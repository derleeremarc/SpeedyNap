extends MapBackground
## Strand: heller Sand, oben das Meer mit Schaumkronen, ein Holzsteg als Weg, Sonnenschirme,
## Badetücher, eine Sandburg, eine Palme, Muscheln und Seesterne.
## Bewegt (jedes Bild neu gezeichnet): Wellen laufen an den Strand, das Meer glitzert,
## ein Rettungsring schaukelt.

const SAND := Color(0.93, 0.83, 0.6)
const SHORE := 150.0
const CASTLE := Vector2(330, 560)
const PALM := Vector2(1225, 690)
const BUOY := Vector2(700, 95)
const UMBRELLA_COLS := [Color(1.0, 0.35, 0.35), Color(0.25, 0.6, 1.0), Color(1.0, 0.8, 0.2), Color(0.35, 0.8, 0.5), Color(0.95, 0.5, 0.85)]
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
	return p.y > SHORE + 40.0 and not blocked(p, margin, [Rect2(CASTLE - Vector2(60, 60), Vector2(120, 110)),
		Rect2(PALM - Vector2(90, 110), Vector2(180, 200))])


func _shore_y(x: float) -> float:
	return SHORE + sin(x * 0.012) * 12.0 + sin(x * 0.031) * 5.0


func _draw() -> void:
	rng.seed = 707
	draw_rect(Rect2(-700, -500, 2700, 1700), SAND)
	for i in 50:
		var p := Vector2(rng.randf_range(-300, 1600), rng.randf_range(100, 900))
		ellipse(p, Vector2(rng.randf_range(60, 180), rng.randf_range(20, 60)),
			Color(0.98, 0.9, 0.7, 0.4).lerp(Color(0.85, 0.74, 0.52, 0.4), rng.randf()), rng.randf_range(-0.3, 0.3))
	# feuchter Sand am Wasser, dann das Meer
	var wet := PackedVector2Array([Vector2(-700, -500)])
	var sea := PackedVector2Array([Vector2(-700, -500)])
	var x := -700.0
	while x <= 2000.0:
		wet.append(Vector2(x, _shore_y(x) + 34.0))
		sea.append(Vector2(x, _shore_y(x)))
		x += 20.0
	wet.append(Vector2(2000, -500))
	sea.append(Vector2(2000, -500))
	draw_colored_polygon(wet, Color(0.78, 0.68, 0.48))
	draw_colored_polygon(sea, Color(0.15, 0.6, 0.75))
	for i in 30:
		var p := Vector2(rng.randf_range(-300, 1600), rng.randf_range(-200, SHORE - 30.0))
		ellipse(p, Vector2(rng.randf_range(60, 160), rng.randf_range(8, 20)), Color(0.3, 0.75, 0.85, 0.35))
	# Fussspuren im Sand
	for i in 12:
		var a := Vector2(rng.randf_range(0, 1280), rng.randf_range(200, 720))
		var dir := Vector2.from_angle(rng.randf_range(0, TAU))
		for k in 8:
			var p := a + dir * k * 16.0 + dir.orthogonal() * (5.0 if k % 2 == 0 else -5.0)
			if _free(p, 34.0):
				ellipse(p, Vector2(4, 2.5), Color(0.8, 0.7, 0.5, 0.6), dir.angle())
	_draw_boardwalk()
	# Muscheln und Seesterne
	for i in 40:
		var p := Vector2(rng.randf_range(0, 1280), rng.randf_range(SHORE + 30.0, 720))
		if not _free(p, 40.0):
			continue
		if i % 3 == 0:
			_starfish(p, rng.randf_range(0.7, 1.1), rng.randf() * TAU)
		else:
			_shell(p, rng.randf_range(0.7, 1.1), rng.randf() * TAU)
	# Badetücher und Sonnenschirme
	var placed := 0
	for i in 70:
		if placed >= 7:
			break
		var p := Vector2(rng.randf_range(40, 1240), rng.randf_range(SHORE + 60.0, 720))
		if not _free(p, 80.0):
			continue
		if placed % 2 == 0:
			_towel(p, rng.randf_range(-0.6, 0.6), UMBRELLA_COLS[placed % UMBRELLA_COLS.size()])
		else:
			_umbrella(p, UMBRELLA_COLS[(placed + 1) % UMBRELLA_COLS.size()])
		placed += 1
	_ball(Vector2(170, 760 - 90), 1.0)
	_sandcastle(CASTLE)
	_palm(PALM)


