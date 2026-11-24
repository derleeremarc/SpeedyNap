"""Weltrangliste für Speedy Nap: kleiner HTTP-Dienst ohne Abhängigkeiten (nur Python-Standardbibliothek).

Läuft im Container speedynap-api hinter Caddy (https://speedynap.sabineundmarc.ch/api/...).
Gespeichert wird pro Spieler (zufällige Kennung aus dem Spiel) und Tabelle nur der beste Wert
und der selbst gewählte Name - keine IP-Adressen, keine Geräte-Daten.

  POST /api/sync    {"player": "<32 hex>", "name": "...", "scores": {"w12_0": 1234, ...}}
                    -> {"ranks": {"w12_0": 7, ...}}   (Bestwerte übernehmen, Name überall setzen)
  GET  /api/top?board=w12_0&player=<id>
                    -> {"top": [{"name": "...", "score": 1, "me": false}, ...], "me": {"rank": 7, "score": 1} | null, "count": 42}
  POST /api/delete  {"player": "<32 hex>"}  -> {"ok": true}   (alle Einträge löschen, beim Austreten)
"""

import json
import os
import re
import sqlite3
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

DB_PATH = os.environ.get("BOARD_DB", "/data/board.db")
PORT = int(os.environ.get("BOARD_PORT", "8080"))
TOP_N = 20
MAX_SCORE = 50_000_000
MAX_NAME = 16
MAX_BODY = 4096
# Schreib-Anfragen pro IP-Adresse (nur im Speicher, wird nie gespeichert)
WRITE_LIMIT = 40
WRITE_WINDOW = 600.0

DIFFS = range(4)
BOARDS = {f"w{w}_{d}" for w in (6, 12, 18) for d in DIFFS}
BOARDS |= {f"endless_{d}" for d in DIFFS} | {f"campaign_{d}" for d in DIFFS}
PLAYER_RE = re.compile(r"^[0-9a-f]{32}$")

_lock = threading.Lock()
_hits: dict[str, list[float]] = {}


def db() -> sqlite3.Connection:
    con = sqlite3.connect(DB_PATH, timeout=10)
    con.execute("PRAGMA journal_mode=WAL")
    return con


def init_db() -> None:
    with db() as con:
        con.execute(
            "CREATE TABLE IF NOT EXISTS scores (player TEXT NOT NULL, board TEXT NOT NULL, name TEXT NOT NULL,"
            " score INTEGER NOT NULL, updated INTEGER NOT NULL, PRIMARY KEY (player, board))"
        )
        con.execute("CREATE INDEX IF NOT EXISTS by_board ON scores (board, score DESC)")


def clean_name(raw) -> str:
    name = "".join(ch for ch in str(raw or "") if ch.isprintable()).strip()
    name = re.sub(r"\s+", " ", name)[:MAX_NAME].strip()
    return name or "Speedy-Fan"


def rate_ok(ip: str) -> bool:
    now = time.monotonic()
    with _lock:
        hits = [t for t in _hits.get(ip, []) if now - t < WRITE_WINDOW]
        if len(hits) >= WRITE_LIMIT:
            _hits[ip] = hits
            return False
        hits.append(now)
        _hits[ip] = hits
        if len(_hits) > 10000:  # alte Einträge wegräumen
            for k in [k for k, v in _hits.items() if not v or now - v[-1] > WRITE_WINDOW]:
                del _hits[k]
        return True


def rank_of(con: sqlite3.Connection, board: str, score: int) -> int:
    return con.execute("SELECT COUNT(*) FROM scores WHERE board = ? AND score > ?", (board, score)).fetchone()[0] + 1


class Handler(BaseHTTPRequestHandler):
    server_version = "SpeedyNapBoard"
    sys_version = ""

    def log_message(self, fmt, *args):  # keine Zugriffs-Logs (enthielten IP-Adressen)
        pass

    def _send(self, code: int, data: dict) -> None:
        body = json.dumps(data, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def _client_ip(self) -> str:
        # Caddy setzt X-Forwarded-For selbst (eingehende Werte von aussen werden nicht übernommen)
        return (self.headers.get("X-Forwarded-For") or self.client_address[0]).split(",")[-1].strip()

    def _json_body(self):
        length = int(self.headers.get("Content-Length") or 0)
        if length <= 0 or length > MAX_BODY:
            return None
        try:
            data = json.loads(self.rfile.read(length).decode("utf-8"))
        except (ValueError, UnicodeDecodeError):
            return None
        return data if isinstance(data, dict) else None

    def do_GET(self):
        url = urlparse(self.path)
        if url.path != "/api/top":
            return self._send(404, {"error": "not found"})
        q = parse_qs(url.query)
        board = (q.get("board") or [""])[0]
        player = (q.get("player") or [""])[0]
        if board not in BOARDS:
            return self._send(400, {"error": "board"})
        with db() as con:
            rows = con.execute(
                "SELECT player, name, score FROM scores WHERE board = ? ORDER BY score DESC, updated ASC LIMIT ?",
                (board, TOP_N),
            ).fetchall()
            count = con.execute("SELECT COUNT(*) FROM scores WHERE board = ?", (board,)).fetchone()[0]
            me = None
            if PLAYER_RE.match(player):
                row = con.execute("SELECT score FROM scores WHERE board = ? AND player = ?", (board, player)).fetchone()
                if row:
                    me = {"rank": rank_of(con, board, row[0]), "score": row[0]}
            top = []
            for p, name, score in rows:
                top.append({"name": name, "score": score, "rank": rank_of(con, board, score), "me": p == player})
        self._send(200, {"top": top, "me": me, "count": count})

    def do_POST(self):
        path = urlparse(self.path).path
        if path not in ("/api/sync", "/api/delete"):
            return self._send(404, {"error": "not found"})
        if not rate_ok(self._client_ip()):
            return self._send(429, {"error": "too many requests"})
        data = self._json_body()
        if data is None or not PLAYER_RE.match(str(data.get("player", ""))):
            return self._send(400, {"error": "bad request"})
        player = data["player"]
        if path == "/api/delete":
            with db() as con:
                con.execute("DELETE FROM scores WHERE player = ?", (player,))
            return self._send(200, {"ok": True})
        name = clean_name(data.get("name"))
        scores = data.get("scores")
        if not isinstance(scores, dict):
            return self._send(400, {"error": "scores"})
        now = int(time.time())
        ranks = {}
        with db() as con:
            con.execute("UPDATE scores SET name = ? WHERE player = ?", (name, player))
            for board, score in scores.items():
                if board not in BOARDS or not isinstance(score, int) or isinstance(score, bool):
                    continue
                if score <= 0 or score > MAX_SCORE:
                    continue
                con.execute(
                    "INSERT INTO scores (player, board, name, score, updated) VALUES (?, ?, ?, ?, ?)"
                    " ON CONFLICT (player, board) DO UPDATE SET score = excluded.score, updated = excluded.updated"
                    " WHERE excluded.score > scores.score",
                    (player, board, name, score, now),
                )
                best = con.execute("SELECT score FROM scores WHERE board = ? AND player = ?", (board, player)).fetchone()[0]
                ranks[board] = rank_of(con, board, best)
        self._send(200, {"ranks": ranks})


if __name__ == "__main__":
    init_db()
    ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
