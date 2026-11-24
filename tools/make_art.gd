extends SceneTree
## Erzeugt alle Grafiken aus der echten Spielgrafik:
##   assets/icon.png            App-Icon (512, runde Ecken)       -> Projekt-Icon, Favicon
##   assets/splash.png          Ladebildschirm (1280x720)
##   assets/icon_fg.png         Android adaptives Icon, Vordergrund (432, transparent)
##   assets/icon_bg.png         Android adaptives Icon, Hintergrund (432)
##   store/icon_512.png         Play-Store-Icon (512, volle Fläche)
##   assets/icon_ios.png        iOS-App-Icon (1024, volle Fläche, ohne Transparenz)
##   store/feature_de.png       Play-Store-Feature-Grafik (1024x500), deutsch
##   store/feature_en.png       dito, englisch
## Aufruf (mit Fenster, nicht headless):
##   godot --path . -s tools/make_art.gd

const PURPLE := Color(0.12, 0.09, 0.24)
const NIGHT := Color(0.075, 0.06, 0.15)


class Backdrop extends Node2D:
	var size := Vector2(256, 256)
	var rounded := false
	var bg := Color(0.12, 0.09, 0.24)
	var glow_center := Vector2(0.5, 0.55)
	var glow_size := 1.1
	var zs: Array = []   # [Position, Schriftgrösse]

	func _draw() -> void:
		if rounded:
			draw_colored_polygon(_rounded_rect(Rect2(Vector2.ZERO, size), size.x * 0.2), bg)
		elif bg.a > 0.0:
			draw_rect(Rect2(Vector2.ZERO, size), bg)
		if glow_size > 0.0:
			var glow: Texture2D = load("res://scripts/fx.gd").dot_texture()
			var c := size * glow_center
			var gs := Vector2.ONE * maxf(size.x, size.y) * glow_size
			draw_texture_rect(glow, Rect2(c - gs / 2.0, gs), false, Color(0.35, 0.28, 0.75, 0.55))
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
	var title := "Speedy Nap"
	var sub := ""
	var center_x := 640.0
	var y := 190.0
	var size := 96
	var sub_size := 30
	var align_left := false

	func _draw() -> void:
		var font := ThemeDB.fallback_font
		var w := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var x := center_x if align_left else center_x - w / 2.0
		draw_string_outline(font, Vector2(x, y), title, HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(size * 0.15), Color(0.05, 0.03, 0.12))
		draw_string(font, Vector2(x, y), title, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1.0, 0.86, 0.45))
		if sub != "":
			var w2 := font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_size).x
			var x2 := center_x if align_left else center_x - w2 / 2.0
			draw_string_outline(font, Vector2(x2, y + sub_size * 1.8), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_size, 6, Color(0.05, 0.03, 0.12))
			draw_string(font, Vector2(x2, y + sub_size * 1.8), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_size, Color(0.82, 0.8, 1.0))


var frames := 0
var jobs: Array = []   # [SubViewport, Zielpfad]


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
	s.t = 0.6
	s.zzz_t = 9999.0
	s.snore_t = 9999.0
	s.roll_t = 9999.0
	s.meow_t = 9999.0
	s.process_mode = Node.PROCESS_MODE_DISABLED
	return s


## Ein Gegner als reines Bild (ohne Bewegung, ohne Sound).
func _enemy(type_id: String, pos: Vector2, scale_factor: float, anim: float) -> Node2D:
	var e: Node2D = load("res://scripts/enemy.gd").new()
	var d: Dictionary = e.TYPES[type_id]
	e.type_id = type_id
	e.radius = d["radius"]
	e.flying = d["flying"]
	e.max_hp = 1.0
	e.hp = 1.0
	e.anim_t = anim
	e.coat = Color(1.0, 0.6, 0.25)
	e.facing = 1.0
	e.position = pos
	e.scale = Vector2.ONE * scale_factor
	e.process_mode = Node.PROCESS_MODE_DISABLED
	return e


func _icon_scene(vp: SubViewport, size: float, rounded: bool, bg: Color, with_backdrop: bool) -> void:
	if with_backdrop:
		var bd := Backdrop.new()
		bd.size = Vector2(size, size)
		bd.rounded = rounded
		bd.bg = bg
		bd.zs = [[Vector2(352, 150) * size / 512.0, int(88 * size / 512.0)], [Vector2(420, 92) * size / 512.0, int(60 * size / 512.0)]]
		vp.add_child(bd)
	vp.add_child(_speedy(2.55 * size / 512.0, Vector2(262, 318) * size / 512.0))


