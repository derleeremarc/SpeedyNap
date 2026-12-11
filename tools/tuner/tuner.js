// Speedy Nap – Tuner: alle Balancing-Werte einstellen, Kurven ansehen, Konfiguration
// speichern oder direkt im Spiel testen. Daten kommen aus defaults.js (tools/export_tuning.gd).
"use strict";

const D = window.SN_DATA;
const DEF = D.defaults;
const GAME_KEY = "speedynap_tuning";      // liest das Spiel bei ?unlock&cfg=local
const WORK_KEY = "speedynap_tuner_work";  // Arbeitsstand des Tuners
const SALVO_TIME = 1.2;

// ------------------------------------------------------------------ Beschriftungen
const MULT_LABELS = {
  enemy_hp: ["Leben normaler Gegner", "alle Mäuse, Vögel, Bienen …"],
  boss_hp: ["Leben der Endgegner", ""],
  enemy_speed: ["Tempo aller Gegner", ""],
  enemy_reward: ["Leckerlis pro Gegner", "Belohnung beim Verjagen"],
  enemy_disturb: ["Schlafverlust pro Gegner", "wie stark Speedy gestört wird"],
  tower_damage: ["Schaden aller Türme", "Schaden, Schaden/s, Brand …"],
  tower_rate: ["Feuerrate aller Türme", "> 1 = schneller (kürzere Nachladezeit)"],
  tower_range: ["Reichweite aller Türme", ""],
  tower_cost: ["Preise aller Türme", "Bau und Ausbau"],
};
const GAME_LABELS = {
  SHEEP_COST: ["Schaf: Preis", "Leckerlis für das erste Schaf"],
  SHEEP_COST_STEP: ["Schaf: Aufpreis pro Kauf", ""],
  SHEEP_SLEEP: ["Schaf: Schlaf zurück", "von 100"],
  DJ_COST: ["DJ: Preis", ""],
  DJ_COST_STEP: ["DJ: Aufpreis pro Kauf", ""],
  DJ_TIME: ["DJ: Dauer", "Sekunden"],
  DJ_SLOW: ["DJ: Gegnertempo beim Tanzen", "0.4 = 40 % Tempo"],
  SELL_REFUND: ["Verkaufen: Rückerstattung", "0.7 = 70 % des Bezahlten"],
  SKIPPED_BONUS: ["Wellenmodus 6/18: Bonus übersprungener Wellen", "Anteil am Wert der Wellen"],
  BOSS_RAMP_MAX: ["Wellenmodus: max. Endgegner-Steigerungen", "so viele Stufen höchstens"],
};
const DIFF_LABELS = {
  hp: ["Gegner-Leben ×", "nur Wellenmodus (Kampagne: siehe Kampagne)"],
  speed: ["Gegnertempo ×", "nur Wellenmodus"],
  treats: ["Start-Leckerlis", "Wellenmodus und Kampagne"],
  auto: ["Nächste Welle automatisch nach", "Sekunden, 0 = selber starten"],
  boss_ramp: ["Endgegner-Steigerung je Boss", "nur Wellenmodus, +10 % = 0.1"],
};
const CURVE_GROUPS = [
  ["Zähigkeit je Welle", "Leben-Faktor = 1 + Anstieg × Vorlage + Zusatz × (Vorlage − ab)²", [
    ["hp_lin", "Anstieg pro Wellen-Vorlage", ""],
    ["hp_quad", "Zusatz-Anstieg (quadratisch)", "macht späte Wellen deutlich zäher"],
    ["hp_quad_start", "Zusatz ab Vorlage", ""],
    ["endless_hp", "Endlos-Phase: Anstieg", "Zähigkeit pro 25 s nach Welle 12"]]],
  ["Gegnermenge je Welle", "Gesamt-Leben der normalen Gegner einer Vorlage (vor Zähigkeit) = Grund + linear × t + quadratisch × t²", [
    ["target_base", "Grundwert", ""],
    ["target_lin", "linear", ""],
    ["target_quad", "quadratisch", ""],
    ["boss_share", "Anteil in Wellen mit Endgegner", "dort kommen weniger normale Gegner"],
    ["count_min", "Anzahl-Faktor min", "Vorlagen werden höchstens so stark verkleinert"],
    ["count_max", "Anzahl-Faktor max", "… und höchstens so stark vergrössert"]]],
  ["Leckerlis je Welle", "Belohnung normaler Gegner = max(Minimum, 1 − Abnahme × (Vorlage − ab))", [
    ["reward_decay", "Abnahme pro Vorlage", ""],
    ["reward_start", "Abnahme ab Vorlage", ""],
    ["reward_min", "Minimum", "0.7 = höchstens 30 % weniger"]]],
  ["Endgegner in der Kampagne", "Leben höchstens Grundwert + Schritt × Level; Zwischenbosse am Levelanfang schwächer", [
    ["boss_base", "Obergrenze Leben in Level 1", ""],
    ["boss_step", "… plus pro Level", ""],
    ["boss_mid_min", "Zwischenboss am Levelanfang", "Anteil am vollen Leben"],
    ["boss_mid_pow", "Zwischenboss: Kurvenform", "> 1 = bleibt länger schwach"]]],
];
const ENEMY_COLS = [["hp", "Leben"], ["speed", "Tempo"], ["reward", "Leckerlis"], ["disturb", "Schlafverlust"]];
const LEVEL_COLS = [["waves", "Wellen"], ["cap", "Höchste Vorlage"], ["hp", "Leben ×"], ["speed", "Tempo ×"]];
const TOWER_KEYS = {
  cost: "Preis", range: "Reichweite", cooldown: "Nachladezeit (s)", damage: "Schaden", shots: "Schüsse",
  dps: "Schaden pro s", slow: "Verlangsamt auf ×", slow_time: "Verlangsamung (s)", cone: "Kegelbreite",
  push: "Rückstoss", boost: "Boost für alle Türme ×", daze: "Verzücken (s)", daze_cd: "Verzücken Pause (s)",
  back: "Zurücktreiben", float: "Schwebezeit (s)", warp: "Versetzt zurück um", open: "Offen (s)", cap: "Platz",
  splash: "Splash-Radius", ground: "Schaden am Boden ×", pierce: "Durchschlag", speed: "Kugeltempo",
  blast: "Explosionsradius", mines: "Minen höchstens", per_shot: "Minen pro Schuss", burn: "Brand pro s",
  beams: "Strahlen", hit: "Treffer-Schaden", time: "Klebezeit (s)", salvo: "Steine pro Salve",
  pause: "Pause (s)", lie_damage: "Schaden liegender Steine", life: "Liegedauer (s)",
};
const DIFF_COLORS = ["#5fd38a", "#58b4ff", "#ffb43a", "#ff6b6b"];

