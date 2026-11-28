extends MapBackground
## Piratenschiff: Holzdeck mit Reling oben und unten, zwei Masten mit Tauwerk, Kanonen an
## der Reling, Fässer und Kisten, eine Ladeluke und das Steuerrad. Jenseits der Reling das Meer.
## Wellen, Totenkopfflagge und Steuerrad bewegen sich (jedes Bild neu gezeichnet).

const WOOD := Color(0.56, 0.39, 0.22)
const DECK_TOP := -6.0
const DECK_BOTTOM := 726.0
const MASTS := [Vector2(430, 560), Vector2(1090, 420)]
const CANNONS := [Vector2(110, 26), Vector2(610, 24), Vector2(1010, 26), Vector2(130, 694), Vector2(610, 698), Vector2(1010, 698)]
const HATCH := Rect2(724, 352, 72, 56)
const HELM := Vector2(1220, 92)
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
	var extra := [HATCH.grow(24), Rect2(HELM - Vector2(60, 60), Vector2(120, 120))]
	for m in MASTS:
		extra.append(Rect2(m - Vector2(50, 50), Vector2(100, 100)))
	for c in CANNONS:
		extra.append(Rect2(c - Vector2(45, 35), Vector2(90, 70)))
	return not blocked(p, margin, extra) and p.y > DECK_TOP + 40.0 and p.y < DECK_BOTTOM - 40.0


func _draw() -> void:
	rng.seed = 1717
	draw_rect(Rect2(-700, -500, 2700, 1700), Color(0.1, 0.25, 0.38))
	draw_planks(Rect2(-700, DECK_TOP, 2700, DECK_BOTTOM - DECK_TOP), WOOD, 34.0, 77)
	# Nägel in den Planken
	for i in 260:
		var p := Vector2(rng.randf_range(-60, 1340), rng.randf_range(DECK_TOP + 10, DECK_BOTTOM - 10))
		draw_circle(Vector2(p.x, floorf(p.y / 34.0) * 34.0 + 30.0), 1.3, WOOD.darkened(0.45), true, -1.0, true)
	# Laufsteg: eine Bahn quer gelegter, hellerer Bretter
	var pts := curve.get_baked_points()
	draw_polyline(pts, Color(0.3, 0.19, 0.1), 66.0, true)
	draw_polyline(pts, Color(0.72, 0.55, 0.34), 56.0, true)
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		draw_line(p - n * 27.0, p + n * 27.0, Color(0.55, 0.4, 0.24), 1.5)
		draw_circle(p - n * 21.0, 1.4, Color(0.3, 0.22, 0.15), true, -1.0, true)
		draw_circle(p + n * 21.0, 1.4, Color(0.3, 0.22, 0.15), true, -1.0, true)
		d += 18.0
	_draw_hatch()
	# Fässer, Kisten und Taurollen
	for i in 50:
		var p := Vector2(rng.randf_range(20, 1260), rng.randf_range(60, 680))
		if not _free(p, 64.0):
			continue
		match i % 3:
			0: _barrel(p)
			1: _crate(p)
			_: _rope_coil(p)
	for m in MASTS:
		_draw_mast(m)
	for c in CANNONS:
		_cannon(c, 1.0 if c.y > 360.0 else -1.0)
	_draw_rails()
	_draw_helm_base()


func _draw_rails() -> void:
	for y: float in [DECK_TOP, DECK_BOTTOM]:
		draw_rect(Rect2(-700, y - 10, 2700, 20), Color(0.33, 0.2, 0.1))
		draw_line(Vector2(-700, y - 10), Vector2(2000, y - 10), Color(0.45, 0.3, 0.16), 3.0)
		for x in range(-80, 1400, 40):
			draw_rect(Rect2(x, y - 7, 8, 14), Color(0.25, 0.15, 0.08))


func _draw_hatch() -> void:
	var r := HATCH
	draw_rect(r.grow(6), Color(0.35, 0.22, 0.11))
	draw_rect(r, Color(0.14, 0.1, 0.07))
	for k in range(1, 6):
		draw_line(Vector2(r.position.x + k * r.size.x / 6.0, r.position.y), Vector2(r.position.x + k * r.size.x / 6.0, r.end.y), Color(0.45, 0.3, 0.16), 3.0)
	for k in range(1, 4):
		draw_line(Vector2(r.position.x, r.position.y + k * r.size.y / 4.0), Vector2(r.end.x, r.position.y + k * r.size.y / 4.0), Color(0.45, 0.3, 0.16), 3.0)


func _barrel(c: Vector2) -> void:
	ellipse(c + Vector2(5, 6), Vector2(22, 20), Color(0, 0, 0, 0.3))
	draw_circle(c, 19.0, Color(0.5, 0.32, 0.16), true, -1.0, true)
	draw_arc(c, 19.0, 0.0, TAU, 24, Color(0.25, 0.25, 0.28), 3.0, true)
	draw_arc(c, 12.0, 0.0, TAU, 20, Color(0.25, 0.25, 0.28), 2.0, true)
	draw_circle(c, 4.0, Color(0.35, 0.22, 0.1), true, -1.0, true)


func _crate(c: Vector2) -> void:
	var r := Rect2(c - Vector2(20, 20), Vector2(40, 40))
	draw_rect(Rect2(r.position + Vector2(5, 5), r.size), Color(0, 0, 0, 0.3))
	draw_rect(r, Color(0.68, 0.5, 0.3))
	draw_rect(r, Color(0.42, 0.28, 0.14), false, 3.0)
	draw_line(r.position, r.end, Color(0.42, 0.28, 0.14), 3.0)
	draw_line(Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), Color(0.42, 0.28, 0.14), 3.0)


