extends MapBackground
## Oktoberfest: Festwiese mit Kiesweg, ein blau-weiss gestreiftes Bierzelt, Festbänke mit
## Masskrügen, ein Lebkuchenherz-Stand, Brezeln im Gras und blau-weisse Wimpelketten.
## Das Riesenrad dreht sich und die Lämpchen am Zelt blinken (jedes Bild neu gezeichnet).

const GROUND := Color(0.6, 0.58, 0.42)
const TENT := Rect2(340, -28, 230, 172)
const STAND := Rect2(-10, 590, 160, 120)
const WHEEL := Vector2(1190, 132)
const WHEEL_R := 80.0
const BLUE := Color(0.3, 0.55, 0.95)
const WHITE := Color(0.97, 0.97, 1.0)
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
	return not blocked(p, margin, [TENT.grow(20), STAND.grow(20), Rect2(WHEEL - Vector2(110, 110), Vector2(220, 260))])


func _draw() -> void:
	rng.seed = 1810
	draw_rect(Rect2(-700, -500, 2700, 1700), GROUND)
	# zertrampelte Wiese: helle Sandflecken und Grasbüschel
	for i in 50:
		var p := Vector2(rng.randf_range(-300, 1600), rng.randf_range(-200, 900))
		ellipse(p, Vector2(rng.randf_range(60, 160), rng.randf_range(25, 60)),
			Color(0.66, 0.63, 0.47, 0.5).lerp(Color(0.5, 0.56, 0.34, 0.5), rng.randf()), rng.randf_range(-0.3, 0.3))
	for i in 140:
		var p := Vector2(rng.randf_range(-60, 1340), rng.randf_range(20, 760))
		if not _free(p, 40.0):
			continue
		for k in 3:
			draw_line(p, p + Vector2(-3 + k * 3, -6 - k % 2 * 2), Color(0.38, 0.52, 0.25), 1.5)
	# Kiesweg
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.5, 0.45, 0.35), 66.0, true)
	draw_polyline(pts, Color(0.78, 0.72, 0.6), 56.0, true)
	var length := curve.get_baked_length()
	for i in 420:
		var p := curve.sample_baked(rng.randf() * length) + Vector2(rng.randf_range(-24, 24), rng.randf_range(-24, 24))
		if curve.get_closest_point(p).distance_to(p) < 26.0:
			draw_circle(p, rng.randf_range(1.2, 2.6), Color(0.66, 0.6, 0.5).lerp(Color(0.88, 0.84, 0.74), rng.randf()), true, -1.0, true)
	# Festbänke mit Masskrügen
	var placed := 0
	for i in 60:
		if placed >= 6:
			break
		var p := Vector2(rng.randf_range(40, 1240), rng.randf_range(80, 720))
		if not _free(p, 96.0):
			continue
		_bench(p)
		placed += 1
	# Brezeln im Gras
	for i in 30:
		var p := Vector2(rng.randf_range(0, 1280), rng.randf_range(60, 720))
		if _free(p, 50.0):
			_pretzel(p, rng.randf_range(0.8, 1.1), rng.randf_range(-0.5, 0.5))
	_draw_garland(Vector2(-30, 14), Vector2(330, 34), 28.0)
	_draw_garland(Vector2(580, 22), Vector2(1100, 30), 34.0)
	_draw_stand()
	_draw_tent()
	_draw_wheel_frame()


## Festbank: Tisch mit zwei Bänken, darauf ein paar Masskrüge und eine Brezel.
func _bench(c: Vector2) -> void:
	ellipse(c + Vector2(4, 30), Vector2(90, 14), Color(0, 0, 0, 0.22))
	for y: float in [-26.0, 26.0]:
		draw_rect(Rect2(c.x - 76, c.y + y - 5, 152, 10), Color(0.5, 0.33, 0.17))
	draw_rect(Rect2(c.x - 80, c.y - 16, 160, 32), Color(0.62, 0.43, 0.24))
	draw_line(c + Vector2(-80, -16), c + Vector2(80, -16), Color(0.72, 0.52, 0.3), 2.0)
	for k in 4:
		var m := c + Vector2(-58 + k * 36 + rng.randf_range(-6, 6), rng.randf_range(-6, 4))
		draw_rect(Rect2(m - Vector2(5, 6), Vector2(10, 13)), Color(0.92, 0.66, 0.2))
		ellipse(m + Vector2(0, -6), Vector2(6, 3), Color(0.98, 0.97, 0.92))
		draw_arc(m + Vector2(6, 0), 3.2, -PI / 2.0, PI / 2.0, 6, Color(0.85, 0.88, 0.9), 1.6, true)
	_pretzel(c + Vector2(60, 4), 0.7, 0.3)