## Holzsteg: Bretter quer zum Weg.
func _draw_boardwalk() -> void:
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0, 0, 0, 0.15), 70.0, true)
	draw_polyline(pts, Color(0.55, 0.38, 0.22), 60.0, true)
	draw_polyline(pts, Color(0.72, 0.52, 0.32), 54.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		draw_line(p - n * 27.0, p + n * 27.0, Color(0.48, 0.32, 0.18), 2.0, true)
		if int(d / 14.0) % 3 == 0:
			draw_circle(p + n * 20.0, 1.3, Color(0.35, 0.3, 0.28), true, -1.0, true)
			draw_circle(p - n * 20.0, 1.3, Color(0.35, 0.3, 0.28), true, -1.0, true)
		d += 14.0


func _shell(c: Vector2, s: float, rot: float) -> void:
	var col := Color(1.0, 0.88, 0.82).lerp(Color(0.95, 0.7, 0.6), rng.randf())
	var pts := PackedVector2Array()
	for i in 9:
		var a := PI + i * PI / 8.0
		pts.append(c + Vector2(cos(a) * 8.0, sin(a) * 7.0 + 3.0).rotated(rot) * s)
	pts.append(c + Vector2(0, 5).rotated(rot) * s)
	draw_colored_polygon(pts, col)
	for k in 4:
		var a := PI + (k + 1) * PI / 5.0
		draw_line(c + Vector2(0, 4).rotated(rot) * s, c + Vector2(cos(a) * 7.0, sin(a) * 6.0 + 3.0).rotated(rot) * s, col.darkened(0.2), 1.0, true)


func _starfish(c: Vector2, s: float, rot: float) -> void:
	var col := Color(1.0, 0.5, 0.3).lerp(Color(0.95, 0.35, 0.45), rng.randf())
	var pts := PackedVector2Array()
	for i in 10:
		var a := rot + i * TAU / 10.0
		pts.append(c + Vector2.from_angle(a) * (11.0 if i % 2 == 0 else 4.5) * s)
	draw_colored_polygon(pts, col)
	draw_circle(c, 2.0 * s, col.lightened(0.3), true, -1.0, true)


func _towel(c: Vector2, rot: float, col: Color) -> void:
	for k in 5:
		var o := Vector2(-40 + k * 16, -22)
		var pts := PackedVector2Array()
		for v: Vector2 in [o, o + Vector2(16, 0), o + Vector2(16, 44), o + Vector2(0, 44)]:
			pts.append(c + v.rotated(rot))
		draw_colored_polygon(pts, col if k % 2 == 0 else Color(0.98, 0.97, 0.94))


func _umbrella(c: Vector2, col: Color) -> void:
	ellipse(c + Vector2(18, 16), Vector2(52, 30), Color(0, 0, 0, 0.18))
	for k in 8:
		var a0 := k * TAU / 8.0
		var a1 := (k + 1) * TAU / 8.0
		draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a0) * 46.0, c + Vector2.from_angle(a1) * 46.0]),
			col if k % 2 == 0 else Color(0.98, 0.97, 0.94))
	draw_circle(c, 4.0, col.darkened(0.3), true, -1.0, true)


func _ball(c: Vector2, s: float) -> void:
	if not _free(c, 30.0):
		return
	ellipse(c + Vector2(4, 12), Vector2(16, 5), Color(0, 0, 0, 0.2))
	var cols := [Color(1.0, 0.3, 0.3), Color(0.98, 0.97, 0.94), Color(0.25, 0.55, 1.0), Color(0.98, 0.97, 0.94), Color(1.0, 0.85, 0.2), Color(0.98, 0.97, 0.94)]
	for k in 6:
		var pts := PackedVector2Array([c])
		for j in 5:
			pts.append(c + Vector2.from_angle((k + j / 4.0) * TAU / 6.0) * 15.0 * s)
		draw_colored_polygon(pts, cols[k])


