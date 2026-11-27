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
var snow := false      ## Schneeball statt Wollknäuel: klebt im Gesicht und bremst
var slow := 1.0
var slow_time := 0.0
var bubble := false    ## Seifenblase: schliesst kleine Gegner ein
var back := 0.0
var float_time := 0.0
var portal := false    ## Portal-Kugel: schickt den Gegner ein Stück zurück
var flak := false      ## Popcorn-Flak: platzt am Ziel und trifft alle rundherum
var splash := 0.0
var ground_mult := 1.0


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
	if flak:
		# Popcorn platzt: alles in der Nähe bekommt etwas ab, Fliegendes voll
		for n in Game.enemies():
			var e := n as Enemy
			if e == null or e.dead or e.burrowed:
				continue
			if e.global_position.distance_to(target_pos) <= splash + e.radius:
				e.take_damage(damage * (1.0 if e.flying or e.perching() else ground_mult))
		Sfx.play("popcorn", -6.0, 1.0, 0.12, 0.05)
		Fx.burst(target_pos, Color(1.6, 1.5, 1.1), 14, 170.0, 0.4, 0.5)
		Fx.burst(target_pos, Color(2.4, 2.0, 0.8), 6, 110.0, 0.25, 0.3)
		queue_free()
		return
	if portal and is_instance_valid(target):
		target.warp_pending = maxi(0, target.warp_pending - 1)
	if is_instance_valid(target) and not target.dead:
		target.take_damage(damage)
		if snow and not target.dead:
			target.snow_hit(slow, slow_time)
		if bubble and not target.dead:
			target.trap_bubble(back, float_time)
		if portal and not target.dead:
			target.warp(back)
	if snow:
		Sfx.play("snowball_hit", -9.0, 1.0, 0.12, 0.06)
	Fx.burst(target_pos, Color(color.r * 2.0, color.g * 2.0, color.b * 2.0), 10, 150.0, 0.35, 0.35)
	queue_free()


func _draw() -> void:
	if flak:
		# ein Popcornkorn, das sich dreht
		draw_set_transform(Vector2.ZERO, spin, Vector2.ONE)
		for k in 4:
			DrawUtil.dot(self, Vector2.from_angle(k * TAU / 4.0) * 3.0, 3.2, Color(1.4, 1.3, 0.95))
		DrawUtil.dot(self, Vector2.ZERO, 2.2, Color(1.6, 1.2, 0.5))
		return
	if portal:
		for i in trail.size():
			DrawUtil.dot(self, trail[i] - global_position, 1.5 + i * 0.6, Color(color.r, color.g, color.b, 0.08 + i * 0.05))
		draw_set_transform(Vector2.ZERO, spin, Vector2.ONE)
		draw_circle(Vector2.ZERO, 8.0, Color(color.r, color.g, color.b, 0.3), true, -1.0, true)
		draw_arc(Vector2.ZERO, 6.0, 0.0, 4.4, 10, color, 2.5, true)
		draw_circle(Vector2.ZERO, 2.5, Color(2.6, 2.6, 2.6), true, -1.0, true)
		return
	if bubble:
		var wob := sin(spin * 0.7) * 0.08
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0 + wob, 1.0 - wob))
		draw_circle(Vector2.ZERO, 9.0, Color(0.7, 0.85, 1.2, 0.18), true, -1.0, true)
		draw_arc(Vector2.ZERO, 9.0, 0.0, TAU, 18, Color(1.1, 1.0, 1.6, 0.7), 1.5, true)
		draw_arc(Vector2.ZERO, 6.0, -2.4, -1.4, 6, Color(2.0, 2.0, 2.2, 0.8), 1.5, true)
		return
	if snow:
		for i in trail.size():
			DrawUtil.dot(self, trail[i] - global_position, 1.0 + i * 0.4, Color(1.2, 1.25, 1.4, 0.15 + i * 0.05))
		draw_circle(Vector2.ZERO, 7.0, Color(0.7, 0.76, 0.9), true, -1.0, true)
		draw_circle(Vector2(-1, -1), 6.0, color, true, -1.0, true)
		draw_circle(Vector2(-2.5, -2.5), 2.0, Color(1.6, 1.6, 1.8), true, -1.0, true)
		return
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
