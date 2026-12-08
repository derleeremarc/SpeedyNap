extends MapBackground
## 80er-Trash-Sci-Fi: dunkelvioletter Himmel, eine gestreifte Retro-Sonne am Horizont,
## Drahtgitter-Berge, ein Neon-Gitterboden in Perspektive, eine leuchtende Bahn als Weg,
## Chrompyramiden und Neon-Palmen.
## Bewegt: Sterne funkeln, eine wackelige Fliegende Untertasse schwebt, die Bahn pulsiert.

const HORIZON := 120.0
const VANISH := Vector2(640, HORIZON)
const SUN := Vector2(470, HORIZON)
const SAUCER := Vector2(250, 55)
const PINK := Color(2.0, 0.35, 1.5)
const CYAN := Color(0.35, 1.8, 2.4)
const GRID := Color(0.75, 0.2, 0.65, 0.45)
const EDGE := Color(0.25, 1.0, 1.25)
var t := 0.0
var anim: Node2D
var stars: Array = []


func _ready() -> void:
	anim = Node2D.new()
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(anim)
	anim.draw.connect(_draw_anim)
	var r := RandomNumberGenerator.new()
	r.seed = 88
	for i in 60:
		stars.append([Vector2(r.randf_range(-200, 1480), r.randf_range(-150, HORIZON - 30.0)), r.randf_range(0.6, 1.8), r.randf() * TAU])


func _process(delta: float) -> void:
	t += delta
	anim.queue_redraw()


func _free(p: Vector2, margin: float) -> bool:
	for s in spot_positions:
		if p.distance_to(s) < margin + 30.0:
			return false
	return p.y > HORIZON + 40.0 and not blocked(p, margin)


func _draw() -> void:
	rng.seed = 1984
	# Himmel: Verlauf von fast schwarz nach violett
	for i in 12:
		var y0 := -500.0 + i * (HORIZON + 500.0) / 12.0
		draw_rect(Rect2(-700, y0, 2700, (HORIZON + 500.0) / 12.0 + 1.0), Color(0.06, 0.02, 0.14).lerp(Color(0.35, 0.08, 0.4), i / 11.0))
	_sun()
	_mountains()
	# Boden mit Neon-Gitter
	draw_rect(Rect2(-700, HORIZON, 2700, 1200), Color(0.08, 0.03, 0.16))
	var y := HORIZON + 4.0
	var gap := 6.0
	while y < 1000.0:
		draw_line(Vector2(-700, y), Vector2(2000, y), GRID, 1.5)
		y += gap
		gap *= 1.28
	for k in range(-30, 31):
		var bottom := Vector2(VANISH.x + k * 110.0, 1000.0)
		draw_line(VANISH.lerp(bottom, 0.004), bottom, GRID, 1.5, true)
	draw_rect(Rect2(-700, HORIZON - 1, 2700, 3), Color(1.4, 0.5, 1.2))
	_draw_road()
	# Chrompyramiden und Neon-Palmen
	var placed := 0
	for i in 80:
		if placed >= 8:
			break
		var p := Vector2(rng.randf_range(40, 1240), rng.randf_range(HORIZON + 60.0, 715))
		if not _free(p, 60.0):
			continue
		if placed % 2 == 0:
			_pyramid(p, rng.randf_range(0.7, 1.1))
		else:
			_neon_palm(p, rng.randf_range(0.8, 1.1), PINK if placed % 4 == 1 else CYAN)
		placed += 1
	# Kassetten und Würfel als Kleinkram
	for i in 30:
		var p := Vector2(rng.randf_range(40, 1240), rng.randf_range(HORIZON + 40.0, 715))
		if _free(p, 30.0):
			if i % 2 == 0:
				_cassette(p, rng.randf_range(-0.6, 0.6))
			else:
				_cube(p)