// ------------------------------------------------------------------ Zustand
const clone = (o) => JSON.parse(JSON.stringify(o));
let cur = clone(DEF);
let cfgName = "";
let tab = "overview";
const view = { level: 23, diff: 3, enemyFilter: "" };

function merge(base, cfg) {
  if (Array.isArray(base)) {
    if (!Array.isArray(cfg)) return base;
    return base.map((v, i) => (i < cfg.length ? merge(v, cfg[i]) : v));
  }
  if (base && typeof base === "object") {
    const out = {};
    for (const k of Object.keys(base)) out[k] = cfg && typeof cfg === "object" && k in cfg ? merge(base[k], cfg[k]) : base[k];
    return out;
  }
  const n = Number(cfg);
  return cfg === undefined || cfg === null || Number.isNaN(n) ? base : n;
}

const same = (a, b) => Math.abs(Number(a) - Number(b)) < 1e-9;

// Nur die Abweichungen von den Grundwerten
function diffCfg() {
  const out = {};
  const sec = (name, fn) => { const v = fn(cur[name], DEF[name]); if (v !== undefined) out[name] = v; };
  const flat = (c, d) => {
    const o = {};
    for (const k of Object.keys(d)) if (!same(c[k], d[k])) o[k] = c[k];
    return Object.keys(o).length ? o : undefined;
  };
  const nested = (c, d) => {
    const o = {};
    for (const k of Object.keys(d)) { const v = flat(c[k], d[k]); if (v) o[k] = v; }
    return Object.keys(o).length ? o : undefined;
  };
  sec("mult", flat);
  sec("game", flat);
  sec("difficulties", nested);
  sec("curve", flat);
  sec("campaign_diff", (c, d) => {
    const o = {};
    for (const k of Object.keys(d)) if (d[k].some((v, i) => !same(v, c[k][i]))) o[k] = c[k];
    return Object.keys(o).length ? o : undefined;
  });
  sec("enemies", nested);
  sec("levels", nested);
  sec("towers", (c, d) => {
    const o = {};
    for (const id of Object.keys(d)) {
      const rows = d[id].map((lv, i) => flat(c[id][i], lv) || {});
      if (rows.some((r) => Object.keys(r).length)) o[id] = rows;
    }
    return Object.keys(o).length ? o : undefined;
  });
  return out;
}

function countChanges(cfg) {
  let n = 0;
  const walk = (v) => {
    if (Array.isArray(v)) { if (v.every((x) => typeof x === "number")) n += 1; else v.forEach(walk); }
    else if (v && typeof v === "object") Object.values(v).forEach(walk);
    else n += 1;
  };
  walk(cfg);
  return n;
}

function exportCfg() {
  const cfg = diffCfg();
  return Object.assign({ name: cfgName || "test", version: D.version }, cfg);
}

function saveWork() {
  localStorage.setItem(WORK_KEY, JSON.stringify({ name: cfgName, cfg: diffCfg() }));
}

function loadCfg(cfg) {
  cur = merge(clone(DEF), cfg || {});
  if (cfg && cfg.name) cfgName = String(cfg.name);
}

// ------------------------------------------------------------------ Spiel-Rechnung
// Wirksame Werte wie im Spiel: Abweichungen plus Gesamt-Faktoren (scripts/tuning.gd)
function effective(c) {
  const e = clone(c);
  const m = (k) => Number(c.mult[k] ?? 1);
  for (const id of Object.keys(e.enemies)) {
    const t = e.enemies[id];
    const f = D.enemies[id].boss ? m("boss_hp") : m("enemy_hp");
    t.hp *= f;
    if ("total_hp" in t) t.total_hp *= f;
    t.speed *= m("enemy_speed");
    t.reward = Math.max(1, Math.round(t.reward * m("enemy_reward")));
    t.disturb *= m("enemy_disturb");
  }
  for (const id of Object.keys(e.towers)) {
    for (const lv of e.towers[id]) {
      for (const k of ["damage", "dps", "hit", "lie_damage", "burn"]) if (k in lv) lv[k] *= m("tower_damage");
      for (const k of ["cooldown", "pause"]) if (k in lv) lv[k] /= Math.max(0.05, m("tower_rate"));
      if (lv.range > 0) lv.range *= m("tower_range");
      lv.cost = Math.max(1, Math.round(lv.cost * m("tower_cost")));
    }
  }
  return e;
}

