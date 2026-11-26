extends MapBackground
## Schweizer Alp im Sommer: saftige Weiden, ein Wanderweg mit gelbem Wegweiser,
## Holzzäune, Alpenblumen, Felsen, Tannen, ein Brunnen und ein Chalet mit Schweizerfahne.

const MEADOW := Color(0.55, 0.78, 0.42)
const CHALET := Rect2(1150, 30, 150, 120)
const TROUGH := Vector2(1050, 640)
const POLE := Vector2(1118, 160)
const FLOWERS := [Color(0.95, 0.95, 1.0), Color(0.35, 0.45, 1.2), Color(1.1, 0.4, 0.6), Color(1.2, 1.0, 0.3)]
var t := 0.0
var anim: Node2D   ## nur die Fahne wird jedes Bild neu gezeichnet


func _ready() -> void:
	anim = Node2D.new()
	add_child(anim)
	anim.draw.connect(_draw_anim)


func _process(delta: float) -> void:
	t += delta
	anim.queue_redraw()


func _free(p: Vector2, margin: float) -> bool:
	return not blocked(p, margin, [CHALET.grow(30), Rect2(TROUGH - Vector2(70, 40), Vector2(140, 80)), Rect2(POLE - Vector2(20, 130), Vector2(40, 150))])


func _draw() -> void:
	rng.seed = 23
	draw_rect(Rect2(-700, -500, 2700, 1700), MEADOW)
	# Wiese: hellere und dunklere Flecken
	for i in 60:
		var p := Vector2(rng.randf_range(-400, 1700), rng.randf_range(-250, 950))
		ellipse(p, Vector2(rng.randf_range(60, 170), rng.randf_range(25, 60)), Color(0.64, 0.85, 0.48, 0.45), rng.randf_range(-0.3, 0.3))
	for i in 40:
		var p := Vector2(rng.randf_range(-400, 1700), rng.randf_range(-250, 950))
		ellipse(p, Vector2(rng.randf_range(40, 120), rng.randf_range(16, 40)), Color(0.42, 0.66, 0.34, 0.4), rng.randf_range(-0.3, 0.3))
	_draw_peaks()

	# Wanderweg aus Kies, mit Steinchen
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.5, 0.42, 0.32), 66.0, true)
	draw_polyline(pts, Color(0.8, 0.72, 0.58), 54.0, true)
	draw_polyline(pts, Color(0.86, 0.79, 0.64), 24.0, true)
	var length := curve.get_baked_length()
	for i in 260:
		var along := curve.sample_baked(rng.randf() * length)
		var off := Vector2(rng.randf_range(-23, 23), rng.randf_range(-23, 23))
		draw_circle(along + off, rng.randf_range(1.5, 3.2), Color(0.62, 0.57, 0.5, 0.8), true, -1.0, true)
	# Grasbüschel am Wegrand
	for i in 420:
		var p := Vector2(rng.randf_range(-100, 1380), rng.randf_range(40, 760))
		if not _free(p, 40.0):
			continue
		var c := Color(0.42, 0.64, 0.34).lerp(Color(0.6, 0.82, 0.45), rng.randf())
		for k in 3:
			var a := -PI / 2.0 + (k - 1) * 0.45 + rng.randf_range(-0.1, 0.1)
			draw_line(p, p + Vector2.from_angle(a) * rng.randf_range(6, 12), c, 1.5, true)

	_draw_fences()
	# Alpenblumen: Edelweiss, Enzian, Alpenrosen, Arnika
	for i in 110:
		var p := Vector2(rng.randf_range(-60, 1340), rng.randf_range(60, 760))
		if not _free(p, 46.0):
			continue
		var col: Color = FLOWERS[rng.randi() % FLOWERS.size()]
		if col.r > 0.9 and col.b > 0.9:
			# Edelweiss: weisser, filziger Stern
			for k in 6:
				ellipse(p + Vector2.from_angle(k * TAU / 6.0) * 4.0, Vector2(3.6, 1.6), Color(0.95, 0.95, 0.9), k * TAU / 6.0)
			draw_circle(p, 2.2, Color(1.2, 1.1, 0.5), true, -1.0, true)
		else:
			for k in 5:
				draw_circle(p + Vector2.from_angle(k * TAU / 5.0) * 3.2, 2.4, col, true, -1.0, true)
			draw_circle(p, 1.8, Color(1.3, 1.1, 0.5), true, -1.0, true)
	# Felsen mit Moos
	for i in 12:
		var p := Vector2(rng.randf_range(-40, 1300), rng.randf_range(80, 720))
		if not _free(p, 70.0):
			continue
		var s := rng.randf_range(0.6, 1.3)
		ellipse(p + Vector2(0, 8) * s, Vector2(26, 8) * s, Color(0, 0, 0, 0.2))
		ellipse(p, Vector2(24, 15) * s, Color(0.48, 0.47, 0.5))
		ellipse(p + Vector2(-5, -5) * s, Vector2(14, 7) * s, Color(0.6, 0.6, 0.62))
		ellipse(p + Vector2(8, -8) * s, Vector2(8, 4) * s, Color(0.35, 0.55, 0.28))

	_draw_trough()
	_draw_chalet()
	_draw_sign(curve.sample_baked(80.0) + Vector2(0, -52))
	# Tannen: hinten zuerst
	var trees: Array = []
	for i in 46:
		var p := Vector2(rng.randf_range(-60, 1340), rng.randf_range(70, 760))
		if not _free(p, 66.0) or _near_spot(p, 62.0):
			continue
		trees.append([p, rng.randf_range(0.75, 1.25)])
	trees.sort_custom(func(a, b): return a[0].y < b[0].y)
	for tr in trees:
		_tree(tr[0], tr[1])


