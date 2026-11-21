extends SceneTree
## Automatischer Rauchtest: wählt Karte und Schwierigkeit (Umgebungsvariablen SN_MAP, SN_DIFF),
## baut alle Türme, spielt alle Wellen im Schnelldurchlauf, kauft Nassfutter.
## Bei Schwierigkeit > 0 werden die Wellen NICHT manuell gestartet (Test des Auto-Starts).

var main
var Game
var frames := 0
var food_checks := 0
var map_id := OS.get_environment("SN_MAP")
var diff := int(OS.get_environment("SN_DIFF")) if OS.get_environment("SN_DIFF") != "" else 0

func _initialize() -> void:
	var g = root.get_node("Game")
	g.persist = false

	g.pending_map = map_id if map_id != "" else "garden"
	change_scene_to_file("res://scenes/main.tscn")

func _process(_delta: float) -> bool:
	frames += 1
	if frames == 5:
		main = current_scene
		Game = root.get_node("Game")
		Game.persist = false
		Game.difficulty = diff
		main._on_setup_play()
		Game.add_treats(5000)
		var types := ["yarn", "sprinkler", "cucumber", "chili", "laser"]
		for i in main.spots.size():
			main.selected_spot = i
			main._on_build(types[i % 5])
			main._on_upgrade()
			if i % 2 == 0:
				main._on_upgrade()
		main._deselect()
		main._next_upgrade()
		main._deselect()
		Engine.time_scale = 4.0
	if frames > 5 and main != null and not main.wave_active and not Game.over and Game.wave < Game.TOTAL_WAVES:
		if Game.wave == 4 and food_checks == 0:
			Game.disturb(40)
			main._buy_food()
			food_checks = 1
			return false
		if food_checks == 1 and not main.speedy.eating:
			print("  Schlaf nach Nassfutter ", Game.sleep)
			food_checks = 2
		if Game.wave == 0 or diff == 0:
			if not main.speedy.eating:
				main._start_wave()
	if main != null and main.wave_active and Game.wave == 6 and Game.sheep_bought == 0:
		Game.disturb(30)
		var before: float = Game.sleep
		main._buy_sheep()
		print("  Schaf gekauft (Schlaf ", before, ")")
	if main != null and Game.sheep_bought == 1 and not main.sheep_active and food_checks < 3:
		food_checks = 3
		print("  Schaf fertig, Schlaf ", Game.sleep, ", nächstes Schaf kostet ", Game.sheep_cost())
	if Game != null and (Game.over or (Game.wave >= Game.TOTAL_WAVES and not main.wave_active) or frames > 40000):
		var sc: Dictionary = Game.final_score()
		print("ENDE ", Game.map_id, " diff=", Game.difficulty, " nach ", frames, " Frames | Welle ", Game.wave,
			" | Schlaf ", Game.sleep, " | Kills ", sc["kills"], " | Punkte ", sc["total"], " | over=", Game.over, " | Bike-Schleife: ", root.get_node("Sfx")._bike_count)
		return true
	return false
