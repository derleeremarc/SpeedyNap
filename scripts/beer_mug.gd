class_name BeerMug
extends Node2D
## Masskrug, den die Kellnerin auf einen Turm wirft: fliegt im Bogen, dreht sich und
## legt den getroffenen Turm kurz lahm (Bier und Schaum spritzen).

const STUN := 2.2
var from := Vector2.ZERO
var target: Node2D
var flight := 0.7
var _to := Vector2.ZERO
var _t := 0.0


func _ready() -> void:
	z_index = 60
	position = from
	_to = from + Vector2(80, 0)
	if target != null and is_instance_valid(target):
		_to = target.global_position + Vector2(0, -24)


func _process(delta: float) -> void:
	_t += delta
	if target != null and is_instance_valid(target):
		_to = target.global_position + Vector2(0, -24)
	var k := clampf(_t / flight, 0.0, 1.0)
	position = from.lerp(_to, k) + Vector2(0, -sin(k * PI) * 110.0)
	rotation = k * TAU * 1.25 * signf(_to.x - from.x + 0.01)
	queue_redraw()
	if k >= 1.0:
		_land()


func _land() -> void:
	if target != null and is_instance_valid(target):
		target.stun(STUN)
		Fx.float_text(_to + Vector2(0, -30), L.t("PROSIT"), Color(2.4, 2.0, 0.8), 18, 30, 1.2)
	Sfx.play("krug", -3.0, 1.0, 0.08, 0.08)
	Fx.burst(_to, Color(2.0, 2.0, 1.9), 14, 140.0, 0.35, 0.45)
	Fx.burst(_to, Color(1.9, 1.35, 0.4), 8, 120.0, 0.3, 0.4)
	queue_free()


func _draw() -> void:
	DrawUtil.fill(self, PackedVector2Array([Vector2(-7, -9), Vector2(7, -9), Vector2(7, 10), Vector2(-7, 10)]), Color(1.1, 0.78, 0.24))
	DrawUtil.line(self, Vector2(-3, -6), Vector2(-3, 8), Color(1.3, 1.05, 0.5), 2.0)
	DrawUtil.arc(self, Vector2(8, 0.5), 5.0, -PI / 2.0, PI / 2.0, 6, Color(0.95, 0.97, 1.0), 2.4)
	DrawUtil.disc(self, Vector2(0, -10), Vector2(9, 4.5), Color(1.2, 1.2, 1.15))
