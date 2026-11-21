class_name Speedy
extends Node2D
## Speedy, der schwarze Kater, schläft auf seinem Kissen.
## Er schnarcht, dreht sich auf den Rücken und miaut im Traum.

const BLACK := Color(0.06, 0.06, 0.08)
const RIM := Color(0.34, 0.32, 0.46)
const PINK := Color(0.95, 0.55, 0.65)

var t := 0.0
var on_back := false
var squash := 1.0
var snore_t := 3.0
var roll_t := 14.0
var meow_t := 9.0
var zzz_t := 1.0
var snore_puff := 0.0
var flinch_t := 0.0
var awake := false
var eating := false
var food_left := 0.0
## Schlafplatz je nach Karte: cushion, basket, box, pillow
var bed := "cushion"


func _process(delta: float) -> void:
	t += delta
	snore_puff = maxf(0.0, snore_puff - delta * 1.5)
	flinch_t = maxf(0.0, flinch_t - delta)
	queue_redraw()
	if awake:
		return
	var restless := 1.0 - Game.sleep / Game.MAX_SLEEP
	zzz_t -= delta
	if zzz_t <= 0.0:
		zzz_t = randf_range(0.9, 1.6) + restless
		var z := "Z" if randf() < 0.5 else "z"
		Fx.float_text(global_position + Vector2(randf_range(-30.0, 10.0), -60), z,
			Color(0.8, 0.85, 1.6, 0.9), randi_range(16, 28), 70, 2.2)
	snore_t -= delta
	if snore_t <= 0.0:
		snore_t = randf_range(5.0, 9.0)
		snore()
	roll_t -= delta
	if roll_t <= 0.0:
		roll_t = randf_range(12.0, 22.0) * (1.0 - restless * 0.6)
		roll_over()
	meow_t -= delta
	if meow_t <= 0.0:
		meow_t = randf_range(13.0, 24.0)
		var lines := L.arr("DREAM_LINES")
		var idx := randi() % lines.size()
		var line: String = lines[idx]
		if idx == 0 or idx == 2:
			Sfx.play("speedy_meow", -6.0, 1.0, 0.06, 1.0)  # leise im Traum
		Fx.float_text(global_position + Vector2(-30, -80), line, Color(1.5, 1.1, 1.7), 18, 40, 2.5)


func snore() -> void:
	snore_puff = 1.0
	var restless := 1.0 - Game.sleep / Game.MAX_SLEEP
	Sfx.play("snore", -7.0, 1.0 + restless * 0.15, 0.05, 1.0)
	Fx.float_text(global_position + Vector2(-10, -70), L.t("SNORE"), Color(1.1, 1.1, 1.3), 20, 50, 1.8)


