extends SceneTree
## Traumland: der Sandmann streut Schlafsand, nahe Türme schlafen kurz ein; fliegende
## Schweine ersetzen die Vögel.
##   godot --headless --path . -s tests/sandman_test.gd

var frames := 0
var main
var Game
var fails := 0
var sandman
var slept := 0
var pigs := 0


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	Game = root.get_node("Game")
	Game.persist = false
	Game.campaign = false
	Game.show_setup = false
	Game.pending_map = "dream"
	change_scene_to_file("res://scenes/main.tscn")


func _check(ok: bool, what: String) -> void:
	print(("OK   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _process(_d: float) -> bool:
	frames += 1
	if frames == 5:
		main = current_scene
		Game.add_treats(5000)
		Game.loadout = ["yarn", "laser", "flak", "gong", "catnip"]
		for i in [4, 6, 3]:
			main.selected_spot = i
			main._on_build("yarn")
		main._deselect()
		main._spawn("sandman")
		main._spawn("crow")
		main._spawn("duck")
		for e in get_nodes_in_group("enemies"):
			if e.type_id == "sandman":
				sandman = e
				e.max_hp = 999999.0
				e.hp = 999999.0
				e.progress = 900.0
			elif e.type_id == "pig":
				pigs += 1
	if frames > 5 and frames < 1500:
		for t in get_nodes_in_group("towers"):
			if t.stunned_t > 0.0:
				slept = maxi(slept, 1)
	if frames == 1500:
		_check(Game.dream and root.get_node("Sfx").dream, "Traumland: Spielmarke und Traum-Sounds sind an")
		_check(pigs == 2, "Krähe und Ente kommen als fliegende Schweine (%d)" % pigs)
		_check(is_instance_valid(sandman), "Sandmann ist da")
		_check(slept > 0, "Türme schlafen durch den Schlafsand ein")
		print("ENDE Fehler: %d" % fails)
		quit(1 if fails > 0 else 0)
	return false
