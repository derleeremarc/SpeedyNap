extends SceneTree
## Prüft den Festdrachen (Kopf + 4 Teile) und die Eule: spawnt sie ohne Türme bzw. mit
## einem Turm und protokolliert Leben, Fortschritt und Zustand.

var main
var Game
var frames := 0
var owl_tower = null

func _initialize() -> void:
	root.get_node("Game").persist = false
	root.get_node("Game").pending_map = "china"

func _process(_d: float) -> bool:
	frames += 1
	if frames == 1:
		root.get_node("Game").campaign = false
		change_scene_to_file("res://scenes/main.tscn")
	if frames == 5:
		main = current_scene
		Game = root.get_node("Game")
		Game.persist = false
		main._on_setup_play()
		Game.add_treats(5000)
		main.selected_spot = 6
		main._on_build("yarn")
		owl_tower = main.spots[6]["tower"]
		main.hp_mult = 1.0
		main._spawn("dragon")
		main._spawn("owl")
		main._spawn("bat")
	if frames > 5 and frames % 60 == 0:
		var line := "t=%d " % (frames / 60)
		for e in get_nodes_in_group("enemies"):
			line += "%s%d[p%d hp%d%s] " % [e.type_id, e.seg_index, int(e.progress), int(e.hp),
				" perch%d" % e.perch_state if e.type_id == "owl" else ""]
		line += " turm_blockiert=%.1f" % owl_tower.stunned_t
		print(line, " schlaf=", Game.sleep)
	if frames > 5 and get_nodes_in_group("enemies").is_empty() or frames > 60 * 90:
		print("ENDE nach ", frames / 60, " s, Schlaf ", Game.sleep)
		return true
	return false
