extends MapBackground
## Gletscher in der Polarnacht: bläulicher Schnee, Gletscherspalten, Eisblöcke, ein Iglu, ein
## zugefrorener See mit Eisloch und ein festgetretener Schneeweg mit Fussspuren.
## Bewegt (jedes Bild neu gezeichnet): Polarlichter wabern über den Himmel, Sterne funkeln,
## das Eis glitzert.

const SNOW := Color(0.5, 0.6, 0.76)
const IGLOO := Vector2(1180, 140)
const LAKE := Vector2(1150, 615)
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
		if p.distance_to(s) < margin:
			return false
	return not blocked(p, margin, [Rect2(IGLOO - Vector2(80, 70), Vector2(160, 130)), Rect2(LAKE - Vector2(110, 70), Vector2(220, 140))])


func _draw() -> void:
	rng.seed = 1911
	draw_rect(Rect2(-700, -500, 2700, 1700), SNOW)
	# Schneeverwehungen: hellere und dunklere Flecken
	for i in 60:
		var p := Vector2(rng.randf_range(-300, 1600), rng.randf_range(-200, 900))
		ellipse(p, Vector2(rng.randf_range(60, 200), rng.randf_range(20, 60)),
			Color(0.72, 0.8, 0.92, 0.35).lerp(Color(0.36, 0.45, 0.62, 0.35), rng.randf()), rng.randf_range(-0.4, 0.4))
	# Gletscherspalten
	for i in 14:
		var p := Vector2(rng.randf_range(0, 1280), rng.randf_range(60, 720))
		if _free(p, 80.0):
			_crevasse(p, rng.randf_range(-0.5, 0.5), rng.randf_range(0.7, 1.2))
	_draw_track()
	# Eisblöcke
	var placed := 0
	for i in 80:
		if placed >= 9:
			break
		var p := Vector2(rng.randf_range(30, 1250), rng.randf_range(80, 720))
		if not _free(p, 70.0):
			continue
		_ice_block(p, rng.randf_range(0.7, 1.2))
		placed += 1
	# kleine Steine, die aus dem Schnee schauen
	for i in 30:
		var p := Vector2(rng.randf_range(0, 1280), rng.randf_range(60, 720))
		if _free(p, 40.0):
			ellipse(p, Vector2(rng.randf_range(4, 9), rng.randf_range(3, 6)), Color(0.3, 0.32, 0.38))
			ellipse(p + Vector2(-1, -2), Vector2(3, 2), Color(0.85, 0.9, 1.0, 0.8))
	_draw_lake()
	_draw_igloo()


## Festgetretener Schneeweg mit Fussspuren.
func _draw_track() -> void:
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.36, 0.45, 0.6), 68.0, true)
	draw_polyline(pts, Color(0.82, 0.88, 0.97), 56.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	var k := 0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var dir := (q - p).normalized()
		var side := dir.orthogonal() * (6.0 if k % 2 == 0 else -6.0)
		ellipse(p + side + dir.orthogonal() * rng.randf_range(-12, 12), Vector2(5, 3), Color(0.6, 0.68, 0.82), dir.angle())
		d += 18.0
		k += 1


func _crevasse(c: Vector2, rot: float, s: float) -> void:
	var top := PackedVector2Array()
	var bottom := PackedVector2Array()
	for i in 8:
		var x := (i - 3.5) * 14.0 * s
		var w := (1.0 - absf(i - 3.5) / 4.0) * 9.0 * s
		top.append(c + Vector2(x, -w * rng.randf_range(0.7, 1.3)).rotated(rot))
		bottom.append(c + Vector2(x, w * rng.randf_range(0.7, 1.3)).rotated(rot))
	bottom.reverse()
	draw_colored_polygon(top + bottom, Color(0.12, 0.2, 0.36))
	draw_polyline(top, Color(0.75, 0.88, 1.0), 1.5, true)


func _ice_block(c: Vector2, s: float) -> void:
	ellipse(c + Vector2(10, 8) * s, Vector2(34, 10) * s, Color(0, 0, 0, 0.18))
	var pts := PackedVector2Array([c + Vector2(-26, 6) * s, c + Vector2(-20, -30) * s, c + Vector2(4, -42) * s,
		c + Vector2(26, -22) * s, c + Vector2(24, 8) * s])
	draw_colored_polygon(pts, Color(0.55, 0.78, 0.95))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-20, -30) * s, c + Vector2(4, -42) * s, c + Vector2(26, -22) * s, c + Vector2(2, -18) * s]), Color(0.8, 0.93, 1.0))
	draw_line(c + Vector2(2, -18) * s, c + Vector2(0, 6) * s, Color(0.4, 0.62, 0.85), 1.5, true)


