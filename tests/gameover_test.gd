extends SceneTree
## Rauchtest ohne Türme: Speedy muss aufwachen, Game-Over-Bildschirm muss erscheinen.

var main
var Game
var frames := 0
var over_frame := -1

func _initialize() -> void:
	root.get_node("Game").persist = false
	change_scene_to_file("res://scenes/main.tscn")

func _process(_delta: float) -> bool:
	frames += 1
	if frames == 5:
		main = current_scene
		Game = root.get_node("Game")
		main._on_setup_play()
		Engine.time_scale = 4.0
	if main != null and not main.wave_active and not Game.over and Game.wave < Game.total_waves():
		main._start_wave()
	if Game != null and Game.over and over_frame < 0:
		over_frame = frames
		print("Game Over in Welle ", Game.wave, " nach ", frames, " Frames")
	if over_frame > 0 and frames == over_frame + 200:
		print("Neustart...")
		main._restart()
	if over_frame > 0 and frames == over_frame + 260:
		print("Nach Neustart: Welle ", Game.wave, " Schlaf ", Game.sleep, " Leckerlis ", Game.treats, " over=", Game.over)
		return true
	return frames > 30000
