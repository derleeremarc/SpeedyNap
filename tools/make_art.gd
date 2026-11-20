extends SceneTree
## Erzeugt App-Icon und Ladebildschirm aus der echten Spielgrafik von Speedy.
## Aufruf (mit Fenster, nicht headless):
##   godot --path . -s tools/make_art.gd
## Ergebnis: assets/icon.png (512x512) und assets/splash.png (1280x720)

const BG := Color(0.075, 0.06, 0.15)


class Backdrop extends Node2D:
	var size := Vector2(256, 256)
	var rounded := false
	var zs: Array = []   # [Position, Schriftgrösse]

	func _draw() -> void:
		if rounded:
			draw_colored_polygon(_rounded_rect(Rect2(Vector2.ZERO, size), size.x * 0.2), Color(0.12, 0.09, 0.24))
		else:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.075, 0.06, 0.15))
		# Weicher Mondschein-Schimmer in der Mitte
		var glow: Texture2D = load("res://scripts/fx.gd").dot_texture()
		var c := size * Vector2(0.5, 0.55)
		draw_texture_rect(glow, Rect2(c - size * 0.55, size * 1.1), false, Color(0.35, 0.28, 0.75, 0.55))
		var font := ThemeDB.fallback_font
		for z in zs:
			draw_string_outline(font, z[0], "z", HORIZONTAL_ALIGNMENT_LEFT, -1, z[1], int(z[1] * 0.12), Color(0.1, 0.07, 0.2))
			draw_string(font, z[0], "z", HORIZONTAL_ALIGNMENT_LEFT, -1, z[1], Color(0.78, 0.78, 1.0))

	func _rounded_rect(r: Rect2, radius: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		var corners := [
			[r.position + Vector2(radius, radius), PI],
			[Vector2(r.end.x - radius, r.position.y + radius), PI * 1.5],
			[r.end - Vector2(radius, radius), 0.0],
			[Vector2(r.position.x + radius, r.end.y - radius), PI * 0.5],
		]
		for c in corners:
			for i in 9:
				var a: float = c[1] + i / 8.0 * PI * 0.5
				pts.append(c[0] + Vector2(cos(a), sin(a)) * radius)
		return pts


class Title extends Node2D:
	func _draw() -> void:
		var font := ThemeDB.fallback_font
		var title := "Speedy Nap"
		var size := 96
		var w := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var pos := Vector2(640 - w / 2.0, 190)
		draw_string_outline(font, pos, title, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 14, Color(0.05, 0.03, 0.12))
		draw_string(font, pos, title, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1.0, 0.86, 0.45))
		var sub := "Psst... er schläft."
		var w2 := font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		draw_string(font, Vector2(640 - w2 / 2.0, 245), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.78, 0.76, 1.0))


var frames := 0
var icon_vp: SubViewport
var splash_vp: SubViewport


func _make_viewport(size: Vector2i, transparent: bool) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = size
	vp.transparent_bg = transparent
	vp.msaa_2d = Viewport.MSAA_8X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	return vp


func _speedy(scale_factor: float, pos: Vector2) -> Node2D:
	var s: Node2D = load("res://scripts/speedy.gd").new()
	s.position = pos
	s.scale = Vector2.ONE * scale_factor
	s.t = 0.6          # Atemphase: leicht eingeatmet
	s.zzz_t = 9999.0   # keine schwebenden Texte
	s.snore_t = 9999.0
	s.roll_t = 9999.0
	s.meow_t = 9999.0
	return s


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 2:
		# --- Icon 512x512, transparente runde Ecken
		icon_vp = _make_viewport(Vector2i(512, 512), true)
		var bd := Backdrop.new()
		bd.size = Vector2(512, 512)
		bd.rounded = true
		bd.zs = [[Vector2(352, 150), 88], [Vector2(420, 92), 60]]
		icon_vp.add_child(bd)
		var s1 := _speedy(2.55, Vector2(262, 318))
		icon_vp.add_child(s1)
		s1.process_mode = Node.PROCESS_MODE_DISABLED

		# --- Ladebildschirm 1280x720
		splash_vp = _make_viewport(Vector2i(1280, 720), false)
		var bd2 := Backdrop.new()
		bd2.size = Vector2(1280, 720)
		bd2.zs = [[Vector2(800, 380), 64], [Vector2(850, 330), 48], [Vector2(890, 292), 34]]
		splash_vp.add_child(bd2)
		var s2 := _speedy(2.6, Vector2(640, 480))
		splash_vp.add_child(s2)
		s2.process_mode = Node.PROCESS_MODE_DISABLED
		splash_vp.add_child(Title.new())
	if frames == 8:
		icon_vp.get_texture().get_image().save_png("res://assets/icon.png")
		splash_vp.get_texture().get_image().save_png("res://assets/splash.png")
		print("Gespeichert: assets/icon.png, assets/splash.png")
		return true
	return false
