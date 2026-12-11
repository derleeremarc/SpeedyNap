extends SceneTree
## Schreibt alle einstellbaren Grundwerte und die Daten für die Diagramme in
## tools/tuner/defaults.js (wird vom Tuner gelesen, auch als lokale Datei).
##   godot --headless --path . -s tools/export_tuning.gd
## Läuft beim Deploy automatisch mit, damit der Tuner zum Spiel passt.


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var tuning = load("res://scripts/tuning.gd")
	var camp = load("res://scripts/campaign.gd")
	var enemy_types: Dictionary = load("res://scripts/enemy.gd").TYPES
	var tower_types: Dictionary = load("res://scripts/tower.gd").TYPES
	var maps: Dictionary = load("res://scripts/maps/maps.gd").MAPS
	var waves_table: Array = load("res://scripts/main.gd").WAVES
	var loc = root.get_node("L")
	loc.lang = "de"   # der Tuner ist deutsch, egal welche Sprache eingestellt ist
	var presets := ConfigFile.new()
	presets.load("res://export_presets.cfg")
	var version := ""
	for s in presets.get_sections():
		if presets.has_section_key(s, "version/name"):
			version = str(presets.get_value(s, "version/name"))
	var g = root.get_node("Game")

	var enemies := {}
	for id: String in enemy_types:
		var e: Dictionary = enemy_types[id]
		enemies[id] = {"name": loc.t(e["name"]), "boss": e.get("boss", false), "flying": e["flying"]}
	var towers := {}
	for id: String in g.ALL_TOWERS:
		var t: Dictionary = tower_types[id]
		var titles: Array = []
		for lv: Dictionary in t["levels"]:
			titles.append(loc.t(lv["title"]))
		towers[id] = {"name": loc.t(t["name"]), "titles": titles, "air": t["air"], "ground": t["ground"]}
	var levels: Array = []
	for i in camp.count():
		var lv: Dictionary = camp.level(i)
		var bosses := {}
		for w in lv["bosses"]:
			bosses[str(w)] = lv["bosses"][w]
		levels.append({"map": lv["map"], "name": loc.t(maps[lv["map"]]["name"]),
			"bosses": bosses, "allowed": camp.allowed_enemies(i)})
	var diffs: Array = []
	for d: Dictionary in g.DIFFICULTIES:
		diffs.append({"key": d["key"], "name": loc.t(d["key"])})

	var data := {"defaults": tuning.defaults(), "enemies": enemies, "towers": towers,
		"levels": levels, "difficulties": diffs, "waves": waves_table, "version": version}
	var path := ProjectSettings.globalize_path("res://tools/tuner/defaults.js")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("// Automatisch erzeugt von tools/export_tuning.gd - nicht von Hand ändern.\n")
	f.store_string("window.SN_DATA = " + JSON.stringify(data, "", false) + ";\n")
	f.close()
	print("geschrieben: ", path, " (", enemies.size(), " Gegner, ", towers.size(), " Türme, ", levels.size(), " Level)")
	quit()
