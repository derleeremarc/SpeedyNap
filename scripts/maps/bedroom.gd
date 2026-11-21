extends MapBackground
## Schlafzimmer bei Nacht: Holzboden, Mondlicht, runder Teppich, grosses Bett
## (Speedy schläft auf der Decke), Nachttisch mit Lampe, Pantoffeln.

const BED := Rect2(1060, 310, 330, 300)


func _draw() -> void:
	rng.seed = 44
	draw_planks(Rect2(-700, -500, 2700, 1700), Color(0.34, 0.27, 0.24), 30.0, 9)
	# Wand oben mit Fenster
	draw_rect(Rect2(-700, -500, 2700, 530), Color(0.22, 0.2, 0.3))
	draw_rect(Rect2(-700, 26, 2700, 8), Color(0.16, 0.14, 0.22))
	draw_rect(Rect2(640, -8, 220, 32), Color(0.4, 0.5, 0.85))
	# Mondlicht fällt schräg durchs Fenster
	var beam := PackedVector2Array([Vector2(640, 30), Vector2(860, 30), Vector2(990, 420), Vector2(770, 420)])
	draw_colored_polygon(beam, Color(0.65, 0.75, 1.0, 0.09))
	var beam2 := PackedVector2Array([Vector2(690, 30), Vector2(810, 30), Vector2(930, 380), Vector2(810, 380)])
	draw_colored_polygon(beam2, Color(0.65, 0.75, 1.0, 0.07))

	# Runder Flauschteppich
	ellipse(Vector2(400, 470), Vector2(140, 95), Color(0.55, 0.45, 0.6))
	ellipse(Vector2(400, 470), Vector2(126, 84), Color(0.62, 0.52, 0.68))
	for i in 40:
		var a := rng.randf() * TAU
		var d := rng.randf() * 0.9
		draw_circle(Vector2(400, 470) + Vector2(cos(a) * 126 * d, sin(a) * 84 * d), 2.0, Color(0.7, 0.6, 0.76), true, -1.0, true)

	draw_runner(Color(0.3, 0.26, 0.32), Color(0.56, 0.5, 0.58), Color(0.42, 0.36, 0.46))

	# Bett
	ellipse(BED.get_center() + Vector2(0, BED.size.y * 0.5), Vector2(BED.size.x * 0.55, 18), Color(0, 0, 0, 0.35))
	draw_rect(BED.grow(8), Color(0.3, 0.19, 0.12))
	draw_rect(Rect2(BED.end.x - 6, BED.position.y - 14, 26, BED.size.y + 28), Color(0.38, 0.24, 0.15))  # Kopfteil
	draw_rect(BED, Color(0.86, 0.86, 0.9))
	# Kissen beim Kopfteil
	for y in [BED.position.y + 20, BED.position.y + 160]:
		draw_rect(Rect2(BED.end.x - 90, y, 76, 120), Color(0.95, 0.95, 0.98))
		draw_rect(Rect2(BED.end.x - 86, y + 4, 68, 112), Color(0.9, 0.9, 0.95))
	# Bettdecke mit Karomuster
	var quilt := Rect2(BED.position.x, BED.position.y, BED.size.x - 110, BED.size.y)
	draw_rect(quilt, Color(0.3, 0.36, 0.6))
	for x in range(int(quilt.position.x), int(quilt.end.x), 36):
		draw_line(Vector2(x, quilt.position.y), Vector2(x, quilt.end.y), Color(0.38, 0.45, 0.72), 3.0)
	for y in range(int(quilt.position.y), int(quilt.end.y), 36):
		draw_line(Vector2(quilt.position.x, y), Vector2(quilt.end.x, y), Color(0.38, 0.45, 0.72), 3.0)
	draw_rect(Rect2(quilt.end.x - 18, quilt.position.y, 18, quilt.size.y), Color(0.95, 0.95, 0.98))  # umgeschlagene Kante

	# Nachttisch mit Lampe
	var stand := Rect2(1250, 200, 90, 80)
	glow(stand.get_center(), Vector2(420, 360), Color(1.0, 0.75, 0.45, 0.35))
	draw_rect(stand, Color(0.4, 0.26, 0.16))
	draw_rect(stand.grow(-6), Color(0.47, 0.31, 0.19))
	draw_circle(stand.get_center(), 22, Color(0.95, 0.88, 0.7), true, -1.0, true)
	draw_circle(stand.get_center(), 15, Color(1.9, 1.6, 1.0), true, -1.0, true)

	# Pantoffeln und ein Buch
	for dx in [0.0, 30.0]:
		ellipse(Vector2(1000 + dx, 690), Vector2(12, 24), Color(0.75, 0.35, 0.45))
		ellipse(Vector2(1000 + dx, 682), Vector2(9, 12), Color(0.9, 0.55, 0.6))
	if not blocked(Vector2(130, 680), 45.0):
		draw_rect(Rect2(100, 665, 64, 44), Color(0.2, 0.35, 0.55))
		draw_rect(Rect2(104, 669, 56, 36), Color(0.92, 0.9, 0.85))
		draw_line(Vector2(132, 669), Vector2(132, 705), Color(0.6, 0.6, 0.6), 2.0)
	plant(Vector2(40, 140), 1.0)