const waveHp = (C, t) => 1 + C.hp_lin * t + C.hp_quad * Math.max(0, t - C.hp_quad_start) ** 2;
const rewardScale = (C, t) => Math.max(C.reward_min, 1 - C.reward_decay * Math.max(0, t - C.reward_start));
const waveTarget = (C, t) => C.target_base + C.target_lin * t + C.target_quad * t * t;

function templates(lv) {
  const list = [];
  for (let w = 0; w < lv.waves; w++) list.push(Math.round((w * lv.cap) / Math.max(1, lv.waves - 1)));
  return list;
}

function replacement(E, type, allowed) {
  const flying = D.enemies[type].flying;
  const hp = E[type].hp;
  let best = "", bestD = Infinity;
  for (const passFlying of [true, false]) {
    for (const a of allowed) {
      if (passFlying && D.enemies[a].flying !== flying) continue;
      const d = Math.abs(Math.log(E[a].hp / hp));
      if (d < bestD) { bestD = d; best = a; }
    }
    if (best) return best;
  }
  return allowed[0];
}

function waveGroups(e, i, lv, wave, tpl) {
  const meta = D.levels[i];
  const out = [];
  for (const [type0, n0] of D.waves[tpl] || []) {
    if (type0 === "BOSS") continue;
    let type = type0, n = n0;
    if (meta.allowed.length && !meta.allowed.includes(type)) {
      const repl = replacement(e.enemies, type, meta.allowed);
      n = Math.min(Math.max(Math.round((n * e.enemies[type].hp) / e.enemies[repl].hp), 1), n * 3);
      type = repl;
    }
    out.push([type, n]);
  }
  for (const b of meta.bosses[String(wave)] || []) out.splice(Math.min(1, out.length), 0, [b, 1]);
  return out;
}

function scaleGroups(e, groups, t) {
  let raw = 0, hasBoss = false;
  for (const [id, n] of groups) {
    if (D.enemies[id].boss) hasBoss = true;
    else raw += e.enemies[id].hp * n;
  }
  if (raw <= 0) return groups;
  const C = e.curve;
  const k = Math.min(Math.max((waveTarget(C, t) * (hasBoss ? C.boss_share : 1)) / raw, C.count_min), C.count_max);
  return groups.map(([id, n]) => (D.enemies[id].boss ? [id, n] : [id, Math.max(1, Math.round(n * k))]));
}

function bossScale(e, i, lv, id, wave) {
  const C = e.curve;
  const target = C.boss_base + C.boss_step * i;
  const lo = C.boss_mid_min;
  const mid = wave < lv.waves ? lo + (1 - lo) * (wave / lv.waves) ** C.boss_mid_pow : 1;
  const t = e.enemies[id];
  return Math.min(1, target / (t.total_hp ?? t.hp)) * mid;
}

// Grobe Turmkraft: Schaden pro Sekunde auf ein Ziel
function towerDps(id, lv) {
  if (id === "catnip") return 0;
  if (id === "bricks") return (lv.damage * lv.salvo) / (lv.pause + SALVO_TIME);
  if (id === "waffle") return (lv.hit * (lv.shots || 1)) / lv.cooldown + lv.dps * Math.min(1, lv.time / lv.cooldown);
  if (id === "chili") return lv.dps + lv.burn * 0.5;
  if ("dps" in lv) return lv.dps;
  if ("cooldown" in lv && "damage" in lv) return (lv.damage * (lv.shots || 1) * (lv.per_shot || 1)) / lv.cooldown;
  return 0;
}

// Durchschnittliche Turmkraft pro Leckerli (über alle Türme und Stufen)
function towerPower(e) {
  let sum = 0, n = 0;
  for (const id of Object.keys(e.towers)) {
    let paid = 0;
    for (const lv of e.towers[id]) {
      paid += lv.cost;
      const d = towerDps(id, lv);
      if (d > 0) { sum += d / paid; n++; }
    }
  }
  return n ? sum / n : 1;
}

// "Druck" einer Welle: Gegner-Leben × Tempo im Verhältnis zu allen bis dahin verdienten
// Leckerlis (wie tools/difficulty_table.gd), geteilt durch die relative Turmkraft.
function levelPressure(e, i, d, powerRatio) {
  const lv = e.levels[D.levels[i].map];
  const dhp = lv.hp * e.campaign_diff.hp[d];
  const spd = lv.speed * e.campaign_diff.speed[d];
  let treats = e.difficulties[D.difficulties[d].key].treats;
  const tpl = templates(lv);
  const waves = [];
  for (let w = 1; w <= lv.waves; w++) {
    const t = tpl[w - 1];
    const hpMult = waveHp(e.curve, t) * dhp;
    let hp = 0, gain = 0, boss = false;
    for (const [id, n] of scaleGroups(e, waveGroups(e, i, lv, w, t), t)) {
      const T = e.enemies[id];
      let m = hpMult;
      if (D.enemies[id].boss) { m *= bossScale(e, i, lv, id, w); boss = true; }
      hp += (T.total_hp ?? T.hp) * m * n;
      gain += T.reward * n * (D.enemies[id].boss ? 1 : rewardScale(e.curve, t));
    }
    waves.push({ p: (hp * spd) / treats / powerRatio, boss, treats, hp });
    treats += gain;
  }
  return waves;
}

