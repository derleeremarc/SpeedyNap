extends SceneTree
## Erzeugt Play-Store-Screenshots (1920x1080) aus dem echten Spiel.
## Aufruf (mit Fenster):
##   godot --path . --resolution 1920x1080 -s tools/store_screenshots.gd -- de
##   godot --path . --resolution 1920x1080 -s tools/store_screenshots.gd -- en
## App Store (Unterordner als zweites Argument):
##   godot --path . --resolution 2868x1320 -s tools/store_screenshots.gd -- de ios_iphone   (iPhone 6,9")
##   godot --path . -s tools/store_screenshots.gd -- de ios_ipad 2752x2064     (iPad 13", grösser als der Bildschirm)
## Ergebnis: store/screenshots/<sprache>/01_... .png

## Szenen: [Name, Karte, Türme {Platz: [Typ, Upgrades]}, Welle (die gestartet wird), Bildzeitpunkt in Frames, Extra,
##          Endgegner direkt auf den Weg setzen: [[Typ, Wegstrecke, Frame, (Aktion so viele Frames vor dem Bild)]]]
## Wellen ohne eigenen Endgegner (12er-Spiel: 4, 7, 10 und 12 haben einen) - die Bosse setzen wir selbst.
const SHOTS := [
	["01_menu", "garden", {}, 0, 40, "menu", []],
	["02_garden_animals", "garden", {0: ["sprinkler", 1], 1: ["yarn", 1], 3: ["yarn", 1], 4: ["yarn", 2],
		6: ["laser", 1], 7: ["sprinkler", 0], 8: ["laser", 0], 9: ["waffle", 1]}, 5, 520, "",
		[["robot", 1180.0, 380], ["chicken", 700.0, 470], ["duck", 520.0, 480], ["cow", 900.0, 430]]],
	["03_mountain_snowcat", "mountain", {0: ["snowball", 1], 2: ["snowball", 2], 3: ["yarn", 1], 4: ["waffle", 1],
		6: ["snowball", 1], 7: ["laser", 1], 9: ["yarn", 2], 11: ["snowball", 0]}, 8, 520, "",
		[["snowcat", 420.0, 300, 30], ["skier", 1150.0, 380, 40]]],
	["04_dino_trex", "dino", {1: ["bubbles", 1], 2: ["dryer", 1], 3: ["yarn", 2], 5: ["bubbles", 2],
		6: ["chili", 1], 8: ["dryer", 0], 9: ["yarn", 1], 10: ["chili", 0]}, 6, 520, "",
		[["trex", 1150.0, 300, 24]]],
	["05_school_teacher", "school", {0: ["catnip", 1], 2: ["yarn", 1], 3: ["catnip", 0], 4: ["laser", 1],
		5: ["cucumber", 1], 7: ["yarn", 2], 8: ["laser", 0], 9: ["yarn", 1]}, 5, 500, "",
		[["teacher", 1250.0, 300, 24], ["kids", 600.0, 380]]],
	["06_xmas_disco", "xmas", {0: ["bricks", 1], 1: ["yarn", 1], 2: ["waffle", 1], 3: ["bricks", 0], 5: ["yarn", 2],
		6: ["waffle", 2], 7: ["laser", 1], 9: ["bricks", 1]}, 9, 540, "dj",
		[["santa", 900.0, 330], ["krampus", 480.0, 360]]],
	["07_moon_kids", "moon", {0: ["yarn", 1], 2: ["waffle", 2], 3: ["laser", 1], 4: ["yarn", 1],
		5: ["yarn", 1], 6: ["waffle", 1], 7: ["yarn", 2], 9: ["laser", 0]}, 8, 520, "",
		[["kids", 1400.0, 300], ["snail", 820.0, 400], ["cow", 1100.0, 420]]],
	["08_campaign_win", "garden", {1: ["yarn", 2], 3: ["cucumber", 2], 4: ["laser", 2], 6: ["bubbles", 1], 8: ["sprinkler", 1]}, 7, 300, "win", []],
]

