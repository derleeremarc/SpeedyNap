class_name Tuning
## Test-Einstellungen fürs Balancing (nur mit Cheat bzw. lokal): eine JSON-Konfiguration
## überschreibt Gegner-, Turm-, Kampagnen- und Schwierigkeitswerte zur Laufzeit.
## Erstellt werden die Konfigurationen mit dem Tuner (tools/tuner/index.html).
##
## Aufbau einer Konfiguration (alles optional, nur Abweichungen nötig):
##   {"name": "...",
##    "mult":  {"enemy_hp": 1.1, "boss_hp": 1, "enemy_speed": 1, "enemy_reward": 1, "enemy_disturb": 1,
##              "tower_damage": 1, "tower_cost": 1, "tower_range": 1, "tower_rate": 1},
##    "game":  {"SHEEP_SLEEP": 20, ...},
##    "difficulties": {"EASY": {"hp": 0.8, ...}, ...},
##    "campaign_diff": {"hp": [1, 1.4, 1.85, 2.35], "speed": [...]},
##    "curve": {"hp_lin": 0.15, ...},
##    "enemies": {"mouse": {"hp": 22, ...}, ...},
##    "towers": {"yarn": [{"damage": 14}, {}, {}], ...},
##    "levels": {"living": {"waves": 4, ...}, ...}}

## Einfache Spielwerte in Game, die eingestellt werden können
const GAME_KEYS := ["SHEEP_SLEEP", "SHEEP_COST", "SHEEP_COST_STEP", "DJ_TIME", "DJ_SLOW", "DJ_COST",
	"DJ_COST_STEP", "BOSS_RAMP_MAX", "SKIPPED_BONUS", "SELL_REFUND"]
const DIFF_KEYS := ["hp", "speed", "treats", "auto", "boss_ramp"]
const ENEMY_KEYS := ["hp", "speed", "reward", "disturb", "total_hp"]
const LEVEL_KEYS := ["waves", "cap", "hp", "speed"]
## Turmwerte, die keine Zahlen fürs Balancing sind
const TOWER_SKIP := ["title"]
const MULT_KEYS := ["enemy_hp", "boss_hp", "enemy_speed", "enemy_reward", "enemy_disturb",
	"tower_damage", "tower_cost", "tower_range", "tower_rate"]
## Welche Turmwerte von welchem Gesamt-Faktor betroffen sind
const DAMAGE_KEYS := ["damage", "dps", "hit", "lie_damage", "burn"]
const RATE_KEYS := ["cooldown", "pause"]   ## kürzer = schneller

## Name der aktiven Konfiguration ("" = keine)
static var active_name := ""
static var _base := {}   ## Grundwerte vor der ersten Änderung (für erneutes Anwenden)


## Alle einstellbaren Grundwerte (für den Tuner, siehe tools/export_tuning.gd).
static func defaults() -> Dictionary:
	if not _base.is_empty():
		return _base.duplicate(true)
	return _snapshot()


static func _snapshot() -> Dictionary:
	var g := _game()
	var out := {"mult": {}, "game": {}, "difficulties": {}, "curve": Campaign.CURVE.duplicate(),
		"campaign_diff": {"hp": g.CAMPAIGN_HP.duplicate(), "speed": g.CAMPAIGN_SPEED.duplicate()},
		"enemies": {}, "towers": {}, "levels": {}}
	for k in MULT_KEYS:
		out["mult"][k] = 1.0
	for k in GAME_KEYS:
		out["game"][k] = g.get(k)
	for d: Dictionary in g.DIFFICULTIES:
		var row := {}
		for k in DIFF_KEYS:
			row[k] = d[k]
		out["difficulties"][d["key"]] = row
	for id: String in Enemy.TYPES:
		var row := {}
		for k in ENEMY_KEYS:
			if Enemy.TYPES[id].has(k):
				row[k] = Enemy.TYPES[id][k]
		out["enemies"][id] = row
	for id: String in Tower.TYPES:
		var levels: Array = []
		for lv: Dictionary in Tower.TYPES[id]["levels"]:
			var row := {}
			for k: String in lv:
				if not TOWER_SKIP.has(k) and (lv[k] is float or lv[k] is int):
					row[k] = lv[k]
			levels.append(row)
		out["towers"][id] = levels
	for lv: Dictionary in Campaign.LEVELS:
		var row := {}
		for k in LEVEL_KEYS:
			row[k] = lv[k]
		out["levels"][lv["map"]] = row
	return out