func _sun() -> void:
	glow(SUN, Vector2(520, 380), Color(1.4, 0.5, 1.0, 0.3))
	var r := 92.0
	var y := SUN.y - r
	while y < SUN.y:
		var dy := SUN.y - y
		var hw := sqrt(maxf(0.0, r * r - dy * dy))
		var u := (y - (SUN.y - r)) / r
		# unten immer breitere Lücken
		var band := 6.0
		var gap := lerpf(0.0, 5.0, u * u)
		draw_rect(Rect2(SUN.x - hw, y, hw * 2.0, band - gap), Color(1.3, 0.95, 0.3).lerp(Color(1.2, 0.25, 0.7), u))
		y += band


func _mountains() -> void:
	var pts := PackedVector2Array([Vector2(-200, HORIZON)])
	var x := -200.0
	var r := RandomNumberGenerator.new()
	r.seed = 7
	while x < 1500.0:
		x += r.randf_range(40, 90)
		pts.append(Vector2(x, HORIZON - r.randf_range(10, 70) * (0.4 if absf(x - SUN.x) < 120.0 else 1.0)))
		x += r.randf_range(40, 90)
		pts.append(Vector2(x, HORIZON - r.randf_range(0, 12)))
	pts.append(Vector2(1500, HORIZON))
	var fill_pts := pts.duplicate()
	fill_pts.append(Vector2(1500, HORIZON + 2))
	fill_pts.append(Vector2(-200, HORIZON + 2))
	draw_colored_polygon(fill_pts, Color(0.1, 0.03, 0.2))
	draw_polyline(pts, CYAN, 2.0, true)
	for i in range(1, pts.size() - 1):
		draw_line(pts[i], Vector2(pts[i].x + (pts[i].x - 640.0) * 0.05, HORIZON), Color(CYAN.r, CYAN.g, CYAN.b, 0.35), 1.0, true)


