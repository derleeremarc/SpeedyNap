extends MapBackground
## Burghof im Mittelalter: oben die Burgmauer mit Zinnen und zwei runden Ecktürmen, links das
## Burgtor, ein Pflasterweg, ein Brunnen, Heuballen, eine Zielscheibe und ein gestreiftes
## Turnierzelt. Fahnen wehen und Fackeln flackern (jedes Bild neu gezeichnet).

const GRASS := Color(0.42, 0.5, 0.32)
const STONE := Color(0.58, 0.56, 0.52)
const WALL_Y := 34.0   ## Unterkante der Mauer
const BANNERS := [150.0, 470.0, 830.0, 1110.0]
const TORCHES := [300.0, 560.0, 980.0, 1200.0]
const WELL := Vector2(620, 432)
const TENT := Vector2(1236, 668)
const TARGET := Vector2(42, 300)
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
	return not blocked(p, margin, [Rect2(-700, -500, 2700, 500 + WALL_Y + 40), Rect2(WELL - Vector2(60, 60), Vector2(120, 120)),
		Rect2(TENT - Vector2(80, 80), Vector2(200, 160)), Rect2(TARGET - Vector2(50, 50), Vector2(100, 100)),
		Rect2(-700, 470, 740, 190)])


func _draw() -> void:
	rng.seed = 1291
	draw_rect(Rect2(-700, -500, 2700, 1700), GRASS)
	for i in 45:
		var p := Vector2(rng.randf_range(-300, 1600), rng.randf_range(0, 900))
		ellipse(p, Vector2(rng.randf_range(60, 150), rng.randf_range(25, 55)),
			Color(0.5, 0.44, 0.3, 0.4).lerp(Color(0.36, 0.48, 0.28, 0.5), rng.randf()), rng.randf_range(-0.3, 0.3))
	for i in 160:
		var p := Vector2(rng.randf_range(-60, 1340), rng.randf_range(WALL_Y + 20, 760))
		if _free(p, 40.0):
			for k in 3:
				draw_line(p, p + Vector2(-3 + k * 3, -6 - k % 2 * 2), Color(0.3, 0.42, 0.22), 1.5)
	# Pflasterweg
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.34, 0.32, 0.3), 68.0, true)
	draw_polyline(pts, Color(0.5, 0.48, 0.45), 58.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		var off := 0.0 if int(d / 15.0) % 2 == 0 else 7.0
		for k in 4:
			var s := p + n * (-21.0 + k * 14.0 + off - 3.5)
			if absf(-21.0 + k * 14.0 + off - 3.5) < 25.0:
				ellipse(s, Vector2(6.5, 5.5), STONE.lerp(Color(0.68, 0.66, 0.62), rng.randf()), rng.randf_range(-0.4, 0.4))
		d += 15.0
	# Heuballen, Fässer, Blumen
	for i in 40:
		var p := Vector2(rng.randf_range(40, 1240), rng.randf_range(WALL_Y + 60, 700))
		if not _free(p, 60.0):
			continue
		if i % 2 == 0:
			_hay(p)
		else:
			for k in 5:
				draw_circle(p + Vector2(rng.randf_range(-16, 16), rng.randf_range(-10, 10)), 3.0,
					[Color(1.0, 0.85, 0.3), Color(0.95, 0.4, 0.5), Color(0.8, 0.8, 1.0)][k % 3], true, -1.0, true)
	_draw_well()
	_draw_target()
	_draw_tent()
	_draw_wall()
	_draw_gate()


func _hay(c: Vector2) -> void:
	ellipse(c + Vector2(5, 14), Vector2(30, 9), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(c - Vector2(26, 16), Vector2(52, 30)), Color(0.85, 0.72, 0.32))
	for k in 6:
		draw_line(c + Vector2(-24 + k * 9, -14), c + Vector2(-22 + k * 9, 12), Color(0.7, 0.56, 0.22), 1.5)
	for y: float in [-6.0, 6.0]:
		draw_line(c + Vector2(-26, y), c + Vector2(26, y), Color(0.55, 0.35, 0.18), 2.0)


## Burgmauer mit Quadern, Schiessscharten und Zinnen, zwei runde Ecktürme mit Kegeldach.
func _draw_wall() -> void:
	draw_rect(Rect2(-700, -500, 2700, 500 + WALL_Y), STONE.darkened(0.1))
	for y in range(int(WALL_Y) - 18, -60, -18):
		var off := 0 if int(y / 18.0) % 2 == 0 else 20
		for x in range(-60 + off, 1400, 40):
			draw_rect(Rect2(x + 1, y + 1, 38, 16), STONE.lerp(Color(0.5, 0.48, 0.45), rng.randf()))
	draw_rect(Rect2(-700, WALL_Y - 4, 2700, 6), STONE.darkened(0.35))
	for x in range(40, 1280, 120):
		draw_rect(Rect2(x, WALL_Y - 26, 6, 18), Color(0.12, 0.1, 0.1))
	for c: Vector2 in [Vector2(-10, 10), Vector2(1290, 10)]:
		ellipse(c + Vector2(10, 60), Vector2(70, 18), Color(0, 0, 0, 0.3))
		draw_rect(Rect2(c.x - 60, c.y - 80, 120, 140), STONE.darkened(0.05))
		ellipse(c + Vector2(0, 60), Vector2(60, 16), STONE.darkened(0.05))
		for k in 4:
			draw_line(Vector2(c.x - 60, c.y - 40 + k * 22), Vector2(c.x + 60, c.y - 40 + k * 22), STONE.darkened(0.3), 1.5)
		draw_rect(Rect2(c.x - 5, c.y - 10, 10, 26), Color(0.12, 0.1, 0.1))
		draw_colored_polygon(PackedVector2Array([c + Vector2(-70, -80), c + Vector2(70, -80), c + Vector2(0, -200)]), Color(0.62, 0.15, 0.15))


func _draw_gate() -> void:
	# Torbogen links, durch den der Weg in den Hof führt
	var c := Vector2(14, 560)
	draw_rect(Rect2(c.x - 70, c.y - 90, 70, 180), STONE.darkened(0.12))
	for k in 6:
		draw_line(Vector2(c.x - 70, c.y - 80 + k * 30), Vector2(c.x, c.y - 80 + k * 30), STONE.darkened(0.35), 1.5)
	draw_rect(Rect2(c.x - 10, c.y - 92, 22, 184), STONE.darkened(0.25))
	for y: float in [-86.0, 86.0]:
		draw_circle(c + Vector2(0, y), 14.0, STONE.darkened(0.2), true, -1.0, true)


func _draw_well() -> void:
	var c := WELL
	ellipse(c + Vector2(6, 26), Vector2(40, 12), Color(0, 0, 0, 0.3))
	draw_circle(c, 32.0, STONE.darkened(0.15), true, -1.0, true)
	draw_circle(c, 22.0, Color(0.12, 0.22, 0.3), true, -1.0, true)
	for k in 12:
		var a := k * TAU / 12.0
		draw_line(c + Vector2.from_angle(a) * 22.0, c + Vector2.from_angle(a) * 32.0, STONE.darkened(0.35), 1.5)
	for side: float in [-1.0, 1.0]:
		draw_rect(Rect2(c.x + side * 30 - 3, c.y - 46, 6, 40), Color(0.45, 0.3, 0.16))
	draw_line(c + Vector2(-34, -44), c + Vector2(34, -44), Color(0.45, 0.3, 0.16), 5.0)
	draw_line(c + Vector2(0, -44), c + Vector2(0, -12), Color(0.6, 0.5, 0.35), 1.5)
	draw_rect(Rect2(c.x - 6, c.y - 14, 12, 10), Color(0.5, 0.33, 0.17))


func _draw_target() -> void:
	var c := TARGET
	ellipse(c + Vector2(6, 34), Vector2(30, 8), Color(0, 0, 0, 0.3))
	for side: float in [-1.0, 1.0]:
		draw_line(c + Vector2(side * 14, 0), c + Vector2(side * 24, 34), Color(0.45, 0.3, 0.16), 4.0)
	var cols := [Color(0.95, 0.95, 0.9), Color(0.2, 0.2, 0.25), Color(0.3, 0.5, 0.95), Color(0.9, 0.2, 0.2), Color(1.2, 0.95, 0.3)]
	for k in 5:
		draw_circle(c, 28.0 - k * 5.5, cols[k], true, -1.0, true)
	draw_line(c + Vector2(4, -3), c + Vector2(24, -14), Color(0.5, 0.35, 0.18), 2.0)
	draw_colored_polygon(PackedVector2Array([c + Vector2(22, -16), c + Vector2(30, -18), c + Vector2(26, -10)]), Color(0.95, 0.95, 0.95))


## Gestreiftes Turnierzelt mit Wimpel.
func _draw_tent() -> void:
	var c := TENT
	ellipse(c + Vector2(10, 44), Vector2(70, 14), Color(0, 0, 0, 0.3))
	for k in 8:
		var x0 := c.x - 60 + k * 15.0
		draw_colored_polygon(PackedVector2Array([Vector2(c.x, c.y - 70), Vector2(x0, c.y + 40), Vector2(x0 + 15, c.y + 40)]),
			Color(0.2, 0.3, 0.75) if k % 2 == 0 else Color(1.3, 1.05, 0.35))
	draw_colored_polygon(PackedVector2Array([Vector2(c.x - 10, c.y + 40), Vector2(c.x, c.y - 4), Vector2(c.x + 10, c.y + 40)]), Color(0.12, 0.1, 0.12))
	draw_line(Vector2(c.x, c.y - 70), Vector2(c.x, c.y - 96), Color(0.45, 0.3, 0.16), 3.0)


func _draw_anim() -> void:
	# Fahnen an der Mauer wiegen sich im Wind
	for i in BANNERS.size():
		var x: float = BANNERS[i]
		var col := Color(0.7, 0.1, 0.12) if i % 2 == 0 else Color(0.18, 0.28, 0.7)
		var sway := sin(t * 1.6 + i) * 4.0
		var top := Vector2(x, WALL_Y - 30)
		var poly := PackedVector2Array([top + Vector2(-16, 0), top + Vector2(16, 0), top + Vector2(16 + sway, 58),
			top + Vector2(sway, 70), top + Vector2(-16 + sway, 58)])
		anim.draw_colored_polygon(poly, col)
		anim.draw_line(top + Vector2(-20, 0), top + Vector2(20, 0), Color(0.4, 0.28, 0.14), 4.0)
		# goldene Pfote als Wappen
		var m := top + Vector2(sway * 0.6, 30)
		DrawUtil.disc(anim, m + Vector2(0, 3), Vector2(5, 4.2), Color(1.4, 1.05, 0.35))
		for p: Vector2 in [Vector2(-5, -3), Vector2(0, -6), Vector2(5, -3)]:
			DrawUtil.dot(anim, m + p, 2.0, Color(1.4, 1.05, 0.35))
	# Fackeln flackern
	for i in TORCHES.size():
		var p := Vector2(TORCHES[i], WALL_Y - 22)
		anim.draw_line(p, p + Vector2(0, 18), Color(0.35, 0.22, 0.1), 4.0)
		var f := 1.0 + sin(t * 17.0 + i * 2.1) * 0.15 + sin(t * 9.0 + i) * 0.1
		DrawUtil.disc(anim, p + Vector2(0, -6), Vector2(16, 18) * f, Color(2.0, 1.0, 0.3, 0.18))
		DrawUtil.disc(anim, p + Vector2(0, -6), Vector2(5, 9) * f, Color(2.6, 1.3, 0.35))
		DrawUtil.disc(anim, p + Vector2(0, -4), Vector2(2.5, 5) * f, Color(2.8, 2.4, 1.2))
