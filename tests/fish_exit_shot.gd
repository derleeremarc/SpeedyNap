extends SceneTree
## Bild eines besiegten Fisches, der sich dreht und nach oben treibt (mit Fenster starten).
var frames := 0
var main
func _initialize() -> void:
	root.get_node("Game").persist = false
	root.get_node("Game").pending_map = "ocean"
	root.get_node("Game").show_setup = false
func _process(_d: float) -> bool:
	frames += 1
	if frames == 2:
		root.get_node("Game").campaign = false
		change_scene_to_file("res://scenes/main.tscn")
	if frames == 6:
		main = current_scene
		main._on_setup_play()
		for t in ["clownfish", "parrotfish", "angler"]:
			main._spawn(t)
	if frames == 10:
		var k := 0.35
		for e in get_nodes_in_group("enemies"):
			e.progress = e.path_length * k
			k += 0.15
	if frames == 60:
		for e in get_nodes_in_group("enemies"):
			e.take_damage(9999.0)
	if frames == 60 + 45:
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
		return true
	return false
