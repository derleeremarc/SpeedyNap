extends SceneTree
## Bilder neuer Inhalte zum Anschauen (mit Fenster starten):
##   godot --path . --resolution 1600x900 -s tests/shots_new.gd -- <ausgabeordner>
## Je Szene: Karte, Welle, Gegner mit Wegstrecke (Endgegner werden direkt gesetzt),
## Türme, auf die sich ein Bär bzw. eine Eule setzt, und Bildzeitpunkt.

var out := "user://shots"
var step := -1
var frames := 0
var main
var Game

const SCENES := [
	{"name": "z_gym", "map": "gym", "wave": 6, "spawn": [["gymbro", 900.0], ["mouse", 0.0], ["crow", 0.0]], "perch": [], "shot": 150},
	{"name": "z_gym_flex", "map": "gym", "wave": 6, "spawn": [["gymbro", 900.0]], "perch": [], "shot": 262},
	{"name": "z_retro", "map": "retro", "wave": 6, "spawn": [["retrobot", 900.0], ["mouse", 0.0], ["crow", 0.0]], "perch": [], "shot": 150},
	{"name": "z_retro_laser", "map": "retro", "wave": 6, "spawn": [["retrobot", 900.0]], "perch": [], "shot": 590},
	{"name": "z_carnival", "map": "carnival", "wave": 6, "spawn": [["capoeira", 1000.0], ["mouse", 0.0], ["crow", 0.0]], "perch": [], "shot": 120},
	{"name": "z_carnival_kick", "map": "carnival", "wave": 6, "spawn": [["capoeira", 1000.0]], "perch": [], "shot": 188},
	{"name": "beach", "map": "beach", "wave": 6, "spawn": [["crab", 1000.0], ["mouse", 0.0], ["crow", 0.0]], "perch": [], "shot": 150},
	{"name": "beach_pinch", "map": "beach", "wave": 6, "spawn": [["crab", 1000.0]], "perch": [], "shot": 230},
	{"name": "glacier", "map": "glacier", "wave": 6, "spawn": [["polarbear", 1100.0], ["chicken", 0.0], ["snail", 0.0]], "perch": [], "shot": 240},
	{"name": "glacier_peng", "map": "glacier", "wave": 6, "spawn": [["chicken", 330.0], ["snail", 420.0], ["chicken", 520.0]], "perch": [], "shot": 260},
	{"name": "glacier_slam", "map": "glacier", "wave": 6, "spawn": [["polarbear", 1100.0]], "perch": [], "shot": 215},
	{"name": "dream", "map": "dream", "wave": 6, "spawn": [["sandman", 1000.0], ["pig", 0.0], ["pig", 0.0], ["crow", 0.0]], "perch": [], "shot": 150},
	{"name": "dream_sand", "map": "dream", "wave": 6, "spawn": [["sandman", 1000.0]], "perch": [], "shot": 236},
	{"name": "dream_sleep", "map": "dream", "wave": 6, "spawn": [["sandman", 1000.0]], "perch": [], "shot": 300},
	{"name": "portal", "map": "garden", "wave": 6, "spawn": [], "perch": [], "shot": 330, "build": {1: "portal", 3: "portal", 6: "marbles"}},
	{"name": "marbles", "map": "garden", "wave": 6, "spawn": [], "perch": [], "shot": 200, "build": {3: "marbles", 6: "marbles", 8: "marbles"}},
	{"name": "ufo_beam", "map": "moon", "wave": 6, "spawn": [["ufo", 700.0]], "perch": [], "shot": 262},
	{"name": "oktoberfest", "map": "oktoberfest", "wave": 6, "spawn": [["waitress", 760.0]], "perch": [], "shot": 150},
	{"name": "oktoberfest_throw", "map": "oktoberfest", "wave": 6, "spawn": [["waitress", 760.0]], "perch": [], "shot": 228},
	{"name": "ship", "map": "ship", "wave": 6, "spawn": [["pirate", 760.0]], "perch": [], "shot": 150},
	{"name": "ship_slash", "map": "ship", "wave": 6, "spawn": [["pirate", 760.0]], "perch": [], "shot": 262},
	{"name": "castle", "map": "castle", "wave": 6, "spawn": [["knight", 900.0]], "perch": [], "shot": 150},
	{"name": "castle_charge", "map": "castle", "wave": 6, "spawn": [["knight", 900.0]], "perch": [], "shot": 262},
	{"name": "rock", "map": "rock", "wave": 6, "spawn": [["guitarist", 700.0], ["drummer", 1350.0]], "perch": [], "shot": 200},
	{"name": "ocean", "map": "ocean", "wave": 6, "spawn": [["shark", 640.0], ["whale", 1250.0], ["crow", 0.0], ["duck", 0.0], ["owl", 0.0]],
		"perch": [], "shot": 260},
	{"name": "ireland", "map": "ireland", "wave": 6, "spawn": [["gnome", 650.0], ["horseman", 1250.0]], "perch": [["bear", 7]], "shot": 140},
	{"name": "china_panda", "map": "china", "wave": 2, "spawn": [], "perch": [["bear", 7]], "shot": 110, "only": 7},
	{"name": "panda_fall", "map": "china", "wave": 2, "spawn": [], "perch": [["bear", 7]], "shot": 222, "only": 7},
	{"name": "rock_close", "map": "rock", "wave": 2, "spawn": [["guitarist", 520.0]], "perch": [["bear", 7]], "shot": 110, "only": 7},
]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	root.get_node("Game").persist = false
	_next()


