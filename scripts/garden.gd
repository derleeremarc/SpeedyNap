class_name Garden
extends Node2D
## Der nächtliche Garten als Hintergrund: Rasen, Weg, Terrasse, Haus, Büsche.

const HOUSE := Rect2(1240, -500, 800, 860)
const PATIO := Rect2(1040, 392, 900, 196)
const BUSHES := [
	Vector2(40, 650), Vector2(125, 700), Vector2(720, 690), Vector2(835, 655),
	Vector2(1210, 680), Vector2(1320, 650), Vector2(-40, 330), Vector2(420, 25),
	Vector2(790, 40), Vector2(1130, 30),
]
const FLOWER_COLORS := [Color(0.95, 0.5, 0.7), Color(0.6, 0.6, 1.0), Color(1.0, 0.9, 0.5), Color(0.9, 0.9, 1.0)]

var curve: Curve2D
var spot_positions: Array = []


func _blocked(p: Vector2, margin: float) -> bool:
	if HOUSE.has_point(p) or PATIO.has_point(p):
		return true
	if curve.get_closest_point(p).distance_to(p) < margin:
		return true
	for s in spot_positions:
		if p.distance_to(s) < 34.0:
			return true
	return false


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	draw_rect(Rect2(-700, -500, 2700, 1700), Color(0.14, 0.23, 0.16))
	for i in 60:
		var p := Vector2(rng.randf_range(-500, 1800), rng.randf_range(-300, 1000))
		var r := Vector2(rng.randf_range(50, 150), rng.randf_range(30, 90))
		draw_colored_polygon(DrawUtil.ellipse(p, r, rng.randf() * PI), Color(0.17, 0.28, 0.18, 0.5))

	_draw_house()

	# Gartenweg
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.2, 0.15, 0.11), 68.0, true)
	draw_polyline(pts, Color(0.36, 0.28, 0.2), 56.0, true)
	draw_polyline(pts, Color(0.41, 0.33, 0.24), 28.0, true)
	var length := curve.get_baked_length()
	for i in 240:
		var along := curve.sample_baked(rng.randf() * length)
		var off := Vector2(rng.randf_range(-24, 24), rng.randf_range(-24, 24))
		draw_circle(along + off, rng.randf_range(1.5, 3.5), Color(0.5, 0.43, 0.34, 0.8), true, -1.0, true)

	# Grasbüschel
	for i in 380:
		var p := Vector2(rng.randf_range(-500, 1800), rng.randf_range(-300, 1000))
		if _blocked(p, 42.0):
			continue
		var c := Color(0.19, 0.33, 0.2).lerp(Color(0.27, 0.43, 0.25), rng.randf())
		for k in 3:
			var a := -PI / 2.0 + (k - 1) * 0.45 + rng.randf_range(-0.1, 0.1)
			draw_line(p, p + Vector2.from_angle(a) * rng.randf_range(6, 12), c, 1.5, true)

	# Blumen
	for i in 70:
		var p := Vector2(rng.randf_range(-400, 1700), rng.randf_range(-250, 950))
		if _blocked(p, 50.0):
			continue
		var col: Color = FLOWER_COLORS[rng.randi() % FLOWER_COLORS.size()]
		for k in 5:
			draw_circle(p + Vector2.from_angle(k * TAU / 5.0) * 3.5, 2.6, col, true, -1.0, true)
		draw_circle(p, 2.0, Color(1.2, 1.0, 0.4), true, -1.0, true)

	# Büsche
	for bpos in BUSHES:
		var center: Vector2 = bpos
		draw_colored_polygon(DrawUtil.ellipse(center + Vector2(0, 26), Vector2(60, 18)), Color(0, 0, 0, 0.3))
		for k in 6:
			var o := Vector2(rng.randf_range(-36, 36), rng.randf_range(-18, 14))
			draw_circle(center + o, rng.randf_range(22, 32), Color(0.07, 0.15, 0.09), true, -1.0, true)
		for k in 5:
			var o := Vector2(rng.randf_range(-30, 30), rng.randf_range(-24, 4))
			draw_circle(center + o, rng.randf_range(12, 20), Color(0.1, 0.21, 0.12), true, -1.0, true)


func _draw_house() -> void:
	# Terrasse
	draw_rect(PATIO, Color(0.34, 0.31, 0.32))
	for x in range(int(PATIO.position.x), int(PATIO.end.x), 56):
		draw_line(Vector2(x, PATIO.position.y), Vector2(x, PATIO.end.y), Color(0.27, 0.25, 0.26), 2.0)
	for y in range(int(PATIO.position.y), int(PATIO.end.y), 49):
		draw_line(Vector2(PATIO.position.x, y), Vector2(PATIO.end.x, y), Color(0.27, 0.25, 0.26), 2.0)
	draw_rect(Rect2(PATIO.position.x, PATIO.end.y - 4, PATIO.size.x, 8), Color(0.2, 0.18, 0.19))
	# Hauswand
	draw_rect(HOUSE, Color(0.24, 0.2, 0.27))
	for y in range(int(HOUSE.position.y), int(HOUSE.end.y), 22):
		draw_line(Vector2(HOUSE.position.x, y), Vector2(HOUSE.end.x, y), Color(0.2, 0.17, 0.23), 2.0)
	draw_rect(Rect2(HOUSE.position.x, HOUSE.end.y - 10, HOUSE.size.x, 12), Color(0.14, 0.11, 0.15))
	# Leuchtendes Fenster
	var win := Rect2(1290, 150, 80, 100)
	draw_texture_rect(Fx.dot_texture(), win.grow(90), false, Color(1.0, 0.75, 0.35, 0.35))
	draw_rect(win.grow(6), Color(0.15, 0.1, 0.08))
	draw_rect(win, Color(1.7, 1.3, 0.6))
	draw_line(Vector2(win.get_center().x, win.position.y), Vector2(win.get_center().x, win.end.y), Color(0.15, 0.1, 0.08), 4.0)
	draw_line(Vector2(win.position.x, win.get_center().y), Vector2(win.end.x, win.get_center().y), Color(0.15, 0.1, 0.08), 4.0)
	# Tür
	draw_rect(Rect2(1420, 205, 84, 145), Color(0.33, 0.21, 0.14))
	draw_rect(Rect2(1428, 213, 68, 129), Color(0.38, 0.25, 0.17))
	draw_circle(Vector2(1488, 280), 4.0, Color(1.4, 1.1, 0.5), true, -1.0, true)
