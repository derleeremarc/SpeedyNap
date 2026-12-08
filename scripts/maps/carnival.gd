extends MapBackground
## Karneval in Brasilien: Gehweg mit geschwungenem Wellenmosaik, die Umzugsstrasse als Weg
## mit gelben Randlinien, Trommeln, bunte Federn, Palmen und Luftschlangen.
## Bewegt: Wimpelketten flattern, Luftballons tanzen, Konfetti liegt überall.

const GROUND := Color(0.95, 0.9, 0.8)
const WAVE := Color(0.22, 0.2, 0.22)
const FLAG_COLS := [Color(0.1, 0.65, 0.3), Color(1.0, 0.85, 0.1), Color(0.15, 0.35, 0.85), Color(0.95, 0.3, 0.35), Color(0.95, 0.5, 0.9)]
const BALLOONS := [Vector2(1230, 60), Vector2(40, 690), Vector2(640, 700)]
var t := 0.0
var anim: Node2D


func _ready() -> void:
	anim = Node2D.new()
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(anim)
	anim.draw.connect(_draw_anim)


func _process(delta: float) -> void:
	t += delta
	anim.queue_redraw()


func _free(p: Vector2, margin: float) -> bool:
	for s in spot_positions:
		if p.distance_to(s) < margin + 30.0:
			return false
	return not blocked(p, margin)


func _draw() -> void:
	rng.seed = 2024
	draw_rect(Rect2(-700, -500, 2700, 1700), GROUND)
	# Wellenmosaik: dunkle Wellenbänder quer über den Gehweg
	var y := -300.0
	while y < 1000.0:
		var top := PackedVector2Array()
		var bottom := PackedVector2Array()
		var x := -400.0
		while x <= 1700.0:
			top.append(Vector2(x, y + sin(x * 0.02) * 22.0))
			bottom.append(Vector2(x, y + 26.0 + sin(x * 0.02) * 22.0))
			x += 16.0
		bottom.reverse()
		top.append_array(bottom)
		draw_colored_polygon(top, Color(WAVE.r, WAVE.g, WAVE.b, 0.22))
		y += 64.0
	# Mosaiksteinchen-Fugen
	for i in 700:
		var p := Vector2(rng.randf_range(-300, 1600), rng.randf_range(-200, 900))
		draw_circle(p, 1.0, Color(0.6, 0.58, 0.55, 0.35), true, -1.0, true)
	_draw_street()
	# Konfetti und Luftschlangen am Boden
	for i in 260:
		var p := Vector2(rng.randf_range(0, 1280), rng.randf_range(0, 720))
		var col: Color = FLAG_COLS[rng.randi() % FLAG_COLS.size()]
		var pts := PackedVector2Array()
		var rot := rng.randf() * TAU
		for v: Vector2 in [Vector2(-3, -2), Vector2(3, -2), Vector2(3, 2), Vector2(-3, 2)]:
			pts.append(p + v.rotated(rot))
		draw_colored_polygon(pts, col)
	for i in 14:
		var p := Vector2(rng.randf_range(0, 1280), rng.randf_range(0, 720))
		if not _free(p, 30.0):
			continue
		var col: Color = FLAG_COLS[rng.randi() % FLAG_COLS.size()]
		var pts := PackedVector2Array()
		var dir := Vector2.from_angle(rng.randf() * TAU)
		for k in 12:
			pts.append(p + dir * k * 6.0 + dir.orthogonal() * sin(k * 1.3) * 6.0)
		draw_polyline(pts, col, 2.5, true)
	# Trommeln, Federn und Palmen
	var placed := 0
	for i in 90:
		if placed >= 8:
			break
		var p := Vector2(rng.randf_range(40, 1240), rng.randf_range(60, 715))
		if not _free(p, 56.0):
			continue
		match placed % 3:
			0: _drum(p)
			1: _feathers(p)
			2: _palm(p)
		placed += 1


