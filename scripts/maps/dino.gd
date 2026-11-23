extends MapBackground
## Urzeit-Tal: dampfender Vulkan, Farne, Palmfarne, Knochen, ein Dino-Gelege
## und Fussspuren auf dem Trampelpfad.

const VOLCANO := Vector2(1180, 60)
var t := 0.0
var anim: Node2D   ## Lava und Rauch werden jedes Bild neu gezeichnet


func _ready() -> void:
	anim = Node2D.new()
	add_child(anim)
	anim.draw.connect(_draw_anim)


func _process(delta: float) -> void:
	t += delta
	anim.queue_redraw()


func _draw() -> void:
	rng.seed = 65
	draw_rect(Rect2(-700, -500, 2700, 1700), Color(0.27, 0.33, 0.17))
	for i in 60:
		var p := Vector2(rng.randf_range(-400, 1700), rng.randf_range(-250, 950))
		ellipse(p, Vector2(rng.randf_range(50, 150), rng.randf_range(30, 80)), Color(0.33, 0.37, 0.18, 0.5), rng.randf() * PI)
	for i in 30:
		var p := Vector2(rng.randf_range(-400, 1700), rng.randf_range(-250, 950))
		ellipse(p, Vector2(rng.randf_range(40, 100), rng.randf_range(20, 50)), Color(0.33, 0.24, 0.14, 0.45), rng.randf() * PI)

	# Vulkan oben rechts (unter dem HUD und hinter allem)
	draw_colored_polygon(PackedVector2Array([VOLCANO + Vector2(-260, 10), VOLCANO + Vector2(-50, -150), VOLCANO + Vector2(50, -150),
		VOLCANO + Vector2(260, 10)]), Color(0.27, 0.2, 0.18))
	draw_colored_polygon(PackedVector2Array([VOLCANO + Vector2(-60, -150), VOLCANO + Vector2(-10, -70), VOLCANO + Vector2(10, -110),
		VOLCANO + Vector2(30, -60), VOLCANO + Vector2(60, -150)]), Color(1.6, 0.5, 0.15))

	# Trampelpfad mit Fussspuren
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.25, 0.18, 0.1), 70.0, true)
	draw_polyline(pts, Color(0.47, 0.36, 0.22), 58.0, true)
	var length := curve.get_baked_length()
	var d := 30.0
	var side := 1.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var dir := (q - p).normalized()
		var c := p + dir.orthogonal() * 10.0 * side
		var col := Color(0.36, 0.27, 0.16)
		for a: float in [-0.5, 0.0, 0.5]:
			draw_line(c, c + dir.rotated(a) * 11.0, col, 3.5, true)
		draw_circle(c - dir * 2.0, 4.0, col, true, -1.0, true)
		side = -side
		d += 46.0
	for i in 200:
		var along := curve.sample_baked(rng.randf() * length)
		draw_circle(along + Vector2(rng.randf_range(-24, 24), rng.randf_range(-24, 24)), rng.randf_range(1.5, 3.0), Color(0.55, 0.44, 0.3, 0.7), true, -1.0, true)

	# Knochen und Steine
	for i in 10:
		var p := Vector2(rng.randf_range(0, 1280), rng.randf_range(80, 710))
		if blocked(p, 60.0):
			continue
		if i % 2 == 0:
			var a := rng.randf() * PI
			var h := Vector2.from_angle(a) * 12.0
			draw_line(p - h, p + h, Color(0.9, 0.86, 0.75), 5.0, true)
			for e: Vector2 in [p - h, p + h]:
				draw_circle(e + h.orthogonal().normalized() * 3.0, 4.0, Color(0.9, 0.86, 0.75), true, -1.0, true)
				draw_circle(e - h.orthogonal().normalized() * 3.0, 4.0, Color(0.9, 0.86, 0.75), true, -1.0, true)
		else:
			ellipse(p, Vector2(18, 11), Color(0.36, 0.34, 0.3))
			ellipse(p + Vector2(-3, -3), Vector2(10, 5), Color(0.48, 0.45, 0.4))

	# Gelege mit gefleckten Eiern
	var nest := Vector2(60, 640)
	if not blocked(nest, 50.0):
		ellipse(nest, Vector2(44, 22), Color(0.4, 0.3, 0.16))
		ellipse(nest, Vector2(34, 15), Color(0.28, 0.2, 0.1))
		for k in 3:
			var e := nest + Vector2(-14 + k * 14, -4 + (k % 2) * 4)
			ellipse(e, Vector2(9, 12), Color(0.88, 0.86, 0.72))
			draw_circle(e + Vector2(-2, -3), 2.0, Color(0.5, 0.6, 0.35), true, -1.0, true)
			draw_circle(e + Vector2(3, 3), 1.6, Color(0.5, 0.6, 0.35), true, -1.0, true)

	# Farne und Palmfarne
	var plants: Array = []
	for i in 60:
		var p := Vector2(rng.randf_range(-60, 1340), rng.randf_range(60, 760))
		if blocked(p, 62.0):
			continue
		plants.append([p, rng.randf_range(0.7, 1.3), rng.randi() % 3])
	plants.sort_custom(func(a, b): return a[0].y < b[0].y)
	for pl in plants:
		if pl[2] == 0:
			_cycad(pl[0], pl[1])
		else:
			_fern(pl[0], pl[1])