func _feature(lang: String) -> SubViewport:
	var vp := _make_viewport(Vector2i(1024, 500), false)
	var bd := Backdrop.new()
	bd.size = Vector2(1024, 500)
	bd.bg = NIGHT
	bd.glow_center = Vector2(0.68, 0.62)
	bd.glow_size = 0.9
	bd.zs = [[Vector2(850, 250), 52], [Vector2(895, 205), 38], [Vector2(930, 172), 28]]
	vp.add_child(bd)
	# Weg, auf dem die Störenfriede anschleichen
	var path := Line2D.new()
	path.points = PackedVector2Array([Vector2(-40, 470), Vector2(300, 440), Vector2(560, 430), Vector2(700, 420)])
	path.width = 70
	path.default_color = Color(0.25, 0.2, 0.16, 0.8)
	vp.add_child(path)
	vp.add_child(_enemy("terrier", Vector2(110, 420), 1.6, 0.2))
	vp.add_child(_enemy("raccoon", Vector2(250, 418), 1.6, 0.9))
	vp.add_child(_enemy("kitten", Vector2(370, 418), 1.8, 1.7))
	vp.add_child(_enemy("mouse", Vector2(470, 425), 1.8, 0.5))
	vp.add_child(_enemy("crow", Vector2(330, 300), 1.7, 0.3))
	vp.add_child(_speedy(2.3, Vector2(740, 390)))
	var t := Title.new()
	t.title = "Speedy Nap"
	t.sub = "Psst... er schläft." if lang == "de" else "Shh... he's asleep."
	t.center_x = 60.0
	t.align_left = true
	t.y = 150.0
	t.size = 104
	t.sub_size = 34
	vp.add_child(t)
	return vp


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 2:
		root.get_node("L").lang = "de"
		# App-Icon mit runden Ecken (Projekt, Browser)
		var vp := _make_viewport(Vector2i(512, 512), true)
		_icon_scene(vp, 512, true, PURPLE, true)
		jobs.append([vp, "res://assets/icon.png"])
		# Play-Store-Icon: volle quadratische Fläche (Google rundet selbst ab)
		vp = _make_viewport(Vector2i(512, 512), false)
		_icon_scene(vp, 512, false, PURPLE, true)
		jobs.append([vp, "res://store/icon_512.png"])
		# iOS-Icon: 1024, volle Fläche ohne Transparenz (Apple rundet selbst ab)
		vp = _make_viewport(Vector2i(1024, 1024), false)
		_icon_scene(vp, 1024, false, PURPLE, true)
		jobs.append([vp, "res://assets/icon_ios.png"])
		# Android adaptives Icon: Hintergrund + Vordergrund (Speedy in der sicheren Mitte)
		vp = _make_viewport(Vector2i(432, 432), false)
		var bg := Backdrop.new()
		bg.size = Vector2(432, 432)
		bg.bg = PURPLE
		bg.zs = [[Vector2(270, 150), 56], [Vector2(312, 115), 40]]
		vp.add_child(bg)
		jobs.append([vp, "res://assets/icon_bg.png"])
		vp = _make_viewport(Vector2i(432, 432), true)
		vp.add_child(_speedy(1.45, Vector2(222, 248)))
		jobs.append([vp, "res://assets/icon_fg.png"])
		# Ladebildschirm
		vp = _make_viewport(Vector2i(1280, 720), false)
		var bd2 := Backdrop.new()
		bd2.size = Vector2(1280, 720)
		bd2.bg = NIGHT
		bd2.zs = [[Vector2(800, 380), 64], [Vector2(850, 330), 48], [Vector2(890, 292), 34]]
		vp.add_child(bd2)
		vp.add_child(_speedy(2.6, Vector2(640, 480)))
		var t := Title.new()
		t.sub = "Psst... er schläft."
		vp.add_child(t)
		jobs.append([vp, "res://assets/splash.png"])
		# Feature-Grafiken
		jobs.append([_feature("de"), "res://store/feature_de.png"])
		jobs.append([_feature("en"), "res://store/feature_en.png"])
	if frames == 10:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://store"))
		for j in jobs:
			var img: Image = j[0].get_texture().get_image()
			if not j[0].transparent_bg:
				img.convert(Image.FORMAT_RGB8)   # Play Store: keine Transparenz
			img.save_png(j[1])
			print("Gespeichert: ", j[1], " ", img.get_size())
		return true
	return false