func _sandcastle(c: Vector2) -> void:
	ellipse(c + Vector2(6, 26), Vector2(62, 16), Color(0, 0, 0, 0.18))
	var sand := Color(0.88, 0.75, 0.5)
	draw_rect(Rect2(c + Vector2(-44, -18), Vector2(88, 40)), sand)
	draw_rect(Rect2(c + Vector2(-44, -18), Vector2(88, 6)), sand.lightened(0.15))
	for x: float in [-44.0, 22.0]:
		draw_rect(Rect2(c + Vector2(x, -44), Vector2(22, 66)), sand.darkened(0.06))
		for k in 3:
			draw_rect(Rect2(c + Vector2(x + k * 8, -50), Vector2(5, 7)), sand.darkened(0.06))
	draw_rect(Rect2(c + Vector2(-8, 2), Vector2(16, 20)), sand.darkened(0.3))
	draw_line(c + Vector2(33, -50), c + Vector2(33, -72), Color(0.4, 0.3, 0.2), 1.5, true)
	draw_colored_polygon(PackedVector2Array([c + Vector2(33, -72), c + Vector2(48, -67), c + Vector2(33, -62)]), Color(1.0, 0.35, 0.3))


func _palm(c: Vector2) -> void:
	ellipse(c + Vector2(30, 40), Vector2(90, 30), Color(0, 0, 0, 0.18))
	var top := c + Vector2(-20, -70)
	var trunk := PackedVector2Array()
	for i in 8:
		var u := i / 7.0
		trunk.append(c.lerp(top, u) + Vector2(sin(u * PI) * 14.0, 0))
	draw_polyline(trunk, Color(0.55, 0.4, 0.25), 14.0, true)
	for i in 7:
		draw_line(trunk[i] + Vector2(-7, 0), trunk[i] + Vector2(7, -3), Color(0.45, 0.32, 0.2), 2.0, true)
	for k in 7:
		var a := k * TAU / 7.0 + 0.3
		var tip := top + Vector2.from_angle(a) * 70.0 + Vector2(0, 10)
		var mid := top.lerp(tip, 0.5) + Vector2.from_angle(a).orthogonal() * 8.0
		draw_polyline(PackedVector2Array([top, mid, tip]), Color(0.2, 0.55, 0.25), 9.0, true)
		draw_polyline(PackedVector2Array([top, mid, tip]), Color(0.3, 0.68, 0.32), 4.0, true)
	for k in 3:
		draw_circle(top + Vector2(-6 + k * 7, 6), 5.0, Color(0.45, 0.3, 0.15), true, -1.0, true)


func _draw_anim() -> void:
	# Wellen laufen an den Strand und ziehen sich wieder zurück
	for k in 2:
		var phase := fmod(t * 0.25 + k * 0.5, 1.0)
		var reach := sin(phase * PI) * 26.0
		var alpha := sin(phase * PI) * 0.8
		var foam := PackedVector2Array()
		var x := -60.0
		while x <= 1340.0:
			foam.append(Vector2(x, _shore_y(x) + reach + sin(x * 0.05 + t * 2.0) * 3.0))
			x += 16.0
		anim.draw_polyline(foam, Color(1.0, 1.0, 1.0, alpha), 4.0, true)
	# Glitzern auf dem Wasser
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 26:
		var p := Vector2(r.randf_range(0, 1280), r.randf_range(80, SHORE - 15.0))
		var k := maxf(0.0, sin(t * r.randf_range(1.5, 3.0) + i * 1.7))
		DrawUtil.dot(anim, p, 1.0 + k * 2.2, Color(2.2, 2.2, 1.9, k * 0.8))
	# Rettungsring schaukelt
	var b := BUOY + Vector2(sin(t * 1.3) * 4.0, sin(t * 1.9) * 3.0)
	DrawUtil.disc(anim, b, Vector2(19, 13), Color(1.0, 0.3, 0.25))
	for k in 4:
		var a := k * PI / 2.0 + 0.4
		DrawUtil.line(anim, b + Vector2(cos(a) * 11.0, sin(a) * 7.5), b + Vector2(cos(a) * 19.0, sin(a) * 13.0), Color(0.98, 0.97, 0.94), 5.0)
	DrawUtil.disc(anim, b, Vector2(9, 6), Color(0.2, 0.6, 0.75))
