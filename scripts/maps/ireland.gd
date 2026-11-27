extends MapBackground
## Irland: sattgrüne Hügel mit Trockensteinmauern, ein Feldweg, Kleeblätter, ein keltisches
## Steinkreuz, eine Burgruine und ein Regenbogen, an dessen Ende ein Goldtopf steht.
## Nur die Nebelschwaden ziehen (werden jedes Bild neu gezeichnet).

const GRASS := Color(0.45, 0.68, 0.38)
const RUIN := Rect2(1180, 30, 130, 150)
const CROSS := Vector2(80, 640)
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
	return not blocked(p, margin, [RUIN.grow(30), Rect2(CROSS - Vector2(40, 90), Vector2(80, 110))])


func _near_spot(p: Vector2, dist: float) -> bool:
	for s in spot_positions:
		if p.distance_to(s) < dist:
			return true
	return p.distance_to(speedy_pos) < 110.0


func _draw() -> void:
	rng.seed = 353
	draw_rect(Rect2(-700, -500, 2700, 1700), GRASS)
	# Hügel in verschiedenen Grüntönen
	for i in 40:
		var p := Vector2(rng.randf_range(-400, 1700), rng.randf_range(-250, 950))
		ellipse(p, Vector2(rng.randf_range(120, 260), rng.randf_range(50, 110)),
			Color(0.38, 0.62, 0.32, 0.5).lerp(Color(0.55, 0.78, 0.42, 0.5), rng.randf()), rng.randf_range(-0.2, 0.2))
	_draw_rainbow()
	# Trockensteinmauern quer über die Felder
	for i in 7:
		var a := Vector2(rng.randf_range(-60, 1200), rng.randf_range(80, 740))
		var dir := Vector2.from_angle(rng.randf_range(-0.4, 0.4))
		for k in 14:
			var p := a + dir * k * 14.0 + Vector2(0, sin(k * 0.7) * 3.0)
			if not _free(p, 44.0) or _near_spot(p, 44.0):
				continue
			ellipse(p + Vector2(0, 4), Vector2(9, 4), Color(0, 0, 0, 0.18))
			ellipse(p, Vector2(8, 6), Color(0.56, 0.56, 0.58).lerp(Color(0.7, 0.7, 0.72), rng.randf()))
			ellipse(p + Vector2(4, -6), Vector2(6, 4.5), Color(0.62, 0.62, 0.64))
	# Feldweg mit Fahrspuren
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.36, 0.3, 0.2), 64.0, true)
	draw_polyline(pts, Color(0.58, 0.48, 0.32), 54.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		draw_line(p - n * 13.0, q - n * 13.0, Color(0.48, 0.39, 0.26), 6.0, true)
		draw_line(p + n * 13.0, q + n * 13.0, Color(0.48, 0.39, 0.26), 6.0, true)
		d += 2.0
	for i in 160:
		var p := curve.sample_baked(rng.randf() * length) + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3))
		draw_line(p, p + Vector2(0, -5), Color(0.38, 0.6, 0.3), 1.5)   # Gras in der Wegmitte
	# Kleeblätter
	for i in 90:
		var p := Vector2(rng.randf_range(-60, 1340), rng.randf_range(60, 760))
		if not _free(p, 40.0):
			continue
		for k in 3:
			draw_circle(p + Vector2.from_angle(-PI / 2.0 + k * TAU / 3.0) * 3.2, 3.0, Color(0.22, 0.55, 0.22), true, -1.0, true)
		draw_line(p, p + Vector2(1, 5), Color(0.2, 0.45, 0.2), 1.2)
	_draw_cross()
	_draw_ruin()


