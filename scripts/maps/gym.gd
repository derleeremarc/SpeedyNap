extends MapBackground
## Gym: dunkler Gummiboden mit Fugen, eine rote Laufbahn mit weissen Linien als Weg,
## oben eine Spiegelwand mit Lampen, dazu Hantelbänke, Hantelablagen, Gewichtsscheiben,
## Kettlebells, Yogamatten und Trinkflaschen.
## Bewegt: ein Boxsack pendelt, die Digitaluhr an der Wand läuft, die Lampen flackern leicht.

const FLOOR := Color(0.25, 0.26, 0.29)
const WALL := 70.0
const BAG := Vector2(1225, 560)
const CLOCK := Vector2(1150, 30)
const MAT_COLS := [Color(0.55, 0.3, 0.75), Color(0.2, 0.65, 0.6), Color(0.9, 0.45, 0.5), Color(0.3, 0.5, 0.85)]
var t := 0.0
var anim: Node2D


func _ready() -> void:
	anim = Node2D.new()
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(anim)
	anim.draw.connect(_draw_anim)


func _process(delta: float) -> void:
	t += delta
	anim.queue_redraw()


func _free(p: Vector2, margin: float) -> bool:
	for s in spot_positions:
		if p.distance_to(s) < margin + 30.0:
			return false
	return p.y > WALL + 30.0 and not blocked(p, margin, [Rect2(BAG - Vector2(70, 120), Vector2(140, 200))])


func _draw() -> void:
	rng.seed = 4242
	draw_rect(Rect2(-700, -500, 2700, 1700), FLOOR)
	# Gummimatten-Fugen und Sprenkel
	for x in range(-300, 1700, 80):
		draw_line(Vector2(x, -500), Vector2(x, 1200), Color(0.2, 0.21, 0.24), 2.0)
	for y in range(-500, 1200, 80):
		draw_line(Vector2(-700, y), Vector2(2000, y), Color(0.2, 0.21, 0.24), 2.0)
	for i in 500:
		var p := Vector2(rng.randf_range(-300, 1600), rng.randf_range(-100, 900))
		draw_circle(p, rng.randf_range(0.8, 1.8), Color(0.4, 0.42, 0.46, 0.5) if i % 3 else Color(0.5, 0.25, 0.25, 0.4), true, -1.0, true)
	# Spiegelwand oben
	draw_rect(Rect2(-700, -500, 2700, 500 + WALL), Color(0.55, 0.62, 0.7))
	for x in range(-300, 1700, 160):
		draw_rect(Rect2(x + 4, -500, 152, 500 + WALL - 6), Color(0.68, 0.76, 0.84))
		draw_line(Vector2(x + 30, WALL - 10), Vector2(x + 70, -40), Color(0.85, 0.9, 0.95, 0.6), 6.0)
		draw_line(Vector2(x + 55, WALL - 10), Vector2(x + 85, -20), Color(0.85, 0.9, 0.95, 0.4), 3.0)
	draw_rect(Rect2(-700, WALL - 6, 2700, 10), Color(0.15, 0.15, 0.17))
	_draw_track()
	# Yogamatten
	var placed := 0
	for i in 60:
		if placed >= 3:
			break
		var p := Vector2(rng.randf_range(60, 1220), rng.randf_range(WALL + 80.0, 700))
		if _free(p, 70.0):
			_yoga_mat(p, rng.randf_range(-0.4, 0.4), MAT_COLS[placed % MAT_COLS.size()])
			placed += 1
	# Hantelbänke, Hantelablagen und Gewichte
	placed = 0
	for i in 120:
		if placed >= 9:
			break
		var p := Vector2(rng.randf_range(40, 1240), rng.randf_range(WALL + 50.0, 715))
		if not _free(p, 52.0):
			continue
		match placed % 3:
			0: _bench(p, rng.randf_range(-0.3, 0.3))
			1: _plates(p)
			2: _kettlebell(p, [Color(0.9, 0.3, 0.2), Color(0.25, 0.6, 0.9), Color(0.95, 0.75, 0.2)][rng.randi() % 3])
		placed += 1
	for i in 40:
		var p := Vector2(rng.randf_range(40, 1240), rng.randf_range(WALL + 40.0, 715))
		if _free(p, 30.0):
			if i % 2 == 0:
				_dumbbell(p, rng.randf() * TAU)
			else:
				_bottle(p)
	# Hantelablage an der Wand
	for k in 8:
		_dumbbell(Vector2(80 + k * 38, WALL + 18), 0.0)