func _fern(p: Vector2, s: float) -> void:
	ellipse(p + Vector2(0, 4) * s, Vector2(22, 7) * s, Color(0, 0, 0, 0.25))
	for k in 7:
		var a := -PI / 2.0 + (k - 3) * 0.42
		var tip := p + Vector2.from_angle(a) * 30.0 * s
		var col := Color(0.16, 0.38, 0.14).lerp(Color(0.3, 0.5, 0.18), k / 6.0)
		draw_line(p, tip, col, 2.0, true)
		for j in 5:
			var b := p.lerp(tip, 0.2 + j * 0.16)
			var leaf := Vector2.from_angle(a + 1.2) * (7.0 - j) * s
			draw_line(b, b + leaf, col, 2.5, true)
			draw_line(b, b - leaf.reflect(Vector2.from_angle(a)), col, 2.5, true)


func _cycad(p: Vector2, s: float) -> void:
	ellipse(p + Vector2(8, 6) * s, Vector2(30, 9) * s, Color(0, 0, 0, 0.25))
	draw_line(p, p + Vector2(0, -30) * s, Color(0.4, 0.28, 0.16), 9.0 * s, true)
	for k in 4:
		draw_line(p + Vector2(-4, -6 - k * 7) * s, p + Vector2(4, -9 - k * 7) * s, Color(0.3, 0.2, 0.1), 2.0, true)
	var top := p + Vector2(0, -32) * s
	for k in 8:
		var a := -PI + k * PI / 7.0
		var tip := top + Vector2(cos(a) * 34.0, sin(a) * 18.0 + 8.0) * s
		draw_line(top, tip, Color(0.18, 0.42, 0.18), 5.0 * s, true)
		draw_line(top, top.lerp(tip, 0.7), Color(0.26, 0.52, 0.22), 2.0 * s, true)


func _draw_anim() -> void:
	# Lava glüht im Krater, Rauch steigt auf
	var glow_k := 0.75 + 0.25 * sin(t * 2.3)
	anim.draw_texture_rect(Fx.dot_texture(), Rect2(VOLCANO + Vector2(-110, -200), Vector2(220, 150)), false, Color(1.6, 0.6, 0.2, 0.4 * glow_k))
	for i in 7:
		var k := fposmod(t * 0.12 + i / 7.0, 1.0)
		var p := VOLCANO + Vector2(sin(k * 4.0 + i * 1.3) * 18.0 - k * 60.0, -150 - k * 120.0)
		anim.draw_circle(p, 14.0 + k * 26.0, Color(0.35, 0.3, 0.3, 0.45 * (1.0 - k)), true, -1.0, true)
