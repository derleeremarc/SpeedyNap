class_name MapBackground
extends Node2D
## Basis für alle Karten-Hintergründe: kennt Weg, Bauplätze und Speedys Platz,
## damit Deko nicht im Weg liegt.

var curve: Curve2D
var spot_positions: Array = []
var speedy_pos := Vector2.ZERO
var rng := RandomNumberGenerator.new()


## true, wenn p zu nah am Weg, an einem Bauplatz oder an Speedy liegt.
func blocked(p: Vector2, margin: float, extra: Array = []) -> bool:
	if curve.get_closest_point(p).distance_to(p) < margin:
		return true
	for s in spot_positions:
		if p.distance_to(s) < 36.0:
			return true
	if p.distance_to(speedy_pos) < 100.0:
		return true
	for r in extra:
		if (r as Rect2).has_point(p):
			return true
	return false


func ellipse(c: Vector2, r: Vector2, col: Color, rot: float = 0.0) -> void:
	draw_colored_polygon(DrawUtil.ellipse(c, r, rot), col)


## Weg als Teppich-Läufer (für Innenräume): Rand, Fläche, Mittelstreifen.
func draw_runner(edge: Color, fill: Color, stripe: Color, width: float = 56.0) -> void:
	var pts := curve.get_baked_points()
	draw_polyline(pts, edge, width + 12.0, true)
	draw_polyline(pts, fill, width, true)
	draw_polyline(pts, stripe, 4.0, true)
	# Fransen-/Musterpunkte entlang des Läufers
	var length := curve.get_baked_length()
	var d := 0.0
	while d < length:
		var p := curve.sample_baked(d)
		var q := curve.sample_baked(minf(d + 2.0, length))
		var n := (q - p).normalized().orthogonal()
		draw_circle(p + n * (width * 0.32), 2.2, stripe, true, -1.0, true)
		draw_circle(p - n * (width * 0.32), 2.2, stripe, true, -1.0, true)
		d += 22.0


## Holzdielen-Boden.
func draw_planks(area: Rect2, base: Color, plank_h: float, seed_val: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = seed_val
	draw_rect(area, base)
	var y := area.position.y
	var row := 0
	while y < area.end.y:
		var x := area.position.x - r.randf_range(0, 240)
		while x < area.end.x:
			var w := r.randf_range(160, 320)
			var shade := r.randf_range(-0.04, 0.04)
			draw_rect(Rect2(x + 1, y + 1, w - 2, plank_h - 2), Color(base.r + shade, base.g + shade * 0.8, base.b + shade * 0.6))
			draw_line(Vector2(x, y), Vector2(x, y + plank_h), base.darkened(0.3), 1.5)
			x += w
		draw_line(Vector2(area.position.x, y), Vector2(area.end.x, y), base.darkened(0.3), 1.5)
		y += plank_h
		row += 1


## Weicher Lichtkegel (Lampe, Mond, Kamin).
func glow(c: Vector2, size: Vector2, col: Color) -> void:
	draw_texture_rect(Fx.dot_texture(), Rect2(c - size / 2.0, size), false, col)


## Topfpflanze von oben.
func plant(c: Vector2, s: float = 1.0) -> void:
	ellipse(c + Vector2(0, 10) * s, Vector2(26, 9) * s, Color(0, 0, 0, 0.3))
	draw_circle(c, 18 * s, Color(0.55, 0.3, 0.2), true, -1.0, true)
	draw_circle(c, 14 * s, Color(0.3, 0.2, 0.12), true, -1.0, true)
	var r := RandomNumberGenerator.new()
	r.seed = int(c.x * 7 + c.y * 13)
	for i in 9:
		var a := i * TAU / 9.0 + r.randf_range(-0.2, 0.2)
		var tip := c + Vector2.from_angle(a) * r.randf_range(26, 38) * s
		ellipse((c + tip) / 2.0, Vector2(18, 7) * s, Color(0.16, 0.42, 0.2).lerp(Color(0.25, 0.55, 0.25), r.randf()), a)