let defEff = null, defPower = 1;
function campaignTable(c) {
  const e = effective(c);
  const ratio = towerPower(e) / defPower;
  const out = [];
  for (let i = 0; i < D.levels.length; i++) {
    const row = [];
    for (let d = 0; d < 4; d++) row.push(levelPressure(e, i, d, ratio));
    out.push(row);
  }
  return out;
}

// ------------------------------------------------------------------ Diagramme
function chart(canvas, opts) {
  const dpr = window.devicePixelRatio || 1;
  const W = canvas.clientWidth, H = opts.height || 300;
  canvas.style.height = H + "px";
  canvas.width = W * dpr; canvas.height = H * dpr;
  const g = canvas.getContext("2d");
  g.scale(dpr, dpr);
  const L = 48, R = 12, T = 12, B = 30;
  let ymax = 0;
  for (const s of opts.series) for (const v of s.values) if (v != null && isFinite(v)) ymax = Math.max(ymax, v);
  if (opts.bars) for (const v of opts.bars.values) ymax = Math.max(ymax, v);
  ymax = niceMax(ymax * 1.05 || 1);
  const n = opts.labels.length;
  const x = (i) => L + ((W - L - R) * (n === 1 ? 0.5 : i / (n - 1)));
  const y = (v) => T + (H - T - B) * (1 - v / ymax);
  g.font = "11px system-ui, sans-serif";
  g.strokeStyle = "#241d48"; g.fillStyle = "#9a93c4"; g.lineWidth = 1;
  for (let k = 0; k <= 4; k++) {
    const v = (ymax * k) / 4;
    g.beginPath(); g.moveTo(L, y(v)); g.lineTo(W - R, y(v)); g.stroke();
    g.textAlign = "right"; g.fillText(fmt(v), L - 6, y(v) + 4);
  }
  g.textAlign = "center";
  const every = Math.ceil(n / 24);
  opts.labels.forEach((lab, i) => { if (i % every === 0) g.fillText(lab, x(i), H - 10); });
  if (opts.marks) {
    g.fillStyle = "#ffb43a22";
    opts.marks.forEach((on, i) => { if (on) g.fillRect(x(i) - 6, T, 12, H - T - B); });
  }
  if (opts.bars) {
    g.fillStyle = opts.bars.color;
    const bw = Math.max(3, (W - L - R) / n / 3);
    opts.bars.values.forEach((v, i) => g.fillRect(x(i) - bw / 2, y(v), bw, y(0) - y(v)));
  }
  for (const s of opts.series) {
    g.strokeStyle = s.color; g.lineWidth = s.dash ? 1.5 : 2.5;
    g.setLineDash(s.dash ? [5, 4] : []);
    g.globalAlpha = s.dash ? 0.6 : 1;
    g.beginPath();
    s.values.forEach((v, i) => (i ? g.lineTo(x(i), y(v)) : g.moveTo(x(i), y(v))));
    g.stroke();
    if (!s.dash) { g.fillStyle = s.color; s.values.forEach((v, i) => { g.beginPath(); g.arc(x(i), y(v), 2.5, 0, 7); g.fill(); }); }
  }
  g.setLineDash([]); g.globalAlpha = 1;
}

function niceMax(v) {
  const p = 10 ** Math.floor(Math.log10(v));
  for (const m of [1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10]) if (m * p >= v) return m * p;
  return v;
}

function fmt(v) {
  if (v == null || !isFinite(v)) return "–";
  const a = Math.abs(v);
  if (a >= 1000) return Math.round(v).toString();
  if (a >= 100) return (Math.round(v * 10) / 10).toString();
  return (Math.round(v * 1000) / 1000).toString();
}

function legend(items) {
  return `<div class="legend">${items.map(([c, t, dash]) => `<span style="color:${c}"><i class="${dash ? "dash" : ""}" style="background:${c}"></i><span style="color:var(--dim)">${t}</span></span>`).join("")}</div>`;
}

// ------------------------------------------------------------------ Eingabefelder
// Pfad z.B. ["enemies","mouse","hp"] → Wert in cur bzw. DEF
const getAt = (o, p) => p.reduce((a, k) => a[k], o);
function setAt(o, p, v) { const last = p[p.length - 1]; getAt(o, p.slice(0, -1))[last] = v; }

function numInput(path, attrs = "") {
  const v = getAt(cur, path), d = getAt(DEF, path);
  return `<input type="number" step="any" data-path='${JSON.stringify(path)}' value="${v}" class="${same(v, d) ? "" : "changed"}" title="Standard: ${d}" ${attrs}>`;
}

function field(path, label, hint = "") {
  const v = getAt(cur, path), d = getAt(DEF, path);
  return `<div class="field ${same(v, d) ? "" : "changed-row"}">
    <div class="lbl">${label}${hint ? `<small>${hint}</small>` : ""}</div>
    <div>${numInput(path)} <button class="small reset" data-reset='${JSON.stringify(path)}' title="auf Standard">↺</button></div>
    <div class="def">Std. ${fmt(d)}</div></div>`;
}