## Neon-Bahn: dunkle Fläche, türkis leuchtende Ränder, pinke Mittelstriche.
func _draw_road() -> void:
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(EDGE.r, EDGE.g, EDGE.b, 0.15), 80.0, true)
	draw_polyline(pts, EDGE, 66.0, true)
	draw_polyline(pts, Color(0.06, 0.03, 0.12), 60.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var a := curve.sample_baked(d)
		var b := curve.sample_baked(minf(d + 18.0, length))
		draw_line(a, b, Color(1.3, 0.3, 1.0), 3.0, true)
		d += 36.0


func _pyramid(c: Vector2, s: float) -> void:
	ellipse(c + Vector2(10, 4) * s, Vector2(46, 10) * s, Color(0, 0, 0, 0.3))
	var top := c + Vector2(0, -60) * s
	var l := c + Vector2(-40, 0) * s
	var m := c + Vector2(8, 8) * s
	var rr := c + Vector2(42, 0) * s
	draw_colored_polygon(PackedVector2Array([top, l, m]), Color(0.75, 0.78, 0.88))
	draw_colored_polygon(PackedVector2Array([top, m, rr]), Color(0.42, 0.42, 0.6))
	draw_line(top, m, Color(2.2, 2.2, 2.4, 0.7), 1.5, true)
	draw_polyline(PackedVector2Array([l, top, rr]), PINK, 1.5, true)


func _neon_palm(c: Vector2, s: float, col: Color) -> void:
	var top := c + Vector2(-10, -70) * s
	var trunk := PackedVector2Array()
	for i in 7:
		var u := i / 6.0
		trunk.append(c.lerp(top, u) + Vector2(sin(u * PI) * 8.0 * s, 0))
	col = col * Color(0.6, 0.6, 0.6, 1.0)
	draw_polyline(trunk, Color(col.r, col.g, col.b, 0.25), 9.0 * s, true)
	draw_polyline(trunk, col, 2.5, true)
	for k in 6:
		var a := k * TAU / 6.0 + 0.4
		var tip := top + Vector2.from_angle(a) * 46.0 * s + Vector2(0, 14) * s
		var mid := top.lerp(tip, 0.5) + Vector2.from_angle(a).orthogonal() * 7.0 * s
		draw_polyline(PackedVector2Array([top, mid, tip]), col, 2.5, true)
	draw_line(c + Vector2(-14, 0) * s, c + Vector2(14, 0) * s, Color(col.r, col.g, col.b, 0.5), 2.0, true)


func _cassette(c: Vector2, rot: float) -> void:
	var pts := PackedVector2Array()
	for v: Vector2 in [Vector2(-16, -10), Vector2(16, -10), Vector2(16, 10), Vector2(-16, 10)]:
		pts.append(c + v.rotated(rot))
	draw_colored_polygon(pts, Color(0.12, 0.12, 0.15))
	pts.clear()
	for v: Vector2 in [Vector2(-13, -8), Vector2(13, -8), Vector2(13, 0), Vector2(-13, 0)]:
		pts.append(c + v.rotated(rot))
	draw_colored_polygon(pts, [Color(1.0, 0.6, 0.2), Color(0.95, 0.35, 0.6), Color(0.3, 0.8, 0.9)][rng.randi() % 3])
	for x: float in [-6.0, 6.0]:
		draw_circle(c + Vector2(x, 4).rotated(rot), 2.5, Color(0.85, 0.85, 0.9), true, -1.0, true)


func _cube(c: Vector2) -> void:
	var col: Color = [PINK, CYAN, Color(2.2, 1.8, 0.4)][rng.randi() % 3]
	var pts := PackedVector2Array([c + Vector2(0, -12), c + Vector2(11, -6), c + Vector2(11, 7), c + Vector2(0, 13), c + Vector2(-11, 7), c + Vector2(-11, -6)])
	draw_colored_polygon(pts, Color(0.12, 0.05, 0.22))
	pts.append(pts[0])
	draw_polyline(pts, col, 1.5, true)
	draw_polyline(PackedVector2Array([c + Vector2(-11, -6), c, c + Vector2(11, -6)]), col, 1.2, true)
	draw_line(c, c + Vector2(0, 13), col, 1.2, true)


func _draw_anim() -> void:
	for s in stars:
		var a := 0.4 + 0.6 * absf(sin(t * s[1] + s[2]))
		anim.draw_circle(s[0], s[1], Color(1.8, 1.6, 2.2, a), true, -1.0, true)
	# die Bahn pulsiert: ein heller Lichtpunkt rast den Weg entlang
	var length := curve.get_baked_length()
	for k in 3:
		var d := fmod(t * 260.0 + k * length / 3.0, length)
		var p := curve.sample_baked(d)
		anim.draw_texture_rect(Fx.dot_texture(), Rect2(p - Vector2(40, 40), Vector2(80, 80)), false, Color(EDGE.r, EDGE.g, EDGE.b, 0.3))
	# trashige Fliegende Untertasse an sichtbaren Fäden
	var c := SAUCER + Vector2(sin(t * 0.7) * 60.0, sin(t * 2.3) * 6.0)
	var tilt := sin(t * 1.9) * 0.12
	for x: float in [-30.0, 30.0]:
		var hook := c + Vector2(x, -10).rotated(tilt)
		anim.draw_line(hook, Vector2(hook.x, -200), Color(0.8, 0.8, 0.9, 0.18), 1.0, true)
	anim.draw_colored_polygon(DrawUtil.ellipse(c + Vector2(0, -8).rotated(tilt), Vector2(18, 13), tilt), Color(0.5, 1.2, 1.6, 0.7))
	anim.draw_colored_polygon(DrawUtil.ellipse(c, Vector2(48, 11), tilt), Color(0.62, 0.64, 0.72))
	anim.draw_colored_polygon(DrawUtil.ellipse(c + Vector2(0, -3).rotated(tilt), Vector2(42, 6), tilt), Color(0.82, 0.84, 0.9))
	for k in 5:
		var on := int(t * 6.0 + k) % 2 == 0
		anim.draw_circle(c + Vector2(-32 + k * 16, 4).rotated(tilt), 2.6, Color(2.4, 2.0, 0.5) if on else Color(0.5, 0.4, 0.2), true, -1.0, true)
