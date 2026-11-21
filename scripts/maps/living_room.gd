extends MapBackground
## Wohnzimmer bei Nacht: Parkett, Teppich, Sofa, Stehlampe, Kamin neben Speedys Korb.

const FIREPLACE := Rect2(1228, 196, 80, 190)
const SOFA := Rect2(410, 662, 300, 74)


func _draw() -> void:
	rng.seed = 21
	draw_planks(Rect2(-700, -500, 2700, 1700), Color(0.36, 0.24, 0.15), 34.0, 5)

	# Wände oben (unter dem HUD) mit Fenster und Mondlicht
	draw_rect(Rect2(-700, -500, 2700, 530), Color(0.27, 0.2, 0.24))
	draw_rect(Rect2(-700, 26, 2700, 8), Color(0.2, 0.14, 0.16))
	draw_rect(Rect2(380, -10, 160, 34), Color(0.35, 0.45, 0.7))
	var moon := PackedVector2Array([Vector2(380, 34), Vector2(540, 34), Vector2(600, 260), Vector2(440, 260)])
	draw_colored_polygon(moon, Color(0.6, 0.7, 1.0, 0.07))

	# Grosser runder Teppich
	ellipse(Vector2(560, 380), Vector2(250, 165), Color(0.42, 0.3, 0.12))
	ellipse(Vector2(560, 380), Vector2(238, 154), Color(0.36, 0.11, 0.14))
	ellipse(Vector2(560, 380), Vector2(190, 120), Color(0.42, 0.3, 0.12))
	ellipse(Vector2(560, 380), Vector2(182, 113), Color(0.2, 0.17, 0.32))
	ellipse(Vector2(560, 380), Vector2(100, 62), Color(0.36, 0.11, 0.14))
	for i in 12:
		var a := i * TAU / 12.0
		draw_circle(Vector2(560, 380) + Vector2(cos(a) * 145, sin(a) * 92), 6, Color(0.6, 0.45, 0.2), true, -1.0, true)

	draw_runner(Color(0.26, 0.17, 0.1), Color(0.6, 0.47, 0.3), Color(0.45, 0.32, 0.18))

	# Sofa unten
	ellipse(SOFA.get_center() + Vector2(0, 30), Vector2(170, 20), Color(0, 0, 0, 0.3))
	draw_rect(SOFA, Color(0.16, 0.3, 0.33))
	draw_rect(Rect2(SOFA.position.x, SOFA.position.y + 40, SOFA.size.x, 34), Color(0.13, 0.25, 0.28))
	for k in 3:
		draw_rect(Rect2(SOFA.position.x + 28 + k * 83, SOFA.position.y + 6, 78, 36), Color(0.2, 0.37, 0.4))
	draw_rect(Rect2(SOFA.position.x - 18, SOFA.position.y - 4, 24, 80), Color(0.13, 0.25, 0.28))
	draw_rect(Rect2(SOFA.end.x - 6, SOFA.position.y - 4, 24, 80), Color(0.13, 0.25, 0.28))
	draw_rect(Rect2(SOFA.position.x + 40, SOFA.position.y + 10, 46, 30), Color(0.85, 0.6, 0.25))  # Kissen

	# Stehlampe oben links
	glow(Vector2(90, 150), Vector2(420, 360), Color(1.0, 0.75, 0.4, 0.35))
	draw_circle(Vector2(90, 150), 30, Color(0.95, 0.85, 0.6), true, -1.0, true)
	draw_circle(Vector2(90, 150), 22, Color(1.8, 1.5, 0.9), true, -1.0, true)

	# Kamin rechts neben Speedy
	glow(FIREPLACE.get_center() + Vector2(-40, 0), Vector2(460, 420), Color(1.0, 0.45, 0.15, 0.4))
	draw_rect(FIREPLACE.grow(10), Color(0.35, 0.32, 0.33))
	for y in range(int(FIREPLACE.position.y) - 10, int(FIREPLACE.end.y) + 10, 22):
		draw_line(Vector2(FIREPLACE.position.x - 10, y), Vector2(FIREPLACE.end.x + 10, y), Color(0.27, 0.25, 0.26), 2.0)
	draw_rect(Rect2(FIREPLACE.position.x + 14, FIREPLACE.position.y + 18, 50, 154), Color(0.06, 0.04, 0.04))
	for i in 9:
		var p := Vector2(FIREPLACE.position.x + 22 + rng.randf() * 34, FIREPLACE.position.y + 40 + rng.randf() * 110)
		draw_circle(p, rng.randf_range(4, 9), Color(2.6, 1.0, 0.3), true, -1.0, true)
	draw_line(Vector2(FIREPLACE.position.x + 20, FIREPLACE.position.y + 60), Vector2(FIREPLACE.position.x + 58, FIREPLACE.position.y + 140), Color(0.3, 0.18, 0.1), 7.0)
	draw_line(Vector2(FIREPLACE.position.x + 56, FIREPLACE.position.y + 60), Vector2(FIREPLACE.position.x + 22, FIREPLACE.position.y + 140), Color(0.3, 0.18, 0.1), 7.0)

	# Pflanzen und Spielzeug
	plant(Vector2(60, 690), 1.1)
	plant(Vector2(1235, 660), 1.0)
	plant(Vector2(1180, 70), 0.8)
	for p in [Vector2(80, 420), Vector2(1020, 680), Vector2(640, 250)]:
		if not blocked(p, 45.0):
			draw_circle(p, 9, Color(0.9, 0.4, 0.55), true, -1.0, true)  # Wollknäuel
			draw_arc(p, 6, 0.3, 2.5, 8, Color(0.7, 0.25, 0.4), 1.5, true)
	if not blocked(Vector2(150, 360), 45.0):
		ellipse(Vector2(150, 360), Vector2(10, 6), Color(0.6, 0.6, 0.65))  # Spielzeugmaus
		draw_line(Vector2(140, 360), Vector2(126, 366), Color(0.9, 0.6, 0.65), 1.5)
