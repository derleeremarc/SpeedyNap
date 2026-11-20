class_name Projectile
extends Node2D
## Ein fliegendes Wollknäuel mit Fadenspur.

var target: Enemy
var target_pos := Vector2.ZERO
var speed := 560.0
var damage := 10.0
var color := Color.WHITE
var spin := 0.0
var trail: Array[Vector2] = []


func _process(delta: float) -> void:
	if is_instance_valid(target) and not target.dead:
		target_pos = target.global_position
	trail.append(global_position)
	if trail.size() > 8:
		trail.pop_front()
	var to := target_pos - global_position
	var step := speed * delta
	if to.length() <= step:
		_hit()
		return
	global_position += to.normalized() * step
	spin += delta * 14.0
	queue_redraw()


func _hit() -> void:
	if is_instance_valid(target) and not target.dead:
		target.take_damage(damage)
	Fx.burst(target_pos, Color(color.r * 2.0, color.g * 2.0, color.b * 2.0), 10, 150.0, 0.35, 0.35)
	queue_free()


func _draw() -> void:
	if trail.size() > 1:
		var pts := PackedVector2Array()
		for p in trail:
			pts.append(p - global_position)
		pts.append(Vector2.ZERO)
		draw_polyline(pts, Color(color.r, color.g, color.b, 0.6), 2.0, true)
	draw_set_transform(Vector2.ZERO, spin, Vector2.ONE)
	draw_circle(Vector2.ZERO, 7.0, color, true, -1.0, true)
	var dark := color.darkened(0.35)
	draw_arc(Vector2.ZERO, 5.0, 0.2, 2.6, 8, dark, 1.5, true)
	draw_arc(Vector2.ZERO, 4.0, 3.4, 5.8, 8, dark, 1.5, true)
	draw_line(Vector2(-5, 2), Vector2(4, -4), dark, 1.2, true)
