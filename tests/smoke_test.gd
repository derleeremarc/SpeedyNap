extends SceneTree
## Automatischer Rauchtest: wählt Karte und Schwierigkeit (Umgebungsvariablen SN_MAP, SN_DIFF),
## baut alle Türme, spielt alle Wellen im Schnelldurchlauf, kauft ein Schaf.
## Bei Schwierigkeit > 0 werden die Wellen NICHT manuell gestartet (Test des Auto-Starts).

var main
var Game
var frames := 0
var dj_checked := 0
var seen_boss := {}
var food_checks := 0
var map_id := OS.get_environment("SN_MAP")
var diff := int(OS.get_environment("SN_DIFF")) if OS.get_environment("SN_DIFF") != "" else 0
var endless := OS.get_environment("SN_ENDLESS") == "1"
var waves := int(OS.get_environment("SN_WAVES")) if OS.get_environment("SN_WAVES") != "" else 12

func _initialize() -> void:
	var g = root.get_node("Game")
	g.persist = false

	g.pending_map = map_id if map_id != "" else "garden"

func _process(_delta: float) -> bool:
	frames += 1
	if frames == 1:
		# erst jetzt: die gespeicherten Einstellungen sind gelesen (sonst überschreiben sie den Test)
		root.get_node("Game").campaign = false
		root.get_node("Game").persist = false
		change_scene_to_file("res://scenes/main.tscn")
	if frames == 5:
		main = current_scene
		Game = root.get_node("Game")
		Game.persist = false
		Game.difficulty = diff
		Game.endless = endless
		Game.wave_count = waves
		main._on_setup_play()
		Game.add_treats(5000)
		if OS.get_environment("SN_LOADOUT") != "":
			Game.loadout = Array(OS.get_environment("SN_LOADOUT").split(","))
		var types: Array = Game.loadout
		for i in main.spots.size():
			main.selected_spot = i
			main._on_build(types[i % types.size()])
			main._on_upgrade()
			if i % 2 == 0:
				main._on_upgrade()
		main._deselect()
		main._next_upgrade()
		main._deselect()
		Engine.time_scale = 4.0
	if frames > 5 and main != null and not main.wave_active and not Game.over and Game.wave < Game.total_waves():
		if Game.wave == 0 or diff == 0:
			main._start_wave()
	if main != null and main.wave_active and Game.wave == 6 and Game.sheep_bought == 0:
		Game.disturb(30)
		var before: float = Game.sleep
		main._buy_sheep()
		print("  Schaf gekauft (Schlaf ", before, ")")
	if main != null and main.wave_active and not main.get_tree().get_nodes_in_group("enemies").is_empty():
		for e in main.get_tree().get_nodes_in_group("enemies"):
			if e.boss and not seen_boss.has(e.type_id):
				seen_boss[e.type_id] = true
				print("  BOSS-LOG Welle ", Game.wave, ": ", e.type_id)
	if main != null and main.wave_active and Game.wave == 4 and Game.dj_bought == 0:
		Game.add_treats(Game.dj_cost())
		main._buy_dj()
		print("  DJ gekauft, nächster kostet ", Game.dj_cost())
	if main != null and Game.dj_bought == 1 and Game.disco_level >= 1.0 and dj_checked == 0:
		dj_checked = 1
		print("  Disco läuft, Gegner-Tempo x", Game.disco_speed())
	if main != null and dj_checked == 1 and Game.dj_bought == 1 and not main.dj_active:
		dj_checked = 2
		print("  DJ fertig, Disco ", Game.disco_level)
	if main != null and Game.sheep_bought == 1 and not main.sheep_active and food_checks < 3:
		food_checks = 3
		print("  Schaf fertig, Schlaf ", Game.sleep, ", nächstes Schaf kostet ", Game.sheep_cost())
	if Game != null and (Game.over or (Game.wave >= Game.total_waves() and not main.wave_active and not main.endless_active) or frames > 70000):
		var sc: Dictionary = Game.final_score()
		print("ENDE ", Game.map_id, " diff=", Game.difficulty, " nach ", frames, " Frames | Welle ", Game.wave,
			" | Schlaf ", Game.sleep, " | Kills ", sc["kills"], " | Punkte ", sc["total"], " | over=", Game.over, " | Endlos ", int(Game.endless_time), " s | Gegner aktiv ", main.get_tree().get_nodes_in_group("enemies").size(), " | Schleifen bike/mower/reggae: ", root.get_node("Sfx").loop_count("bike"), "/", root.get_node("Sfx").loop_count("lawnmower"), "/", root.get_node("Sfx")._reggae_count)
		var sfx = root.get_node("Sfx")
		var stuck: Array = sfx.LOOPS.keys().filter(func(k): return sfx.loop_count(k) > 0)
		if not Game.over:
			print("SCHLEIFEN noch an: ", stuck)
		return true
	return false
