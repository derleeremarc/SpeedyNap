extends MapBackground
## Chinesischer Hof beim Frühlingsfest: Steinplatten, roter Festteppich als Weg,
## Kirschbäume, Bambus, ein Teich mit Lotus und Koi, Steinlaternen und ein Tempeldach.
## Rote Papierlaternen schaukeln an Schnüren (nur sie werden jedes Bild neu gezeichnet).

const GROUND := Color(0.36, 0.2, 0.16)
const POND := Rect2(890, 450, 190, 110)
const LANTERN_ROWS := [[Vector2(-20, 100), Vector2(250, 70)], [Vector2(610, 90), Vector2(840, 60)], [Vector2(150, 700), Vector2(470, 700)]]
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
	return not blocked(p, margin, [POND.grow(26)])


func _draw() -> void:
	rng.seed = 88
	draw_rect(Rect2(-700, -500, 2700, 1700), GROUND)
	# Steinplatten im Hof
	for y in range(-40, 800, 46):
		var shift := 0 if int(y / 46.0) % 2 == 0 else 32
		for x in range(-100 + shift, 1400, 64):
			var shade := rng.randf_range(-0.03, 0.03)
			draw_rect(Rect2(x + 2, y + 2, 60, 42), Color(0.46 + shade, 0.42 + shade, 0.4 + shade))
	_draw_temple()

	# Roter Festteppich mit goldenem Rand
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.95, 0.7, 0.2), 66.0, true)
	draw_polyline(pts, Color(0.62, 0.06, 0.08), 56.0, true)
	draw_polyline(pts, Color(0.75, 0.1, 0.1), 40.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		# goldene Rauten-Ornamente in der Mitte
		var dir := (q - p).normalized()
		draw_colored_polygon(PackedVector2Array([p - dir * 7, p + n * 5, p + dir * 7, p - n * 5]), Color(1.1, 0.8, 0.25))
		draw_circle(p + n * 22.0, 1.8, Color(1.1, 0.8, 0.25), true, -1.0, true)
		draw_circle(p - n * 22.0, 1.8, Color(1.1, 0.8, 0.25), true, -1.0, true)
		d += 34.0

	_draw_pond()
	# Steinlaternen
	for i in 8:
		var p := Vector2(rng.randf_range(-20, 1300), rng.randf_range(90, 730))
		if not _free(p, 64.0) or _near_spot(p, 56.0):
			continue
		_stone_lantern(p)
	# Bambus-Gruppen
	for i in 12:
		var p := Vector2(rng.randf_range(-40, 1320), rng.randf_range(80, 760))
		if not _free(p, 60.0) or _near_spot(p, 56.0):
			continue
		_bamboo(p)
	# Kirschbäume
	var trees: Array = []
	for i in 24:
		var p := Vector2(rng.randf_range(-60, 1340), rng.randf_range(90, 760))
		if not _free(p, 80.0) or _near_spot(p, 70.0):
			continue
		trees.append([p, rng.randf_range(0.8, 1.2)])
	trees.sort_custom(func(a, b): return a[0].y < b[0].y)
	for tr in trees:
		_cherry(tr[0], tr[1])


func _near_spot(p: Vector2, dist: float) -> bool:
	for s in spot_positions:
		if p.distance_to(s) < dist:
			return true
	return p.distance_to(speedy_pos) < 110.0


## Tempeldach oben (unter der Anzeige): rote Säulen, geschwungenes dunkles Dach, goldene Spitzen.
func _draw_temple() -> void:
	draw_rect(Rect2(-700, -500, 2700, 548), Color(0.5, 0.08, 0.08))
	for x in range(-40, 1400, 120):
		draw_rect(Rect2(x, -20, 16, 66), Color(0.75, 0.12, 0.1))
		draw_rect(Rect2(x - 4, 40, 24, 8), Color(0.25, 0.2, 0.2))
	var roof := PackedVector2Array([Vector2(-700, 14)])
	for x in range(-700, 2101, 100):
		roof.append(Vector2(x + 50, 6))
		roof.append(Vector2(x + 100, 14))
	roof.append(Vector2(2100, -500))
	roof.append(Vector2(-700, -500))
	draw_colored_polygon(roof, Color(0.16, 0.16, 0.2))
	for x in range(-700, 2101, 100):
		draw_line(Vector2(x + 100, 14), Vector2(x + 108, 2), Color(1.2, 0.85, 0.25), 3.0, true)
	draw_line(Vector2(-700, 15), Vector2(2100, 15), Color(1.1, 0.75, 0.2), 2.5)


## Teich mit Lotusblättern und Koi.
func _draw_pond() -> void:
	var c := POND.get_center()
	ellipse(c, POND.size / 2.0 + Vector2(10, 8), Color(0.5, 0.48, 0.46))
	ellipse(c, POND.size / 2.0, Color(0.14, 0.32, 0.38))
	ellipse(c + Vector2(-20, -14), POND.size / 2.0 * 0.6, Color(0.18, 0.4, 0.46, 0.6))
	for i in 5:
		var p := c + Vector2(rng.randf_range(-70, 70), rng.randf_range(-36, 36))
		ellipse(p, Vector2(14, 10), Color(0.22, 0.5, 0.26))
		draw_line(p, p + Vector2(12, -2), Color(0.14, 0.32, 0.38), 2.0)
		if i % 2 == 0:
			for k in 5:
				ellipse(p + Vector2(0, -4) + Vector2.from_angle(-PI / 2.0 + (k - 2) * 0.5) * 5.0, Vector2(4, 2), Color(1.4, 0.8, 1.0),
					-PI / 2.0 + (k - 2) * 0.5)


func _stone_lantern(p: Vector2) -> void:
	ellipse(p + Vector2(0, 14), Vector2(22, 7), Color(0, 0, 0, 0.25))
	var stone := Color(0.58, 0.56, 0.55)
	draw_rect(Rect2(p + Vector2(-12, 4), Vector2(24, 8)), stone.darkened(0.2))
	draw_rect(Rect2(p + Vector2(-4, -18), Vector2(8, 22)), stone)
	draw_rect(Rect2(p + Vector2(-11, -32), Vector2(22, 15)), stone)
	draw_rect(Rect2(p + Vector2(-6, -29), Vector2(12, 9)), Color(1.8, 1.2, 0.5))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-18, -32), p + Vector2(0, -44), p + Vector2(18, -32)]), stone.darkened(0.15))