function slider(key) {
  const [label, hint] = MULT_LABELS[key];
  const v = Number(cur.mult[key]);
  const pct = Math.round((v - 1) * 100);
  return `<div class="slider">
    <div>${label}${hint ? `<br><small style="color:var(--dim)">${hint}</small>` : ""}</div>
    <input type="range" min="0.3" max="2.5" step="0.01" value="${v}" data-mult="${key}">
    <input type="number" step="0.01" value="${v}" data-path='["mult","${key}"]' class="${same(v, 1) ? "" : "changed"}">
    <span class="pct ${pct > 0 ? "up" : pct < 0 ? "down" : ""}">${pct > 0 ? "+" : ""}${pct} %</span>
    <button class="small" data-reset='["mult","${key}"]'>↺</button></div>`;
}

// ------------------------------------------------------------------ Seiten
const TABS = [
  ["overview", "Übersicht", null],
  ["mult", "Gesamt-Faktoren", ["mult"]],
  ["diff", "Schwierigkeit & Spiel", ["difficulties", "game", "campaign_diff"]],
  ["curve", "Wellenkurve", ["curve"]],
  ["enemies", "Gegner", ["enemies:normal"]],
  ["bosses", "Endgegner", ["enemies:boss"]],
  ["towers", "Türme", ["towers"]],
  ["campaign", "Kampagne", ["levels", "campaign_diff"]],
];

function tabChanges(secs, cfg) {
  if (!secs) return 0;
  let n = 0;
  for (const s of secs) {
    const [name, kind] = s.split(":");
    let part = cfg[name];
    if (!part) continue;
    if (kind) part = Object.fromEntries(Object.entries(part).filter(([id]) => D.enemies[id].boss === (kind === "boss")));
    n += countChanges(part);
  }
  return n;
}

function renderTabs() {
  const cfg = diffCfg();
  document.getElementById("tabs").innerHTML = TABS.map(([id, name, secs]) => {
    const n = tabChanges(secs, cfg);
    return `<button data-tab="${id}" class="${tab === id ? "active" : ""}">${name}${n ? `<span class="dot">${n}</span>` : ""}</button>`;
  }).join("");
  const total = countChanges(cfg);
  const pill = document.getElementById("changeCount");
  pill.textContent = total === 1 ? "1 Änderung" : `${total} Änderungen`;
  pill.classList.toggle("on", total > 0);
}