func _draw_rainbow() -> void:
	var c := Vector2(260, 330)
	var cols := [Color(1.0, 0.3, 0.3), Color(1.0, 0.62, 0.25), Color(1.0, 0.92, 0.35), Color(0.4, 0.85, 0.4),
		Color(0.35, 0.6, 1.0), Color(0.6, 0.4, 0.95)]
	for i in cols.size():
		var col: Color = cols[i]
		draw_arc(c, 330.0 - i * 9.0, PI * 1.02, PI * 1.6, 48, Color(col.r, col.g, col.b, 0.35), 9.0, true)
	# Goldtopf am Ende des Regenbogens
	var pot := c + Vector2.from_angle(PI * 1.02) * 305.0 + Vector2(10, 20)
	if not blocked(pot, 40.0):
		ellipse(pot + Vector2(0, 14), Vector2(26, 7), Color(0, 0, 0, 0.3))
		ellipse(pot, Vector2(22, 16), Color(0.1, 0.1, 0.12))
		ellipse(pot + Vector2(0, -12), Vector2(20, 6), Color(1.5, 1.15, 0.3))
		for k in 5:
			draw_circle(pot + Vector2(-12 + k * 6, -16 - (k % 2) * 3), 3.5, Color(1.7, 1.3, 0.35), true, -1.0, true)


## Keltisches Steinkreuz mit Ring.
func _draw_cross() -> void:
	var p := CROSS
	var stone := Color(0.62, 0.62, 0.6)
	ellipse(p + Vector2(8, 6), Vector2(30, 8), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(p + Vector2(-16, -6), Vector2(32, 12)), stone.darkened(0.2))
	draw_rect(Rect2(p + Vector2(-7, -70), Vector2(14, 66)), stone)
	draw_rect(Rect2(p + Vector2(-24, -58), Vector2(48, 12)), stone)
	draw_arc(p + Vector2(0, -52), 15.0, 0.0, TAU, 24, stone.darkened(0.1), 5.0, true)
	draw_line(p + Vector2(0, -66), p + Vector2(0, -10), stone.darkened(0.25), 1.5)
	draw_circle(p + Vector2(0, -52), 3.0, stone.darkened(0.3), true, -1.0, true)


## Burgruine: runder Turm mit Zinnen, einem Fenster und Efeu.
func _draw_ruin() -> void:
	var r := RUIN
	ellipse(Vector2(r.get_center().x + 10, r.end.y), Vector2(80, 16), Color(0, 0, 0, 0.25))
	draw_rect(r, Color(0.55, 0.54, 0.52))
	for y in range(int(r.position.y) + 14, int(r.end.y), 16):
		var off := 0 if int(y / 16.0) % 2 == 0 else 12
		for x in range(int(r.position.x) + off, int(r.end.x), 24):
			draw_rect(Rect2(x, y, 22, 14), Color(0.6, 0.59, 0.57).lerp(Color(0.5, 0.49, 0.47), rng.randf()))
	for k in 5:
		draw_rect(Rect2(r.position.x + k * 28, r.position.y - 14, 18, 16), Color(0.55, 0.54, 0.52))
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(52, 100), r.position + Vector2(52, 60), r.position + Vector2(65, 50),
		r.position + Vector2(78, 60), r.position + Vector2(78, 100)]), Color(0.14, 0.14, 0.16))
	for i in 18:
		draw_circle(r.position + Vector2(rng.randf_range(0, 50), rng.randf_range(40, 150)), rng.randf_range(4, 8), Color(0.2, 0.48, 0.22), true, -1.0, true)


func _draw_anim() -> void:
	# Nebelschwaden ziehen langsam über die Hügel
	for i in 6:
		var x := fposmod(t * (12.0 + i * 3.0) + i * 260.0, 1700.0) - 200.0
		var y := 120.0 + i * 110.0 + sin(t * 0.3 + i) * 20.0
		DrawUtil.disc(anim, Vector2(x, y), Vector2(170, 34), Color(1.0, 1.0, 1.05, 0.12))
		DrawUtil.disc(anim, Vector2(x + 90, y - 12), Vector2(110, 24), Color(1.0, 1.0, 1.05, 0.1))