func _bamboo(p: Vector2) -> void:
	for k in 5:
		var x := p.x + (k - 2) * 7.0 + rng.randf_range(-2, 2)
		var h := rng.randf_range(40, 70)
		var col := Color(0.35, 0.6, 0.25).lerp(Color(0.5, 0.72, 0.3), rng.randf())
		draw_line(Vector2(x, p.y), Vector2(x, p.y - h), col, 4.0, true)
		for j in int(h / 14.0):
			draw_line(Vector2(x - 2.5, p.y - j * 14.0), Vector2(x + 2.5, p.y - j * 14.0), col.darkened(0.3), 1.5)
		ellipse(Vector2(x + 7, p.y - h + 4), Vector2(9, 2.5), Color(0.3, 0.58, 0.25), -0.4)
		ellipse(Vector2(x - 6, p.y - h + 12), Vector2(8, 2.2), Color(0.3, 0.58, 0.25), 0.5)


func _cherry(p: Vector2, s: float) -> void:
	ellipse(p + Vector2(8, 10) * s, Vector2(40, 12) * s, Color(0, 0, 0, 0.25))
	draw_line(p, p + Vector2(-4, -30) * s, Color(0.3, 0.18, 0.14), 7.0 * s, true)
	draw_line(p + Vector2(-3, -22) * s, p + Vector2(-20, -40) * s, Color(0.3, 0.18, 0.14), 4.0 * s, true)
	draw_line(p + Vector2(-3, -26) * s, p + Vector2(16, -44) * s, Color(0.3, 0.18, 0.14), 4.0 * s, true)
	for k in 9:
		var o := Vector2(rng.randf_range(-30, 30), rng.randf_range(-62, -34)) * s
		draw_circle(p + o, rng.randf_range(12, 18) * s, Color(0.95, 0.55, 0.7).lerp(Color(1.1, 0.8, 0.9), rng.randf()), true, -1.0, true)
	for k in 10:
		var o := Vector2(rng.randf_range(-34, 34), rng.randf_range(-66, -28)) * s
		draw_circle(p + o, 2.0 * s, Color(1.3, 1.0, 1.1), true, -1.0, true)


func _draw_anim() -> void:
	# Schnüre mit schaukelnden roten Laternen
	for row in LANTERN_ROWS:
		var a: Vector2 = row[0]
		var b: Vector2 = row[1]
		var sag := Vector2(0, 26)
		var last := a
		for i in 9:
			var u := (i + 1) / 9.0
			var p := a.lerp(b, u) + sag * sin(u * PI)
			anim.draw_line(last, p, Color(0.2, 0.15, 0.12), 1.5, true)
			last = p
		for i in 4:
			var u := (i + 0.5) / 4.0
			var top := a.lerp(b, u) + sag * sin(u * PI)
			var swing := sin(t * 1.6 + i * 1.3 + a.x * 0.01) * 0.18
			DrawUtil.paper_lantern(anim, top, 1.0, swing)
