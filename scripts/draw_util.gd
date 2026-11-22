class_name DrawUtil
## Kleine Helfer zum Zeichnen von Formen per Code.


static func ellipse(center: Vector2, radius: Vector2, rot: float = 0.0, segments: int = 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segments:
		var a := TAU * float(i) / float(segments)
		pts.append(center + Vector2(cos(a) * radius.x, sin(a) * radius.y).rotated(rot))
	return pts


static func closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out := pts.duplicate()
	if pts.size() > 0:
		out.append(pts[0])
	return out


## Kopfbedeckung je nach Karte: Weltraumhaube auf dem Mond, Nikolausmütze an Weihnachten.
static func headwear(ci: CanvasItem, c: Vector2, r: Vector2) -> void:
	if Game.space:
		helmet(ci, c, r)
	elif Game.xmas:
		santa_hat(ci, c, r)


## Rote Nikolausmütze auf einem Kopf (gleiche Mitte/Radien wie die Weltraumhaube),
## die Spitze hängt nach hinten.
static func santa_hat(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var band_y := c.y - r.y * 0.5
	var red := Color(0.85, 0.08, 0.1)
	var cone := PackedVector2Array()
	cone.append(Vector2(c.x - r.x * 0.8, band_y))
	cone.append(Vector2(c.x - r.x * 0.55, band_y - r.y * 0.75))
	cone.append(Vector2(c.x - r.x * 0.05, band_y - r.y * 1.05))
	cone.append(Vector2(c.x + r.x * 0.45, band_y - r.y * 0.8))
	cone.append(Vector2(c.x + r.x * 0.8, band_y))
	ci.draw_colored_polygon(cone, red)
	# Zipfel nach hinten
	var tip_base := Vector2(c.x - r.x * 0.3, band_y - r.y * 0.9)
	var tip := tip_base + (Vector2(c.x - r.x * 1.15, band_y - r.y * 0.25) - tip_base).rotated(swing)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(c.x - r.x * 0.55, band_y - r.y * 0.75),
		Vector2(c.x - r.x * 0.05, band_y - r.y * 1.05), tip]), red.darkened(0.12))
	# weisser Rand und Bommel
	ci.draw_colored_polygon(ellipse(Vector2(c.x, band_y), Vector2(r.x * 0.92, r.y * 0.2)), Color(0.96, 0.96, 1.0))
	ci.draw_circle(tip, maxf(2.5, r.x * 0.2), Color(0.96, 0.96, 1.0), true, -1.0, true)


## Gläserne Weltraumhaube (Mond-Karte) um einen Kopf.
static func helmet(ci: CanvasItem, c: Vector2, r: Vector2) -> void:
	ci.draw_colored_polygon(ellipse(c, r), Color(0.6, 0.85, 1.25, 0.16))
	ci.draw_polyline(closed(ellipse(c, r)), Color(0.85, 0.95, 1.4, 0.8), 2.0, true)
	var shine := PackedVector2Array()
	for i in 8:
		var a := lerpf(-2.7, -1.75, i / 7.0)
		shine.append(c + Vector2(cos(a) * r.x * 0.72, sin(a) * r.y * 0.72))
	ci.draw_polyline(shine, Color(1.8, 1.9, 2.2, 0.7), 2.5, true)
	var collar_y := c.y + r.y * 0.82
	var half := r.x * 0.58
	ci.draw_line(Vector2(c.x - half, collar_y), Vector2(c.x + half, collar_y), Color(0.78, 0.8, 0.88), 3.5, true)
	var top := c + Vector2(r.x * 0.45, -r.y * 0.9)
	ci.draw_line(top, top + Vector2(3, -8), Color(0.75, 0.78, 0.85), 1.5, true)
	ci.draw_circle(top + Vector2(3, -9), 2.2, Color(2.6, 0.5, 0.4), true, -1.0, true)