func _next() -> void:
	step += 1
	frames = 0
	# SN_ONLY=dream: nur Szenen, deren Name so beginnt
	while step < SCENES.size() and not String(SCENES[step]["name"]).begins_with(OS.get_environment("SN_ONLY")):
		step += 1
	if step >= SCENES.size():
		quit()
		return
	var g = root.get_node("Game")
	g.persist = false
	g.campaign = false
	g.show_setup = false
	g.pending_map = SCENES[step]["map"]
	change_scene_to_file("res://scenes/main.tscn")


func _process(_d: float) -> bool:
	frames += 1
	var sc: Dictionary = SCENES[step]
	if frames == 4:
		main = current_scene
		Game = root.get_node("Game")
		Game.persist = false
		Game.add_treats(9000)
		Game.loadout = ["flak", "gong", "catnip", "yarn", "laser"]
		var plan := {0: ["flak", 2], 2: ["gong", 1], 3: ["yarn", 1], 5: ["flak", 1], 6: ["laser", 1], 7: ["yarn", 2], 9: ["flak", 0]}
		if sc.has("build"):
			plan = {}
			for k in sc["build"]:
				plan[k] = [sc["build"][k], k % 3]
			Game.loadout = ["marbles", "yarn", "laser", "portal", "flak"]
		if sc.has("only"):
			plan = {sc["only"]: ["catnip", 0]}
			Game.loadout = ["catnip", "yarn", "laser", "gong", "flak"]
		for i in plan:
			main.selected_spot = i
			main._on_build(plan[i][0])
			for k in plan[i][1]:
				main._on_upgrade()
		main._deselect()
		if sc["wave"] < 0:
			main.hud.show_loadout()
		else:
			Game.wave = sc["wave"]
			main._start_wave()
	if frames == 30:
		main.hp_mult = 4.0
		for s in sc["spawn"]:
			main._spawn(s[0])
			if s[1] > 0.0:
				var e = _last(main.map.get("swap", {}).get(s[0], s[0]))
				e.progress = s[1]
				e.ability_t = 3.0 + randf()
		for p in sc["perch"]:
			_perch(p[0], p[1])
	if sc.has("kill_at") and frames == sc["kill_at"]:
		var w = _last("whale")
		if w != null:
			w.take_damage(999999.0)
	if frames == sc["shot"]:
		root.get_texture().get_image().save_png(out + "/" + sc["name"] + ".png")
		print("Bild ", sc["name"])
	if frames == sc["shot"] + 2:
		_next()
	return false


func _last(type_id: String):
	var found = null
	for e in get_nodes_in_group("enemies"):
		if e.type_id == type_id:
			found = e
	return found


func _perch(type_id: String, spot: int) -> void:
	main._spawn(type_id)
	var e = _last(main.map.get("swap", {}).get(type_id, type_id))
	var t = main.spots[spot]["tower"]
	e.progress = main.curve.get_closest_offset(t.global_position)
	e.position = e._sample(e.progress)
	e.perch_tower = t
	e.perch_state = 1
	e.swoop_from = e.position