const PAGES = {
  overview() {
    const opts = D.levels.map((l, i) => `<option value="${i}" ${i === view.level ? "selected" : ""}>${i + 1}. ${l.name}</option>`).join("");
    const dopts = D.difficulties.map((d, i) => `<option value="${i}" ${i === view.diff ? "selected" : ""}>${d.name}</option>`).join("");
    return `<h2>Übersicht: Druck in der Kampagne</h2>
      <p class="hint"><b>Druck</b> = Leben × Tempo der Gegner einer Welle im Verhältnis zu allen Leckerlis, die man bis zu dieser Welle verdienen kann,
      geteilt durch die relative Turmkraft (Schaden pro Leckerli). Höher = schwieriger. Gestrichelt: Standard, durchgezogen: deine Einstellung.
      Das ist eine Schätzung, das Spiel selbst entscheidet – aber Verhältnisse und Sprünge sieht man gut.</p>
      <div class="card"><h3 style="margin-top:0">Schwierigste Welle je Level</h3>
        ${legend(D.difficulties.map((d, i) => [DIFF_COLORS[i], d.name]).concat([["#9a93c4", "Standard", true]]))}
        <canvas id="cLevels"></canvas></div>
      <div class="card"><h3 style="margin-top:0">Wellen eines Levels</h3>
        <div class="row"><select id="selLevel">${opts}</select><select id="selDiff">${dopts}</select>
        <span id="levelInfo" style="color:var(--dim)"></span></div>
        ${legend([["#ffb43a", "Druck (deine Einstellung)"], ["#9a93c4", "Standard", true], ["#58b4ff55", "Leckerlis zu Wellenbeginn (rechte Skala nicht gezeigt)"], ["#ffb43a44", "Welle mit Endgegner"]])}
        <canvas id="cWaves"></canvas></div>
      <div class="card"><h3 style="margin-top:0">Turmkraft</h3><div id="powerInfo"></div></div>`;
  },
  mult() {
    return `<h2>Gesamt-Faktoren</h2>
      <p class="hint">Grobe Hebel für alles auf einmal. Sie wirken zusätzlich zu den Einzelwerten der anderen Seiten.
      Beispiel: „Leben normaler Gegner“ 1.15 macht alle normalen Gegner 15 % zäher.</p>
      <div class="card">${Object.keys(MULT_LABELS).map(slider).join("")}</div>`;
  },
  diff() {
    const cols = D.difficulties.map((d) => `<th>${d.name}</th>`).join("");
    const rows = Object.keys(DIFF_LABELS).map((k) => `<tr><td>${DIFF_LABELS[k][0]}<span class="tag">${DIFF_LABELS[k][1]}</span></td>${
      D.difficulties.map((d) => cell(["difficulties", d.key, k])).join("")}</tr>`).join("");
    const camp = ["hp", "speed"].map((k) => `<tr><td>${k === "hp" ? "Gegner-Leben ×" : "Gegnertempo ×"}<span class="tag">Kampagne, zusätzlich zum Level-Wert</span></td>${
      D.difficulties.map((d, i) => cell(["campaign_diff", k, i])).join("")}</tr>`).join("");
    return `<h2>Schwierigkeit & Spiel</h2>
      <div class="card tables-scroll"><h3 style="margin-top:0">Schwierigkeitsstufen</h3>
      <table><tr><th></th>${cols}</tr>${rows}${camp}</table></div>
      <div class="card"><h3 style="margin-top:0">Hilfen und Wirtschaft</h3>
      ${Object.keys(GAME_LABELS).map((k) => field(["game", k], GAME_LABELS[k][0], GAME_LABELS[k][1])).join("")}</div>`;
  },
  curve() {
    return `<h2>Wellenkurve</h2>
      <p class="hint">Gilt für Kampagne und Wellenmodus. Eine „Vorlage“ ist eine der 18 Wellen-Vorlagen (0 = erste, leichteste);
      die Kampagne verteilt ihre Wellen gleichmässig von 0 bis zur „höchsten Vorlage“ des Levels.</p>
      <div class="grid">${CURVE_GROUPS.map(([title, hint, keys]) => `<div class="card"><h3 style="margin-top:0">${title}</h3>
        <p class="hint">${hint}</p>${keys.map(([k, l, h]) => field(["curve", k], l, h)).join("")}</div>`).join("")}</div>
      <div class="grid">
        <div class="card"><h3 style="margin-top:0">Zähigkeit je Vorlage</h3>${legend([["#ff6b6b", "aktuell"], ["#9a93c4", "Standard", true]])}<canvas id="cHp"></canvas></div>
        <div class="card"><h3 style="margin-top:0">Gegner-Leben je Vorlage (Menge × Zähigkeit)</h3>${legend([["#ffb43a", "aktuell"], ["#9a93c4", "Standard", true]])}<canvas id="cTarget"></canvas></div>
        <div class="card"><h3 style="margin-top:0">Leckerli-Faktor je Vorlage</h3>${legend([["#5fd38a", "aktuell"], ["#9a93c4", "Standard", true]])}<canvas id="cReward"></canvas></div>
      </div>`;
  },
  enemies() { return enemyPage(false); },
  bosses() { return enemyPage(true); },
  towers() {
    const e = effective(cur);
    return `<h2>Türme</h2>
      <p class="hint">Alle Werte je Ausbaustufe. „≈ Schaden/s“ ist eine grobe Schätzung auf ein Ziel (mit den Gesamt-Faktoren),
      „pro 100 Leckerlis“ bezieht sich auf alles bis zu dieser Stufe Bezahlte.</p>
      <div class="grid wide">${Object.keys(D.towers).map((id) => {
        const t = D.towers[id];
        const keys = Object.keys(DEF.towers[id][0]);
        let paid = 0;
        const dps = e.towers[id].map((lv) => towerDps(id, lv));
        const per = e.towers[id].map((lv, i) => { paid += lv.cost; return dps[i] ? (dps[i] / paid) * 100 : 0; });
        return `<div class="card tower-card"><h3 style="margin-top:0">${t.name}
          <span class="tag" style="color:var(--dim);font-size:12px;font-weight:400">${t.air && t.ground ? "Luft + Boden" : t.ground ? "nur Boden" : "Hilfsturm"}</span></h3>
          <table><tr><th></th>${t.titles.map((x, i) => `<th title="${x}">Stufe ${i + 1}</th>`).join("")}</tr>
          ${keys.map((k) => `<tr><td>${TOWER_KEYS[k] || k}</td>${DEF.towers[id].map((_, i) => cell(["towers", id, i, k])).join("")}</tr>`).join("")}
          ${dps.some((v) => v) ? `<tr><td>≈ Schaden/s</td>${dps.map((v) => `<td>${fmt(v)}</td>`).join("")}</tr>
          <tr><td>≈ Schaden/s pro 100 Leckerlis</td>${per.map((v) => `<td>${fmt(v)}</td>`).join("")}</tr>` : ""}
          </table></div>`;
      }).join("")}</div>`;
  },
  campaign() {
    return `<h2>Kampagne</h2>
      <p class="hint">Je Level: Anzahl Wellen, höchste Wellen-Vorlage (0–17) und Grund-Zähigkeit/-Tempo (gilt auf Leicht;
      Mittel/Schwer/Extrem multiplizieren mit den Werten unter „Schwierigkeit & Spiel“).</p>
      <div class="card tables-scroll"><table><tr><th>Level</th>${LEVEL_COLS.map(([, l]) => `<th>${l}</th>`).join("")}<th>Endgegner (Welle)</th></tr>
      ${D.levels.map((l, i) => `<tr><td>${i + 1}. ${l.name}</td>${LEVEL_COLS.map(([k]) => cell(["levels", l.map, k])).join("")}
        <td style="text-align:left;color:var(--dim)">${Object.entries(l.bosses).map(([w, b]) => b.map((id) => `${D.enemies[id].name} (${w})`).join(", ")).join(", ")}</td></tr>`).join("")}
      </table></div>`;
  },
};

function cell(path) {
  const v = getAt(cur, path), d = getAt(DEF, path);
  return `<td class="${same(v, d) ? "" : "changed-cell"}">${numInput(path)}</td>`;
}