func _draw_lake() -> void:
	ellipse(LAKE, Vector2(100, 56), Color(0.62, 0.78, 0.92))
	ellipse(LAKE, Vector2(92, 50), Color(0.45, 0.66, 0.86))
	for i in 6:
		var a := LAKE + Vector2(rng.randf_range(-70, 70), rng.randf_range(-35, 35))
		var b := a + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(18, 34)
		draw_line(a, b, Color(0.85, 0.95, 1.0, 0.7), 1.2, true)
	# Eisloch mit Angel
	var hole := LAKE + Vector2(30, 6)
	ellipse(hole, Vector2(15, 9), Color(0.85, 0.95, 1.0))
	ellipse(hole, Vector2(12, 7), Color(0.08, 0.2, 0.35))
	draw_line(hole + Vector2(-34, -30), hole + Vector2(-4, -2), Color(0.45, 0.32, 0.2), 2.5, true)


func _draw_igloo() -> void:
	ellipse(IGLOO + Vector2(10, 40), Vector2(80, 18), Color(0, 0, 0, 0.18))
	draw_circle(IGLOO, 56.0, Color(0.85, 0.92, 1.0), true, -1.0, true)
	draw_rect(Rect2(IGLOO + Vector2(-60, 0), Vector2(120, 60)), SNOW)
	draw_colored_polygon(PackedVector2Array([IGLOO + Vector2(-56, 0), IGLOO + Vector2(56, 0), IGLOO + Vector2(56, 26), IGLOO + Vector2(-56, 26)]), Color(0.85, 0.92, 1.0))
	for k in 4:
		var y := -42.0 + k * 16.0
		var w := sqrt(maxf(0.0, 56.0 * 56.0 - y * y))
		draw_line(IGLOO + Vector2(-w, y), IGLOO + Vector2(w, y), Color(0.6, 0.72, 0.88), 1.5, true)
	draw_line(IGLOO + Vector2(-56, 26), IGLOO + Vector2(56, 26), Color(0.6, 0.72, 0.88), 1.5, true)
	ellipse(IGLOO + Vector2(22, 14), Vector2(18, 16), Color(0.85, 0.92, 1.0))
	ellipse(IGLOO + Vector2(24, 18), Vector2(11, 11), Color(0.1, 0.12, 0.22))
	glow(IGLOO + Vector2(24, 18), Vector2(50, 40), Color(1.8, 1.2, 0.5, 0.5))


## Ein Streifen Polarlicht an der Stelle x: [oberer Punkt, unterer Punkt, Farbe unten].
func _aurora(x: float, band: int, base_y: float, col: Color) -> Array:
	var wave := sin(x * 0.006 + t * 0.4 + band * 1.7) * 30.0 + sin(x * 0.017 - t * 0.7) * 10.0
	var h := 70.0 + sin(x * 0.011 + t * 0.9 + band) * 28.0
	var bright := 0.5 + 0.5 * sin(x * 0.02 + t * 1.3 + band * 2.0)
	var top := Vector2(x, base_y + wave)
	return [top, top + Vector2(0, h), Color(col.r, col.g, col.b, 0.05 + 0.1 * bright)]


func _draw_anim() -> void:
	# Polarlichter: Vorhänge aus grünem und violettem Licht, die langsam wabern
	for band in 3:
		var base_y := 20.0 + band * 40.0
		var col_a: Color = [Color(0.2, 2.2, 1.0), Color(0.5, 1.8, 1.6), Color(1.2, 0.5, 2.0)][band]
		var x := -40.0
		var w := 10.0
		while x < 1320.0:
			var c0 := _aurora(x, band, base_y, col_a)
			var c1 := _aurora(x + w, band, base_y, col_a)
			anim.draw_polygon(PackedVector2Array([c0[0], c1[0], c1[1], c0[1]]),
				PackedColorArray([Color(col_a.r, col_a.g, col_a.b, 0.0), Color(col_a.r, col_a.g, col_a.b, 0.0), c1[2], c0[2]]))
			x += w
	# Sterne funkeln, das Eis glitzert
	var r := RandomNumberGenerator.new()
	r.seed = 31
	for i in 40:
		var p := Vector2(r.randf_range(0, 1280), r.randf_range(0, 720))
		var k := maxf(0.0, sin(t * r.randf_range(1.0, 3.0) + i * 2.1))
		if _free(p, 30.0):
			DrawUtil.dot(anim, p, 0.8 + k * 1.8, Color(1.8, 2.0, 2.4, k * 0.8))
