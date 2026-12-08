extends SceneTree
## Gym, 80er-Zukunft und Karneval: Gym Bro lässt nahe Türme staunen (und steckt dabei
## Treffer weg), der Blechroboter schiesst mit dem Augenlaser, der Capoeirista kickt Türme um.
##   godot --headless --path . -s tests/gym_retro_carnival_test.gd

var frames := 0
var step := 0
var main
var Game
var fails := 0
var boss
var hit := false
const MAPS := ["gym", "retro", "carnival"]
const BOSS := {"gym": "gymbro", "retro": "retrobot", "carnival": "capoeira"}
var shielded := false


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
	if frames > 5 and frames < 1500:
		for t in get_nodes_in_group("towers"):
			if t.stunned_t > 0.0:
				hit = true
		if m == "gym" and is_instance_valid(boss) and boss.shield_t > 0.0:
			var before: float = boss.hp
			boss.take_damage(100.0, false)
			shielded = shielded or (before - boss.hp) < 60.0
	if frames == 1500:
		_check(Game.gym == (m == "gym") and Game.retro == (m == "retro"), m + ": Kopfschmuck-Marke gesetzt")
		_check(is_instance_valid(boss) and boss.type_id == BOSS[m], m + ": Endgegner %s ist da" % BOSS[m])
		_check(hit, m + ": Türme in der Nähe werden getroffen")
		if m == "gym":
			_check(shielded, "Gym Bro steckt beim Posen Treffer weg")
		step += 1
		if step >= MAPS.size():
			print("ENDE Fehler: %d" % fails)
			quit(1 if fails > 0 else 0)
		else:
			_load()
	return false
