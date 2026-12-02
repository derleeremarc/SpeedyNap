extends MapBackground
## Traumland: ein Wolkenweg über einer violetten, pastellfarbenen Traumwelt. Riesenpilze,
## Lutscherbäume, schachbrettartige Bodenflecken, eine Treppe, die ins Nichts führt, eine
## schwebende Insel mit verkehrt herum wachsendem Baum und ein Mond mit Schlafmütze.
## Bewegt (jedes Bild neu gezeichnet): Schafe springen über einen Zaun, die Inseln schweben,
## eine Uhr dreht viel zu schnell, Sterne funkeln.

const GROUND := Color(0.42, 0.36, 0.6)
const STAIRS := Rect2(440, 20, 170, 170)
const MOON := Vector2(1215, 205)
const FENCE := Vector2(120, 655)
const ISLAND := Vector2(1010, 140)
const ISLAND_2 := Vector2(1090, 665)
const CLOCK := Vector2(690, 150)
const PASTELS := [Color(1.0, 0.62, 0.8), Color(0.62, 0.85, 1.0), Color(0.75, 1.0, 0.72), Color(1.0, 0.92, 0.55), Color(0.85, 0.7, 1.0)]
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
	return not blocked(p, margin, [STAIRS.grow(25), Rect2(MOON - Vector2(90, 80), Vector2(180, 170)),
		Rect2(FENCE - Vector2(110, 80), Vector2(220, 120)), Rect2(ISLAND - Vector2(90, 60), Vector2(180, 150)),
		Rect2(ISLAND_2 - Vector2(90, 50), Vector2(180, 110)), Rect2(CLOCK - Vector2(50, 50), Vector2(100, 100))])


func _draw() -> void:
	rng.seed = 2412
	draw_rect(Rect2(-700, -500, 2700, 1700), GROUND)
	# weiche Farbschleier
	for i in 40:
		var p := Vector2(rng.randf_range(-300, 1600), rng.randf_range(-200, 900))
		var c: Color = PASTELS[i % PASTELS.size()]
		ellipse(p, Vector2(rng.randf_range(120, 280), rng.randf_range(60, 140)), Color(c.r, c.g, c.b, 0.12), rng.randf_range(-0.6, 0.6))
	# schief liegende Schachbrett-Flecken
	for i in 5:
		var p := Vector2(rng.randf_range(80, 1200), rng.randf_range(80, 700))
		if _free(p, 110.0):
			_checker(p, rng.randf_range(-0.6, 0.6), rng.randf_range(0.7, 1.1))
	# kleine Sterne im Boden
	for i in 160:
		var p := Vector2(rng.randf_range(-60, 1340), rng.randf_range(0, 760))
		if _free(p, 34.0):
			DrawUtil.dot(self, p, rng.randf_range(0.8, 1.8), Color(1.0, 0.95, 1.0, rng.randf_range(0.3, 0.7)))
	_draw_cloud_path()
	# Riesenpilze und Lutscherbäume
	var placed := 0
	for i in 80:
		if placed >= 9:
			break
		var p := Vector2(rng.randf_range(30, 1250), rng.randf_range(70, 720))
		if not _free(p, 70.0):
			continue
		if placed % 2 == 0:
			_mushroom(p, rng.randf_range(0.8, 1.2), PASTELS[placed % PASTELS.size()])
		else:
			_lollipop(p, rng.randf_range(0.8, 1.1), PASTELS[(placed + 2) % PASTELS.size()])
		placed += 1
	_draw_stairs()
	_draw_moon()
	_draw_fence()


