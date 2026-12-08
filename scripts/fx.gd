class_name Fx
## Effekte: Partikelexplosionen, schwebende Texte, Schockwellen-Ringe.
## Farben mit Werten > 1.0 leuchten dank HDR + Glow.


class Ring extends Node2D:
	var color := Color.WHITE
	var width := 4.0
	var radius := 4.0:
		set(v):
			radius = v
			queue_redraw()

	func _draw() -> void:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 56, color, width, true)


## Laserstrahl: zittert leicht, wird dünner und blasst aus.
class Beam extends Node2D:
	var to := Vector2.ZERO
	var color := Color.WHITE
	var width := 5.0
	var t := 0.0
	var duration := 0.5

	func _process(delta: float) -> void:
		t += delta
		if t >= duration:
			queue_free()
		queue_redraw()

	func _draw() -> void:
		var k := 1.0 - t / duration
		var pts := PackedVector2Array()
		var n := (to).normalized().orthogonal()
		for i in 9:
			var u := i / 8.0
			pts.append(to * u + n * (sin(u * 30.0 + t * 60.0) * 3.0 * k if i > 0 and i < 8 else 0.0))
		draw_polyline(pts, Color(color.r, color.g, color.b, 0.35 * k), width * 2.6 * k + 1.0, true)
		draw_polyline(pts, Color(color.r, color.g, color.b, k), width * k + 0.5, true)
		draw_polyline(pts, Color(2.4, 2.4, 2.4, k), maxf(0.8, width * 0.3 * k), true)
		draw_circle(to, width * 1.6 * k + 1.0, Color(color.r, color.g, color.b, 0.8 * k), true, -1.0, true)


static var _dot_tex: Texture2D


static func dot_texture() -> Texture2D:
	if _dot_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.3, Color(1, 1, 1, 0.85))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 64
		t.height = 64
		_dot_tex = t
	return _dot_tex


static func burst(pos: Vector2, color: Color, amount: int = 16, speed: float = 160.0,
		size: float = 0.5, lifetime: float = 0.6, gravity: float = 0.0) -> void:
	var parent: Node2D = Game.fx_layer
	if parent == null:
		return
	var p := CPUParticles2D.new()
	p.texture = dot_texture()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = amount
	p.lifetime = lifetime
	p.direction = Vector2.UP
	p.spread = 180.0
	p.gravity = Vector2(0, gravity)
	p.initial_velocity_min = speed * 0.35
	p.initial_velocity_max = speed
	p.damping_min = speed * 0.6
	p.damping_max = speed * 1.2
	p.scale_amount_min = size * 0.5
	p.scale_amount_max = size
	var ramp := Gradient.new()
	ramp.set_color(0, color)
	ramp.set_color(1, Color(color.r, color.g, color.b, 0.0))
	p.color_ramp = ramp
	p.position = pos
	parent.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


static func float_text(pos: Vector2, text: String, color: Color = Color.WHITE, font_size: int = 22,
		rise: float = 50.0, duration: float = 1.0) -> void:
	var parent: Node2D = Game.fx_layer
	if parent == null:
		return
	var l := Label.new()
	l.text = text
	var ls := LabelSettings.new()
	ls.font_size = font_size
	ls.font_color = color
	ls.outline_size = 6
	ls.outline_color = Color(0, 0, 0, 0.75)
	l.label_settings = ls
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size = Vector2(260, font_size * 1.6)
	l.position = pos - Vector2(130, font_size)
	parent.add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - rise, duration) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, duration * 0.5).set_delay(duration * 0.5)
	tw.chain().tween_callback(l.queue_free)


static func beam(from: Vector2, to: Vector2, color: Color, duration: float = 0.5, width: float = 5.0) -> void:
	var parent: Node2D = Game.fx_layer
	if parent == null:
		return
	var b := Beam.new()
	b.position = from
	b.to = to - from
	b.color = color
	b.width = width
	b.duration = duration
	parent.add_child(b)


static func ring(pos: Vector2, color: Color, max_radius: float, duration: float = 0.5, width: float = 4.0) -> void:
	var parent: Node2D = Game.fx_layer
	if parent == null:
		return
	var r := Ring.new()
	r.color = color
	r.width = width
	r.position = pos
	parent.add_child(r)
	var tw := r.create_tween()
	tw.set_parallel(true)
	tw.tween_property(r, "radius", max_radius, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(r, "modulate:a", 0.0, duration).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(r.queue_free)
