extends Node
## Weltrangliste (Autoload "Board"). Nur wer mitmacht (Game.board_optin) schickt Punkte:
## eine zufällige Spieler-Kennung, den gewählten Namen und die eigenen Bestwerte.
## Der Server liegt neben der Webversion (deploy/leaderboard/server.py).

signal synced(ranks: Dictionary)          ## eigene Plätze je Tabelle nach dem Abgleich
signal top_loaded(board: String, data: Dictionary)   ## {top: [...], me: {...} | null, count}
signal top_failed(board: String)

const TIMEOUT := 8.0

## Für Tests umstellbar (z.B. auf eine nicht erreichbare Adresse)
var api := "https://speedynap.sabineundmarc.ch/api"

var last_ranks := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func active() -> bool:
	return Game.board_optin and Game.board_name != "" and Game.persist


## Mitmachen mit diesem Namen (oder nur den Namen ändern).
func join(player_name: String) -> void:
	if Game.player_id == "":
		Game.player_id = Crypto.new().generate_random_bytes(16).hex_encode()
	Game.board_name = player_name.strip_edges().left(16)
	Game.board_optin = Game.board_name != ""
	Game.save_settings()
	sync()


## Austreten: alle Einträge auf dem Server löschen, die Kennung vergessen.
func leave() -> void:
	if Game.player_id != "":
		_request("/delete", HTTPClient.METHOD_POST, {"player": Game.player_id}, func(_c: int, _d): pass)
	Game.board_optin = false
	Game.player_id = ""
	last_ranks = {}
	Game.save_settings()


## Eigene Bestwerte hochladen; der Server behält jeweils den besten.
func sync() -> void:
	if not active():
		return
	var body := {"player": Game.player_id, "name": Game.board_name, "scores": Game.board_scores()}
	_request("/sync", HTTPClient.METHOD_POST, body, func(code: int, data):
		if code == 200 and data is Dictionary and data.get("ranks") is Dictionary:
			last_ranks = data["ranks"]
			synced.emit(last_ranks))


func load_top(board: String) -> void:
	var url := "/top?board=" + board.uri_encode()
	if Game.player_id != "":
		url += "&player=" + Game.player_id
	_request(url, HTTPClient.METHOD_GET, null, func(code: int, data):
		if code == 200 and data is Dictionary:
			top_loaded.emit(board, data)
		else:
			top_failed.emit(board))


func _init() -> void:
	if OS.get_environment("SN_API") != "":
		api = OS.get_environment("SN_API")


## Alle Antworten kommen verzögert (nie noch während des Aufrufs) und nie doppelt, auch
## wenn das Netz fehlt: so kann die Anzeige, die gefragt hat, nicht über sich selbst stolpern.
func _request(path: String, method: int, body, done: Callable) -> void:
	if not is_inside_tree():
		return
	var http := HTTPRequest.new()
	http.timeout = TIMEOUT
	http.use_threads = false
	add_child(http)
	var state := {"done": false}
	var finish := func(code: int, data):
		if state["done"]:
			return
		state["done"] = true
		if is_instance_valid(http):
			http.queue_free()
		done.call(code, data)
	http.request_completed.connect(func(result: int, code: int, _h: PackedStringArray, raw: PackedByteArray):
		var ok := result == HTTPRequest.RESULT_SUCCESS and code == 200
		var data = null
		if ok and raw.size() > 0:
			var json := JSON.new()
			if json.parse(raw.get_string_from_utf8()) == OK:
				data = json.data
		finish.call(code if result == HTTPRequest.RESULT_SUCCESS else 0, data))
	var headers := PackedStringArray(["Content-Type: application/json"])
	var err := http.request(api + path, headers, method, JSON.stringify(body) if body != null else "")
	if err != OK:
		finish.call_deferred(0, null)
