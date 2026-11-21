extends MapBackground
## Büro bei Nacht: Teppichfliesen, Schreibtische mit leuchtenden Bildschirmen,
## Wasserspender, Drucker. Der Weg ist mit gelbem Klebeband markiert.

const DESKS := [Rect2(600, 330, 80, 140), Rect2(50, 400, 140, 80), Rect2(900, 365, 120, 70)]


func _draw() -> void:
	rng.seed = 33
	# Teppichfliesen
	draw_rect(Rect2(-700, -500, 2700, 1700), Color(0.23, 0.26, 0.32))
	var tile := 80
	for x in range(-640, 1960, tile):
		for y in range(-480, 1200, tile):
			if (x / tile + y / tile) % 2 == 0:
				draw_rect(Rect2(x, y, tile, tile), Color(0.21, 0.24, 0.3))
	# Deckenlampen-Lichtflecken
	for c in [Vector2(250, 420), Vector2(640, 220), Vector2(1000, 620), Vector2(1150, 160)]:
		glow(c, Vector2(380, 300), Color(0.7, 0.85, 1.0, 0.14))

	# Wand oben mit Whiteboard
	draw_rect(Rect2(-700, -500, 2700, 530), Color(0.3, 0.32, 0.36))
	draw_rect(Rect2(-700, 26, 2700, 8), Color(0.2, 0.21, 0.24))
	draw_rect(Rect2(560, -6, 300, 30), Color(0.92, 0.93, 0.95))

	# Laufweg mit gelbem Klebeband
	draw_runner(Color(0.9, 0.75, 0.15), Color(0.3, 0.32, 0.37), Color(0.45, 0.47, 0.52), 54.0)

	# Schreibtische
	for d in DESKS:
		_desk(d)

	# Wasserspender
	glow(Vector2(60, 620), Vector2(120, 120), Color(0.4, 0.8, 1.6, 0.4))
	draw_rect(Rect2(36, 596, 48, 48), Color(0.85, 0.86, 0.9))
	draw_circle(Vector2(60, 620), 18, Color(0.35, 0.65, 1.1), true, -1.0, true)
	draw_circle(Vector2(54, 614), 5, Color(0.8, 1.2, 1.8), true, -1.0, true)

	# Drucker mit grüner LED
	draw_rect(Rect2(250, 640, 90, 60), Color(0.75, 0.76, 0.8))
	draw_rect(Rect2(262, 650, 66, 16), Color(0.25, 0.26, 0.3))
	draw_circle(Vector2(326, 688), 4, Color(0.4, 2.4, 0.6), true, -1.0, true)
	draw_rect(Rect2(270, 626, 50, 18), Color(0.97, 0.97, 0.97))

	plant(Vector2(1235, 650), 1.1)
	plant(Vector2(40, 260), 0.9)
	# Verstreute Blätter Papier
	for i in 7:
		var p := Vector2(rng.randf_range(0, 1250), rng.randf_range(80, 700))
		if not blocked(p, 45.0):
			draw_colored_polygon(DrawUtil.ellipse(p, Vector2(9, 12), rng.randf() * PI, 4), Color(0.92, 0.92, 0.95))


func _desk(r: Rect2) -> void:
	ellipse(r.get_center() + Vector2(0, r.size.y * 0.45), Vector2(r.size.x * 0.6, 12), Color(0, 0, 0, 0.3))
	draw_rect(r, Color(0.5, 0.4, 0.3))
	draw_rect(r.grow(-4), Color(0.58, 0.47, 0.35))
	var vertical := r.size.y > r.size.x
	var screen := Rect2(r.get_center() - (Vector2(14, 44) if vertical else Vector2(44, 14)) / 2.0 + (Vector2(-18, 0) if vertical else Vector2(0, -16)),
		Vector2(14, 44) if vertical else Vector2(44, 14))
	glow(screen.get_center(), Vector2(150, 150), Color(0.4, 0.8, 1.6, 0.35))
	draw_rect(screen.grow(2), Color(0.1, 0.1, 0.12))
	draw_rect(screen, Color(0.5, 1.1, 1.9))
	var kb := Rect2(r.get_center() + (Vector2(6, -18) if vertical else Vector2(-24, 6)), Vector2(10, 36) if vertical else Vector2(48, 10))
	draw_rect(kb, Color(0.82, 0.83, 0.86))
	# Kaffeetasse
	var mug := r.position + Vector2(r.size.x - 14, r.size.y - 14)
	draw_circle(mug, 7, Color(0.9, 0.9, 0.92), true, -1.0, true)
	draw_circle(mug, 5, Color(0.3, 0.18, 0.1), true, -1.0, true)
	# Bürostuhl
	var chair := r.get_center() + (Vector2(r.size.x * 0.5 + 20, 0) if vertical else Vector2(0, r.size.y * 0.5 + 20))
	draw_circle(chair, 17, Color(0.12, 0.12, 0.15), true, -1.0, true)
	draw_circle(chair, 12, Color(0.2, 0.2, 0.25), true, -1.0, true)
