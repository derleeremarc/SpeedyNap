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
