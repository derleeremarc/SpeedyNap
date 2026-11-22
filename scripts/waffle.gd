class_name Waffle
extends Node2D
## Eine geschleuderte Waffel: fliegt im hohen Bogen zum Ziel, bleibt kleben und
## schadet kontinuierlich. Gegen Endgegner wirkt sie deutlich stärker.

const BOSS_MULT := 2.6

var target: Enemy
var target_pos := Vector2.ZERO
var hit := 10.0
var dps := 10.0
var duration := 5.0
var flight := 0.0
var flight_time := 0.7
var start := Vector2.ZERO
var height := 0.0
var spin := 0.0


func launch(from: Vector2, tgt: Enemy) -> void:
	start = from
	position = from
	target = tgt
	target_pos = tgt.global_position
	flight_time = clampf(from.distance_to(target_pos) / 420.0, 0.45, 0.9)


func _process(delta: float) -> void:
	if is_instance_valid(target) and not target.dead:
		target_pos = target.global_position + Vector2(0, -target.radius * 0.4)
	flight += delta
	var k := minf(flight / flight_time, 1.0)
	position = start.lerp(target_pos, k)
	height = sin(k * PI) * (60.0 + start.distance_to(target_pos) * 0.25)
	spin += delta * 9.0
	queue_redraw()
	if k >= 1.0:
		_land()


func _land() -> void:
	if is_instance_valid(target) and not target.dead:
		var mult := BOSS_MULT if target.boss else 1.0
		target.stick_waffle(dps * mult, duration)
		target.take_damage(hit * mult)
		Sfx.play("waffle", -7.0, 1.0, 0.1, 0.12)
		Fx.burst(position, Color(1.9, 1.4, 0.6), 10, 130.0, 0.35, 0.45, 200.0)
		if target.boss and randf() < 0.35:
			Fx.float_text(position + Vector2(0, -30), L.t("STICKY"), Color(2.2, 1.6, 0.6), 16, 30, 0.9)
	else:
		Fx.burst(position, Color(1.6, 1.2, 0.5), 8, 90.0, 0.3, 0.4, 200.0)
	queue_free()


func _draw() -> void:
	var shadow := 1.0 - height / 260.0
	draw_colored_polygon(DrawUtil.ellipse(Vector2(0, 6), Vector2(11, 3.5) * shadow), Color(0, 0, 0, 0.25))
	paint(self, Vector2(0, -height), 1.0, spin, 1.0)


## Zeichnet eine Waffel (auch für die klebenden Waffeln an Gegnern und am Turm).
static func paint(ci: CanvasItem, o: Vector2, s: float, rot: float, alpha: float) -> void:
	var gold := Color(0.95, 0.68, 0.26, alpha)
	var dark := Color(0.62, 0.38, 0.12, alpha)
	var pts := PackedVector2Array()
	for i in 4:
		var a := rot + PI / 4.0 + i * PI / 2.0
		pts.append(o + Vector2.from_angle(a) * 11.0 * s)
	ci.draw_colored_polygon(DrawUtil.ellipse(o, Vector2(11, 11) * s, rot, 16), dark)
	ci.draw_colored_polygon(pts, gold)
	var u := Vector2.from_angle(rot) * s
	var v := Vector2.from_angle(rot + PI / 2.0) * s
	for k in [-1.0, 0.0, 1.0]:
		ci.draw_line(o + u * k * 3.6 - v * 7.0, o + u * k * 3.6 + v * 7.0, dark, 1.4 * s, true)
		ci.draw_line(o + v * k * 3.6 - u * 7.0, o + v * k * 3.6 + u * 7.0, dark, 1.4 * s, true)
	ci.draw_circle(o + u * 2.0 - v * 2.0, 2.6 * s, Color(1.6, 0.75, 0.25, 0.8 * alpha), true, -1.0, true)
