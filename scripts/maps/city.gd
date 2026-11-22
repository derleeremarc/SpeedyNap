extends MapBackground
## Die Stadt bei Nacht von oben: Trottoirplatten, eine Strasse mit Mittelstreifen und
## Fussgängerstreifen, Hausdächer am Rand, Strassenlaternen, parkierte Autos und Bäume.
## Speedy schläft in einem Karton vor dem Hauseingang.

const ROOFS := [Rect2(-80, -80, 290, 210), Rect2(380, -80, 280, 150), Rect2(1060, -80, 300, 190),
	Rect2(-80, 560, 330, 240), Rect2(760, 650, 320, 140)]
const CAR_COLORS := [Color(0.75, 0.15, 0.15), Color(0.2, 0.4, 0.8), Color(0.85, 0.85, 0.88), Color(0.95, 0.7, 0.15), Color(0.2, 0.55, 0.35)]


func _draw() -> void:
	rng.seed = 51
	# Trottoirplatten
	draw_rect(Rect2(-700, -500, 2700, 1700), Color(0.3, 0.3, 0.34))
	for x in range(-640, 1960, 48):
		draw_line(Vector2(x, -500), Vector2(x, 1200), Color(0.26, 0.26, 0.3), 1.5)
	for y in range(-480, 1200, 48):
		draw_line(Vector2(-700, y), Vector2(2000, y), Color(0.26, 0.26, 0.3), 1.5)

	# Hausdächer
	for r in ROOFS:
		_roof(r)

	# Strasse: Randstein, Asphalt, gestrichelte Mittellinie
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.55, 0.55, 0.58), 74.0, true)
	draw_polyline(pts, Color(0.16, 0.16, 0.19), 64.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length - 30.0:
		draw_line(curve.sample_baked(d), curve.sample_baked(d + 18.0), Color(0.95, 0.85, 0.4, 0.85), 3.0, true)
		d += 40.0
	# Fussgängerstreifen auf dem oberen Strassenstück
	for k in 6:
		draw_rect(Rect2(820 + k * 14, 92, 8, 56), Color(0.92, 0.92, 0.95, 0.85))
	# Dolendeckel
	for at in [0.18, 0.55, 0.82]:
		var p := curve.sample_baked(length * at)
		draw_circle(p + Vector2(10, 8), 9.0, Color(0.1, 0.1, 0.12), true, -1.0, true)
		draw_arc(p + Vector2(10, 8), 9.0, 0.0, TAU, 16, Color(0.35, 0.35, 0.38), 1.5, true)

	# Strassenlaternen mit Lichtkegel
	d = 120.0
	var side := 1.0
	while d < length - 60.0:
		var p := curve.sample_baked(d)
		var n := (curve.sample_baked(d + 4.0) - p).normalized().orthogonal() * side
		var lamp := p + n * 52.0
		if not _near_spot(lamp, 40.0):
			glow(lamp, Vector2(230, 230), Color(1.6, 1.15, 0.5, 0.22))
			draw_circle(lamp, 7.0, Color(0.2, 0.2, 0.22), true, -1.0, true)
			draw_circle(lamp, 4.5, Color(2.4, 1.8, 0.8), true, -1.0, true)
		d += 230.0
		side = -side

	# Bäume in Rabatten, parkierte Autos, Abfalleimer
	for i in 26:
		var p := Vector2(rng.randf_range(20, 1260), rng.randf_range(90, 700))
		if blocked(p, 75.0) or _in_roof(p, 30.0):
			continue
		match i % 3:
			0: _tree(p)
			1: _car(p, CAR_COLORS[i % CAR_COLORS.size()], rng.randf() < 0.5)
			_: _bin(p)

	# Hauseingang hinter Speedy
	draw_rect(Rect2(speedy_pos.x - 70, speedy_pos.y - 120, 140, 50), Color(0.35, 0.22, 0.16))
	glow(speedy_pos + Vector2(0, -95), Vector2(260, 160), Color(1.6, 1.2, 0.6, 0.25))
	draw_circle(speedy_pos + Vector2(0, -112), 5.0, Color(2.6, 2.0, 0.9), true, -1.0, true)


func _near_spot(p: Vector2, dist: float) -> bool:
	for s in spot_positions:
		if p.distance_to(s) < dist:
			return true
	return p.distance_to(speedy_pos) < 90.0


func _in_roof(p: Vector2, margin: float) -> bool:
	for r in ROOFS:
		if (r as Rect2).grow(margin).has_point(p):
			return true
	return false


func _roof(r: Rect2) -> void:
	draw_rect(r.grow(6), Color(0.13, 0.13, 0.16))
	draw_rect(r, Color(0.24, 0.23, 0.27))
	draw_rect(r.grow(-10), Color(0.2, 0.19, 0.23))
	var c := r.get_center()
	# Klimaanlage, Oberlicht mit warmem Licht, Kamin
	draw_rect(Rect2(c + Vector2(-60, -18), Vector2(34, 26)), Color(0.55, 0.56, 0.6))
	draw_circle(c + Vector2(-43, -5), 9.0, Color(0.3, 0.3, 0.34), true, -1.0, true)
	glow(c + Vector2(30, 10), Vector2(120, 90), Color(1.6, 1.2, 0.5, 0.25))
	draw_rect(Rect2(c + Vector2(10, -4), Vector2(40, 28)), Color(1.3, 1.0, 0.5))
	draw_line(c + Vector2(30, -4), c + Vector2(30, 24), Color(0.25, 0.22, 0.2), 2.0)
	draw_rect(Rect2(c + Vector2(-10, 28), Vector2(16, 16)), Color(0.45, 0.28, 0.22))


func _tree(p: Vector2) -> void:
	ellipse(p + Vector2(6, 10), Vector2(30, 12), Color(0, 0, 0, 0.3))
	draw_rect(Rect2(p - Vector2(26, 26), Vector2(52, 52)), Color(0.38, 0.3, 0.22))
	for k in 6:
		var a := k * TAU / 6.0
		draw_circle(p + Vector2.from_angle(a) * 12.0, 17.0, Color(0.12, 0.3, 0.18), true, -1.0, true)
	draw_circle(p, 16.0, Color(0.18, 0.4, 0.22), true, -1.0, true)


func _car(p: Vector2, col: Color, vertical: bool) -> void:
	var size := Vector2(38, 74) if vertical else Vector2(74, 38)
	var r := Rect2(p - size / 2.0, size)
	draw_rect(r.grow(3), Color(0, 0, 0, 0.3))
	draw_rect(r, col.darkened(0.25))
	draw_rect(r.grow(-4), col)
	var glass := Color(0.35, 0.5, 0.7)
	if vertical:
		draw_rect(Rect2(r.position + Vector2(6, 14), Vector2(26, 14)), glass)
		draw_rect(Rect2(r.position + Vector2(6, 50), Vector2(26, 10)), glass)
		draw_circle(r.position + Vector2(8, 3), 3.0, Color(2.2, 2.0, 1.2), true, -1.0, true)
		draw_circle(r.position + Vector2(30, 3), 3.0, Color(2.2, 2.0, 1.2), true, -1.0, true)
	else:
		draw_rect(Rect2(r.position + Vector2(46, 6), Vector2(14, 26)), glass)
		draw_rect(Rect2(r.position + Vector2(12, 6), Vector2(10, 26)), glass)
		draw_circle(r.position + Vector2(71, 8), 3.0, Color(2.2, 2.0, 1.2), true, -1.0, true)
		draw_circle(r.position + Vector2(71, 30), 3.0, Color(2.2, 2.0, 1.2), true, -1.0, true)


func _bin(p: Vector2) -> void:
	ellipse(p + Vector2(3, 6), Vector2(14, 6), Color(0, 0, 0, 0.3))
	draw_circle(p, 11.0, Color(0.2, 0.42, 0.3), true, -1.0, true)
	draw_circle(p, 7.0, Color(0.12, 0.25, 0.18), true, -1.0, true)