var lang := "de"
var big_size := Vector2i.ZERO
var folder := ""   ## optional: Unterordner, z.B. "ios_iphone" -> store/screenshots/ios_iphone/de
var step := -1
var frames := 0
var main
var Game


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		lang = args[0]
	if args.size() > 1:
		folder = args[1] + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://store/screenshots/" + folder + lang))
	# Grösser als der Bildschirm (iPad): rahmenloses Fenster, das Windows nicht auf die Bildschirmhöhe kürzt
	if args.size() > 2:
		var wh := args[2].split("x")
		big_size = Vector2i(int(wh[0]), int(wh[1]))


func _next() -> void:
	step += 1
	frames = 0
	if step >= SHOTS.size():
		return
	Game.pending_map = SHOTS[step][1]
	Game.show_setup = true
	Game.difficulty = 0
	Game.endless = false
	Game.wave_count = 12
	# Startmenü und Siegesbild zeigen die Kampagne (Level 4: Garten), sonst freies Spiel
	var kind: String = SHOTS[step][5]
	Game.campaign = kind == "menu" or kind == "win"
	Game.campaign_done = 3
	Game.campaign_level = 3
	Game.campaign_loadout = ["yarn", "sprinkler", "cucumber", "laser", "bubbles"]
	Game.loadout = ["yarn", "sprinkler", "cucumber", "laser", "bubbles"] if Game.campaign else ["yarn", "cucumber", "laser", "waffle", "bricks"]
	Game.highscores.fill(0)
	Engine.time_scale = 1.0
	if step == 0:
		change_scene_to_file("res://scenes/main.tscn")
	else:
		reload_current_scene()


func _process(_delta: float) -> bool:
	if big_size != Vector2i.ZERO and root.size != big_size:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
		DisplayServer.window_set_position(Vector2i.ZERO)
		DisplayServer.window_set_size(big_size)
		print("Fenster: ", DisplayServer.window_get_size())
		return false
	if step == -1:
		Game = root.get_node("Game")
		Game.persist = false
		root.get_node("L").lang = lang
		AudioServer.set_bus_mute(0, true)  # stumm, Knopf zeigt trotzdem "Ton an"
		_next()
		return false
	if step >= SHOTS.size():
		return true
	frames += 1
	var s: Array = SHOTS[step]
	if frames == 5:
		main = current_scene
		if s[5] == "menu":
			return false
		var towers: Dictionary = s[2]
		# Wie im Spiel: nicht mehr Turmarten als erlaubt
		var used: Array = []
		for i in towers:
			if not used.has(towers[i][0]):
				used.append(towers[i][0])
		assert(used.size() <= Game.MAX_TOWER_TYPES)
		Game.loadout = used
		main._on_setup_play()
		Game.add_treats(4000)
		for i in towers:
			main.selected_spot = i
			main._on_build(towers[i][0])
			for k in int(towers[i][1]):
				main._on_upgrade()
		main._deselect()
		Game.treats = 0
		Game.add_treats(randi_range(55, 69))
		Game.wave = int(s[3]) - 1
		Game.disturb(randf_range(8.0, 22.0))
		main._start_wave()
	for b in s[6]:
		if frames == b[2]:
			main._spawn(b[0])
			var boss = main.world.get_child(main.world.get_child_count() - 1)
			boss.progress = b[1]
			boss.position = boss._sample(b[1])
			if b.size() > 3:
				boss.ability_t = 999.0   # Aktion erst kurz vor dem Bild (siehe unten)
		# nach Frames getimt, nicht nach Sekunden: das Fenster läuft nicht genau mit 60 fps
		if b.size() > 3 and frames == s[4] - int(b[3]):
			for e in main.get_tree().get_nodes_in_group("enemies"):
				if e.type_id == b[0]:
					e.ability_t = 0.0
	if s[5] == "dj" and frames == s[4] - 200:
		Game.add_treats(100)
		main._buy_dj()
	if s[5] == "win" and frames == s[4] - 150:
		main._deselect()
		Game.kills = 214
		Game.kill_points = 7480
		Game.treats = 187
		Game.sleep = 81.0
		var score: Dictionary = Game.final_score()
		score.merge(Game.campaign_win(int(score["total"])), true)
		main.hud.show_end(true, score)
	if frames == s[4]:
		var img := root.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		var path := "res://store/screenshots/%s%s/%s.png" % [folder, lang, s[0]]
		img.save_png(path)
		print("Gespeichert: ", path, " ", img.get_size())
		_next()
	return false
