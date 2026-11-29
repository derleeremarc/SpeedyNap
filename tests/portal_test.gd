extends SceneTree
## Portalfalle: Gegner verschwinden im Portal und kommen weiter hinten heraus, wenn es voll
## ist oder die Zeit um ist. Katzenminze: wirkt auf alle Türme, egal wie weit weg.
##   godot --headless --path . -s tests/portal_test.gd

var frames := 0
var main
var Game
var fails := 0
var tower
var catnip
var far
var mice: Array = []
var seen_trapped := 0
var max_back := 0.0
var trap_seen := false
var closed_at := -1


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
		Game.add_treats(5000)
		Game.loadout = ["portal", "catnip", "yarn", "laser", "bricks"]
		main.selected_spot = 1
		main._on_build("portal")
		tower = main.spots[1]["tower"]
		main.selected_spot = 11
		main._on_build("catnip")
		catnip = main.spots[11]["tower"]
		main.selected_spot = 0
		main._on_build("yarn")
		far = main.spots[0]["tower"]
		main._deselect()
	if frames == 10:
		_check(far.boost > 1.0 and far.global_position.distance_to(catnip.global_position) > 600.0,
			"Katzenminze Stufe 1 wirkt auch auf einen weit entfernten Turm (x%.2f)" % far.boost)
		var b1: float = far.boost
		main.selected_spot = 11
		main._on_upgrade()
		main._on_upgrade()
		main._deselect()
		await_boost = b1
	if frames == 14:
		_check(far.boost > await_boost, "ausgebaut wirkt sie stärker (x%.2f)" % far.boost)
		for i in 6:
			main._spawn("mouse")
		for e in get_nodes_in_group("enemies"):
			if e.type_id == "mouse":
				e.max_hp = 99999.0
				e.hp = 99999.0
				mice.append(e)
		for i in mice.size():
			mice[i].progress = 60.0 + i * 25.0
	if frames > 14 and frames < 2000:
		var n := 0
		for e in mice:
			if is_instance_valid(e) and e.trap != null:
				n += 1
		seen_trapped = maxi(seen_trapped, n)
		if tower.trap != null and is_instance_valid(tower.trap):
			trap_seen = true
		elif trap_seen and closed_at < 0:
			closed_at = frames
	if frames == 2000:
		_check(trap_seen, "Portal wurde auf den Weg gelegt")
		_check(seen_trapped >= 1 and seen_trapped <= 4, "Gegner verschwinden im Portal (höchstens 4 gleichzeitig: %d)" % seen_trapped)
		_check(closed_at > 0, "Portal schliesst sich wieder")
		var stuck := 0
		for e in mice:
			if is_instance_valid(e) and (e.trap != null or not e.visible):
				stuck += 1
		_check(stuck == 0, "niemand bleibt im Portal stecken")
		print("ENDE Fehler: %d" % fails)
		quit(1 if fails > 0 else 0)
	return false


var await_boost := 0.0
