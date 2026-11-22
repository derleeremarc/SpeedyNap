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
