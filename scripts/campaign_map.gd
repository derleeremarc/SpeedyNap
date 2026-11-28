class_name CampaignMap
extends Control
## Übersichtskarte der Kampagne: alle Level als Bilder der Karte, verbunden durch eine Spur
## aus Pfotenabdrücken (in Schlangenlinien, fünf Level pro Reihe). Geschaffte Level haben einen
## Haken, gesperrte ein Schloss, beim nächsten offenen Level schläft Speedy ("Zzz").
## Alles gilt für die gewählte Schwierigkeit "diff". Ein Tipp auf ein Level sendet "picked".

signal picked(index: int)

const COLS := 5
const GOLD := Color(1.0, 0.82, 0.38)

var diff := 0
var selected := 0
var _t := 0.0
var _thumbs := {}
var _stars: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Mit HDR-2D werden Bilder beim Zeichnen von sRGB nach linear umgerechnet, aber nicht
	# zurück - die Vorschaubilder wären viel zu dunkel. Darum vorher in die Gegenrichtung.
	var hdr := get_viewport().use_hdr_2d and RenderingServer.get_current_rendering_method() != "gl_compatibility"
	for i in Campaign.count():
		var id: String = Campaign.level(i)["map"]
		var path := "res://assets/maps/%s.png" % id
		if _thumbs.has(id) or not ResourceLoader.exists(path):
			continue
		var tex: Texture2D = load(path)
		if hdr:
			var img := tex.get_image()
			img.convert(Image.FORMAT_RGBA8)
			img.linear_to_srgb()
			img.generate_mipmaps()
			tex = ImageTexture.create_from_image(img)
		_thumbs[id] = tex
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 70:
		_stars.append([Vector2(rng.randf(), rng.randf()), rng.randf_range(0.8, 2.0), rng.randf() * TAU])


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


## Bis 15 Level fünf je Reihe, danach sechs (damit die Bilder gross genug bleiben).
static func columns() -> int:
	return COLS if Campaign.count() <= 15 else 6


## Bild-Rechtecke aller Level (Reihe 1 von links, Reihe 2 von rechts, ...).
func level_rects() -> Array:
	var n := Campaign.count()
	var cols := columns()
	var rows := ceili(n / float(cols))
	var cell := Vector2(size.x / cols, size.y / rows)
	var tw := minf(cell.x - 40.0, (cell.y - 42.0) * 16.0 / 9.0)
	var th := tw * 9.0 / 16.0
	var out: Array = []
	for i in n:
		var row := i / cols
		var col := i % cols
		if row % 2 == 1:
			col = cols - 1 - col
		var c := Vector2((col + 0.5) * cell.x, (row + 0.5) * cell.y - 11.0)
		out.append(Rect2(c - Vector2(tw, th) / 2.0, Vector2(tw, th)))
	return out


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var rs := level_rects()
		for i in rs.size():
			var r: Rect2 = rs[i]
			if r.grow(12).has_point(event.position):
				accept_event()
				picked.emit(i)
				return


func _draw() -> void:
	var font := get_theme_default_font()
	# Sterne im Hintergrund funkeln leise
	for s in _stars:
		var p: Vector2 = s[0] * size
		var a := 0.25 + 0.25 * sin(_t * 1.3 + s[2])
		draw_circle(p, s[1], Color(0.85, 0.85, 1.2, a), true, -1.0, true)
	var rs := level_rects()
	var progress := Game.progress_of(diff)
	var playable := Game.playable_level(diff)
	# Pfotenspur von Level zu Level
	for i in rs.size() - 1:
		var a: Vector2 = rs[i].get_center()
		var b: Vector2 = rs[i + 1].get_center()
		var col := Color(GOLD.r, GOLD.g, GOLD.b, 0.75) if i < progress else Color(0.6, 0.58, 0.85, 0.32)
		_paw_trail(a, b, rs[i], rs[i + 1], col)
	for i in rs.size():
		_draw_level(font, i, rs[i], i < progress, i <= playable, i == progress)


func _paw_trail(a: Vector2, b: Vector2, ra: Rect2, rb: Rect2, col: Color) -> void:
	var dir := (b - a).normalized()
	var side := dir.orthogonal()
	var length := a.distance_to(b)
	var d := 0.0
	var k := 0
	while d < length:
		var p := a + dir * d + side * (5.0 if k % 2 == 0 else -5.0)
		if not ra.grow(8).has_point(p) and not rb.grow(8).has_point(p):
			_paw(p, dir.angle() + PI / 2.0, col)
		d += 17.0
		k += 1


