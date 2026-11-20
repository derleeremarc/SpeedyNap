extends SceneTree
## Automatischer Rauchtest: baut alle Türme, spielt alle Wellen im Schnelldurchlauf,
## kauft zwischendurch Nassfutter.

var main
var Game
var frames := 0
var food_checks := 0

func _initialize() -> void:
	change_scene_to_file("res://scenes/main.tscn")

func _process(_delta: float) -> bool:
	frames += 1
	if frames == 5:
		main = current_scene
		Game = root.get_node("Game")
		Game.add_treats(5000)
		var types := ["yarn", "sprinkler", "cucumber", "laser"]
		for i in main.spots.size():
			main.selected_spot = i
			main._on_build(types[i % 4])
			main._on_upgrade()
			if i % 2 == 0:
				main._on_upgrade()
		main._deselect()
		Engine.time_scale = 4.0
	if frames > 5 and main != null and not main.wave_active and not Game.over and Game.wave < Game.TOTAL_WAVES:
		if Game.wave == 4 and food_checks == 0:
			Game.disturb(40)
			var before: float = Game.sleep
			main._buy_food()
			food_checks = 1
			print("Nassfutter gekauft, Schlaf vorher ", before)
			return false
		if food_checks == 1:
			if main.speedy.eating:
				return false
			print("Schlaf nach Nassfutter ", Game.sleep, " | nächster Preis ", Game.food_cost())
			food_checks = 2
		var mines := 0
		for n in main.world.get_children():
			if n.has_method("_explode"):
				mines += 1
		print("Starte Welle ", Game.wave + 1, " | Schlaf: ", Game.sleep, " | Leckerlis: ", Game.treats, " | Gurken: ", mines)
		main._start_wave()
	if Game != null and (Game.over or (Game.wave >= Game.TOTAL_WAVES and not main.wave_active) or frames > 30000):
		print("ENDE nach ", frames, " Frames | Welle ", Game.wave, " | Schlaf ", Game.sleep, " | over=", Game.over, " | Staubsauger aktiv: ", root.get_node("Sfx")._vacuum_count)
		return true
	return false