## Umzugsstrasse: Asphalt mit gelben Randlinien.
func _draw_street() -> void:
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0, 0, 0, 0.18), 76.0, true)
	draw_polyline(pts, Color(0.95, 0.8, 0.15), 70.0, true)
	draw_polyline(pts, Color(0.4, 0.38, 0.42), 62.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var a := curve.sample_baked(d)
		var b := curve.sample_baked(minf(d + 14.0, length))
		draw_line(a, b, Color(0.95, 0.95, 0.95, 0.8), 2.5, true)
		d += 32.0


func _drum(c: Vector2) -> void:
	ellipse(c + Vector2(6, 22), Vector2(30, 9), Color(0, 0, 0, 0.2))
	var col: Color = FLAG_COLS[rng.randi() % 3]
	draw_rect(Rect2(c + Vector2(-24, -10), Vector2(48, 32)), col)
	for k in 5:
		draw_line(c + Vector2(-24 + k * 12, -10), c + Vector2(-18 + k * 12, 22), Color(0.95, 0.95, 0.9), 1.5, true)
	ellipse(c + Vector2(0, -10), Vector2(24, 8), Color(0.95, 0.92, 0.85))
	ellipse(c + Vector2(0, 22), Vector2(24, 6), col.darkened(0.3))
	draw_line(c + Vector2(10, -16), c + Vector2(34, -34), Color(0.6, 0.45, 0.3), 3.0, true)
	draw_circle(c + Vector2(34, -34), 4.0, Color(0.95, 0.95, 0.9), true, -1.0, true)


func _feathers(c: Vector2) -> void:
	for k in 5:
		var a := -PI * 0.5 + (k - 2) * 0.35
		var tip := c + Vector2.from_angle(a) * rng.randf_range(34, 46)
		var col: Color = FLAG_COLS[(k + rng.randi()) % FLAG_COLS.size()]
		var n := (tip - c).normalized().orthogonal()
		draw_colored_polygon(PackedVector2Array([c, c.lerp(tip, 0.5) + n * 7.0, tip, c.lerp(tip, 0.5) - n * 7.0]), col)
		draw_line(c, tip, col.darkened(0.3), 1.0, true)
	draw_circle(c, 5.0, Color(1.6, 1.3, 0.4), true, -1.0, true)


func _palm(c: Vector2) -> void:
	ellipse(c + Vector2(20, 30), Vector2(60, 20), Color(0, 0, 0, 0.16))
	var top := c + Vector2(-10, -46)
	draw_line(c, top, Color(0.55, 0.4, 0.25), 9.0, true)
	for k in 6:
		var a := k * TAU / 6.0 + 0.2
		var tip := top + Vector2.from_angle(a) * 46.0 + Vector2(0, 8)
		var mid := top.lerp(tip, 0.5) + Vector2.from_angle(a).orthogonal() * 6.0
		draw_polyline(PackedVector2Array([top, mid, tip]), Color(0.15, 0.55, 0.25), 7.0, true)
		draw_polyline(PackedVector2Array([top, mid, tip]), Color(0.3, 0.7, 0.3), 3.0, true)


func _draw_anim() -> void:
	# Wimpelketten über der Strasse
	for row in 2:
		var a := Vector2(-40, 12 + row * 26)
		var b := Vector2(1320, 30 + row * 18)
		var sag := 22.0 + sin(t * 1.3 + row) * 3.0
		var n := 30
		for i in n:
			var u0 := float(i) / n
			var u1 := float(i + 1) / n
			var p0 := a.lerp(b, u0) + Vector2(0, sin(u0 * PI) * sag)
			var p1 := a.lerp(b, u1) + Vector2(0, sin(u1 * PI) * sag)
			anim.draw_line(p0, p1, Color(0.3, 0.25, 0.2), 1.2, true)
			var mid := p0.lerp(p1, 0.5)
			var flap := sin(t * 5.0 + i * 0.8 + row) * 4.0
			anim.draw_colored_polygon(PackedVector2Array([p0, p1, mid + Vector2(flap, 18)]), FLAG_COLS[(i + row * 2) % FLAG_COLS.size()])
	# Luftballons tanzen an ihren Schnüren
	for k in BALLOONS.size():
		var base: Vector2 = BALLOONS[k]
		for j in 3:
			var p := base + Vector2(-16 + j * 16 + sin(t * 1.5 + j + k) * 6.0, -40 - j % 2 * 10 + sin(t * 2.0 + j * 1.7) * 4.0)
			anim.draw_line(base, p + Vector2(0, 14), Color(0.3, 0.3, 0.3, 0.6), 1.0, true)
			anim.draw_colored_polygon(DrawUtil.ellipse(p, Vector2(11, 14)), FLAG_COLS[(j + k) % FLAG_COLS.size()])
			anim.draw_circle(p + Vector2(-4, -5), 2.5, Color(1.4, 1.4, 1.4, 0.6), true, -1.0, true)
