extends MapBackground
## Rockkonzert: dunkle Halle, Laufsteg mit Warnstreifen, Bühne mit Schlagzeug-Podest,
## Verstärkertürmen und Mikrofonständern, Absperrgitter, Kabel und Konfetti am Boden.
## Nur die Scheinwerferkegel und Lämpchen werden jedes Bild neu gezeichnet.

const FLOOR := Color(0.36, 0.32, 0.46)
const STAGE := Rect2(960, 20, 380, 230)
const LIGHTS := [Vector2(1000, 28), Vector2(1120, 28), Vector2(1240, 28), Vector2(60, 40), Vector2(640, 40)]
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
	return not blocked(p, margin, [STAGE.grow(20)])


func _draw() -> void:
	rng.seed = 66
	draw_rect(Rect2(-700, -500, 2700, 1700), FLOOR)
	# Hallenboden: grosse Platten mit Fugen
	for x in range(-100, 1400, 90):
		draw_line(Vector2(x, -100), Vector2(x, 900), Color(0.28, 0.25, 0.37), 2.0)
	for y in range(-100, 900, 90):
		draw_line(Vector2(-100, y), Vector2(1400, y), Color(0.28, 0.25, 0.37), 2.0)
	# Laufsteg: schwarze Gummimatte mit gelb-schwarzem Rand
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.95, 0.78, 0.1), 66.0, true)
	draw_polyline(pts, Color(0.16, 0.16, 0.19), 56.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	var k := 0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		if k % 2 == 0:
			for side: float in [-1.0, 1.0]:
				draw_line(p + n * side * 29.0, p + n * side * 33.0 + (q - p).normalized() * 6.0, Color(0.1, 0.1, 0.12), 4.0, true)
		draw_line(p - n * 8.0, p + n * 8.0, Color(0.16, 0.16, 0.19), 2.0)
		d += 12.0
		k += 1
	# Kabel quer über den Boden
	for i in 9:
		var a := Vector2(rng.randf_range(-40, 1300), rng.randf_range(80, 760))
		var cable := PackedVector2Array()
		for j in 8:
			cable.append(a + Vector2(j * 22.0, sin(j * 0.9 + i) * 12.0))
		draw_polyline(cable, Color(0.06, 0.06, 0.08), 3.0, true)
	# Konfetti am Boden
	for i in 260:
		var p := Vector2(rng.randf_range(-100, 1380), rng.randf_range(40, 780))
		if not _free(p, 34.0):
			continue
		var col := Color.from_hsv(rng.randf(), 0.75, 1.0)
		draw_rect(Rect2(p, Vector2(4, 2.5)), Color(col.r, col.g, col.b, 0.8))
	# Absperrgitter
	for i in 10:
		var p := Vector2(rng.randf_range(-20, 1300), rng.randf_range(80, 740))
		if not _free(p, 60.0) or _near_spot(p, 56.0):
			continue
		_barrier(p)
	# Lautsprechertürme
	for i in 8:
		var p := Vector2(rng.randf_range(-20, 1300), rng.randf_range(100, 740))
		if not _free(p, 66.0) or _near_spot(p, 62.0):
			continue
		_speaker(p, rng.randf_range(0.8, 1.15))
	_draw_stage()


func _near_spot(p: Vector2, dist: float) -> bool:
	for s in spot_positions:
		if p.distance_to(s) < dist:
			return true
	return p.distance_to(speedy_pos) < 110.0


func _barrier(p: Vector2) -> void:
	var metal := Color(0.6, 0.62, 0.68)
	draw_line(p + Vector2(-34, 0), p + Vector2(34, 0), metal, 3.0, true)
	draw_line(p + Vector2(-34, -22), p + Vector2(34, -22), metal, 3.0, true)
	for x in range(-34, 35, 8):
		draw_line(p + Vector2(x, 0), p + Vector2(x, -22), metal.darkened(0.2), 1.5)
	for x: float in [-30.0, 30.0]:
		draw_line(p + Vector2(x, 0), p + Vector2(x + 6, 8), metal.darkened(0.3), 3.0, true)


func _speaker(p: Vector2, s: float) -> void:
	ellipse(p + Vector2(0, 30) * s, Vector2(32, 8) * s, Color(0, 0, 0, 0.35))
	for row in 2:
		var r := Rect2(p + Vector2(-26, -40 + row * 34) * s, Vector2(52, 34) * s)
		draw_rect(r, Color(0.1, 0.1, 0.12))
		draw_rect(r.grow(-3 * s), Color(0.24, 0.24, 0.29))
		draw_circle(r.get_center(), 12.0 * s, Color(0.05, 0.05, 0.06), true, -1.0, true)
		draw_circle(r.get_center(), 5.0 * s, Color(0.3, 0.3, 0.34), true, -1.0, true)


func _draw_stage() -> void:
	var r := STAGE
	ellipse(Vector2(r.get_center().x, r.end.y + 10), Vector2(r.size.x * 0.55, 18), Color(0, 0, 0, 0.4))
	draw_rect(r, Color(0.3, 0.24, 0.2))
	for x in range(int(r.position.x), int(r.end.x), 40):
		draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), Color(0.22, 0.17, 0.14), 2.0)
	draw_rect(Rect2(r.position.x, r.end.y - 14, r.size.x, 14), Color(0.05, 0.05, 0.06))
	# Schlagzeug-Podest mit Bassdrum
	var riser := Rect2(r.position + Vector2(120, 40), Vector2(150, 80))
	draw_rect(riser, Color(0.42, 0.36, 0.48))
	draw_circle(riser.get_center() + Vector2(0, 14), 26.0, Color(0.85, 0.1, 0.15), true, -1.0, true)
	draw_circle(riser.get_center() + Vector2(0, 14), 21.0, Color(0.95, 0.93, 0.9), true, -1.0, true)
	draw_circle(riser.get_center() + Vector2(0, 14), 7.0, Color(0.1, 0.1, 0.12), true, -1.0, true)
	for side: float in [-1.0, 1.0]:
		draw_circle(riser.get_center() + Vector2(side * 46, -8), 12.0, Color(0.85, 0.75, 0.3), true, -1.0, true)   # Becken
		draw_line(riser.get_center() + Vector2(side * 46, -8), riser.get_center() + Vector2(side * 46, 30), Color(0.5, 0.5, 0.55), 2.0)
	# Verstärker links und rechts
	for x: float in [r.position.x + 20, r.end.x - 80]:
		draw_rect(Rect2(x, r.position.y + 30, 60, 90), Color(0.08, 0.08, 0.1))
		draw_rect(Rect2(x + 4, r.position.y + 50, 52, 64), Color(0.18, 0.18, 0.22))
		draw_rect(Rect2(x, r.position.y + 30, 60, 14), Color(0.75, 0.6, 0.3))
	# Mikrofonständer vorne
	for x: float in [r.position.x + 90, r.position.x + 300]:
		var base := Vector2(x, r.end.y - 24)
		draw_line(base, base + Vector2(0, -60), Color(0.6, 0.6, 0.65), 2.5, true)
		draw_line(base + Vector2(-10, 4), base + Vector2(10, 4), Color(0.6, 0.6, 0.65), 2.5, true)
		draw_circle(base + Vector2(4, -64), 4.0, Color(0.25, 0.25, 0.28), true, -1.0, true)


