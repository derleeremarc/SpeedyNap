class_name Sheep
extends Node2D
## Ein gekauftes Schaf: läuft heran, springt über den schlafenden Speedy und trabt davon.
## Am höchsten Punkt des Sprungs schläft Speedy tiefer (Schäfchenzählen).

var number := 1
var legs := 0.0
var airborne := false
var _peaked := false
var _squash := Vector2.ONE
var _a := Vector2.ZERO
var _b := Vector2.ZERO
var _from := Vector2.ZERO
var _to := Vector2.ZERO


func start(center: Vector2, n: int) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	number = n
	_a = center + Vector2(-150, 28)
	_b = center + Vector2(150, 28)
	_from = _a + Vector2(-180, 0)
	_to = _b + Vector2(220, 0)
	position = _from
	Sfx.play("sheep", -3.0, 1.0, 0.08, 0.0)
	var tw := create_tween()
	tw.tween_method(_run.bind(_from, _a), 0.0, 1.0, 0.7)
	tw.tween_callback(func():
		airborne = true
		Sfx.play("boing", -5.0, 1.0, 0.06, 0.0))
	tw.tween_method(_jump, 0.0, 1.0, 1.0)
	tw.tween_callback(func():
		airborne = false
		rotation = 0.0)
	tw.tween_method(_run.bind(_b, _to), 0.0, 1.0, 0.7)
	tw.parallel().tween_property(self, "modulate:a", 0.0, 0.7).set_delay(0.2)
	tw.tween_callback(queue_free)


func _run(k: float, from: Vector2, to: Vector2) -> void:
	position = from.lerp(to, k)
	legs += 0.6
	var bounce := sin(legs * 2.0) * 0.07
	_squash = Vector2(1.0 - bounce * 0.7, 1.0 + bounce)
	if to == _a and k > 0.72:
		# geht vor dem Sprung in die Knie
		var c := (k - 0.72) / 0.28
		_squash = Vector2(1.0 + c * 0.2, 1.0 - c * 0.28)
	elif from == _b and k < 0.3:
		# federt bei der Landung
		var c := cos(k / 0.3 * PI * 1.5) * (1.0 - k / 0.3)
		_squash = Vector2(1.0 + c * 0.2, 1.0 - c * 0.28)
	queue_redraw()


func _jump(k: float) -> void:
	position = _a.lerp(_b, k) + Vector2(0, -sin(k * PI) * 150.0)
	rotation = lerpf(-0.3, 0.3, k)
	if k >= 0.5 and not _peaked:
		_peaked = true
		Game.restore(Game.SHEEP_SLEEP)
		if Game.speedy != null:
			Game.speedy.snore_puff = 0.8
		Fx.float_text(position + Vector2(0, -50), str(number), Color(2.2, 2.2, 2.6), 40, 60, 1.6)
		Fx.burst(position, Color(2.0, 2.0, 2.4), 24, 160.0, 0.45, 0.8)
	# gestreckt beim Absprung und vor der Landung, rund im Scheitel
	var s := absf(cos(k * PI)) * 0.22 - 0.06
	_squash = Vector2(1.0 - s * 0.7, 1.0 + s)
	queue_redraw()


func _draw() -> void:
	if not airborne:
		DrawUtil.disc(self, Vector2(0, 28), Vector2(34, 8), Color(0, 0, 0, 0.3))
	# um die Füsse stauchen
	var pivot := Vector2(0, 0.0 if airborne else 26.0)
	var rock := 0.0 if airborne else sin(legs) * 0.06
	draw_set_transform_matrix(Transform2D(rock, _squash, 0.0, pivot) * Transform2D(0.0, -pivot))
	var ears := sin(legs - 1.2) * 0.45 if not airborne else -0.7
	paint(self, Vector2.ZERO, 1.45, legs, airborne, ears)
	DrawUtil.headwear(self, Vector2(20, -9) * 1.45, Vector2(14, 13) * 1.45, sin(legs - 1.3) * 0.3)


## Zeichnet ein Schaf (auch fürs Icon im HUD verwendet).
static func paint(ci: CanvasItem, o: Vector2, s: float, leg_phase: float, tucked: bool, ear: float = 0.0) -> void:
	var black := Color(0.12, 0.12, 0.14)
	# beim Rockkonzert ist das Schaf schwarz
	var outline := Color(0.05, 0.05, 0.07) if Game.rock else Color(0.62, 0.62, 0.72)
	var fleece := Color(0.2, 0.19, 0.23) if Game.rock else Color(0.97, 0.97, 1.0)
	for i in 4:
		var x: float = [-12.0, -5.0, 6.0, 13.0][i]
		var swing := 0.0 if tucked else sin(leg_phase + i * PI * 0.5) * 4.0
		var foot := Vector2(x + swing, 18) if not tucked else Vector2(x - 4, 12)
		ci.draw_line(o + Vector2(x, 6) * s, o + foot * s, black, 4.0 * s, true)
	var wool := [Vector2(-14, -2), Vector2(-5, -9), Vector2(7, -8), Vector2(14, 0), Vector2(4, 5), Vector2(-8, 5), Vector2(0, -2)]
	for w in wool:
		ci.draw_circle(o + w * s, 11.5 * s, outline, true, -1.0, true)
	for w in wool:
		ci.draw_circle(o + w * s, 10.0 * s, fleece, true, -1.0, true)
	ci.draw_colored_polygon(DrawUtil.ellipse(o + Vector2(21, -6) * s, Vector2(8, 6.5) * s, 0.3), black)
	ci.draw_colored_polygon(DrawUtil.ellipse(o + Vector2(16, -12) * s, Vector2(5, 2.5) * s, -0.5 + ear), black)
	ci.draw_circle(o + Vector2(18, -13) * s, 4.0 * s, fleece, true, -1.0, true)
	ci.draw_circle(o + Vector2(23, -8) * s, 1.6 * s, Color(1, 1, 1), true, -1.0, true)
