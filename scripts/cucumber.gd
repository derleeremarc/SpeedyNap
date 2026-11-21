class_name CucumberMine
extends Node2D
## Eine Gurke, die vom Katapult auf den Weg geschleudert wird und bei Kontakt explodiert.
## Katzen erschrecken sich zu Tode, Waschbären fressen sie manchmal einfach,
## und der Staubsaugerroboter saugt sie ein, was ihm gar nicht gut bekommt.

var damage := 40.0
var blast := 55.0
var armed := false
var height := 0.0
var spin := 0.0
var t := 0.0


func launch(from: Vector2, to: Vector2) -> void:
	position = from
	spin = randf() * TAU
	var tw := create_tween()
	tw.tween_method(_fly.bind(from, to), 0.0, 1.0, 0.6)
	tw.tween_callback(_land)


func _fly(k: float, from: Vector2, to: Vector2) -> void:
	position = from.lerp(to, k)
	height = sin(k * PI) * 110.0
	spin += 0.25
	queue_redraw()


func _land() -> void:
	armed = true
	height = 0.0
	spin = randf_range(-0.5, 0.5)
	Fx.burst(position, Color(0.55, 0.45, 0.3), 10, 90.0, 0.35, 0.4)
	queue_redraw()


func _process(delta: float) -> void:
	if not armed:
		return
	t += delta
	queue_redraw()
	for n in get_tree().get_nodes_in_group("enemies"):
		var e := n as Enemy
		if e == null or e.dead or e.flying or e.burrowed:
			continue
		if e.position.distance_to(position) < e.radius + 12.0:
			_trigger(e)
			return


func _trigger(e: Enemy) -> void:
	match e.type_id:
		"raccoon":
			if randf() < 0.5:
				e.heal(0.25)
				Sfx.play("munch", -2.0, 1.0, 0.08, 0.3)
				Fx.float_text(position + Vector2(0, -36), L.t("YUM_CUCUMBER"), Color(0.8, 2.0, 0.6), 18, 35, 1.1)
				queue_free()
				return
		"robot":
			Fx.float_text(position + Vector2(0, -50), L.t("SLURP_BOOM"), Color(2.2, 1.4, 0.5), 22, 40, 1.3)
			_explode(2.0)
			return
	_explode(1.0)


func _explode(mult: float) -> void:
	armed = false
	var scared := false
	for n in get_tree().get_nodes_in_group("enemies"):
		var e := n as Enemy
		if e == null or e.dead or e.flying or e.burrowed:
			continue
		if e.position.distance_to(position) <= blast + e.radius:
			if e.family == "cat":
				e.knockback(75.0)
				scared = true
			e.take_damage(damage * mult)
	Sfx.play("explosion", -9.0 + (mult - 1.0) * 5.0, 1.45 / mult, 0.15, 0.08)
	if scared:
		Sfx.play("meow", -6.0, 1.6, 0.1, 0.4)
		Fx.float_text(position + Vector2(0, -44), L.t("EEK_CUCUMBER"), Color(2.2, 2.2, 0.8), 22, 45, 1.2)
	Fx.burst(position, Color(0.7, 2.4, 0.5), 30, blast * 4.0, 0.6, 0.55)
	Fx.burst(position, Color(2.4, 1.6, 0.5), 14, blast * 2.5, 0.5, 0.4)
	Fx.ring(position, Color(0.8, 2.2, 0.6), blast, 0.4, 5.0)
	Game.shake(0.15)
	queue_free()


func _draw() -> void:
	var shadow_scale := 1.0 - height / 160.0
	draw_colored_polygon(DrawUtil.ellipse(Vector2(0, 6), Vector2(14, 4) * shadow_scale), Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2(0, -height), spin, Vector2.ONE)
	draw_colored_polygon(DrawUtil.ellipse(Vector2.ZERO, Vector2(15, 6.5)), Color(0.12, 0.35, 0.12))
	draw_colored_polygon(DrawUtil.ellipse(Vector2(0, -0.5), Vector2(13.5, 5.2)), Color(0.28, 0.62, 0.22))
	draw_colored_polygon(DrawUtil.ellipse(Vector2(-2, -2.2), Vector2(9, 1.6)), Color(0.5, 0.85, 0.4))
	for k in 5:
		draw_circle(Vector2(-10 + k * 5, 1.5 + (k % 2) * -2.5), 0.9, Color(0.1, 0.25, 0.1), true, -1.0, true)
	draw_circle(Vector2(14, 0), 1.6, Color(0.5, 0.4, 0.2), true, -1.0, true)
	if armed:
		# Blinkender Zünder
		var blink := 0.5 + 0.5 * sin(t * 8.0)
		draw_circle(Vector2(-13, -3), 2.2, Color(2.6 * blink + 0.4, 0.4, 0.3), true, -1.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