func _rope_coil(c: Vector2) -> void:
	for k in 4:
		draw_arc(c, 6.0 + k * 4.0, 0.0, TAU, 20, Color(0.8, 0.68, 0.45).darkened(k * 0.06), 3.5, true)


## Mast von oben: dicker Stamm mit Eisenringen, Tauwerk zur Reling.
func _draw_mast(m: Vector2) -> void:
	for k in 4:
		var y := DECK_TOP if k < 2 else DECK_BOTTOM
		var x := m.x + (-90.0 if k % 2 == 0 else 90.0) + (m.y - y) * 0.1
		draw_line(m, Vector2(x, y), Color(0.22, 0.16, 0.1, 0.7), 2.0, true)
	ellipse(m + Vector2(8, 8), Vector2(30, 26), Color(0, 0, 0, 0.3))
	draw_circle(m, 26.0, Color(0.38, 0.25, 0.12), true, -1.0, true)
	draw_circle(m, 20.0, Color(0.6, 0.42, 0.24), true, -1.0, true)
	draw_arc(m, 20.0, 0.0, TAU, 24, Color(0.25, 0.25, 0.28), 3.0, true)
	draw_arc(m, 11.0, 0.0, TAU, 20, Color(0.5, 0.34, 0.18), 1.5, true)


func _cannon(c: Vector2, dir: float) -> void:
	ellipse(c + Vector2(4, 4), Vector2(30, 16), Color(0, 0, 0, 0.3))
	draw_rect(Rect2(c - Vector2(24, 12), Vector2(48, 24)), Color(0.45, 0.28, 0.13))
	for x: float in [-18.0, 18.0]:
		draw_circle(c + Vector2(x, 0), 6.0, Color(0.3, 0.18, 0.08), true, -1.0, true)
	draw_rect(Rect2(c.x - 9, c.y - (4.0 if dir > 0.0 else 30.0), 18, 34), Color(0.12, 0.12, 0.14))
	draw_circle(c + Vector2(0, dir * 30.0), 8.0, Color(0.16, 0.16, 0.18), true, -1.0, true)
	draw_circle(c + Vector2(0, dir * 30.0), 4.0, Color(0.03, 0.03, 0.04), true, -1.0, true)
	for k in 3:
		draw_circle(c + Vector2(-34 + k * 9, -dir * 4.0), 4.5, Color(0.15, 0.15, 0.17), true, -1.0, true)   # Kugeln


func _draw_helm_base() -> void:
	ellipse(HELM + Vector2(6, 46), Vector2(40, 10), Color(0, 0, 0, 0.3))
	draw_rect(Rect2(HELM.x - 8, HELM.y, 16, 48), Color(0.42, 0.27, 0.13))


func _draw_anim() -> void:
	# Wellen jenseits der Reling
	for y: float in [DECK_TOP - 40.0, DECK_TOP - 90.0, DECK_BOTTOM + 40.0, DECK_BOTTOM + 90.0]:
		var wave := PackedVector2Array()
		for i in 60:
			var x := -400.0 + i * 36.0
			wave.append(Vector2(x, y + sin(x * 0.03 + t * 1.6 + y) * 6.0))
		anim.draw_polyline(wave, Color(0.5, 0.75, 0.95, 0.45), 3.0, true)
	# Steuerrad schaukelt leicht
	var a := sin(t * 0.7) * 0.4
	anim.draw_arc(HELM, 30.0, 0.0, TAU, 28, Color(0.55, 0.35, 0.16), 6.0, true)
	for k in 8:
		var dir := Vector2.from_angle(a + k * TAU / 8.0)
		anim.draw_line(HELM, HELM + dir * 40.0, Color(0.55, 0.35, 0.16), 4.0, true)
		DrawUtil.dot(anim, HELM + dir * 40.0, 4.0, Color(0.45, 0.28, 0.12))
	DrawUtil.dot(anim, HELM, 7.0, Color(1.3, 1.0, 0.35))
	# Totenkopfflagge am hinteren Mast
	var pole: Vector2 = MASTS[1] + Vector2(0, -26)
	var flag := PackedVector2Array()
	var w := 70.0
	var h := 46.0
	for i in 9:
		var u := i / 8.0
		flag.append(pole + Vector2(-u * w, -h + sin(t * 5.0 - u * 4.0) * 5.0 * u))
	for i in range(8, -1, -1):
		var u := i / 8.0
		flag.append(pole + Vector2(-u * w, sin(t * 5.0 - u * 4.0) * 5.0 * u))
	anim.draw_colored_polygon(flag, Color(0.06, 0.06, 0.07))
	var sk := pole + Vector2(-w * 0.5, -h * 0.55 + sin(t * 5.0 - 2.0) * 2.5)
	DrawUtil.dot(anim, sk, 8.0, Color(0.97, 0.97, 0.95))
	DrawUtil.dot(anim, sk + Vector2(-3, -1), 2.0, Color(0.06, 0.06, 0.07))
	DrawUtil.dot(anim, sk + Vector2(3, -1), 2.0, Color(0.06, 0.06, 0.07))
	anim.draw_line(sk + Vector2(-12, 8), sk + Vector2(12, 16), Color(0.97, 0.97, 0.95), 3.0, true)
	anim.draw_line(sk + Vector2(12, 8), sk + Vector2(-12, 16), Color(0.97, 0.97, 0.95), 3.0, true)
