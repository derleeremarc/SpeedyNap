extends MapBackground
## Meeresgrund: Sand mit Rippeln, ein Sandweg mit Muscheln, Felsen, Korallen, Seesterne
## und das Wrack eines grossen Ozeandampfers. Seegras wiegt sich, Lichtstrahlen fallen
## von oben herab (nur diese werden jedes Bild neu gezeichnet).

const SAND := Color(0.5, 0.62, 0.62)
const WRECK := Rect2(-140, 480, 560, 260)
const CORAL_COLORS := [Color(1.1, 0.45, 0.45), Color(1.1, 0.7, 0.3), Color(0.8, 0.45, 1.0), Color(1.1, 0.6, 0.8)]
var t := 0.0
var anim: Node2D
var weeds: Array = []   ## [Fuss, Höhe, Phase]


func _ready() -> void:
	anim = Node2D.new()
	add_child(anim)
	anim.draw.connect(_draw_anim)
	rng.seed = 301
	for i in 40:
		var p := Vector2(rng.randf_range(-40, 1320), rng.randf_range(90, 760))
		if _free(p, 46.0) and not _near_spot(p, 46.0):
			weeds.append([p, rng.randf_range(30, 60), rng.randf() * TAU])
		if weeds.size() >= 14:
			break


func _process(delta: float) -> void:
	t += delta
	anim.queue_redraw()


func _free(p: Vector2, margin: float) -> bool:
	return not blocked(p, margin, [WRECK])


func _near_spot(p: Vector2, dist: float) -> bool:
	for s in spot_positions:
		if p.distance_to(s) < dist:
			return true
	return p.distance_to(speedy_pos) < 110.0


func _draw() -> void:
	rng.seed = 77
	draw_rect(Rect2(-700, -500, 2700, 1700), SAND)
	for i in 50:
		var p := Vector2(rng.randf_range(-400, 1700), rng.randf_range(-250, 950))
		ellipse(p, Vector2(rng.randf_range(80, 200), rng.randf_range(30, 70)), Color(0.42, 0.55, 0.6, 0.4), rng.randf_range(-0.3, 0.3))
	# Sandrippeln
	for i in 120:
		var p := Vector2(rng.randf_range(-100, 1380), rng.randf_range(40, 780))
		if not _free(p, 40.0):
			continue
		draw_arc(p, rng.randf_range(10, 22), PI * 1.15, PI * 1.85, 8, Color(0.62, 0.72, 0.7, 0.6), 2.0, true)
	# Sandweg mit Muscheln
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.55, 0.6, 0.55), 66.0, true)
	draw_polyline(pts, Color(0.78, 0.8, 0.68), 54.0, true)
	var length := curve.get_baked_length()
	for i in 90:
		var p := curve.sample_baked(rng.randf() * length) + Vector2(rng.randf_range(-22, 22), rng.randf_range(-22, 22))
		if i % 3 == 0:
			draw_circle(p, 3.5, Color(0.95, 0.85, 0.85), true, -1.0, true)
			draw_line(p, p + Vector2(0, -3), Color(0.75, 0.6, 0.6), 1.0)
		else:
			draw_circle(p, rng.randf_range(1.5, 2.8), Color(0.66, 0.68, 0.6), true, -1.0, true)
	_draw_wreck()
	# Felsen
	for i in 12:
		var p := Vector2(rng.randf_range(-20, 1300), rng.randf_range(90, 740))
		if not _free(p, 64.0) or _near_spot(p, 56.0):
			continue
		var s := rng.randf_range(0.7, 1.3)
		ellipse(p + Vector2(0, 8) * s, Vector2(28, 8) * s, Color(0, 0, 0, 0.2))
		ellipse(p, Vector2(26, 16) * s, Color(0.32, 0.38, 0.42))
		ellipse(p + Vector2(-5, -5) * s, Vector2(14, 7) * s, Color(0.42, 0.5, 0.52))
	# Korallen
	for i in 16:
		var p := Vector2(rng.randf_range(-20, 1300), rng.randf_range(90, 760))
		if not _free(p, 56.0) or _near_spot(p, 52.0):
			continue
		_coral(p, CORAL_COLORS[rng.randi() % CORAL_COLORS.size()])
	# Seesterne
	for i in 14:
		var p := Vector2(rng.randf_range(-20, 1300), rng.randf_range(90, 760))
		if not _free(p, 40.0) or _near_spot(p, 40.0):
			continue
		var star := PackedVector2Array()
		for k in 10:
			star.append(p + Vector2.from_angle(-PI / 2.0 + k * TAU / 10.0) * (9.0 if k % 2 == 0 else 4.0))
		draw_colored_polygon(star, Color(1.1, 0.5, 0.35))


func _coral(p: Vector2, col: Color) -> void:
	for k in 5:
		var a := -PI / 2.0 + (k - 2) * 0.4 + rng.randf_range(-0.1, 0.1)
		var tip := p + Vector2.from_angle(a) * rng.randf_range(20, 34)
		draw_line(p, tip, col, 5.0, true)
		draw_line(tip, tip + Vector2.from_angle(a - 0.6) * 9.0, col, 3.5, true)
		draw_line(tip, tip + Vector2.from_angle(a + 0.6) * 9.0, col, 3.5, true)
		draw_circle(tip, 3.0, col.lightened(0.25), true, -1.0, true)