## Weg aus aneinandergereihten Wölkchen, unten lila Schatten.
func _draw_cloud_path() -> void:
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.55, 0.45, 0.75), 70.0, true)
	draw_polyline(pts, Color(0.92, 0.9, 1.0), 58.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		for side: float in [-1.0, 1.0]:
			var c := p + n * side * rng.randf_range(24.0, 30.0)
			draw_circle(c + Vector2(0, 4), rng.randf_range(11.0, 15.0), Color(0.68, 0.6, 0.88), true, -1.0, true)
			draw_circle(c, rng.randf_range(10.0, 14.0), Color(0.98, 0.97, 1.0), true, -1.0, true)
		d += rng.randf_range(16.0, 22.0)
	for i in 120:
		var p := curve.sample_baked(rng.randf() * length) + Vector2(rng.randf_range(-16, 16), rng.randf_range(-16, 16))
		DrawUtil.disc(self, p, Vector2(rng.randf_range(8, 16), rng.randf_range(4, 7)), Color(1.0, 1.0, 1.0, 0.35))


func _checker(c: Vector2, rot: float, s: float) -> void:
	var size := 24.0 * s
	for gx in 5:
		for gy in 4:
			var o := Vector2((gx - 2.5) * size, (gy - 2.0) * size)
			var col := Color(0.95, 0.92, 1.0, 0.22) if (gx + gy) % 2 == 0 else Color(0.12, 0.08, 0.22, 0.22)
			var pts := PackedVector2Array()
			for k: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				# leicht gewellte Kanten: das Muster wirkt verbogen
				var q := o + k * size
				q.y += sin(q.x * 0.04) * 6.0 * s
				pts.append(c + q.rotated(rot))
			draw_colored_polygon(pts, col)


func _mushroom(c: Vector2, s: float, cap: Color) -> void:
	ellipse(c + Vector2(4, 4) * s, Vector2(30, 8) * s, Color(0, 0, 0, 0.22))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-8, 0) * s, c + Vector2(8, 0) * s, c + Vector2(6, -34) * s, c + Vector2(-6, -34) * s]), Color(0.98, 0.95, 0.88))
	ellipse(c + Vector2(0, -38) * s, Vector2(34, 20) * s, cap.darkened(0.25))
	ellipse(c + Vector2(0, -42) * s, Vector2(32, 18) * s, cap)
	for k in 4:
		DrawUtil.dot(self, c + Vector2(-18 + k * 12, -46 + (k % 2) * 7) * s, 4.0 * s, Color(1.0, 1.0, 1.0, 0.85))


func _lollipop(c: Vector2, s: float, col: Color) -> void:
	ellipse(c + Vector2(4, 3) * s, Vector2(20, 6) * s, Color(0, 0, 0, 0.22))
	draw_line(c, c + Vector2(0, -50) * s, Color(0.95, 0.95, 0.98), 4.0 * s, true)
	var m := c + Vector2(0, -66) * s
	draw_circle(m, 20.0 * s, col.darkened(0.15), true, -1.0, true)
	draw_circle(m, 18.0 * s, col, true, -1.0, true)
	var spiral := PackedVector2Array()
	for i in 30:
		var a := i * 0.55
		spiral.append(m + Vector2.from_angle(a) * (i / 30.0) * 16.0 * s)
	draw_polyline(spiral, Color(1.0, 1.0, 1.0, 0.8), 2.5 * s, true)


## Treppe, die schräg nach oben ins Nichts führt.
func _draw_stairs() -> void:
	var base := Vector2(STAIRS.position.x + 10, STAIRS.end.y - 10)
	for k in 7:
		var p := base + Vector2(k * 22.0, -k * 21.0)
		var col := Color(0.95, 0.88, 0.98).darkened(0.04 * k)
		draw_rect(Rect2(p + Vector2(0, -8), Vector2(40, 8)), col)
		draw_rect(Rect2(p, Vector2(40, 10)), col.darkened(0.25))
	ellipse(base + Vector2(30, 12), Vector2(46, 9), Color(0, 0, 0, 0.2))


## Grosse Mondsichel mit Schlafmütze.
func _draw_moon() -> void:
	glow(MOON, Vector2(260, 260), Color(1.4, 1.3, 0.8, 0.35))
	draw_circle(MOON, 58.0, Color(1.25, 1.15, 0.7), true, -1.0, true)
	draw_circle(MOON + Vector2(26, -14), 52.0, GROUND.lightened(0.05), true, -1.0, true)
	DrawUtil.arc(self, MOON + Vector2(-26, 8), 10.0, 0.3, 2.8, 8, Color(0.45, 0.35, 0.2), 2.0)   # geschlossenes Auge
	DrawUtil.dot(self, MOON + Vector2(-34, 26), 6.0, Color(1.4, 0.8, 0.8, 0.5))
	DrawUtil.nightcap(self, MOON + Vector2(-22, -18), Vector2(40, 34), 0.2, Color(0.4, 0.55, 1.0))


## Zaun, über den die Schafe springen (die Schafe selbst sind bewegt).
func _draw_fence() -> void:
	ellipse(FENCE + Vector2(0, 22), Vector2(70, 10), Color(0, 0, 0, 0.2))
	var wood := Color(0.95, 0.85, 0.7)
	for x: float in [-42.0, 0.0, 42.0]:
		draw_rect(Rect2(FENCE + Vector2(x - 4, -30), Vector2(8, 50)), wood.darkened(0.15))
	draw_rect(Rect2(FENCE + Vector2(-50, -20), Vector2(100, 7)), wood)
	draw_rect(Rect2(FENCE + Vector2(-50, -2), Vector2(100, 7)), wood)