func _pretzel(c: Vector2, s: float, rot: float) -> void:
	var col := Color(0.62, 0.34, 0.12)
	var pts := PackedVector2Array()
	for i in 25:
		var a := i / 24.0 * TAU
		pts.append(c + Vector2(sin(a) * 10.0, sin(2.0 * a) * 5.0 - cos(a) * 3.0).rotated(rot) * s)
	draw_polyline(pts, col, 3.6 * s, true)
	for k in 4:
		draw_circle(c + Vector2(-6 + k * 4, -2 + k % 2 * 3).rotated(rot) * s, 0.9, Color(1.0, 1.0, 1.0), true, -1.0, true)


## Wimpelkette mit blau-weissen Rauten.
func _draw_garland(a: Vector2, b: Vector2, sag: float) -> void:
	var n := int(a.distance_to(b) / 26.0)
	var prev := a
	for i in range(1, n + 1):
		var u := i / float(n)
		var p := a.lerp(b, u) + Vector2(0, sin(u * PI) * sag)
		draw_line(prev, p, Color(0.3, 0.25, 0.2), 1.5, true)
		var m := (prev + p) / 2.0
		draw_colored_polygon(PackedVector2Array([m + Vector2(-7, 0), m + Vector2(7, 0), m + Vector2(0, 14)]), BLUE if i % 2 == 0 else WHITE)
		prev = p


## Lebkuchenherz-Stand mit Holzdach und bunten Herzen.
func _draw_stand() -> void:
	var r := STAND
	ellipse(Vector2(r.get_center().x + 10, r.end.y), Vector2(90, 14), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(r.position.x, r.position.y + 40, r.size.x, r.size.y - 40), Color(0.6, 0.4, 0.22))
	draw_rect(Rect2(r.position.x, r.position.y + 40, r.size.x, 8), Color(0.45, 0.28, 0.14))
	# Dach rot-weiss gestreift
	for k in 8:
		draw_rect(Rect2(r.position.x - 6 + k * 21.5, r.position.y, 21.5, 34), Color(0.85, 0.15, 0.15) if k % 2 == 0 else WHITE)
	for k in 8:
		draw_colored_polygon(PackedVector2Array([Vector2(r.position.x - 6 + k * 21.5, r.position.y + 34),
			Vector2(r.position.x + 15.5 + k * 21.5, r.position.y + 34), Vector2(r.position.x + 4.75 + k * 21.5, r.position.y + 44)]),
			Color(0.85, 0.15, 0.15) if k % 2 == 0 else WHITE)
	var cols := [Color(0.85, 0.2, 0.25), Color(0.95, 0.75, 0.2), Color(0.3, 0.6, 0.9), Color(0.9, 0.4, 0.7)]
	for k in 5:
		_heart(Vector2(r.position.x + 20 + k * 30, r.position.y + 66 + (k % 2) * 8), 11.0, cols[k % cols.size()])


func _heart(c: Vector2, s: float, col: Color) -> void:
	var dark := Color(0.5, 0.3, 0.15)
	for pass_i in 2:
		var g := s + (2.0 if pass_i == 0 else 0.0)
		var cc: Color = dark if pass_i == 0 else col
		draw_circle(c + Vector2(-g * 0.45, -g * 0.2), g * 0.5, cc, true, -1.0, true)
		draw_circle(c + Vector2(g * 0.45, -g * 0.2), g * 0.5, cc, true, -1.0, true)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-g * 0.92, -g * 0.05), c + Vector2(g * 0.92, -g * 0.05), c + Vector2(0, g * 0.9)]), cc)
	draw_line(c + Vector2(-s * 0.4, -s * 0.15), c + Vector2(s * 0.4, -s * 0.15), Color(1.0, 1.0, 1.0), 1.2)


