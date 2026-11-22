class_name Brick
extends Node2D
## Ein fliegender Baustein: trifft, springt ab und bleibt danach am Boden liegen.

const COLORS := [Color(0.92, 0.16, 0.14), Color(0.15, 0.42, 0.95), Color(1.0, 0.82, 0.12), Color(0.16, 0.72, 0.3)]

var target: Enemy
var target_pos := Vector2.ZERO
var target_flying := false
var damage := 8.0
var lie_damage := 3.0
var life := 5.0
var color := Color.WHITE
var spin := 0.0


func launch(from: Vector2, tgt: Enemy) -> void:
	position = from
	target = tgt
	target_pos = tgt.position
	target_flying = tgt.flying
	color = COLORS.pick_random()


func _process(delta: float) -> void:
	if is_instance_valid(target) and not target.dead:
		target_pos = target.position
		target_flying = target.flying
	var to := target_pos - position
	var step := 620.0 * delta
	if to.length() <= step:
		_land()
		return
	position += to.normalized() * step
	spin += delta * 22.0
	queue_redraw()


func _land() -> void:
	var hit_id := 0
	if is_instance_valid(target) and not target.dead:
		hit_id = target.get_instance_id()
		target.hit_by_brick(damage)
	var ground := target_pos + Vector2(randf_range(-16.0, 16.0), randf_range(-14.0, 14.0))
	if target_flying:
		ground.y += 36.0   # fällt auf den Schatten des Fliegers
	if Game.bricks != null:
		Game.bricks.add(ground, lie_damage, life, color, hit_id)
	queue_free()


func _draw() -> void:
	paint(self, Vector2.ZERO, 0.9, spin, color, 1.0)


## Baustein mit vier Noppen, bewusst ohne Logo.
static func paint(ci: CanvasItem, o: Vector2, s: float, rot: float, col: Color, alpha: float) -> void:
	var u := Vector2.from_angle(rot) * s
	var v := u.orthogonal()
	var body := PackedVector2Array([o - u * 7.0 - v * 5.0, o + u * 7.0 - v * 5.0, o + u * 7.0 + v * 5.0, o - u * 7.0 + v * 5.0])
	var side := PackedVector2Array()
	for p in body:
		side.append(p + Vector2(0, 2.5) * s)
	var dark := col.darkened(0.4)
	var light := col.lightened(0.3)
	ci.draw_colored_polygon(side, Color(dark.r, dark.g, dark.b, alpha))
	ci.draw_colored_polygon(body, Color(col.r, col.g, col.b, alpha))
	for x in [-3.2, 3.2]:
		for y in [-2.2, 2.2]:
			ci.draw_circle(o + u * x + v * y, 1.8 * s, Color(light.r, light.g, light.b, alpha))
