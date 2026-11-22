class_name DiscoLights
extends Node2D
## Disco-Effekte, solange der DJ auflegt: Spiegelkugel, drehende Lichtkegel und
## bunte Lichtflecken über dem ganzen Spielfeld. Stärke = Game.disco_level.

const BALL := Vector2(640, 118)
const BEAMS := 8
const SPOTS := 16

var t := 0.0
var ball: Node2D   ## eigene Ebene ohne additives Mischen, damit die Kugel nicht durchscheint


func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	ball = Node2D.new()
	add_child(ball)
	ball.draw.connect(_draw_ball)


func _process(delta: float) -> void:
	if Game.disco_level <= 0.0:
		if visible:
			visible = false
		return
	visible = true
	t += delta
	queue_redraw()
	ball.queue_redraw()


func _draw() -> void:
	var lv := Game.disco_level
	var o := _ball_pos()
	var beat := Sfx.dj_beat()
	var pulse := 0.75 + 0.25 * absf(cos(beat * PI))
	# Lichtkegel von der Kugel aus
	for i in BEAMS:
		var a := PI * 0.5 + sin(t * 0.7 + i * 1.3) * 1.1
		var w := 0.09
		var length := 900.0
		var col := Color.from_hsv(fmod(i / float(BEAMS) + t * 0.05, 1.0), 0.85, 1.0)
		col.a = 0.10 * lv * pulse
		var tip := o + Vector2(cos(a - w), sin(a - w)) * length
		var tip2 := o + Vector2(cos(a + w), sin(a + w)) * length
		draw_colored_polygon(PackedVector2Array([o, tip, tip2]), col)
	# Lichtflecken auf dem Boden
	for i in SPOTS:
		var p := Vector2(640 + sin(t * (0.35 + i * 0.037) + i * 2.1) * 600.0,
			400 + cos(t * (0.29 + i * 0.041) + i * 1.7) * 290.0)
		var col := Color.from_hsv(fmod(i * 0.137 + t * 0.08, 1.0), 0.75, 1.0)
		col.a = 0.16 * lv * pulse
		draw_colored_polygon(DrawUtil.ellipse(p, Vector2(46, 26)), col)
		col.a *= 0.6
		draw_colored_polygon(DrawUtil.ellipse(p, Vector2(24, 14)), col)


func _ball_pos() -> Vector2:
	return BALL + Vector2(0, (1.0 - Game.disco_level) * -160.0)


func _draw_ball() -> void:
	var lv := Game.disco_level
	# Spiegelkugel, die von oben herunterfährt
	var c := _ball_pos()
	ball.draw_line(Vector2(c.x, 60), c + Vector2(0, -24), Color(0.5, 0.5, 0.55, lv), 2.0)
	ball.draw_circle(c, 25.0, Color(0.85, 0.85, 1.0, lv * 0.9), true, -1.0, true)
	ball.draw_circle(c, 23.0, Color(0.5, 0.5, 0.6, lv), true, -1.0, true)
	for row in 5:
		for col_i in 8:
			var ang := col_i / 8.0 * TAU + t * 1.5
			var x := cos(ang)
			if x < -0.1:
				continue
			var y := (row - 2) / 2.4
			var r := sqrt(maxf(0.0, 1.0 - y * y)) * 22.0
			var p := c + Vector2(sin(ang) * r, y * 22.0)
			var shine := 0.6 + 1.6 * maxf(0.0, sin(ang * 3.0 + t * 4.0 + row))
			ball.draw_rect(Rect2(p - Vector2(2.5, 2.5), Vector2(5, 5)), Color(shine, shine, shine * 1.1, lv))
	# Funkeln
	for i in 4:
		var a := t * 2.0 + i * PI * 0.5
		var sp := c + Vector2(cos(a), sin(a)) * 30.0
		var k := maxf(0.0, sin(t * 6.0 + i * 1.7))
		ball.draw_line(sp - Vector2(6, 0) * k, sp + Vector2(6, 0) * k, Color(2.5, 2.5, 2.8, lv * k), 1.5)
		ball.draw_line(sp - Vector2(0, 6) * k, sp + Vector2(0, 6) * k, Color(2.5, 2.5, 2.8, lv * k), 1.5)