func roll_over() -> void:
	var tw := create_tween()
	tw.tween_property(self, "squash", 0.55, 0.18).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): on_back = not on_back)
	tw.tween_property(self, "squash", 1.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Fx.burst(global_position + Vector2(0, -10), Color(1.2, 1.2, 1.6, 0.7), 10, 80.0, 0.4)


## Speedy frisst im Schlaf eine Portion Nassfutter und schläft danach tiefer.
func eat(amount: float) -> void:
	if eating or awake:
		return
	eating = true
	food_left = 1.0
	Sfx.purr_eat()
	if on_back:
		roll_over()
	Fx.burst(global_position + Vector2(-95, 20), Color(1.6, 1.3, 0.9), 14, 120.0, 0.4)
	Fx.float_text(global_position + Vector2(-95, -10), L.t("SNIFF"), Color(1.5, 1.3, 1.0), 16, 30, 1.0)
	var tw := create_tween()
	for k in 3:
		tw.tween_interval(0.7)
		tw.tween_callback(func():
			snore_puff = 0.6
			food_left = 1.0 - (k + 1) / 3.0
			Fx.float_text(global_position + Vector2(-70 + k * 15, -40), L.t("SMACK"), Color(1.8, 1.4, 1.0), 18, 35, 1.0)
			Fx.burst(global_position + Vector2(-95, 18), Color(0.9, 0.6, 0.4), 6, 70.0, 0.3, 0.4, 120.0))
	tw.tween_interval(0.5)
	tw.tween_callback(func():
		Game.restore(amount)
		Fx.burst(global_position + Vector2(0, -20), Color(2.2, 0.8, 1.4), 30, 200.0, 0.55, 0.9)
		Fx.ring(global_position, Color(1.4, 1.0, 2.2), 140.0, 0.7, 5.0)
		Fx.float_text(global_position + Vector2(0, -80), L.t("PURR_AFTER_FOOD"), Color(1.8, 1.3, 2.0), 22, 50, 2.0))
	tw.tween_interval(1.5)
	tw.tween_callback(func():
		eating = false
		if not awake:
			Sfx.purr_sleep())


func flinch() -> void:
	flinch_t = maxf(flinch_t, 0.3)


func hit() -> void:
	if awake:
		return
	flinch_t = 0.5
	Sfx.play("slap", -3.0, 1.0, 0.1, 0.15)
	Fx.float_text(global_position + Vector2(0, -70), L.arr("HIT_LINES").pick_random(), Color(2.2, 0.8, 0.6), 24, 40, 1.2)


func wake_up() -> void:
	awake = true
	on_back = false
	squash = 1.0
	Sfx.purr_stop()
	Sfx.play("speedy_meow", 6.0, 0.8, 0.0, 0.0)  # MRRRAU!
	Fx.float_text(global_position + Vector2(0, -90), L.t("WAKE"), Color(2.4, 0.7, 0.4), 40, 70, 2.5)
	Fx.burst(global_position, Color(2.2, 1.5, 0.5), 50, 320.0, 0.8, 0.9)
	Fx.ring(global_position, Color(2.4, 0.8, 0.4), 220.0, 0.8, 8.0)


# ---------------------------------------------------------------- Zeichnen

func _e(center: Vector2, r: Vector2, col: Color) -> void:
	draw_colored_polygon(DrawUtil.ellipse(center, r), col)


func _poly(pts: Array, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array(pts), col)


func _draw() -> void:
	var restless := 1.0 - Game.sleep / Game.MAX_SLEEP
	var aura := Color(0.45, 0.35, 1.0, 0.4).lerp(Color(1.0, 0.25, 0.2, 0.45), restless)
	var glow := 1.0 + sin(t * 1.7) * 0.08
	draw_texture_rect(Fx.dot_texture(), Rect2(Vector2(-140, -120) * glow, Vector2(280, 200) * glow), false, aura)
	_draw_bed_back()
	if eating:
		_draw_bowl(Vector2(-95, 24))
	# Kater mit Atmung
	var b := sin(t * 1.7) * 0.035 + snore_puff * 0.07
	var sx := sin(t * 70.0) * 8.0 * flinch_t
	draw_set_transform(Vector2(sx, 8), 0.0, Vector2(1.0 + b * 0.5, (1.0 + b) * squash))
	if on_back and not awake:
		_draw_back()
	else:
		_draw_side()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_bed_front()


## Schlafplatz hinter/unter dem Kater.
func _draw_bed_back() -> void:
	_e(Vector2(0, 34), Vector2(86, 18), Color(0, 0, 0, 0.35))
	match bed:
		"basket":
			_e(Vector2(0, 16), Vector2(86, 34), Color(0.42, 0.27, 0.13))
			_e(Vector2(0, 12), Vector2(80, 29), Color(0.55, 0.37, 0.18))
			for k in 9:
				var x := -64.0 + k * 16.0
				draw_line(Vector2(x, -6), Vector2(x + 4, 34), Color(0.45, 0.3, 0.14), 2.0, true)
			_e(Vector2(0, 10), Vector2(68, 22), Color(0.62, 0.18, 0.2))
			for k in 6:
				draw_line(Vector2(-60 + k * 24, -8), Vector2(-60 + k * 24, 28), Color(0.75, 0.62, 0.3, 0.6), 2.0, true)
		"box":
			draw_colored_polygon(PackedVector2Array([Vector2(-88, -30), Vector2(-60, -54), Vector2(60, -54), Vector2(88, -30)]), Color(0.62, 0.46, 0.28))
			draw_rect(Rect2(-84, -32, 168, 72), Color(0.48, 0.34, 0.2))
			draw_rect(Rect2(-78, -28, 156, 62), Color(0.36, 0.25, 0.15))
		"pillow":
			_e(Vector2(0, 14), Vector2(84, 30), Color(0.78, 0.78, 0.86))
			_e(Vector2(0, 10), Vector2(80, 26), Color(0.95, 0.95, 0.99))
			_e(Vector2(-20, 4), Vector2(44, 10), Color(1.0, 1.0, 1.0))
		_:
			_e(Vector2(0, 20), Vector2(78, 27), Color(0.4, 0.08, 0.16))
			_e(Vector2(0, 13), Vector2(72, 22), Color(0.6, 0.15, 0.26))
			_e(Vector2(-12, 8), Vector2(40, 9), Color(0.7, 0.22, 0.33))
			for c in [Vector2(-74, 14), Vector2(74, 14), Vector2(-46, 34), Vector2(46, 34)]:
				draw_circle(c, 4.0, Color(1.4, 1.05, 0.4), true, -1.0, true)


## Teile des Schlafplatzes, die vor dem Kater liegen (Kartonwand, Korbrand).
func _draw_bed_front() -> void:
	match bed:
		"box":
			draw_rect(Rect2(-84, 18, 168, 26), Color(0.55, 0.39, 0.23))
			draw_line(Vector2(-84, 18), Vector2(84, 18), Color(0.66, 0.5, 0.3), 3.0)
			draw_rect(Rect2(-24, 24, 48, 12), Color(0.85, 0.8, 0.7))
			draw_string(ThemeDB.fallback_font, Vector2(-22, 34), "SPEEDY", HORIZONTAL_ALIGNMENT_CENTER, 44, 10, Color(0.3, 0.2, 0.1))
		"basket":
			var rim := PackedVector2Array()
			for i in 17:
				var a := lerpf(0.15, PI - 0.15, i / 16.0)
				rim.append(Vector2(cos(a) * 84.0, 12.0 + sin(a) * 31.0))
			draw_polyline(rim, Color(0.5, 0.33, 0.16), 7.0, true)


func _draw_bowl(p: Vector2) -> void:
	_e(p + Vector2(0, 8), Vector2(26, 7), Color(0, 0, 0, 0.35))
	_e(p, Vector2(24, 8), Color(0.25, 0.5, 0.85))
	if food_left > 0.0:
		_e(p + Vector2(0, -2), Vector2(19 * food_left + 2, 4.5 * food_left + 1), Color(0.55, 0.32, 0.2))
		_e(p + Vector2(-4, -4), Vector2(6 * food_left + 1, 2 * food_left + 0.5), Color(0.7, 0.45, 0.3))
	draw_polyline(DrawUtil.closed(DrawUtil.ellipse(p, Vector2(24, 8))), Color(0.6, 0.8, 1.2), 2.0, true)
	draw_rect(Rect2(p.x - 22, p.y, 44, 10), Color(0.2, 0.42, 0.75))
	_e(p + Vector2(0, 10), Vector2(22, 4), Color(0.2, 0.42, 0.75))
	draw_string(ThemeDB.fallback_font, p + Vector2(-20, 13), "SPEEDY", HORIZONTAL_ALIGNMENT_CENTER, 40, 9, Color(1.4, 1.4, 1.6))


func _draw_side() -> void:
	_e(Vector2(8, -12), Vector2(50, 26), RIM)
	_e(Vector2(8, -12), Vector2(48, 24), BLACK)
	# Schwanz um den Körper gewickelt
	var tail := PackedVector2Array()
	for i in 14:
		var a := lerpf(-0.2, 2.35, i / 13.0)
		var wiggle := sin(t * 2.0) * 3.0 * (i / 13.0) if i > 9 else 0.0
		tail.append(Vector2(8 + cos(a) * 54, -6 + sin(a) * 22 + wiggle))
	draw_polyline(tail, RIM, 13.0, true)
	draw_polyline(tail, BLACK, 10.0, true)
	# Pfote
	_e(Vector2(-16, 6), Vector2(12, 7), RIM)
	_e(Vector2(-16, 6), Vector2(11, 6), BLACK)
	# Kopf
	_e(Vector2(-38, -18), Vector2(23, 21), RIM)
	var ear_l := [Vector2(-55, -27), Vector2(-59, -51), Vector2(-41, -37)]
	var ear_r := [Vector2(-35, -37), Vector2(-24, -53), Vector2(-19, -29)]
	if awake:
		ear_l = [Vector2(-55, -27), Vector2(-62, -56), Vector2(-41, -37)]
		ear_r = [Vector2(-35, -37), Vector2(-20, -58), Vector2(-19, -29)]
	draw_polyline(PackedVector2Array(ear_l + [ear_l[0]]), RIM, 3.0, true)
	draw_polyline(PackedVector2Array(ear_r + [ear_r[0]]), RIM, 3.0, true)
	_poly(ear_l, BLACK)
	_poly(ear_r, BLACK)
	_e(Vector2(-38, -18), Vector2(21, 19), BLACK)
	_poly([Vector2(-53, -31), Vector2(-56, -45), Vector2(-45, -36)], Color(0.55, 0.3, 0.35))
	_poly([Vector2(-31, -36), Vector2(-25, -47), Vector2(-22, -32)], Color(0.55, 0.3, 0.35))
	if awake:
		_e(Vector2(-46, -20), Vector2(5, 4.5), Color(1.6, 2.0, 0.35))
		_e(Vector2(-30, -20), Vector2(5, 4.5), Color(1.6, 2.0, 0.35))
		_e(Vector2(-46, -20), Vector2(1.3, 4), BLACK)
		_e(Vector2(-30, -20), Vector2(1.3, 4), BLACK)
	else:
		draw_arc(Vector2(-46, -21), 4.5, 0.25, PI - 0.25, 10, Color(0.75, 0.75, 0.9), 2.0, true)
		draw_arc(Vector2(-30, -21), 4.5, 0.25, PI - 0.25, 10, Color(0.75, 0.75, 0.9), 2.0, true)
	_poly([Vector2(-41, -12), Vector2(-35, -12), Vector2(-38, -9)], PINK)
	for k in 3:
		draw_line(Vector2(-46, -9 + k * 2.5), Vector2(-68, -13 + k * 4.5), Color(0.8, 0.8, 0.9, 0.45), 1.0, true)
		draw_line(Vector2(-30, -9 + k * 2.5), Vector2(-10, -13 + k * 4.5), Color(0.8, 0.8, 0.9, 0.45), 1.0, true)


func _draw_back() -> void:
	var tail := PackedVector2Array()
	for i in 9:
		tail.append(Vector2(40 + i * 4.5, -4 + sin(i * 0.5 + t * 1.5) * 4.0 - i * 0.8))
	draw_polyline(tail, RIM, 13.0, true)
	draw_polyline(tail, BLACK, 10.0, true)
	var paws := [
		[Vector2(-22, -20), Vector2(-28, -46)],
		[Vector2(-6, -24), Vector2(-6, -50)],
		[Vector2(16, -24), Vector2(20, -48)],
		[Vector2(30, -18), Vector2(40, -40)],
	]
	for i in paws.size():
		var base: Vector2 = paws[i][0]
		var tip: Vector2 = paws[i][1] + Vector2(sin(t * 2.0 + i) * 2.5, cos(t * 1.6 + i) * 1.5)
		draw_line(base, tip, RIM, 13.0, true)
		draw_line(base, tip, BLACK, 10.0, true)
		draw_circle(tip, 3.5, PINK, true, -1.0, true)
	_e(Vector2(2, -8), Vector2(48, 21), RIM)
	_e(Vector2(2, -8), Vector2(46, 19), BLACK)
	_e(Vector2(0, -14), Vector2(28, 9), Color(0.15, 0.15, 0.19))
	# Kopf verkehrt herum, Ohren nach unten
	_e(Vector2(-46, -4), Vector2(21, 21), RIM)
	_poly([Vector2(-58, 8), Vector2(-64, 28), Vector2(-48, 14)], BLACK)
	_poly([Vector2(-40, 14), Vector2(-30, 28), Vector2(-30, 8)], BLACK)
	_e(Vector2(-46, -4), Vector2(19, 19), BLACK)
	draw_arc(Vector2(-53, 2), 4.5, PI + 0.25, TAU - 0.25, 10, Color(0.75, 0.75, 0.9), 2.0, true)
	draw_arc(Vector2(-39, 2), 4.5, PI + 0.25, TAU - 0.25, 10, Color(0.75, 0.75, 0.9), 2.0, true)
	_poly([Vector2(-49, -5), Vector2(-43, -5), Vector2(-46, -8)], PINK)
	_e(Vector2(-46, -13), Vector2(3, 2.4), Color(1.0, 0.45, 0.55))