func _draw_anim() -> void:
	# Scheinwerferkegel schwenken über die Halle
	for i in LIGHTS.size():
		var src: Vector2 = LIGHTS[i]
		var a := PI / 2.0 + sin(t * (0.5 + i * 0.13) + i * 1.7) * 0.7
		var col := Color.from_hsv(fposmod(t * 0.05 + i * 0.21, 1.0), 0.7, 1.0)
		var dir := Vector2.from_angle(a)
		var side := dir.orthogonal()
		var far := src + dir * 620.0
		anim.draw_colored_polygon(PackedVector2Array([src + side * 6.0, src - side * 6.0, far - side * 120.0, far + side * 120.0]),
			Color(col.r, col.g, col.b, 0.07))
		anim.draw_colored_polygon(PackedVector2Array([src + side * 3.0, src - side * 3.0, far - side * 50.0, far + side * 50.0]),
			Color(col.r, col.g, col.b, 0.06))
		DrawUtil.dot(anim, src, 8.0, Color(col.r * 2.2, col.g * 2.2, col.b * 2.2))
	# Lämpchen am Bühnenrand blinken im Takt
	for k in 12:
		var on := int(t * 4.0 + k) % 3 == 0
		var col := Color.from_hsv(k / 12.0, 0.8, 1.0)
		DrawUtil.dot(anim, Vector2(STAGE.position.x + 16 + k * 30, STAGE.end.y - 7), 3.0, col * (2.4 if on else 0.5))
