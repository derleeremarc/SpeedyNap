extends MapBackground
## Klassenzimmer nach Schulschluss: Linoleum, Wandtafel mit "Buongiorno!",
## Schulbänke mit Heften, Globus, Pult der Lehrerin neben Speedys Karton.

const BOARD := Rect2(160, -14, 380, 44)
const DESKS := [Vector2(330, 530), Vector2(680, 210), Vector2(70, 640), Vector2(1180, 560)]


func _draw() -> void:
	rng.seed = 12
	# Linoleumplatten
	draw_rect(Rect2(-700, -500, 2700, 1700), Color(0.3, 0.34, 0.3))
	for x in range(-640, 1960, 60):
		for y in range(-480, 1200, 60):
			if (x / 60 + y / 60) % 2 == 0:
				draw_rect(Rect2(x, y, 60, 60), Color(0.27, 0.31, 0.27))
	for c in [Vector2(300, 400), Vector2(800, 250), Vector2(900, 640)]:
		glow(c, Vector2(420, 320), Color(1.0, 0.95, 0.75, 0.1))

	# Wand mit Wandtafel, Uhr und Landkarte von Italien
	draw_rect(Rect2(-700, -500, 2700, 530), Color(0.42, 0.38, 0.3))
	draw_rect(Rect2(-700, 26, 2700, 8), Color(0.3, 0.26, 0.2))
	draw_rect(BOARD.grow(5), Color(0.45, 0.3, 0.16))
	draw_rect(BOARD, Color(0.12, 0.25, 0.18))
	draw_string(ThemeDB.fallback_font, BOARD.position + Vector2(20, 34), "Buongiorno, ragazzi!", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.92, 0.95, 0.9, 0.85))
	draw_rect(Rect2(BOARD.position.x + 40, BOARD.end.y, 300, 4), Color(0.4, 0.27, 0.15))
	draw_rect(Rect2(BOARD.position.x + 90, BOARD.end.y - 3, 16, 5), Color(0.95, 0.95, 0.95))
	draw_circle(Vector2(760, 8), 15, Color(0.95, 0.95, 0.92), true, -1.0, true)
	draw_arc(Vector2(760, 8), 15, 0, TAU, 20, Color(0.2, 0.2, 0.2), 2.0, true)
	draw_line(Vector2(760, 8), Vector2(760, -2), Color(0.1, 0.1, 0.1), 2.0, true)
	draw_line(Vector2(760, 8), Vector2(768, 10), Color(0.1, 0.1, 0.1), 2.0, true)
	# kleine Italienkarte (Stiefel)
	draw_rect(Rect2(880, -12, 70, 40), Color(0.85, 0.82, 0.7))
	draw_colored_polygon(PackedVector2Array([Vector2(898, -6), Vector2(912, -8), Vector2(918, 4), Vector2(932, 16), Vector2(936, 24),
		Vector2(928, 22), Vector2(918, 12), Vector2(904, 2)]), Color(0.3, 0.6, 0.3))

	# Gang zwischen den Bänken: abgetretener Streifen
	draw_runner(Color(0.22, 0.25, 0.22), Color(0.36, 0.4, 0.35), Color(0.45, 0.48, 0.42), 54.0)

	for d in DESKS:
		if not blocked(d, 40.0):
			_desk(d)
	# Pult der Lehrerin mit Apfel und rotem Stift
	var pult := Rect2(1120, 340, 110, 56)
	ellipse(pult.get_center() + Vector2(0, 32), Vector2(66, 12), Color(0, 0, 0, 0.3))
	draw_rect(pult, Color(0.42, 0.28, 0.16))
	draw_rect(pult.grow(-4), Color(0.52, 0.36, 0.2))
	draw_circle(pult.position + Vector2(20, 18), 7, Color(0.85, 0.12, 0.12), true, -1.0, true)
	draw_line(pult.position + Vector2(20, 11), pult.position + Vector2(22, 6), Color(0.3, 0.2, 0.1), 2.0, true)
	draw_rect(Rect2(pult.position + Vector2(44, 12), Vector2(40, 28)), Color(0.95, 0.95, 0.9))
	draw_line(pult.position + Vector2(50, 20), pult.position + Vector2(76, 20), Color(0.6, 0.6, 0.7), 1.0)
	draw_line(pult.position + Vector2(50, 28), pult.position + Vector2(70, 28), Color(0.6, 0.6, 0.7), 1.0)
	draw_line(pult.position + Vector2(60, 36), pult.position + Vector2(86, 30), Color(0.9, 0.1, 0.1), 2.0, true)

	# Globus
	var g := Vector2(40, 140)
	ellipse(g + Vector2(0, 24), Vector2(22, 6), Color(0, 0, 0, 0.3))
	draw_line(g + Vector2(0, 14), g + Vector2(0, 24), Color(0.5, 0.4, 0.25), 4.0)
	draw_circle(g, 17, Color(0.25, 0.45, 0.8), true, -1.0, true)
	ellipse(g + Vector2(-4, -3), Vector2(7, 9), Color(0.35, 0.65, 0.3), 0.4)
	ellipse(g + Vector2(7, 6), Vector2(4, 5), Color(0.35, 0.65, 0.3))

	# Papierflieger und Hefte am Boden
	for i in 8:
		var p := Vector2(rng.randf_range(20, 1250), rng.randf_range(80, 700))
		if blocked(p, 45.0):
			continue
		if i % 2 == 0:
			var a := rng.randf() * TAU
			draw_colored_polygon(PackedVector2Array([p + Vector2.from_angle(a) * 14.0, p + Vector2.from_angle(a + 2.5) * 9.0,
				p + Vector2.from_angle(a + PI) * 4.0, p + Vector2.from_angle(a - 2.5) * 9.0]), Color(0.95, 0.95, 0.97))
		else:
			draw_set_transform(p, rng.randf_range(-0.6, 0.6), Vector2.ONE)
			draw_rect(Rect2(-10, -13, 20, 26), [Color(0.3, 0.45, 0.8), Color(0.85, 0.3, 0.3), Color(0.95, 0.8, 0.3)][i % 3])
			draw_rect(Rect2(-6, -6, 12, 6), Color(0.95, 0.95, 0.95))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Zweierbank von oben mit Heften, Etui und zwei Stühlen.
func _desk(c: Vector2) -> void:
	var r := Rect2(c - Vector2(60, 24), Vector2(120, 48))
	ellipse(c + Vector2(0, 30), Vector2(70, 12), Color(0, 0, 0, 0.3))
	for x: float in [-30.0, 30.0]:
		draw_circle(c + Vector2(x, 40), 13, Color(0.3, 0.35, 0.55), true, -1.0, true)
		draw_rect(Rect2(c + Vector2(x - 13, 44), Vector2(26, 6)), Color(0.25, 0.28, 0.45))
	draw_rect(r, Color(0.6, 0.48, 0.32))
	draw_rect(r.grow(-3), Color(0.72, 0.6, 0.42))
	draw_rect(Rect2(c + Vector2(-48, -14), Vector2(30, 22)), Color(0.95, 0.95, 0.9))
	draw_line(c + Vector2(-33, -14), c + Vector2(-33, 8), Color(0.7, 0.7, 0.75), 1.0)
	draw_rect(Rect2(c + Vector2(14, -10), Vector2(34, 10)), Color(0.85, 0.3, 0.45))
	draw_line(c + Vector2(-6, 6), c + Vector2(8, -6), Color(1.0, 0.8, 0.2), 3.0, true)