func _near_spot(p: Vector2, dist: float) -> bool:
	for s in spot_positions:
		if p.distance_to(s) < dist:
			return true
	return p.distance_to(speedy_pos) < 110.0


## Gipfel oben am Rand (unter der Anzeige): Fels mit grünen Hängen, ohne Schnee.
func _draw_peaks() -> void:
	var far := PackedVector2Array([Vector2(-700, 44)])
	for i in 17:
		var x := -700.0 + i * 160.0
		far.append(Vector2(x + 80.0, 44.0 - rng.randf_range(70, 140)))
		far.append(Vector2(x + 160.0, 44.0 - rng.randf_range(20, 50)))
	far.append(Vector2(2100, 44))
	far.append(Vector2(2100, -500))
	far.append(Vector2(-700, -500))
	draw_colored_polygon(far, Color(0.7, 0.72, 0.82))
	var near := PackedVector2Array([Vector2(-700, 50)])
	for i in 25:
		var x := -700.0 + i * 110.0
		near.append(Vector2(x + 55.0, 50.0 - rng.randf_range(20, 60)))
		near.append(Vector2(x + 110.0, 50.0 - rng.randf_range(0, 16)))
	near.append(Vector2(2100, 50))
	near.append(Vector2(2100, -500))
	near.append(Vector2(-700, -500))
	draw_colored_polygon(near, Color(0.42, 0.62, 0.38))
	draw_rect(Rect2(-700, 44, 2700, 10), Color(0.48, 0.7, 0.4))


## Lattenzäune mit Schrägstreben entlang einiger Wegstücke.
func _draw_fences() -> void:
	var length := curve.get_baked_length()
	var d := 160.0
	while d < length - 120.0:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var dir := (q - p).normalized()
		var n := dir.orthogonal() * 44.0
		var a := p + n
		var b := curve.sample_baked(minf(d + 90.0, length)) + n
		if _free(a, 30.0) and _free(b, 30.0) and not _near_spot(a, 50.0) and not _near_spot(b, 50.0):
			var wood := Color(0.42, 0.3, 0.18)
			for post: Vector2 in [a, (a + b) / 2.0, b]:
				draw_line(post + Vector2(0, 4), post + Vector2(0, -16), wood.darkened(0.2), 4.0, true)
			draw_line(a + Vector2(0, -12), b + Vector2(0, -12), wood, 3.0, true)
			draw_line(a + Vector2(0, -4), b + Vector2(0, -4), wood, 3.0, true)
		d += 260.0


func _tree(p: Vector2, s: float) -> void:
	ellipse(p + Vector2(10, 6) * s, Vector2(26, 8) * s, Color(0.15, 0.3, 0.1, 0.35))
	draw_rect(Rect2(p + Vector2(-3, -6) * s, Vector2(6, 10) * s), Color(0.32, 0.2, 0.12))
	for k in 3:
		var base := p.y - (6.0 + k * 16.0) * s
		var w := (24.0 - k * 6.0) * s
		var top := base - 26.0 * s
		draw_colored_polygon(PackedVector2Array([Vector2(p.x - w, base), Vector2(p.x + w, base), Vector2(p.x, top)]), Color(0.16, 0.42, 0.24))
		draw_colored_polygon(PackedVector2Array([Vector2(p.x - w * 0.5, base - 6.0 * s), Vector2(p.x, top), Vector2(p.x - w * 0.1, base - 3.0 * s)]),
			Color(0.24, 0.54, 0.3))


## Gelber Wanderwegweiser (wie er an jedem Wanderweg steht).
func _draw_sign(p: Vector2) -> void:
	draw_line(p + Vector2(0, 30), p + Vector2(0, -6), Color(0.6, 0.6, 0.62), 4.0, true)
	for k in 2:
		var y := -6.0 + k * 14.0
		var dir := 1.0 if k == 0 else -1.0
		var x0 := 2.0 if dir > 0.0 else -2.0
		var arrow := PackedVector2Array([p + Vector2(x0, y - 5), p + Vector2(x0 + dir * 40, y - 5), p + Vector2(x0 + dir * 47, y + 1),
			p + Vector2(x0 + dir * 40, y + 7), p + Vector2(x0, y + 7)])
		draw_colored_polygon(arrow, Color(1.15, 0.9, 0.1))
		draw_line(p + Vector2(x0 + dir * 8, y + 1), p + Vector2(x0 + dir * 32, y + 1), Color(0.15, 0.12, 0.1), 1.5, true)