## Wrack eines vierstöckigen Ozeandampfers mit vier Schornsteinen: schräg im Sand,
## in der Mitte auseinandergebrochen, von Rost und Algen überzogen.
func _draw_wreck() -> void:
	var c := WRECK.get_center() + Vector2(10, 10)
	var rot := -0.12
	draw_set_transform(c, rot, Vector2.ONE)
	draw_colored_polygon(DrawUtil.ellipse(Vector2(0, 70), Vector2(300, 30)), Color(0, 0, 0, 0.25))
	for half in 2:
		var x0 := -270.0 if half == 0 else 20.0
		var x1 := -20.0 if half == 0 else 270.0
		var tilt := 0.0 if half == 0 else 0.08
		draw_set_transform(c + Vector2(0, half * 8.0), rot + tilt, Vector2.ONE)
		# Rumpf: schwarz oben, rostrot unten; vorne spitzer Bug
		var hull := PackedVector2Array([Vector2(x0, -20), Vector2(x1, -20), Vector2(x1 + (40.0 if half == 1 else 0.0), -24),
			Vector2(x1 + (10.0 if half == 1 else 0.0), 50), Vector2(x0 + (20.0 if half == 0 else 0.0), 50)])
		draw_colored_polygon(hull, Color(0.12, 0.12, 0.14))
		draw_colored_polygon(PackedVector2Array([Vector2(x0 + (16.0 if half == 0 else 0.0), 28), Vector2(x1 + (14.0 if half == 1 else 0.0), 28),
			Vector2(x1 + (10.0 if half == 1 else 0.0), 50), Vector2(x0 + (20.0 if half == 0 else 0.0), 50)]), Color(0.5, 0.18, 0.12))
		draw_line(Vector2(x0, 0), Vector2(x1 + (16.0 if half == 1 else 0.0), 0), Color(0.85, 0.8, 0.6), 2.0)
		# Bullaugen
		for x in range(int(x0) + 14, int(x1), 18):
			draw_circle(Vector2(x, 12), 3.0, Color(0.3, 0.5, 0.5), true, -1.0, true)
		# Aufbauten und Schornsteine
		draw_rect(Rect2(x0 + 30, -46, x1 - x0 - 60, 26), Color(0.75, 0.72, 0.62))
		for x in range(int(x0) + 36, int(x1) - 30, 14):
			draw_rect(Rect2(x, -40, 7, 8), Color(0.25, 0.35, 0.38))
		for k in 2:
			var fx := x0 + 60.0 + k * 90.0
			draw_colored_polygon(PackedVector2Array([Vector2(fx, -46), Vector2(fx + 30, -46), Vector2(fx + 36, -100), Vector2(fx + 6, -100)]),
				Color(0.85, 0.62, 0.3))
			draw_colored_polygon(PackedVector2Array([Vector2(fx + 4, -86), Vector2(fx + 34, -86), Vector2(fx + 36, -100), Vector2(fx + 6, -100)]),
				Color(0.1, 0.1, 0.1))
		# Rost und Algen
		for i in 10:
			var p := Vector2(rng.randf_range(x0 + 10, x1 - 10), rng.randf_range(-40, 46))
			draw_colored_polygon(DrawUtil.ellipse(p, Vector2(rng.randf_range(6, 14), rng.randf_range(3, 6))), Color(0.55, 0.3, 0.15, 0.6))
		for i in 6:
			var p := Vector2(rng.randf_range(x0 + 10, x1 - 10), -20)
			draw_line(p, p + Vector2(rng.randf_range(-4, 4), rng.randf_range(10, 22)), Color(0.25, 0.55, 0.3, 0.8), 3.0, true)
	draw_set_transform(c, rot + 0.08, Vector2.ONE)
	draw_string(ThemeDB.fallback_font, Vector2(150, 22), "TITANIC", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.85, 0.8, 0.6))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_anim() -> void:
	# Lichtstrahlen von der Wasseroberfläche
	for i in 5:
		var x := 120.0 + i * 260.0 + sin(t * 0.3 + i) * 40.0
		var a := 0.06 + 0.03 * sin(t * 0.7 + i * 1.3)
		anim.draw_colored_polygon(PackedVector2Array([Vector2(x - 30, -60), Vector2(x + 30, -60), Vector2(x + 150, 800), Vector2(x - 10, 800)]),
			Color(0.8, 1.0, 1.1, a))
	# Seegras wiegt sich in der Strömung
	for w in weeds:
		var base: Vector2 = w[0]
		var h: float = w[1]
		var ph: float = w[2]
		var pts := PackedVector2Array()
		for k in 6:
			var u := k / 5.0
			pts.append(base + Vector2(sin(t * 1.4 + ph + u * 2.0) * 8.0 * u, -h * u))
		anim.draw_polyline(pts, Color(0.2, 0.55, 0.3), 4.0, true)
		var pts2 := PackedVector2Array()
		for k in 6:
			var u := k / 5.0
			pts2.append(base + Vector2(6, 0) + Vector2(sin(t * 1.4 + ph + 1.0 + u * 2.0) * 8.0 * u, -h * 0.8 * u))
		anim.draw_polyline(pts2, Color(0.28, 0.65, 0.35), 3.0, true)
