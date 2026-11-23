extends MapBackground
## Verschneiter Berg in der Abenddämmerung: gewalzte Piste mit Markierungsstangen,
## verschneite Tannen, Felsen, Schneewehen und eine kleine Hütte neben Speedys Schlitten.

const SNOW := Color(0.6, 0.66, 0.8)
const HUT := Rect2(1190, 40, 120, 110)
var t := 0.0
var anim: Node2D   ## nur der Rauch aus dem Kamin wird jedes Bild neu gezeichnet


func _ready() -> void:
	anim = Node2D.new()
	add_child(anim)
	anim.draw.connect(_draw_anim)


func _process(delta: float) -> void:
	t += delta
	anim.queue_redraw()


func _draw() -> void:
	rng.seed = 41
	draw_rect(Rect2(-700, -500, 2700, 1700), SNOW)
	# weiche Schneewellen
	for i in 50:
		var p := Vector2(rng.randf_range(-400, 1700), rng.randf_range(-250, 950))
		ellipse(p, Vector2(rng.randf_range(60, 160), rng.randf_range(20, 50)), Color(0.7, 0.76, 0.9, 0.5), rng.randf_range(-0.2, 0.2))
	for i in 30:
		var p := Vector2(rng.randf_range(-400, 1700), rng.randf_range(-250, 950))
		ellipse(p, Vector2(rng.randf_range(40, 120), rng.randf_range(14, 30)), Color(0.5, 0.55, 0.72, 0.35), rng.randf_range(-0.2, 0.2))
	# Bergkette oben (unter dem HUD)
	var ridge := PackedVector2Array([Vector2(-700, 40)])
	for i in 23:
		var x := -700.0 + i * 120.0
		ridge.append(Vector2(x + 60.0, 40.0 - rng.randf_range(30, 110)))
		ridge.append(Vector2(x + 120.0, 40.0 - rng.randf_range(0, 30)))
	ridge.append(Vector2(2100, 40))
	ridge.append(Vector2(2100, -500))
	ridge.append(Vector2(-700, -500))
	draw_colored_polygon(ridge, Color(0.36, 0.4, 0.56))
	draw_rect(Rect2(-700, 34, 2700, 10), Color(0.5, 0.55, 0.72))

	# Gewalzte Piste mit Rillen ("Cord") und Rand
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.48, 0.53, 0.68), 74.0, true)
	draw_polyline(pts, Color(0.82, 0.86, 0.96), 62.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		draw_line(p - n * 27.0, p + n * 27.0, Color(0.72, 0.77, 0.9), 1.5, true)
		d += 9.0
	# orange Markierungsstangen am Pistenrand
	d = 40.0
	var side := 1.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		var pole := p + n * 40.0 * side
		if not _near_spot(pole):
			draw_line(pole + Vector2(0, 6), pole + Vector2(0, -22), Color(1.0, 0.5, 0.1), 3.0, true)
			draw_line(pole + Vector2(0, -12), pole + Vector2(0, -18), Color(0.15, 0.15, 0.2), 3.0, true)
		side = -side
		d += 150.0

	# Felsen
	for i in 14:
		var p := Vector2(rng.randf_range(-40, 1300), rng.randf_range(70, 720))
		if blocked(p, 70.0):
			continue
		var s := rng.randf_range(0.6, 1.3)
		ellipse(p + Vector2(0, 8) * s, Vector2(26, 8) * s, Color(0, 0, 0, 0.2))
		ellipse(p, Vector2(24, 15) * s, Color(0.32, 0.33, 0.4))
		ellipse(p + Vector2(-4, -5) * s, Vector2(16, 8) * s, Color(0.88, 0.92, 1.0))

	_draw_hut()

	# Tannen: hinten zuerst, damit die vorderen überdecken
	var trees: Array = []
	for i in 70:
		var p := Vector2(rng.randf_range(-60, 1340), rng.randf_range(60, 760))
		if blocked(p, 66.0) or HUT.grow(30).has_point(p) or _near_spot(p, 62.0):
			continue
		trees.append([p, rng.randf_range(0.7, 1.25)])
	trees.sort_custom(func(a, b): return a[0].y < b[0].y)
	for tr in trees:
		_tree(tr[0], tr[1])


func _near_spot(p: Vector2, dist: float = 40.0) -> bool:
	for s in spot_positions:
		if p.distance_to(s) < dist:
			return true
	return p.distance_to(speedy_pos) < 100.0


func _tree(p: Vector2, s: float) -> void:
	ellipse(p + Vector2(10, 6) * s, Vector2(26, 8) * s, Color(0.2, 0.22, 0.4, 0.35))
	draw_rect(Rect2(p + Vector2(-3, -6) * s, Vector2(6, 10) * s), Color(0.3, 0.2, 0.14))
	for k in 3:
		var base := p.y - (6.0 + k * 16.0) * s
		var w := (24.0 - k * 6.0) * s
		var top := base - 26.0 * s
		draw_colored_polygon(PackedVector2Array([Vector2(p.x - w, base), Vector2(p.x + w, base), Vector2(p.x, top)]), Color(0.1, 0.24, 0.2))
		# Schnee auf den Ästen
		draw_colored_polygon(PackedVector2Array([Vector2(p.x - w * 0.55, base - 9.0 * s), Vector2(p.x, top), Vector2(p.x + w * 0.3, base - 12.0 * s)]),
			Color(0.9, 0.93, 1.0))


func _draw_hut() -> void:
	ellipse(HUT.get_center() + Vector2(0, 60), Vector2(80, 16), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(HUT.position + Vector2(0, 40), Vector2(HUT.size.x, 70)), Color(0.42, 0.26, 0.15))
	for y in range(int(HUT.position.y) + 48, int(HUT.end.y), 12):
		draw_line(Vector2(HUT.position.x, y), Vector2(HUT.end.x, y), Color(0.32, 0.19, 0.1), 2.0)
	var win := Rect2(HUT.position + Vector2(20, 60), Vector2(28, 24))
	glow(win.get_center(), Vector2(160, 120), Color(1.0, 0.7, 0.3, 0.35))
	draw_rect(win, Color(1.8, 1.3, 0.6))
	draw_line(Vector2(win.get_center().x, win.position.y), Vector2(win.get_center().x, win.end.y), Color(0.3, 0.18, 0.1), 2.0)
	# Dach mit dicker Schneedecke
	draw_colored_polygon(PackedVector2Array([HUT.position + Vector2(-14, 44), HUT.position + Vector2(HUT.size.x / 2.0, -4),
		HUT.position + Vector2(HUT.size.x + 14, 44)]), Color(0.3, 0.18, 0.1))
	draw_colored_polygon(PackedVector2Array([HUT.position + Vector2(-16, 40), HUT.position + Vector2(HUT.size.x / 2.0, -8),
		HUT.position + Vector2(HUT.size.x + 16, 40), HUT.position + Vector2(HUT.size.x + 8, 46), HUT.position + Vector2(-8, 46)]), Color(0.92, 0.95, 1.0))
	draw_rect(Rect2(HUT.position + Vector2(84, 2), Vector2(14, 22)), Color(0.4, 0.38, 0.42))


func _draw_anim() -> void:
	# Rauch aus dem Hüttenkamin
	for i in 6:
		var k := fposmod(t * 0.25 + i / 6.0, 1.0)
		var p := HUT.position + Vector2(91 + sin(k * 5.0 + i) * 6.0 + k * 20.0, -2 - k * 70.0)
		anim.draw_circle(p, 5.0 + k * 10.0, Color(0.85, 0.88, 0.95, 0.35 * (1.0 - k)), true, -1.0, true)