## Laufbahn: rot, mit zwei weissen Bahnlinien.
func _draw_track() -> void:
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0, 0, 0, 0.2), 72.0, true)
	draw_polyline(pts, Color(0.72, 0.24, 0.2), 64.0, true)
	draw_polyline(pts, Color(0.95, 0.95, 0.95, 0.7), 2.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		draw_circle(p + n * 29.0, 1.4, Color(0.95, 0.95, 0.95), true, -1.0, true)
		draw_circle(p - n * 29.0, 1.4, Color(0.95, 0.95, 0.95), true, -1.0, true)
		d += 5.0


func _yoga_mat(c: Vector2, rot: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for v: Vector2 in [Vector2(-60, -20), Vector2(60, -20), Vector2(60, 20), Vector2(-60, 20)]:
		pts.append(c + v.rotated(rot))
	draw_colored_polygon(pts, col)
	ellipse(c + Vector2(-60, 0).rotated(rot), Vector2(8, 20), col.darkened(0.25), rot)


func _bench(c: Vector2, rot: float) -> void:
	ellipse(c + Vector2(6, 10), Vector2(50, 18), Color(0, 0, 0, 0.2), rot)
	var pts := PackedVector2Array()
	for v: Vector2 in [Vector2(-42, -9), Vector2(42, -9), Vector2(42, 9), Vector2(-42, 9)]:
		pts.append(c + v.rotated(rot))
	draw_colored_polygon(pts, Color(0.1, 0.1, 0.12))
	pts.clear()
	for v: Vector2 in [Vector2(-40, -7), Vector2(40, -7), Vector2(40, 5), Vector2(-40, 5)]:
		pts.append(c + v.rotated(rot))
	draw_colored_polygon(pts, Color(0.75, 0.12, 0.14))
	# Langhantel quer darüber
	var a := c + Vector2(-34, -26).rotated(rot)
	var b := c + Vector2(-34, 26).rotated(rot)
	draw_line(a, b, Color(0.75, 0.75, 0.78), 3.0, true)
	for e: Vector2 in [a, b]:
		draw_circle(e, 9.0, Color(0.12, 0.12, 0.14), true, -1.0, true)
		draw_circle(e, 3.0, Color(0.6, 0.6, 0.62), true, -1.0, true)


func _plates(c: Vector2) -> void:
	ellipse(c + Vector2(4, 8), Vector2(26, 10), Color(0, 0, 0, 0.2))
	for k in 3:
		var r := 22.0 - k * 4.0
		draw_circle(c + Vector2(0, -k * 4), r, Color(0.12, 0.12, 0.14), true, -1.0, true)
		draw_arc(c + Vector2(0, -k * 4), r - 3.0, 0.0, TAU, 20, Color(0.3, 0.3, 0.33), 1.5, true)
	draw_circle(c + Vector2(0, -8), 4.0, Color(0.6, 0.6, 0.62), true, -1.0, true)


func _kettlebell(c: Vector2, col: Color) -> void:
	ellipse(c + Vector2(3, 12), Vector2(16, 6), Color(0, 0, 0, 0.2))
	draw_arc(c + Vector2(0, -12), 8.0, PI, TAU, 10, Color(0.15, 0.15, 0.17), 4.0, true)
	draw_circle(c, 13.0, Color(0.15, 0.15, 0.17), true, -1.0, true)
	draw_circle(c + Vector2(-3, -3), 9.0, col, true, -1.0, true)


func _dumbbell(c: Vector2, rot: float) -> void:
	var d := Vector2(12, 0).rotated(rot)
	draw_line(c - d, c + d, Color(0.7, 0.7, 0.72), 3.0, true)
	var n := d.normalized().orthogonal() * 7.0
	for e: Vector2 in [c - d, c + d]:
		draw_line(e - n, e + n, Color(0.12, 0.12, 0.14), 7.0, true)


func _bottle(c: Vector2) -> void:
	ellipse(c + Vector2(2, 9), Vector2(7, 3), Color(0, 0, 0, 0.2))
	draw_rect(Rect2(c + Vector2(-5, -10), Vector2(10, 20)), Color(0.3, 0.7, 0.95, 0.85))
	draw_rect(Rect2(c + Vector2(-4, -15), Vector2(8, 5)), Color(0.15, 0.15, 0.18))


func _draw_anim() -> void:
	# Digitaluhr an der Wand
	var secs := int(t)
	var txt := "%02d:%02d" % [(secs / 60) % 60, secs % 60]
	anim.draw_rect(Rect2(CLOCK + Vector2(-46, -18), Vector2(92, 34)), Color(0.06, 0.06, 0.08))
	anim.draw_string(ThemeDB.fallback_font, CLOCK + Vector2(-42, 10), txt, HORIZONTAL_ALIGNMENT_CENTER, 84, 24, Color(2.4, 0.4, 0.35))
	# Hallenlampen-Licht auf dem Boden
	for k in 4:
		var flick := 0.06 + 0.015 * sin(t * 7.0 + k * 2.0)
		anim.draw_texture_rect(Fx.dot_texture(), Rect2(Vector2(120 + k * 320, 140) - Vector2(220, 140), Vector2(440, 280)), false, Color(1.6, 1.6, 1.4, flick))
	# Boxsack pendelt an seiner Kette
	var ang := sin(t * 1.6) * 0.12
	var top := BAG + Vector2(0, -110)
	var bottom := top + Vector2(0, 110).rotated(ang)
	anim.draw_colored_polygon(DrawUtil.ellipse(BAG + Vector2(10, 24), Vector2(36, 12)), Color(0, 0, 0, 0.22))
	anim.draw_line(top, top + Vector2(0, 30).rotated(ang), Color(0.6, 0.6, 0.62), 2.0, true)
	var c := top.lerp(bottom, 0.65)
	var axis := Vector2(0, 1).rotated(ang)
	var side := axis.orthogonal()
	var pts := PackedVector2Array([c - axis * 50 - side * 22, c - axis * 50 + side * 22, c + axis * 40 + side * 24, c + axis * 40 - side * 24])
	anim.draw_colored_polygon(pts, Color(0.65, 0.12, 0.12))
	anim.draw_colored_polygon(DrawUtil.ellipse(c + axis * 40, Vector2(24, 8), ang), Color(0.5, 0.08, 0.08))
	anim.draw_line(c - axis * 30 - side * 22, c - axis * 30 + side * 22, Color(0.1, 0.1, 0.1), 3.0, true)
	anim.draw_line(c + axis * 20 - side * 23, c + axis * 20 + side * 23, Color(0.1, 0.1, 0.1), 3.0, true)
