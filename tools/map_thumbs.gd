extends SceneTree
## Vorschaubilder aller Karten für die Kampagnenkarte (mit Fenster starten):
##   godot --path . --resolution 1280x720 -s tools/map_thumbs.gd
## Speichert je Karte assets/maps/<id>.png in 384x216 (ohne Bedienoberfläche).

const W := 384
const H := 216

var ids: Array = []
var step := -1
var frames := 0


func _initialize() -> void:
	ids = load("res://scripts/maps/maps.gd").ORDER.duplicate()
	if OS.get_environment("SN_ONLY") != "":
		ids = Array(OS.get_environment("SN_ONLY").split(","))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/maps"))
	root.get_node("Game").persist = false
	_next()


func _next() -> void:
	step += 1
	frames = 0
	if step >= ids.size():
		quit()
		return
	var g = root.get_node("Game")
	g.persist = false
	g.campaign = false
	g.show_setup = false
	g.pending_map = ids[step]
	change_scene_to_file("res://scenes/main.tscn")


func _process(_d: float) -> bool:
	frames += 1
	if frames == 3:
		current_scene.hud.visible = false
	if frames == 40:
		var img := root.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.resize(W, H, Image.INTERPOLATE_LANCZOS)
		img.save_png("res://assets/maps/%s.png" % ids[step])
		print("thumb ", ids[step])
		_next()
	return false