function enemyPage(boss) {
  const ids = Object.keys(D.enemies).filter((id) => D.enemies[id].boss === boss && id !== "dragon_seg" || (boss && id === "dragon_seg"));
  const f = view.enemyFilter.toLowerCase();
  const shown = ids.filter((id) => !f || D.enemies[id].name.toLowerCase().includes(f) || id.includes(f));
  const cols = ENEMY_COLS.concat(boss ? [["total_hp", "Leben gesamt"]] : []);
  return `<h2>${boss ? "Endgegner" : "Gegner"}</h2>
    <p class="hint">${boss ? "Leben der Endgegner. In der Kampagne werden sie zusätzlich je Level begrenzt (siehe Wellenkurve › Endgegner in der Kampagne). „Leben gesamt“ gilt nur für den Festdrachen (alle Teile)." :
      "Tempo in Pixel pro Sekunde, Schlafverlust in Punkten (Speedy hat 100). „Fliegt“ = nur Lufttürme treffen bzw. fliegt direkt zu Speedy."}</p>
    <div class="filter"><input type="text" id="enemyFilter" placeholder="Suchen …" value="${view.enemyFilter}"></div>
    <div class="card tables-scroll"><table><tr><th>${boss ? "Endgegner" : "Gegner"}</th>${cols.map(([, l]) => `<th>${l}</th>`).join("")}</tr>
    ${shown.map((id) => `<tr><td>${D.enemies[id].name}<span class="tag">${id}${D.enemies[id].flying ? " · fliegt" : ""}</span></td>
      ${cols.map(([k]) => (k in DEF.enemies[id] ? cell(["enemies", id, k]) : "<td></td>")).join("")}</tr>`).join("")}
    </table></div>`;
}

// ------------------------------------------------------------------ Zeichnen
function render(keepScroll) {
  const y = window.scrollY;
  renderTabs();
  document.getElementById("page").innerHTML = PAGES[tab]();
  document.getElementById("cfgName").value = cfgName;
  drawCharts();
  if (keepScroll) window.scrollTo(0, y);
}

function drawCharts() {
  if (tab === "overview") {
    const now = campaignTable(cur);
    const def = campaignTable(DEF);
    const maxOf = (tbl, d) => tbl.map((row) => Math.max(...row[d].map((w) => w.p)));
    const series = [];
    for (let d = 0; d < 4; d++) series.push({ values: maxOf(def, d), color: DIFF_COLORS[d], dash: true });
    for (let d = 0; d < 4; d++) series.push({ values: maxOf(now, d), color: DIFF_COLORS[d] });
    chart(document.getElementById("cLevels"), { labels: D.levels.map((_, i) => String(i + 1)), series, height: 320 });
    const w = now[view.level][view.diff], wd = def[view.level][view.diff];
    const tmax = Math.max(...w.map((x) => x.treats));
    const pmax = Math.max(...w.map((x) => x.p), ...wd.map((x) => x.p));
    const n = Math.max(w.length, wd.length);
    const pad = (arr) => Array.from({ length: n }, (_, i) => (i < arr.length ? arr[i] : null));
    chart(document.getElementById("cWaves"), {
      labels: Array.from({ length: n }, (_, i) => String(i + 1)), height: 280,
      marks: pad(w.map((x) => x.boss)),
      bars: { values: pad(w.map((x) => (x.treats / tmax) * pmax * 0.9)).map((v) => v ?? 0), color: "#58b4ff33" },
      series: [{ values: pad(wd.map((x) => x.p)), color: "#9a93c4", dash: true }, { values: pad(w.map((x) => x.p)), color: "#ffb43a" }],
    });
    const lv = effective(cur).levels[D.levels[view.level].map];
    document.getElementById("levelInfo").textContent = `${lv.waves} Wellen · höchste Vorlage ${lv.cap} · schwerste Welle ${
      1 + w.reduce((b, x, i) => (x.p > w[b].p ? i : b), 0)} (Druck ${fmt(Math.max(...w.map((x) => x.p)))}, Standard ${fmt(Math.max(...wd.map((x) => x.p)))})`;
    const ratio = towerPower(effective(cur)) / defPower;
    document.getElementById("powerInfo").innerHTML = `Durchschnittlicher Schaden pro Leckerli aller Türme: <b>${Math.round(ratio * 100)} %</b> vom Standard.
      ${ratio > 1.001 ? "Türme sind stärker – der Druck sinkt entsprechend." : ratio < 0.999 ? "Türme sind schwächer – der Druck steigt entsprechend." : ""}`;
  }
  if (tab === "curve") {
    const ts = Array.from({ length: 18 }, (_, i) => i);
    const lab = ts.map(String);
    const C = cur.curve, Cd = DEF.curve;
    chart(document.getElementById("cHp"), { labels: lab, height: 220, series: [
      { values: ts.map((t) => waveHp(Cd, t)), color: "#9a93c4", dash: true }, { values: ts.map((t) => waveHp(C, t)), color: "#ff6b6b" }] });
    chart(document.getElementById("cTarget"), { labels: lab, height: 220, series: [
      { values: ts.map((t) => waveTarget(Cd, t) * waveHp(Cd, t)), color: "#9a93c4", dash: true },
      { values: ts.map((t) => waveTarget(C, t) * waveHp(C, t)), color: "#ffb43a" }] });
    chart(document.getElementById("cReward"), { labels: lab, height: 220, series: [
      { values: ts.map((t) => rewardScale(Cd, t)), color: "#9a93c4", dash: true }, { values: ts.map((t) => rewardScale(C, t)), color: "#5fd38a" }] });
  }
}

// ------------------------------------------------------------------ Bedienung
function changed() {
  saveWork();
  render(true);
}