func _draw_anim() -> void:
	# Sterne funkeln
	var r := RandomNumberGenerator.new()
	r.seed = 77
	for i in 24:
		var p := Vector2(r.randf_range(0, 1280), r.randf_range(0, 720))
		if not _free(p, 50.0):
			continue
		var k := 0.5 + 0.5 * sin(t * r.randf_range(1.5, 3.5) + i)
		_star(anim, p, 3.0 + k * 3.5, Color(2.0, 1.9, 1.2, 0.3 + 0.6 * k))
	# Schafe zählen: eins nach dem anderen springt über den Zaun
	for k in 3:
		var u := fmod(t * 0.3 + k / 3.0, 1.0)
		var x := lerpf(-110.0, 110.0, u)
		var y := -sin(clampf((u - 0.3) / 0.4, 0.0, 1.0) * PI) * 46.0
		var a := clampf(minf(u, 1.0 - u) * 8.0, 0.0, 1.0)
		_sheep(FENCE + Vector2(x, y - 4), a, u)
	# schwebende Inseln
	_island(ISLAND + Vector2(0, sin(t * 0.8) * 5.0), 0.8)
	_island(ISLAND_2 + Vector2(0, sin(t * 0.7 + 2.0) * 5.0), 0.75)
	# Uhr dreht viel zu schnell und schwankt
	var c := CLOCK + Vector2(0, sin(t * 1.1) * 4.0)
	DrawUtil.disc(anim, CLOCK + Vector2(4, 40), Vector2(26, 6), Color(0, 0, 0, 0.18))
	DrawUtil.dot(anim, c, 30.0, Color(0.95, 0.75, 0.35))
	DrawUtil.dot(anim, c, 25.0, Color(1.0, 0.98, 0.92))
	for i in 12:
		var d := Vector2.from_angle(i * TAU / 12.0)
		DrawUtil.line(anim, c + d * 20.0, c + d * 23.0, Color(0.3, 0.25, 0.35), 1.5)
	DrawUtil.line(anim, c, c + Vector2.from_angle(t * 2.0) * 13.0, Color(0.25, 0.2, 0.3), 3.0)
	DrawUtil.line(anim, c, c + Vector2.from_angle(-t * 7.0) * 19.0, Color(0.25, 0.2, 0.3), 2.0)
	DrawUtil.dot(anim, c, 2.5, Color(0.8, 0.3, 0.4))


func _star(ci: CanvasItem, c: Vector2, s: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		pts.append(c + Vector2.from_angle(i * TAU / 8.0 - PI / 2.0) * (s if i % 2 == 0 else s * 0.35))
	DrawUtil.fill(ci, pts, col)


func _sheep(p: Vector2, alpha: float, u: float) -> void:
	if alpha <= 0.0:
		return
	var white := Color(1.0, 1.0, 1.0, alpha)
	var dark := Color(0.2, 0.18, 0.25, alpha)
	var legs := 0.0 if u > 0.3 and u < 0.7 else sin(t * 14.0) * 3.0
	for x: float in [-9.0, -3.0, 5.0, 11.0]:
		DrawUtil.line(anim, p + Vector2(x, 6), p + Vector2(x + legs * signf(x), 16), dark, 2.5)
	for k in 6:
		DrawUtil.dot(anim, p + Vector2(-12 + k * 5.0, -2 + (k % 2) * 5.0), 8.0, white)
	DrawUtil.disc(anim, p + Vector2(17, -4), Vector2(6, 5), dark)
	DrawUtil.dot(anim, p + Vector2(19, -5), 1.2, white)


## Schwebende Insel mit Gras oben und einem verkehrt herum hängenden Baum darunter.
func _island(c: Vector2, s: float) -> void:
	DrawUtil.disc(anim, c + Vector2(0, 70) * s, Vector2(50, 10) * s, Color(0, 0, 0, 0.15))
	DrawUtil.fill(anim, PackedVector2Array([c + Vector2(-60, 0) * s, c + Vector2(60, 0) * s, c + Vector2(20, 34) * s,
		c + Vector2(0, 46) * s, c + Vector2(-24, 30) * s]), Color(0.62, 0.45, 0.55))
	DrawUtil.disc(anim, c, Vector2(62, 13) * s, Color(0.55, 0.9, 0.65))
	# Baum steht oben ...
	DrawUtil.line(anim, c + Vector2(-20, -2) * s, c + Vector2(-20, -30) * s, Color(0.55, 0.35, 0.3), 4.0 * s)
	DrawUtil.dot(anim, c + Vector2(-20, -40) * s, 16.0 * s, Color(1.0, 0.65, 0.85))
	# ... und einer hängt kopfüber darunter
	DrawUtil.line(anim, c + Vector2(6, 40) * s, c + Vector2(6, 62) * s, Color(0.55, 0.35, 0.3), 3.0 * s)
	DrawUtil.dot(anim, c + Vector2(6, 72) * s, 12.0 * s, Color(0.6, 0.85, 1.0))
	DrawUtil.dot(anim, c + Vector2(32, -6) * s, 5.0 * s, Color(1.6, 1.4, 0.6))