## Holzbrunnen mit Wasser.
func _draw_trough() -> void:
	var c := TROUGH
	ellipse(c + Vector2(0, 22), Vector2(66, 12), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(c + Vector2(-56, -12), Vector2(112, 32)), Color(0.45, 0.3, 0.17))
	draw_rect(Rect2(c + Vector2(-50, -8), Vector2(100, 14)), Color(0.35, 0.6, 0.85))
	draw_line(c + Vector2(-46, -3), c + Vector2(30, -3), Color(0.8, 1.0, 1.3, 0.6), 1.5, true)
	draw_rect(Rect2(c + Vector2(40, -46), Vector2(10, 40)), Color(0.4, 0.27, 0.15))
	draw_line(c + Vector2(44, -38), c + Vector2(28, -36), Color(0.55, 0.55, 0.6), 3.0, true)
	draw_line(c + Vector2(28, -34), c + Vector2(26, -6), Color(0.6, 0.85, 1.3, 0.8), 2.0, true)


## Chalet: dunkles Holz, Steinsockel, rote Fensterläden, Geranien, weites Dach.
func _draw_chalet() -> void:
	var r := CHALET
	ellipse(r.get_center() + Vector2(0, 66), Vector2(96, 16), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(r.position + Vector2(0, 92), Vector2(r.size.x, 28)), Color(0.55, 0.55, 0.56))
	draw_rect(Rect2(r.position + Vector2(0, 40), Vector2(r.size.x, 54)), Color(0.45, 0.26, 0.13))
	for y in range(int(r.position.y) + 46, int(r.position.y) + 92, 10):
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), Color(0.36, 0.2, 0.1), 1.5)
	for k in 2:
		var win := Rect2(r.position + Vector2(22 + k * 70, 54), Vector2(30, 24))
		draw_rect(win, Color(1.6, 1.25, 0.65))
		draw_line(Vector2(win.get_center().x, win.position.y), Vector2(win.get_center().x, win.end.y), Color(0.3, 0.17, 0.08), 2.0)
		for side: float in [-1.0, 1.0]:
			var sh := Rect2(Vector2(win.get_center().x + side * 23 - 6, win.position.y), Vector2(12, 24))
			draw_rect(sh, Color(0.75, 0.1, 0.12))
			draw_line(sh.position + Vector2(6, 3), sh.position + Vector2(6, 21), Color(0.95, 0.9, 0.9), 1.5)
		# Blumenkasten mit Geranien
		draw_rect(Rect2(win.position + Vector2(-4, 24), Vector2(38, 7)), Color(0.4, 0.22, 0.1))
		for j in 5:
			draw_circle(win.position + Vector2(1 + j * 7, 22), 3.2, Color(1.4, 0.15, 0.2), true, -1.0, true)
	# Dach
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(-22, 46), r.position + Vector2(r.size.x / 2.0, -6),
		r.position + Vector2(r.size.x + 22, 46)]), Color(0.3, 0.18, 0.1))
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(-16, 42), r.position + Vector2(r.size.x / 2.0, 0),
		r.position + Vector2(r.size.x + 16, 42), r.position + Vector2(r.size.x + 10, 46), r.position + Vector2(-10, 46)]), Color(0.38, 0.24, 0.14))


func _draw_anim() -> void:
	# Fahnenmast mit wehender Schweizerfahne
	anim.draw_line(POLE + Vector2(0, 10), POLE + Vector2(0, -120), Color(0.85, 0.85, 0.88), 3.0, true)
	anim.draw_circle(POLE + Vector2(0, -122), 3.0, Color(1.6, 1.3, 0.5), true, -1.0, true)
	var flag := PackedVector2Array()
	var size := 44.0
	var top := POLE + Vector2(1, -118)
	for i in 7:
		var u := i / 6.0
		flag.append(top + Vector2(u * size, sin(t * 4.0 - u * 3.0) * 4.0 * u))
	for i in 7:
		var u := 1.0 - i / 6.0
		flag.append(top + Vector2(u * size, size + sin(t * 4.0 - u * 3.0) * 4.0 * u))
	anim.draw_colored_polygon(flag, Color(0.85, 0.08, 0.1))
	var c := top + Vector2(size * 0.5, size * 0.5 + sin(t * 4.0 - 1.5) * 2.0)
	anim.draw_rect(Rect2(c - Vector2(5, 15), Vector2(10, 30)), Color(1.0, 1.0, 1.0))
	anim.draw_rect(Rect2(c - Vector2(15, 5), Vector2(30, 10)), Color(1.0, 1.0, 1.0))