func _paw(p: Vector2, angle: float, col: Color) -> void:
	draw_set_transform(p, angle)
	draw_colored_polygon(DrawUtil.ellipse(Vector2(0, 1.5), Vector2(3.4, 2.8)), col)
	for x: float in [-3.4, 0.0, 3.4]:
		draw_circle(Vector2(x, -3.2 - (0.8 if x == 0.0 else 0.0)), 1.4, col, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_level(font: Font, i: int, r: Rect2, done: bool, open: bool, current: bool) -> void:
	var lv := Campaign.level(i)
	var id: String = lv["map"]
	var sel := i == selected
	var lift := -3.0 if sel else 0.0
	r.position.y += lift
	draw_rect(Rect2(r.position + Vector2(4, 6), r.size), Color(0, 0, 0, 0.45))
	var tex: Texture2D = _thumbs.get(id)
	if tex != null:
		draw_texture_rect(tex, r, false, Color.WHITE if open else Color(0.32, 0.3, 0.42))
	else:
		draw_rect(r, Maps.get_map(id)["clear"] * (1.0 if open else 0.4))
	# Rahmen: gewählt gold, nächstes offenes Level pulsiert
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.set_corner_radius_all(6)
	frame.expand_margin_left = 3
	frame.expand_margin_right = 3
	frame.expand_margin_top = 3
	frame.expand_margin_bottom = 3
	if sel:
		frame.border_color = GOLD
		frame.set_border_width_all(4)
	elif current and open:
		var p := 0.5 + 0.5 * sin(_t * 4.0)
		frame.border_color = Color(0.75, 0.68, 1.0).lerp(Color(1.2, 1.1, 1.6), p)
		frame.set_border_width_all(3)
	else:
		frame.border_color = Color(0.5, 0.45, 0.9, 0.7) if open else Color(0.3, 0.3, 0.4, 0.7)
		frame.set_border_width_all(2)
	draw_style_box(frame, r)
	# Nummer oben links
	var badge := r.position + Vector2(2, 2)
	draw_circle(badge, 15.0, Color(0.2, 0.42, 0.22) if done else (Color(0.27, 0.21, 0.5) if open else Color(0.2, 0.19, 0.26)), true, -1.0, true)
	draw_arc(badge, 15.0, 0.0, TAU, 24, GOLD if done else Color(0.6, 0.5, 1.0, 0.8), 2.0, true)
	draw_string(font, badge + Vector2(-15, 6), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 30.0, 17, Color.WHITE)
	if done:
		# Haken oben rechts
		var c := r.position + Vector2(r.size.x - 2, 2)
		draw_circle(c, 13.0, Color(0.25, 0.7, 0.3), true, -1.0, true)
		draw_polyline(PackedVector2Array([c + Vector2(-6, 0), c + Vector2(-2, 5), c + Vector2(6, -5)]), Color.WHITE, 3.0, true)
	elif not open:
		_lock(r.get_center())
	if current and open:
		# Speedy schläft hier: Zzz steigen auf
		for k in 3:
			var ph := fposmod(_t * 0.6 + k / 3.0, 1.0)
			var zp := r.position + Vector2(r.size.x - 14 + ph * 16.0, 4 - ph * 30.0)
			var zcol := Color(0.85, 0.85, 1.3, 1.0 - ph)
			draw_string_outline(font, zp, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(14 + ph * 8), 4, Color(0, 0, 0, 0.6 * (1.0 - ph)))
			draw_string(font, zp, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(14 + ph * 8), zcol)
	# Name darunter
	var name_pos := Vector2(r.position.x - 20, r.end.y + 22)
	var name_col := (GOLD if sel else Color(0.95, 0.93, 1.0)) if open else Color(0.55, 0.53, 0.65)
	draw_string_outline(font, name_pos, L.t(Maps.get_map(id)["name"]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x + 40, 17, 5, Color(0, 0, 0, 0.8))
	draw_string(font, name_pos, L.t(Maps.get_map(id)["name"]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x + 40, 17, name_col)


func _lock(c: Vector2) -> void:
	draw_circle(c, 22.0, Color(0, 0, 0, 0.45), true, -1.0, true)
	draw_arc(c + Vector2(0, -4), 7.0, PI, TAU, 12, Color(0.85, 0.85, 0.9), 3.0, true)
	draw_rect(Rect2(c + Vector2(-9, -4), Vector2(18, 14)), Color(0.85, 0.85, 0.9))
	draw_circle(c + Vector2(0, 2), 2.2, Color(0.2, 0.2, 0.25), true, -1.0, true)
