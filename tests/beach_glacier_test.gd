extends SceneTree
## Strand und Gletscher: Riesenkrabbe wirft nahe Türme um, Eisbär friert sie ein,
## Pinguine ersetzen Hühner und Schnecken und rutschen ab und zu auf dem Bauch.
##   godot --headless --path . -s tests/beach_glacier_test.gd

var frames := 0
var step := 0
var main
var Game
var fails := 0
var boss
var hit := false
var penguins: Array = []
var slid := false
const MAPS := ["beach", "glacier"]
const BOSS := {"beach": "crab", "glacier": "polarbear"}


func _initialize() -> void:
	_load.call_deferred()


func _load() -> void:
	frames = 0
	Game = root.get_node("Game")
	Game.persist = false
	Game.campaign = false
	Game.show_setup = false
	Game.pending_map = MAPS[step]
	change_scene_to_file("res://scenes/main.tscn")


func _check(ok: bool, what: String) -> void:
	print(("OK   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _process(_d: float) -> bool:
	frames += 1
	var m: String = MAPS[step]
	if frames == 5:
		main = current_scene
		hit = false
		Game.add_treats(5000)
		Game.loadout = ["yarn", "laser", "flak", "gong", "catnip"]
		for i in main.spots.size():
			main.selected_spot = i
			main._on_build("yarn")
		main._deselect()
		main._spawn(BOSS[m])
		for e in get_nodes_in_group("enemies"):
			e.max_hp = 999999.0
			e.hp = 999999.0
			e.progress = 900.0
			boss = e
		if m == "glacier":
			main._spawn("chicken")
			main._spawn("snail")
			for e in get_nodes_in_group("enemies"):
				if e.type_id == "penguin":
					e.max_hp = 999999.0
					e.hp = 999999.0
					penguins.append(e)
	if frames > 5 and frames < 1500:
		for t in get_nodes_in_group("towers"):
			if t.stunned_t > 0.0:
				hit = true
		for e in penguins:
			if is_instance_valid(e) and e.sprint_t > 0.0:
				slid = true
	if frames == 1500:
		_check(Game.beach == (m == "beach") and Game.glacier == (m == "glacier"), m + ": Hut-Marke gesetzt")
		_check(is_instance_valid(boss) and boss.type_id == BOSS[m], m + ": Endgegner %s ist da" % BOSS[m])
		_check(hit, m + ": Türme in der Nähe werden getroffen")
		if m == "glacier":
			_check(penguins.size() == 2, "Huhn und Schnecke kommen als Pinguine (%d)" % penguins.size())
			_check(slid, "Pinguine rutschen auf dem Bauch")
		step += 1
		if step >= MAPS.size():
			print("ENDE Fehler: %d" % fails)
			quit(1 if fails > 0 else 0)
		else:
			_load()
	return false
