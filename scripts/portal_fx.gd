class_name PortalFx
extends Node2D
## Portal der Portal-Kanone: orange zum Hineinfallen, blau zum Herauskommen.
## Öffnet sich, wirbelt kurz und schliesst sich wieder.

const LIFE := 0.85

var orange := true
var size := 20.0
var t := 0.0
var offset := Vector2.ZERO


## pos = Stelle des Portals, behind = Figur, die davor stehen soll (die Welt ist nach y sortiert).
static func spawn(parent: Node, pos: Vector2, behind: Vector2, is_orange: bool, enemy_radius: float) -> void:
	if parent == null:
		return
	var p := PortalFx.new()
	p.orange = is_orange
	p.size = clampf(enemy_radius * 1.25, 16.0, 52.0)
	p.position = behind - Vector2(0, 1)
	p.offset = pos - p.position
	parent.add_child(p)


func _process(delta: float) -> void:
	t += delta
	if t >= LIFE:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	# auf - offen - zu
	var open := minf(1.0, t / 0.14) * minf(1.0, (LIFE - t) / 0.25)
	var r := Vector2(size, size * 0.42) * open
	if r.x < 1.0:
		return
	draw_set_transform(offset)
	var col := Color(2.6, 1.2, 0.3) if orange else Color(0.5, 1.4, 2.8)
	var inner := Color(0.35, 0.15, 0.05, 0.85) if orange else Color(0.05, 0.12, 0.3, 0.85)
	draw_colored_polygon(DrawUtil.ellipse(Vector2.ZERO, r * 1.25), Color(col.r, col.g, col.b, 0.18))
	draw_colored_polygon(DrawUtil.ellipse(Vector2.ZERO, r), inner)
	# wirbelnde Bögen
	for k in 3:
		var a := t * 9.0 * (1.0 if orange else -1.0) + k * TAU / 3.0
		var pts := PackedVector2Array()
		for j in 8:
			var u := a + j * 0.22
			var rr := 1.0 - j * 0.07
			pts.append(Vector2(cos(u) * r.x * rr, sin(u) * r.y * rr))
		draw_polyline(pts, Color(col.r, col.g, col.b, 0.7), 2.0, true)
	draw_polyline(DrawUtil.closed(DrawUtil.ellipse(Vector2.ZERO, r)), col, 3.0, true)
