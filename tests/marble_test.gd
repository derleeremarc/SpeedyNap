extends SceneTree
## Murmelschleuder: schiesst ohne Reichweite, sobald Bodengegner kommen, und die Murmeln
## treffen sie auf dem Weg. Fliegende werden nicht beachtet.
##   godot --headless --path . -s tests/marble_test.gd

var frames := 0
var main
var Game
var fails := 0
var marbles_seen := 0
var hp_before := 0.0
var mouse


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	Game = root.get_node("Game")
	Game.persist = false
	Game.campaign = false
	Game.show_setup = false
	Game.pending_map = "garden"
	change_scene_to_file("res://scenes/main.tscn")


func _check(ok: bool, what: String) -> void:
	print(("OK   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _process(_d: float) -> bool:
	frames += 1
	if frames == 5:
		main = current_scene
		Game.add_treats(2000)
		Game.loadout = ["marbles", "yarn", "laser", "bricks", "flak"]
		# hinterster Bauplatz (nahe bei Speedy): die Gegner sind am Anfang weit weg
		main.selected_spot = 10
		main._on_build("marbles")
		main._deselect()
	if frames == 20:
		_check(_count() == 0, "ohne Gegner keine Murmeln")
		main._spawn("crow")
	if frames == 80:
		_check(_count() == 0, "Fliegende lösen keine Murmeln aus")
		main._spawn("mouse")
		for e in get_nodes_in_group("enemies"):
			if e.type_id == "mouse":
				mouse = e
		mouse.speed = 0.0   # bleibt am Anfang des Wegs stehen, weit ausser Reichweite
		mouse.progress = 300.0
		mouse.max_hp = 100000.0
		mouse.hp = 100000.0
		hp_before = mouse.hp
	if frames > 80 and frames < 1800:
		marbles_seen = maxi(marbles_seen, _count())
	if frames == 1800:
		_check(marbles_seen > 0, "Murmeln rollen, obwohl der Gegner weit weg ist")
		_check(mouse.hp < hp_before, "Murmeln treffen den Gegner (%d Schaden)" % int(hp_before - mouse.hp))
		print("ENDE Fehler: %d" % fails)
		quit(1 if fails > 0 else 0)
	return false


func _count() -> int:
	var n := 0
	for c in main.world.get_children() if main.world != null else []:
		if c.get_script() != null and c.get_script().resource_path.ends_with("marble.gd"):
			n += 1
	return n
