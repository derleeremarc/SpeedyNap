extends SceneTree
## Bilder der neuen Inhalte zum Anschauen (mit Fenster starten):
##   godot --path . --resolution 1600x900 -s tests/shots_new.gd -- <ausgabeordner>
## Alp mit Alphornbläser und Kühen, China mit Festdrache, Eule auf einem Turm, Gong,
## Turmauswahl mit allen Türmen und die Weltrangliste ohne Verbindung.

var out := "user://shots"
var step := -1
var frames := 0
var main
var Game

const SCENES := [
	["alp", "alp", 4], ["china", "china", 6], ["loadout", "china", 0], ["board", "garden", 0],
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
	if step >= SCENES.size():
		quit()
		return
	var g = root.get_node("Game")
	g.persist = false
	g.campaign = false
	g.show_setup = SCENES[step][0] == "board"
	g.pending_map = SCENES[step][1]
	change_scene_to_file("res://scenes/main.tscn")


func _process(_d: float) -> bool:
	frames += 1
	var name: String = SCENES[step][0]
	if frames == 4:
		main = current_scene
		Game = root.get_node("Game")
		Game.persist = false
		if name == "board":
			main.hud.show_leaderboard()
		else:
			main._on_setup_play()
			Game.add_treats(9000)
			Game.loadout = ["gong", "catnip", "portal", "yarn", "laser"]
			var plan := {0: ["gong", 2], 2: ["catnip", 2], 3: ["yarn", 1], 5: ["gong", 0], 6: ["portal", 1], 7: ["laser", 1], 9: ["yarn", 2]}
			for i in plan:
				main.selected_spot = i
				main._on_build(plan[i][0])
				for k in plan[i][1]:
					main._on_upgrade()
			main._deselect()
			if name == "loadout":
				main.hud.show_loadout()
			else:
				Game.wave = SCENES[step][2]
				main._start_wave()
	if frames == 30 and name == "alp":
		main.hp_mult = 3.0
		main._spawn("alphorn")
		var boss = _last("alphorn")
		boss.progress = 820.0
		boss.ability_t = 3.6
		_spawn_owl_on(6)
		for i in 4:
			main._spawn("bat")
	if frames == 30 and name == "china":
		main.hp_mult = 3.0
		main._spawn("dragon")
		var head = _last("dragon")
		head.progress = 1180.0
		head.ability_t = 4.2
		_spawn_owl_on(3)
	var shot_at := 280 if name in ["alp", "china"] else (200 if name == "board" else 40)
	if frames == shot_at:
		var img := root.get_texture().get_image()
		img.save_png(out + "/" + name + ".png")
		print("Bild ", name)
	if frames == shot_at + 2:
		_next()
	return false


func _last(type_id: String):
	var found = null
	for e in get_nodes_in_group("enemies"):
		if e.type_id == type_id:
			found = e
	return found


func _spawn_owl_on(spot: int) -> void:
	main._spawn("owl")
	var owl = _last("owl")
	var t = main.spots[spot]["tower"]
	owl.perch_tower = t
	owl.perch_state = 1
	owl.swoop_from = t.global_position + Vector2(-120, -140)
	owl.position = owl.swoop_from