## Bierzelt: blau-weiss gestreiftes Dach mit Zacken, Holzfront, Eingang, Fahnen.
func _draw_tent() -> void:
	var r := TENT
	ellipse(Vector2(r.get_center().x + 14, r.end.y), Vector2(150, 18), Color(0, 0, 0, 0.3))
	draw_rect(Rect2(r.position.x + 10, r.position.y + 90, r.size.x - 20, r.size.y - 90), Color(0.9, 0.85, 0.72))
	for x in range(int(r.position.x) + 14, int(r.end.x) - 10, 30):
		draw_line(Vector2(x, r.position.y + 92), Vector2(x, r.end.y), Color(0.6, 0.42, 0.24), 3.0)
	draw_rect(Rect2(r.get_center().x - 30, r.position.y + 110, 60, 60), Color(0.2, 0.12, 0.08))
	draw_circle(Vector2(r.get_center().x, r.position.y + 110), 30.0, Color(0.2, 0.12, 0.08), true, -1.0, true)
	# Dach
	var top := r.position.y
	for k in 10:
		var x := r.position.x - 10 + k * 25.0
		draw_rect(Rect2(x, top, 25, 92), BLUE if k % 2 == 0 else WHITE)
		draw_colored_polygon(PackedVector2Array([Vector2(x, top + 92), Vector2(x + 25, top + 92), Vector2(x + 12.5, top + 106)]),
			BLUE if k % 2 == 0 else WHITE)
	draw_line(Vector2(r.position.x - 10, top + 92), Vector2(r.end.x + 10, top + 92), Color(0.2, 0.3, 0.6, 0.5), 2.0)
	# Lebkuchenherzen am Zelt
	_heart(Vector2(r.get_center().x - 70, r.position.y + 128), 12.0, Color(0.85, 0.2, 0.25))
	_heart(Vector2(r.get_center().x + 70, r.position.y + 128), 12.0, Color(0.95, 0.75, 0.2))


## Gestell des Riesenrads (das Rad selbst dreht sich in _draw_anim).
func _draw_wheel_frame() -> void:
	var c := WHEEL
	ellipse(c + Vector2(10, WHEEL_R + 60), Vector2(90, 14), Color(0, 0, 0, 0.3))
	for side: float in [-1.0, 1.0]:
		draw_line(c, c + Vector2(side * 50, WHEEL_R + 58), Color(0.85, 0.85, 0.9), 6.0, true)
	draw_rect(Rect2(c.x - 60, c.y + WHEEL_R + 52, 120, 12), Color(0.5, 0.35, 0.2))


func _draw_anim() -> void:
	# Riesenrad mit Gondeln (hängen immer senkrecht)
	var c := WHEEL
	var rot := t * 0.25
	anim.draw_arc(c, WHEEL_R, 0.0, TAU, 40, Color(0.95, 0.95, 1.0), 4.0, true)
	anim.draw_arc(c, WHEEL_R * 0.8, 0.0, TAU, 40, Color(0.85, 0.85, 0.92), 2.0, true)
	var cols := [Color(0.9, 0.2, 0.2), Color(0.3, 0.55, 0.95), Color(0.95, 0.8, 0.2), Color(0.3, 0.75, 0.4)]
	for i in 8:
		var a := rot + i * TAU / 8.0
		var p := c + Vector2.from_angle(a) * WHEEL_R
		anim.draw_line(c, p, Color(0.9, 0.9, 0.95), 2.0, true)
		anim.draw_line(p, p + Vector2(0, 10), Color(0.4, 0.4, 0.45), 1.5)
		DrawUtil.disc(anim, p + Vector2(0, 16), Vector2(10, 8), cols[i % cols.size()])
		DrawUtil.disc(anim, p + Vector2(0, 12), Vector2(10, 3), Color(1.0, 1.0, 1.0, 0.5))
	DrawUtil.dot(anim, c, 8.0, Color(0.7, 0.7, 0.75))
	# Lämpchen an Zelt und Rad blinken im Wechsel
	for k in 12:
		var on := int(t * 3.0 + k) % 3 != 0
		var p := Vector2(TENT.position.x - 4 + k * 21.5, TENT.position.y + 104 + (k % 2) * 4)
		DrawUtil.dot(anim, p, 3.0, Color(2.6, 2.1, 0.9) if on else Color(0.6, 0.5, 0.3))
	for k in 16:
		var a := rot + k * TAU / 16.0
		var on := int(t * 4.0 + k) % 2 == 0
		DrawUtil.dot(anim, c + Vector2.from_angle(a) * WHEEL_R, 2.6, Color(2.6, 1.6, 2.4) if on else Color(0.7, 0.5, 0.6))
