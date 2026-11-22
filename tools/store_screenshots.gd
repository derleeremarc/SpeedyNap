extends SceneTree
## Erzeugt Play-Store-Screenshots (1920x1080) aus dem echten Spiel.
## Aufruf (mit Fenster):
##   godot --path . --resolution 1920x1080 -s tools/store_screenshots.gd -- de
##   godot --path . --resolution 1920x1080 -s tools/store_screenshots.gd -- en
## Ergebnis: store/screenshots/<sprache>/01_... .png

## Szenen: [Name, Karte, Türme {Platz: [Typ, Upgrades]}, Welle (die gestartet wird), Bildzeitpunkt in Frames, Extra,
##          Endgegner direkt auf den Weg setzen: [[Typ, Wegstrecke, Frame]]]
const SHOTS := [
	["01_menu", "garden", {}, 0, 40, "menu", []],
	["02_garden_animals", "garden", {0: ["sprinkler", 1], 1: ["yarn", 1], 3: ["yarn", 1], 4: ["yarn", 2],
		6: ["laser", 1], 7: ["sprinkler", 0], 8: ["laser", 0], 9: ["waffle", 1]}, 5, 520, "",
		[["robot", 1180.0, 380], ["chicken", 700.0, 470], ["duck", 520.0, 480], ["cow", 900.0, 430]]],
	["03_moon_kids", "moon", {0: ["yarn", 1], 2: ["waffle", 2], 3: ["laser", 1], 4: ["yarn", 1],
		5: ["yarn", 1], 6: ["waffle", 1], 7: ["yarn", 2], 9: ["laser", 0]}, 8, 520, "",
		[["kids", 1400.0, 300], ["snail", 820.0, 400], ["cow", 1100.0, 420]]],
	["04_city_neighbor", "city", {0: ["yarn", 1], 2: ["cucumber", 1], 3: ["yarn", 1], 4: ["waffle", 2],
		6: ["sprinkler", 1], 7: ["yarn", 2], 8: ["waffle", 1], 11: ["sprinkler", 0]}, 8, 500, "",
		[["neighbor", 430.0, 260], ["rasta", 860.0, 300]]],
	["05_office_master", "office", {1: ["yarn", 2], 2: ["cucumber", 1], 3: ["yarn", 1], 4: ["laser", 1],
		5: ["yarn", 1], 6: ["sprinkler", 2], 9: ["laser", 0], 10: ["yarn", 1], 11: ["cucumber", 1]}, 8, 372, "",
		[["master", 1400.0, 330]]],
	["06_bedroom_sheep", "bedroom", {0: ["yarn", 1], 2: ["cucumber", 1], 3: ["chili", 1], 4: ["laser", 1],
		5: ["yarn", 0], 6: ["yarn", 2], 8: ["chili", 0], 9: ["laser", 1]}, 7, 470, "sheep",
		[["mistress", 760.0, 300], ["cloud", 99999.0, 440]]],
	["07_living_bricks", "living", {0: ["bricks", 2], 1: ["yarn", 1], 2: ["bricks", 1], 3: ["cucumber", 1], 5: ["bricks", 2],
		6: ["yarn", 2], 7: ["laser", 1], 9: ["chili", 0]}, 8, 520, "",
		[["kids", 1150.0, 300], ["cow", 700.0, 380]]],
	["08_score", "city", {1: ["yarn", 2], 3: ["chili", 2], 4: ["laser", 2], 6: ["chili", 1], 8: ["laser", 1]}, 12, 300, "score", []],
]

var lang := "de"
var step := -1
var frames := 0
var main
var Game


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		lang = args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://store/screenshots/" + lang))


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
	Game.loadout = ["yarn", "cucumber", "laser", "waffle", "bricks"]
	Game.highscores.fill(0)
	Engine.time_scale = 1.0
	if step == 0:
		change_scene_to_file("res://scenes/main.tscn")
	else:
		reload_current_scene()


func _process(_delta: float) -> bool:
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
		main._on_setup_play()
		main.boss_bag = ["robot", "kids", "mistress", "master"]  # feste, storetaugliche Auswahl
		var towers: Dictionary = s[2]
		# Wie im Spiel: nicht mehr Turmarten als erlaubt
		var used: Array = []
		for i in towers:
			if not used.has(towers[i][0]):
				used.append(towers[i][0])
		assert(used.size() <= Game.MAX_TOWER_TYPES)
		Game.loadout = used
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
	if s[5] == "sheep" and frames == s[4] - 52:
		main._buy_sheep()
	if s[5] == "score" and frames == s[4] - 150:
		main._deselect()
		Game.kills = 382
		Game.kill_points = 15240
		Game.treats = 264
		Game.sleep = 72.0
		main.hud.show_end(true, Game.final_score())
	if frames == s[4]:
		var img := root.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		var path := "res://store/screenshots/%s/%s.png" % [lang, s[0]]
		img.save_png(path)
		print("Gespeichert: ", path, " ", img.get_size())
		_next()
	return false