## Konfiguration anwenden: zuerst alles auf die Grundwerte zurück, dann die Abweichungen,
## zuletzt die Gesamt-Faktoren ("mult").
static func apply(cfg: Dictionary, config_name: String = "") -> void:
	if _base.is_empty():
		_base = _snapshot()
	_write(_base)
	_write(cfg)
	_apply_mult(cfg.get("mult", {}))
	active_name = config_name if config_name != "" else str(cfg.get("name", "Test"))


## Zurück zu den Grundwerten.
static func clear() -> void:
	if not _base.is_empty():
		_write(_base)
	active_name = ""


static func _write(cfg: Dictionary) -> void:
	var g := _game()
	var game_cfg: Dictionary = cfg.get("game", {})
	for k: String in game_cfg:
		if GAME_KEYS.has(k):
			var old = g.get(k)
			g.set(k, int(game_cfg[k]) if old is int else float(game_cfg[k]))
	var diffs: Dictionary = cfg.get("difficulties", {})
	for d: Dictionary in g.DIFFICULTIES:
		var row: Dictionary = diffs.get(d["key"], {})
		for k: String in row:
			if DIFF_KEYS.has(k):
				d[k] = _same_type(d[k], row[k])
	var cd: Dictionary = cfg.get("campaign_diff", {})
	for i in g.CAMPAIGN_HP.size():
		if cd.has("hp") and i < cd["hp"].size():
			g.CAMPAIGN_HP[i] = float(cd["hp"][i])
		if cd.has("speed") and i < cd["speed"].size():
			g.CAMPAIGN_SPEED[i] = float(cd["speed"][i])
	var curve: Dictionary = cfg.get("curve", {})
	for k: String in curve:
		if Campaign.CURVE.has(k):
			Campaign.CURVE[k] = float(curve[k])
	var enemies: Dictionary = cfg.get("enemies", {})
	for id: String in enemies:
		if Enemy.TYPES.has(id):
			for k: String in enemies[id]:
				if ENEMY_KEYS.has(k) and Enemy.TYPES[id].has(k):
					Enemy.TYPES[id][k] = _same_type(Enemy.TYPES[id][k], enemies[id][k])
	var towers: Dictionary = cfg.get("towers", {})
	for id: String in towers:
		if not Tower.TYPES.has(id):
			continue
		var levels: Array = Tower.TYPES[id]["levels"]
		var rows: Array = towers[id]
		for i in mini(levels.size(), rows.size()):
			var row: Dictionary = rows[i] if rows[i] is Dictionary else {}
			for k: String in row:
				if levels[i].has(k) and not TOWER_SKIP.has(k):
					levels[i][k] = _same_type(levels[i][k], row[k])
	var lvs: Dictionary = cfg.get("levels", {})
	for lv: Dictionary in Campaign.LEVELS:
		var row: Dictionary = lvs.get(lv["map"], {})
		for k: String in row:
			if LEVEL_KEYS.has(k):
				lv[k] = _same_type(lv[k], row[k])


static func _apply_mult(m: Dictionary) -> void:
	var f := func(k: String) -> float: return float(m.get(k, 1.0))
	for id: String in Enemy.TYPES:
		var e: Dictionary = Enemy.TYPES[id]
		var hp_f: float = f.call("boss_hp") if e.get("boss", false) else f.call("enemy_hp")
		e["hp"] = float(e["hp"]) * hp_f
		if e.has("total_hp"):
			e["total_hp"] = float(e["total_hp"]) * hp_f
		e["speed"] = float(e["speed"]) * f.call("enemy_speed")
		e["reward"] = maxi(1, int(round(int(e["reward"]) * f.call("enemy_reward"))))
		e["disturb"] = float(e["disturb"]) * f.call("enemy_disturb")
	for id: String in Tower.TYPES:
		for lv: Dictionary in Tower.TYPES[id]["levels"]:
			for k in DAMAGE_KEYS:
				if lv.has(k):
					lv[k] = float(lv[k]) * f.call("tower_damage")
			for k in RATE_KEYS:
				if lv.has(k):
					lv[k] = float(lv[k]) / maxf(0.05, f.call("tower_rate"))
			if lv.has("range") and float(lv["range"]) > 0.0:
				lv["range"] = float(lv["range"]) * f.call("tower_range")
			lv["cost"] = maxi(1, int(round(int(lv["cost"]) * f.call("tower_cost"))))


## Neuer Wert im Typ des alten (ganze Zahlen bleiben ganze Zahlen)
static func _same_type(old, value):
	if old is int:
		return int(round(float(value)))
	if old is float:
		return float(value)
	return value


static func _game() -> Node:
	return Engine.get_main_loop().root.get_node("Game")
