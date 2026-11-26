extends SceneTree
## Leistungstest (mit Fenster starten, nicht headless): baut alle Türme, startet eine volle
## Welle und misst eine Weile, wie viel Zeit Skripte und Zeichnen pro Bild brauchen.

var main
var Game
var frames := 0
var samples: Array = []
var draw_calls: Array = []

func _initialize() -> void:
	root.get_node("Game").persist = false
	root.get_node("Game").pending_map = OS.get_environment("SN_MAP") if OS.get_environment("SN_MAP") != "" else "china"

func _process(_d: float) -> bool:
	frames += 1
	if frames == 1:
		root.get_node("Game").campaign = false
		change_scene_to_file("res://scenes/main.tscn")
	if frames == 5:
		main = current_scene
		Game = root.get_node("Game")
		Game.persist = false
		Game.wave_count = 18
		main._on_setup_play()
		Game.add_treats(20000)
		var types := ["yarn", "laser", "gong", "chili", "bricks", "catnip"]
		Game.loadout = types
		for i in (0 if OS.get_environment("SN_NOTOWERS") != "" else main.spots.size()):
			main.selected_spot = i
			main._on_build(types[i % types.size()])
			main._on_upgrade()
			main._on_upgrade()
		main._deselect()
	if frames == 300:
		_report("ohne Gegner")
		Game.wave = 16
		main._start_wave()
	# messen, sobald viele Gegner unterwegs sind
	if frames > 100:
		samples.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		draw_calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		enemy_counts.append(get_nodes_in_group("enemies").size())
	if frames == 900:
		_report("Welle")
		return true
	return false


var enemy_counts: Array = []

func _report(what: String) -> void:
	var s := 0.0
	for v in samples:
		s += v
	var dc := 0.0
	for v in draw_calls:
		dc += v
	var en := 0.0
	for v in enemy_counts:
		en += v
	var n := maxf(1.0, samples.size())
	print("PERF %s: Skripte %.2f ms/Bild, Zeichenaufrufe %.0f, Gegner %.0f, FPS %d" % [what, s / n, dc / n, en / n, Engine.get_frames_per_second()])
	samples.clear()
	draw_calls.clear()
	enemy_counts.clear()
