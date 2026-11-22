extends "res://scripts/maps/living_room.gd"
## Weihnachtsstube (nur im Dezember): das Wohnzimmer mit Christbaum, Geschenken,
## Lichterkette, Socken am Kamin und Schnee vor dem Fenster.

const TREE := Vector2(1165, 690)   ## Fuss des Baums
const TOP_Y := 690.0 - 18.0 - 3 * 46.0 - 78.0
var t := 0.0
var anim: Node2D   ## nur die blinkenden Teile werden jedes Bild neu gezeichnet


func _ready() -> void:
	anim = Node2D.new()
	add_child(anim)
	anim.draw.connect(_draw_anim)


func _process(delta: float) -> void:
	t += delta
	anim.queue_redraw()


func _draw() -> void:
	super._draw()
	# Fenster mit Schnee auf dem Sims
	draw_rect(Rect2(380, -10, 160, 34), Color(0.22, 0.28, 0.5))
	draw_rect(Rect2(380, 18, 160, 6), Color(0.92, 0.94, 1.0))
	# Kabel der Lichterkette
	var prev := Vector2(-20, 38)
	for i in 34:
		var p := _bulb(i)
		draw_line(prev, p, Color(0.12, 0.25, 0.12), 2.0, true)
		prev = p
	# Socken am Kamin
	for k in 2:
		var s := Vector2(FIREPLACE.position.x + 12 + k * 30, FIREPLACE.position.y - 4)
		draw_rect(Rect2(s, Vector2(14, 22)), Color(0.75, 0.1, 0.12))
		draw_rect(Rect2(s + Vector2(0, 16), Vector2(22, 10)), Color(0.75, 0.1, 0.12))
		draw_rect(Rect2(s + Vector2(-1, -4), Vector2(16, 6)), Color(0.95, 0.95, 1.0))
	# Christbaum unten rechts
	glow(TREE + Vector2(0, -110), Vector2(340, 340), Color(1.0, 0.8, 0.4, 0.25))
	ellipse(TREE + Vector2(0, 6), Vector2(80, 14), Color(0, 0, 0, 0.3))
	draw_rect(Rect2(TREE + Vector2(-10, -22), Vector2(20, 26)), Color(0.4, 0.25, 0.12))
	for layer in 4:
		var base := TREE.y - 18.0 - layer * 46.0
		var w := 78.0 - layer * 16.0
		var tri := PackedVector2Array([Vector2(TREE.x - w, base), Vector2(TREE.x + w, base), Vector2(TREE.x, base - 74.0)])
		draw_colored_polygon(tri, Color(0.08, 0.3 - layer * 0.02, 0.14))
		draw_polyline(PackedVector2Array([tri[0], tri[2], tri[1]]), Color(0.05, 0.22, 0.1), 2.0, true)
	# Christbaumkugeln
	for i in 22:
		var p := _tree_point(i)
		if i % 3 == 0:
			draw_circle(p, 5.0, [Color(0.85, 0.1, 0.12), Color(0.95, 0.75, 0.2), Color(0.3, 0.45, 0.95)][(i / 3) % 3], true, -1.0, true)
			draw_circle(p + Vector2(-1.5, -1.5), 1.6, Color(1.6, 1.6, 1.6), true, -1.0, true)
	# Geschenke unter dem Baum
	for g in [[Vector2(-66, -14), Vector2(30, 24), Color(0.8, 0.12, 0.15), Color(0.95, 0.8, 0.3)],
			[Vector2(40, -18), Vector2(34, 28), Color(0.2, 0.4, 0.85), Color(0.95, 0.95, 1.0)],
			[Vector2(-30, 0), Vector2(26, 18), Color(0.2, 0.6, 0.3), Color(0.9, 0.2, 0.2)],
			[Vector2(10, 2), Vector2(22, 16), Color(0.95, 0.75, 0.2), Color(0.8, 0.1, 0.15)]]:
		var pos: Vector2 = TREE + g[0] - g[1] / 2.0
		draw_rect(Rect2(pos, g[1]), g[2])
		draw_rect(Rect2(pos + Vector2(g[1].x / 2.0 - 2.5, 0), Vector2(5, g[1].y)), g[3])
		draw_rect(Rect2(pos + Vector2(0, g[1].y / 2.0 - 2.5), Vector2(g[1].x, 5)), g[3])
		draw_circle(pos + Vector2(g[1].x / 2.0, 0), 4.0, g[3], true, -1.0, true)


func _bulb(i: int) -> Vector2:
	return Vector2(-20.0 + i * 40.0, 38.0 + sin(i * 1.7) * 3.0)


func _tree_point(i: int) -> Vector2:
	var r := RandomNumberGenerator.new()
	r.seed = 77 + i
	var h := r.randf()
	var half := (78.0 - h * 66.0) * 0.85
	return Vector2(TREE.x + r.randf_range(-half, half), TREE.y - 26.0 - h * 190.0)


func _draw_anim() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 1224
	# Schneeflocken vor dem Fenster
	for i in 14:
		var p := Vector2(386 + r.randf() * 148, fposmod(r.randf() * 40.0 + t * (8.0 + r.randf() * 6.0), 30.0) - 10.0)
		anim.draw_circle(p, r.randf_range(1.2, 2.2), Color(1.6, 1.6, 1.8), true, -1.0, true)
	# Lämpchen der Lichterkette
	for i in 34:
		var col: Color = [Color(2.4, 0.4, 0.3), Color(2.4, 1.9, 0.4), Color(0.4, 2.2, 0.6), Color(0.5, 0.9, 2.6)][i % 4]
		var on := 0.55 + 0.45 * sin(t * 2.2 + i * 1.3)
		anim.draw_circle(_bulb(i) + Vector2(0, 5), 3.6, col * on, true, -1.0, true)
	# Lichter am Baum
	for i in 22:
		if i % 3 != 0:
			var on := 0.5 + 0.5 * sin(t * 3.0 + i * 2.1)
			anim.draw_circle(_tree_point(i), 2.4, Color(2.6, 2.1, 1.0) * (0.5 + on), true, -1.0, true)
	# Stern auf der Spitze
	var top := Vector2(TREE.x, TOP_Y)
	var star := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + i * PI / 5.0
		star.append(top + Vector2(cos(a), sin(a)) * (13.0 if i % 2 == 0 else 5.5))
	anim.draw_colored_polygon(star, Color(2.6, 2.1, 0.6) * (0.85 + 0.15 * sin(t * 2.0)))
