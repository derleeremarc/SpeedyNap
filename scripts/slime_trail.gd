class_name SlimeTrail
extends Node2D
## Schleimspur der Schnecken auf dem Weg. Der Weg ist in kurze Abschnitte geteilt;
## jeder Abschnitt merkt sich, wie lange er noch schleimig ist. Bodengegner auf
## Schleim rutschen schneller voran.

const BUCKET := 14.0      ## Länge eines Abschnitts in Pixeln
const LIFE := 9.0         ## so lange glänzt der Schleim
const BOOST := 1.3        ## Tempo-Faktor für andere Gegner auf Schleim

var curve: Curve2D
var _life := PackedFloat32Array()
var _pos := PackedVector2Array()
var _active := 0
var _redraw_t := 0.0


func _ready() -> void:
	var n := int(curve.get_baked_length() / BUCKET) + 1
	_life.resize(n)
	_pos.resize(n)
	_life.fill(0.0)


## Die Schnecke hinterlässt an dieser Stelle (Wegstrecke + tatsächliche Position) Schleim.
func add(progress: float, at: Vector2) -> void:
	var i := int(progress / BUCKET)
	if i < 0 or i >= _life.size():
		return
	if _life[i] <= 0.0:
		_active += 1
		_pos[i] = at
	_life[i] = LIFE


func is_slimy(progress: float) -> bool:
	var i := int(progress / BUCKET)
	return i >= 0 and i < _life.size() and _life[i] > 0.0


func _process(delta: float) -> void:
	if _active == 0:
		return
	for i in _life.size():
		if _life[i] > 0.0:
			_life[i] -= delta
			if _life[i] <= 0.0:
				_active -= 1
	_redraw_t -= delta
	if _redraw_t <= 0.0:
		_redraw_t = 0.1
		queue_redraw()


func _draw() -> void:
	for i in _life.size():
		var life := _life[i]
		if life <= 0.0:
			continue
		var a := clampf(life / LIFE, 0.0, 1.0)
		var p := _pos[i]
		var wob := sin(i * 1.7) * 3.0
		draw_colored_polygon(DrawUtil.ellipse(p + Vector2(0, 8 + wob * 0.3), Vector2(13, 6.5), sin(i * 0.9) * 0.3, 14),
			Color(0.55, 1.1, 0.7, 0.32 * a))
		draw_colored_polygon(DrawUtil.ellipse(p + Vector2(-3, 6 + wob * 0.3), Vector2(5, 1.8), 0.0, 10),
			Color(1.6, 2.0, 1.7, 0.4 * a))
