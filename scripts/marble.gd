class_name Marble
extends Node2D
## Glasmurmel der Murmelschleuder: rollt dem Weg entlang rückwärts (den Gegnern entgegen),
## bis sie einen Bodengegner trifft. Ab Stufe 2 rollt sie durch mehrere hindurch.

const COLORS := [Color(0.3, 0.6, 1.0), Color(1.0, 0.35, 0.35), Color(0.35, 0.9, 0.45), Color(1.0, 0.8, 0.25), Color(0.75, 0.45, 1.0)]

var curve: Curve2D
var offset := 0.0
var speed := 240.0
var damage := 20.0
var pierce := 1
var color := Color.WHITE
var _hit: Array = []
var _spin := 0.0
var _fade := 0.0     ## > 0: zerspringt bzw. rollt aus


func _ready() -> void:
	z_index = 5
	color = COLORS[randi() % COLORS.size()]
	position = curve.sample_baked(offset)


func _process(delta: float) -> void:
	if _fade > 0.0:
		_fade -= delta
		modulate.a = clampf(_fade / 0.25, 0.0, 1.0)
		if _fade <= 0.0:
			queue_free()
		return
	var old := offset
	offset -= speed * delta
	_spin += delta * speed / 7.0
	position = curve.sample_baked(maxf(offset, 0.0))
	for n in Game.enemies():
		var e := n as Enemy
		if e == null or _hit.has(e) or not e.is_targetable(false, true):
			continue
		var crossed: bool = e.curve == curve and e.progress >= offset - e.radius and e.progress <= old + e.radius
		if crossed or e.global_position.distance_to(position) < e.radius + 8.0:
			_hit.append(e)
			e.take_damage(damage)
			Sfx.play("bonk", -16.0, 1.9, 0.15, 0.06)
			Fx.burst(position, color * 1.6, 6, 110.0, 0.25, 0.3)
			pierce -= 1
			if pierce <= 0:
				_fade = 0.25
				return
	if offset <= 0.0:
		_fade = 0.25
	queue_redraw()


func _draw() -> void:
	DrawUtil.disc(self, Vector2(2, 5), Vector2(8, 3.5), Color(0, 0, 0, 0.3))
	DrawUtil.dot(self, Vector2.ZERO, 7.0, color.darkened(0.2))
	DrawUtil.dot(self, Vector2.ZERO, 5.6, color)
	# Wirbel im Glas dreht sich beim Rollen
	var a := Vector2.from_angle(_spin) * 3.0
	DrawUtil.line(self, -a, a, Color(1.0, 1.0, 1.0, 0.75), 1.6)
	DrawUtil.dot(self, Vector2(-2.2, -2.4), 1.8, Color(1.8, 1.8, 1.9))