function toast(html, ms = 5000) {
  const t = document.createElement("div");
  t.className = "toast"; t.innerHTML = html;
  document.body.appendChild(t);
  setTimeout(() => t.remove(), ms);
}

function download(name, text) {
  const a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([text], { type: "application/json" }));
  a.download = name;
  a.click();
  setTimeout(() => URL.revokeObjectURL(a.href), 1000);
}

const safeName = () => (cfgName || "test").replace(/[^A-Za-z0-9_-]/g, "-");

document.addEventListener("change", (ev) => {
  const el = ev.target;
  if (el.dataset.path) {
    const v = parseFloat(el.value);
    if (!Number.isNaN(v)) setAt(cur, JSON.parse(el.dataset.path), v);
    changed();
  } else if (el.id === "selLevel") { view.level = Number(el.value); render(true); }
  else if (el.id === "selDiff") { view.diff = Number(el.value); render(true); }
  else if (el.id === "cfgName") { cfgName = el.value.trim(); saveWork(); }
});

document.addEventListener("input", (ev) => {
  const el = ev.target;
  if (el.dataset.mult) {
    cur.mult[el.dataset.mult] = Number(el.value);
    const row = el.closest(".slider");
    const num = row.querySelector("input[type=number]");
    num.value = el.value;
    const pct = Math.round((Number(el.value) - 1) * 100);
    const p = row.querySelector(".pct");
    p.textContent = `${pct > 0 ? "+" : ""}${pct} %`;
    p.className = "pct " + (pct > 0 ? "up" : pct < 0 ? "down" : "");
  } else if (el.id === "enemyFilter") {
    view.enemyFilter = el.value;
    const pos = el.selectionStart;
    render(true);
    const f = document.getElementById("enemyFilter");
    f.focus(); f.setSelectionRange(pos, pos);
  }
});

document.addEventListener("pointerup", (ev) => { if (ev.target.dataset && ev.target.dataset.mult) changed(); });
document.addEventListener("keyup", (ev) => { if (ev.target.dataset && ev.target.dataset.mult) changed(); });

document.addEventListener("click", (ev) => {
  const el = ev.target.closest("button");
  if (!el) return;
  if (el.dataset.tab) { tab = el.dataset.tab; history.replaceState(null, "", "#" + tab); render(false); window.scrollTo(0, 0); }
  else if (el.dataset.reset) { const p = JSON.parse(el.dataset.reset); setAt(cur, p, getAt(DEF, p)); changed(); }
  else if (el.id === "btnSave") {
    download(safeName() + ".json", JSON.stringify(exportCfg(), null, 2));
    toast(`Gespeichert als <code>${safeName()}.json</code>. Hochladen: <code>deploy\\upload_tuning.ps1 ${safeName()}.json</code>,
      dann im Spiel <code>?unlock&amp;cfg=${safeName()}</code>.`, 9000);
  } else if (el.id === "btnLoad") document.getElementById("fileInput").click();
  else if (el.id === "btnReset") {
    if (confirm("Alle Änderungen verwerfen und zu den Standardwerten zurück?")) { cur = clone(DEF); cfgName = ""; changed(); }
  } else if (el.id === "btnTest") {
    localStorage.setItem(GAME_KEY, JSON.stringify(exportCfg()));
    if (location.protocol.startsWith("http")) {
      window.open(new URL("../?unlock&cfg=local", location.href).href, "speedynap-test");
    } else {
      toast("„Im Spiel testen“ geht nur, wenn der Tuner auf dem Server läuft (…/tuner/). Lokal: als Datei speichern und als <code>tuning.json</code> ablegen (siehe unten).", 9000);
    }
  }
});

document.getElementById("fileInput").addEventListener("change", async (ev) => {
  const file = ev.target.files[0];
  if (!file) return;
  try {
    const cfg = JSON.parse(await file.text());
    loadCfg(cfg);
    if (!cfg.name) cfgName = file.name.replace(/\.json$/i, "");
    changed();
    toast(`„${cfgName}“ geladen: ${countChanges(diffCfg())} Änderungen.`);
  } catch (e) {
    toast("Die Datei ist keine gültige Konfiguration.");
  }
  ev.target.value = "";
});

window.addEventListener("resize", () => drawCharts());

// ------------------------------------------------------------------ Start
(function init() {
  defEff = effective(DEF);
  defPower = towerPower(defEff);
  try {
    const work = JSON.parse(localStorage.getItem(WORK_KEY) || "null");
    if (work) { loadCfg(work.cfg); cfgName = work.name || ""; }
  } catch (e) { /* alter Stand: ignorieren */ }
  const dir = "%APPDATA%\\Godot\\app_userdata\\Speedy Nap\\tuning.json";
  document.getElementById("foot").innerHTML = `Spielstand der Werte: Version ${D.version || "?"} ·
    Testen im Browser: <b>▶ Im Spiel testen</b> (öffnet <code>?unlock&amp;cfg=local</code>) ·
    Auf dem Server: Datei speichern, mit <code>deploy\\upload_tuning.ps1 datei.json</code> hochladen, dann <code>?unlock&amp;cfg=name</code> (auch auf dem Handy) ·
    Lokal im Godot-Editor: Datei als <code>${dir}</code> ablegen · Mit Test-Konfiguration wird nichts gespeichert und nichts an die Rangliste geschickt.`;
  const h = location.hash.slice(1);
  if (PAGES[h]) tab = h;
  render(false);
})();
