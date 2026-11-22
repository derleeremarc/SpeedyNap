extends MapBackground
## Auf dem Mond: grauer Staub voller Krater, Fussspuren entlang des Wegs, eine Mondfähre,
## eine Fahne, ein Mondauto und die Erde, die über dem Horizont aufgeht.

const LANDER := Vector2(110, 250)
const EARTH := Vector2(1200, 650)


func _draw() -> void:
	rng.seed = 69
	draw_rect(Rect2(-700, -500, 2700, 1700), Color(0.36, 0.36, 0.4))
	for i in 70:
		var p := Vector2(rng.randf_range(-400, 1700), rng.randf_range(-300, 1000))
		ellipse(p, Vector2(rng.randf_range(60, 160), rng.randf_range(40, 100)), Color(0.4, 0.4, 0.45, 0.4), rng.randf() * PI)

	# Krater in allen Grössen
	for i in 60:
		var p := Vector2(rng.randf_range(-20, 1300), rng.randf_range(60, 740))
		var r := rng.randf_range(10, 46) if i > 8 else rng.randf_range(50, 80)
		if blocked(p, r + 34.0) or p.distance_to(LANDER) < r + 70.0 or p.distance_to(EARTH) < r + 80.0:
			continue
		_crater(p, r)

	# Staubpfad mit Fussspuren
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.3, 0.3, 0.34), 66.0, true)
	draw_polyline(pts, Color(0.46, 0.46, 0.5), 56.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	var k := 0
	while d < length:
		var p := curve.sample_baked(d)
		var n := (curve.sample_baked(minf(d + 4.0, length)) - p).normalized().orthogonal()
		var side := 1.0 if k % 2 == 0 else -1.0
		ellipse(p + n * (side * 9.0 - 10.0), Vector2(4, 2.5), Color(0.33, 0.33, 0.37), n.angle())
		ellipse(p + n * 18.0, Vector2(3, 1.5), Color(0.38, 0.38, 0.42), n.angle())
		d += 17.0
		k += 1

	_lander(LANDER)
	_flag(Vector2(700, 50))
	_rover(Vector2(1110, 560))
	_earth(EARTH)


func _crater(p: Vector2, r: float) -> void:
	ellipse(p + Vector2(0, r * 0.08), Vector2(r * 1.12, r * 0.98), Color(0.5, 0.5, 0.55))
	ellipse(p, Vector2(r, r * 0.86), Color(0.27, 0.27, 0.31))
	ellipse(p + Vector2(r * 0.12, r * 0.12), Vector2(r * 0.8, r * 0.64), Color(0.32, 0.32, 0.36))


func _lander(p: Vector2) -> void:
	ellipse(p + Vector2(10, 46), Vector2(70, 18), Color(0, 0, 0, 0.3))
	for x in [-38.0, 38.0]:
		draw_line(p + Vector2(x * 0.5, 10), p + Vector2(x, 44), Color(0.75, 0.75, 0.8), 3.0, true)
		ellipse(p + Vector2(x, 44), Vector2(9, 3), Color(0.7, 0.7, 0.75))
	draw_rect(Rect2(p + Vector2(-26, -4), Vector2(52, 24)), Color(0.9, 0.72, 0.25))
	draw_rect(Rect2(p + Vector2(-20, -32), Vector2(40, 30)), Color(0.82, 0.82, 0.86))
	draw_rect(Rect2(p + Vector2(-8, -26), Vector2(16, 12)), Color(0.15, 0.18, 0.25))
	glow(p + Vector2(0, -20), Vector2(60, 50), Color(0.6, 1.0, 2.0, 0.3))
	draw_line(p + Vector2(10, -32), p + Vector2(18, -50), Color(0.8, 0.8, 0.85), 2.0, true)
	draw_circle(p + Vector2(18, -50), 3.0, Color(2.6, 0.5, 0.4), true, -1.0, true)


func _flag(p: Vector2) -> void:
	draw_line(p + Vector2(0, 40), p + Vector2(0, -10), Color(0.85, 0.85, 0.9), 3.0, true)
	draw_rect(Rect2(p + Vector2(1, -10), Vector2(36, 22)), Color(0.85, 0.15, 0.15))
	# Speedy-Pfote auf der Fahne
	draw_circle(p + Vector2(19, 3), 5.0, Color(0.97, 0.97, 0.97), true, -1.0, true)
	for i in 3:
		draw_circle(p + Vector2(13 + i * 6, -4), 2.2, Color(0.97, 0.97, 0.97), true, -1.0, true)


func _rover(p: Vector2) -> void:
	ellipse(p + Vector2(4, 22), Vector2(50, 10), Color(0, 0, 0, 0.3))
	for x in [-30.0, -10.0, 10.0, 30.0]:
		draw_circle(p + Vector2(x, 16), 8.0, Color(0.2, 0.2, 0.22), true, -1.0, true)
		draw_circle(p + Vector2(x, 16), 3.0, Color(0.6, 0.6, 0.65), true, -1.0, true)
	draw_rect(Rect2(p + Vector2(-38, 0), Vector2(76, 12)), Color(0.75, 0.75, 0.8))
	draw_rect(Rect2(p + Vector2(-20, -10), Vector2(28, 10)), Color(0.85, 0.7, 0.3))
	draw_line(p + Vector2(20, 0), p + Vector2(28, -26), Color(0.8, 0.8, 0.85), 2.0, true)
	ellipse(p + Vector2(28, -28), Vector2(9, 4), Color(0.9, 0.9, 0.95), -0.4)


func _earth(p: Vector2) -> void:
	glow(p, Vector2(260, 260), Color(0.4, 0.8, 2.0, 0.35))
	draw_circle(p, 58.0, Color(0.15, 0.35, 0.8), true, -1.0, true)
	for c in [[Vector2(-20, -14), Vector2(22, 14), 0.4], [Vector2(18, 18), Vector2(16, 24), -0.3], [Vector2(26, -28), Vector2(12, 8), 0.0]]:
		ellipse(p + c[0], c[1], Color(0.25, 0.6, 0.3), c[2])
	ellipse(p + Vector2(-8, 30), Vector2(30, 6), Color(0.95, 0.95, 1.0, 0.7), 0.2)
	ellipse(p + Vector2(10, -40), Vector2(24, 5), Color(0.95, 0.95, 1.0, 0.6), -0.2)
	draw_arc(p, 58.0, 0.0, TAU, 48, Color(0.6, 0.9, 2.0, 0.8), 3.0, true)
