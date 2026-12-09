class_name Speedy
extends Node2D
## Speedy, der schwarze Kater, schläft auf seinem Kissen.
## Er schnarcht, dreht sich auf den Rücken und miaut im Traum.

const BLACK := Color(0.06, 0.06, 0.08)
const RIM := Color(0.34, 0.32, 0.46)
const PINK := Color(0.95, 0.55, 0.65)

var t := 0.0
var on_back := false
## 0 = auf der Seite, 1 = auf dem Rücken; dazwischen rollt er
var roll := 0.0
var roll_tween: Tween
var squash := 1.0
var snore_t := 3.0
var roll_t := 14.0
var meow_t := 9.0
var zzz_t := 1.0
var snore_puff := 0.0
var flinch_t := 0.0
var awake := false
## Schlafplatz je nach Karte: cushion, basket, box, pillow
var bed := "cushion"
var dream_t := 0.0     ## träumt: die Pfoten rennen
var twitch_t := 0.0    ## Ohr zuckt
var twitch_cd := 2.0
var wake_t := 0.0      ## seit dem Aufwachen

## Kopf: auf der Seite / auf dem Rücken. Der Scheitel zeigt auf dem Rücken nach links unten,
## Ohren, Mütze und Haube drehen mit.
const HEAD_SIDE := Vector2(-38, -18)
const HEAD_BACK := Vector2(-46, -4)
const HEAD_BACK_ANGLE := -2.35


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


func _process(delta: float) -> void:
	t += delta
	snore_puff = maxf(0.0, snore_puff - delta * 1.5)
	flinch_t = maxf(0.0, flinch_t - delta)
	dream_t = maxf(0.0, dream_t - delta)
	twitch_t = maxf(0.0, twitch_t - delta)
	queue_redraw()
	if awake:
		wake_t += delta
		return
	var restless := 1.0 - Game.sleep / Game.MAX_SLEEP
	twitch_cd -= delta
	if twitch_cd <= 0.0:
		# je unruhiger, desto öfter zuckt das Ohr
		twitch_cd = randf_range(1.5, 4.5) * (1.0 - restless * 0.7)
		twitch_t = 0.3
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
		dream_t = 2.5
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
	var to_back := not on_back
	on_back = to_back
	var from := roll
	var target := 1.0 if to_back else 0.0
	if roll_tween != null:
		roll_tween.kill()
	roll_tween = create_tween()
	var tw := roll_tween
	# ausholen, rollen, nachfedern
	tw.tween_property(self, "squash", 0.82, 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "squash", 1.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "roll", target, 0.6).from(from).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func(): Fx.burst(global_position + Vector2(0, -10), Color(1.2, 1.2, 1.6, 0.7), 10, 80.0, 0.4))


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
	if roll_tween != null:
		roll_tween.kill()
	roll = 0.0
	squash = 1.0
	wake_t = 0.0
	Sfx.purr_stop()
	Sfx.play("speedy_meow", 6.0, 0.8, 0.0, 0.0)  # MRRRAU!
	Fx.float_text(global_position + Vector2(0, -90), L.t("WAKE"), Color(2.4, 0.7, 0.4), 40, 70, 2.5)
	Fx.burst(global_position, Color(2.2, 1.5, 0.5), 50, 320.0, 0.8, 0.9)
	Fx.ring(global_position, Color(2.4, 0.8, 0.4), 220.0, 0.8, 8.0)


# ---------------------------------------------------------------- Zeichnen

func _e(center: Vector2, r: Vector2, col: Color) -> void:
	DrawUtil.disc(self, center, r, col)


func _poly(pts: Array, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array(pts), col)


func _draw() -> void:
	var restless := 1.0 - Game.sleep / Game.MAX_SLEEP
	var aura := Color(0.45, 0.35, 1.0, 0.4).lerp(Color(1.0, 0.25, 0.2, 0.45), restless)
	var glow := 1.0 + sin(t * 1.7) * 0.08
	draw_texture_rect(Fx.dot_texture(), Rect2(Vector2(-140, -120) * glow, Vector2(280, 200) * glow), false, aura)
	_draw_bed_back()
	# unruhiger Schlaf = schnellerer Atem
	var breath := t * 1.7 + sin(t * 0.5) * restless * 2.0
	var b := sin(breath) * 0.04 + snore_puff * 0.07
	var jolt := clampf(flinch_t / 0.3, 0.0, 1.0)
	var hop := -sin(jolt * PI) * 7.0
	var rolling := sin(clampf(roll, 0.0, 1.0) * PI)
	var size := Vector2(1.0 + b * 0.5 + (1.0 - squash) * 0.5, (1.0 + b) * squash * (1.0 - rolling * 0.3))
	var tilt := -rolling * 0.12
	if awake:
		# schiesst senkrecht hoch, landet mit Katzenbuckel
		var up := clampf(wake_t / 0.6, 0.0, 1.0)
		hop = -sin(up * PI) * 50.0
		size = Vector2(0.9, 1.22).lerp(Vector2(1.0, 1.08), up) + Vector2(0.0, sin(t * 30.0) * 0.015)
		tilt = sin(up * PI) * 0.15
	var body := Transform2D(tilt, size, 0.0, Vector2(sin(t * 70.0) * 8.0 * flinch_t, 8.0 + hop))
	draw_set_transform_matrix(body)
	if roll >= 0.5:
		_draw_back()
	else:
		_draw_side()
	# Der Kopf atmet versetzt zum Körper und dreht beim Rollen mit
	var at := HEAD_SIDE.lerp(HEAD_BACK, roll) + Vector2(0, sin(breath - 1.0) * 1.5 - snore_puff * 2.0 - rolling * 8.0)
	var angle := HEAD_BACK_ANGLE * roll + sin(breath - 1.0) * 0.03 - snore_puff * 0.08 + sin(jolt * PI) * 0.25
	if Game.disco_level > 0.0 and not awake:
		angle += sin(Sfx.dj_beat() * PI) * 0.12 * Game.disco_level   # wippt im Schlaf zur Musik
	var head := body * Transform2D(angle, at)
	draw_set_transform_matrix(head)
	_draw_head(restless, jolt)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_bed_front()
	# Mütze/Haube liegt vor dem Bettrand; der Zipfel hängt immer nach unten
	draw_set_transform_matrix(head)
	DrawUtil.headwear(self, Vector2(0, -6), Vector2(30, 31), 1.65 * roll + sin(breath - 1.8) * 0.12 + jolt * 0.5, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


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
		"crater":
			_e(Vector2(0, 18), Vector2(92, 34), Color(0.52, 0.52, 0.58))
			_e(Vector2(0, 14), Vector2(82, 27), Color(0.26, 0.26, 0.31))
			_e(Vector2(6, 18), Vector2(70, 20), Color(0.31, 0.31, 0.36))
			for k in 7:
				var a := PI + k * PI / 6.0
				DrawUtil.dot(self, Vector2(cos(a) * 86.0, 16.0 + sin(a) * 30.0), 3.0, Color(0.6, 1.2, 2.2))
		"sled":
			# Holzschlitten mit karierter Wolldecke
			for x: float in [-60.0, 60.0]:
				draw_line(Vector2(x, 34), Vector2(x, 20), Color(0.35, 0.2, 0.1), 5.0, true)
			for y: float in [36.0, 24.0]:
				draw_line(Vector2(-92, y), Vector2(82, y), Color(0.55, 0.55, 0.6), 4.0, true)
				draw_arc(Vector2(82, y - 8), 8.0, -PI / 2.0, PI / 2.0, 8, Color(0.55, 0.55, 0.6), 4.0, true)
			draw_rect(Rect2(-90, -6, 172, 28), Color(0.5, 0.3, 0.15))
			for x in range(-86, 80, 22):
				draw_line(Vector2(x, -6), Vector2(x, 22), Color(0.4, 0.23, 0.11), 2.0)
			_e(Vector2(-4, 4), Vector2(78, 18), Color(0.7, 0.15, 0.15))
			for k in 5:
				draw_line(Vector2(-70 + k * 32, -10), Vector2(-70 + k * 32, 20), Color(0.95, 0.85, 0.5, 0.5), 3.0, true)
		"nest":
			# grosses Nest aus Zweigen und Farnwedeln, daneben ein Ei
			_e(Vector2(0, 18), Vector2(92, 32), Color(0.32, 0.22, 0.12))
			_e(Vector2(0, 12), Vector2(80, 25), Color(0.45, 0.33, 0.18))
			var r := RandomNumberGenerator.new()
			r.seed = 5
			for k in 26:
				var a := r.randf() * TAU
				var c := Vector2(cos(a) * 82.0, 14.0 + sin(a) * 28.0)
				draw_line(c, c + Vector2.from_angle(a + r.randf_range(1.2, 1.9)) * r.randf_range(18, 30), Color(0.38, 0.26, 0.13), 3.0, true)
			_e(Vector2(0, 10), Vector2(64, 18), Color(0.3, 0.45, 0.2))
			_e(Vector2(70, 26), Vector2(13, 17), Color(0.9, 0.88, 0.75))
			DrawUtil.dot(self, Vector2(66, 20), 2.5, Color(0.45, 0.55, 0.3))
			DrawUtil.dot(self, Vector2(74, 32), 2.0, Color(0.45, 0.55, 0.3))
		"hay":
			# Heuhaufen von der Alp
			_e(Vector2(0, 18), Vector2(92, 32), Color(0.62, 0.5, 0.2))
			_e(Vector2(0, 12), Vector2(84, 26), Color(0.85, 0.72, 0.3))
			var r := RandomNumberGenerator.new()
			r.seed = 3
			for k in 34:
				var a := r.randf() * TAU
				var c := Vector2(cos(a) * r.randf_range(20.0, 86.0), 12.0 + sin(a) * r.randf_range(8.0, 28.0))
				draw_line(c, c + Vector2.from_angle(r.randf_range(-0.6, 0.6) + (PI if r.randf() < 0.5 else 0.0)) * r.randf_range(10, 20),
					Color(0.95, 0.82, 0.4) if k % 2 == 0 else Color(0.7, 0.56, 0.22), 2.0, true)
		"silk":
			# rotes Seidenkissen mit Goldmuster und Quasten
			_e(Vector2(0, 16), Vector2(86, 30), Color(0.5, 0.05, 0.06))
			_e(Vector2(0, 11), Vector2(80, 26), Color(0.82, 0.1, 0.1))
			for k in 5:
				draw_arc(Vector2(-48 + k * 24, 12), 8.0, 0.0, TAU, 12, Color(1.3, 0.95, 0.3, 0.8), 2.0, true)
			for c in [Vector2(-78, 16), Vector2(78, 16)]:
				draw_line(c, c + Vector2(0, 18), Color(1.3, 0.95, 0.3), 3.0, true)
				DrawUtil.dot(self, c + Vector2(0, 20), 4.0, Color(1.3, 0.95, 0.3))
		"amp":
			# Lautsprecherbox mit Gitterbespannung und Leuchtknöpfen
			draw_rect(Rect2(-88, -22, 176, 60), Color(0.08, 0.08, 0.1))
			draw_rect(Rect2(-82, -16, 164, 48), Color(0.18, 0.18, 0.22))
			for k in 8:
				draw_line(Vector2(-80, -12 + k * 6), Vector2(80, -12 + k * 6), Color(0.12, 0.12, 0.15), 2.0)
			draw_rect(Rect2(-88, -30, 176, 10), Color(0.75, 0.6, 0.3))
			for k in 5:
				DrawUtil.dot(self, Vector2(-60 + k * 30, -25), 3.0, Color(0.2, 0.2, 0.22))
			DrawUtil.dot(self, Vector2(70, -25), 3.0, Color(2.4, 0.4, 0.3))
		"gold":
			# schwarzer Kessel voller Goldmünzen
			_e(Vector2(0, 20), Vector2(88, 32), Color(0.1, 0.1, 0.12))
			_e(Vector2(0, 8), Vector2(82, 22), Color(0.2, 0.2, 0.24))
			_e(Vector2(0, 8), Vector2(74, 17), Color(1.3, 0.95, 0.25))
			var r := RandomNumberGenerator.new()
			r.seed = 11
			for k in 24:
				var a := r.randf() * TAU
				var c := Vector2(cos(a) * r.randf_range(0.0, 70.0), 8.0 + sin(a) * r.randf_range(0.0, 15.0))
				DrawUtil.disc(self, c, Vector2(6, 3.5), Color(1.7, 1.3, 0.35))
				draw_line(c + Vector2(-3, 0), c + Vector2(3, 0), Color(0.9, 0.6, 0.15), 1.0)
		"barrel":
			# liegendes Bierfass mit Eisenreifen und Zapfhahn
			_e(Vector2(0, 30), Vector2(92, 14), Color(0, 0, 0, 0.25))
			draw_rect(Rect2(-86, -14, 172, 46), Color(0.55, 0.34, 0.16))
			_e(Vector2(-86, 9), Vector2(10, 23), Color(0.45, 0.27, 0.12))
			_e(Vector2(86, 9), Vector2(10, 23), Color(0.62, 0.4, 0.2))
			_e(Vector2(86, 9), Vector2(6, 17), Color(0.5, 0.31, 0.14))
			for k in 6:
				draw_line(Vector2(-80, -8 + k * 7), Vector2(80, -8 + k * 7), Color(0.47, 0.28, 0.12), 1.5)
			for x: float in [-58.0, 58.0]:
				draw_rect(Rect2(x - 4, -15, 8, 48), Color(0.3, 0.3, 0.33))
			draw_rect(Rect2(90, 4, 10, 6), Color(1.3, 1.0, 0.35))
			draw_rect(Rect2(96, 8, 4, 10), Color(1.3, 1.0, 0.35))
		"chest":
			# offene Schatzkiste voller Goldmünzen
			_e(Vector2(0, 32), Vector2(92, 14), Color(0, 0, 0, 0.3))
			draw_rect(Rect2(-84, -30, 168, 22), Color(0.42, 0.24, 0.1))   # Deckel hinten
			draw_rect(Rect2(-84, -30, 168, 4), Color(1.3, 1.0, 0.35))
			draw_rect(Rect2(-80, -8, 160, 40), Color(0.5, 0.3, 0.13))
			_e(Vector2(0, -4), Vector2(78, 12), Color(1.4, 1.05, 0.3))
			var r := RandomNumberGenerator.new()
			r.seed = 17
			for k in 22:
				var c := Vector2(r.randf_range(-70, 70), r.randf_range(-12, 2))
				DrawUtil.disc(self, c, Vector2(6, 3.5), Color(1.7, 1.3, 0.35))
			DrawUtil.dot(self, Vector2(52, -8), 5.0, Color(1.8, 0.3, 0.35))
			DrawUtil.dot(self, Vector2(-40, -10), 4.0, Color(0.4, 1.6, 0.7))
		"throne":
			# rotes Samtkissen mit Goldborte und einer kleinen Krone
			_e(Vector2(0, 20), Vector2(88, 30), Color(0.4, 0.04, 0.1))
			_e(Vector2(0, 13), Vector2(82, 25), Color(0.65, 0.08, 0.16))
			for c in [Vector2(-80, 14), Vector2(80, 14), Vector2(-50, 36), Vector2(50, 36)]:
				DrawUtil.dot(self, c, 4.5, Color(1.4, 1.05, 0.35))
			var crown := Vector2(70, 26)
			draw_colored_polygon(PackedVector2Array([crown + Vector2(-12, 0), crown + Vector2(12, 0), crown + Vector2(13, -12),
				crown + Vector2(6, -6), crown + Vector2(0, -14), crown + Vector2(-6, -6), crown + Vector2(-13, -12)]), Color(1.5, 1.15, 0.35))
			DrawUtil.dot(self, crown + Vector2(0, -4), 2.2, Color(1.8, 0.3, 0.35))
		"shell":
			# grosse Muschel, darin eine Perle
			_e(Vector2(0, 18), Vector2(92, 30), Color(0.75, 0.55, 0.6))
			for k in 9:
				var a := PI + (k + 0.5) * PI / 9.0
				draw_line(Vector2(0, 30), Vector2(cos(a) * 88.0, 26.0 + sin(a) * 30.0), Color(0.62, 0.42, 0.48), 3.0, true)
			_e(Vector2(0, 12), Vector2(80, 22), Color(0.95, 0.78, 0.82))
			_e(Vector2(66, 22), Vector2(10, 10), Color(1.5, 1.5, 1.6))
			_e(Vector2(63, 19), Vector2(3, 3), Color(2.2, 2.2, 2.3))
		"towel":
			# gestreiftes Badetuch im Sand, dazu ein Sonnenschirm-Schatten und eine Muschel
			_e(Vector2(-10, 30), Vector2(110, 22), Color(0, 0, 0, 0.12))
			var cols := [Color(0.2, 0.75, 0.8), Color(1.0, 0.85, 0.3), Color(1.0, 0.55, 0.35)]
			for k in 6:
				draw_rect(Rect2(-90 + k * 30, -22, 30, 54), cols[k % 3])
			for k in 9:
				draw_line(Vector2(-92 + k * 3, 32), Vector2(-92 + k * 3, 38), Color(0.95, 0.9, 0.85), 1.5)
			DrawUtil.disc(self, Vector2(74, 26), Vector2(8, 6), Color(1.0, 0.8, 0.7))
		"mat":
			# blaue Turnmatte mit Handtuch und Trinkflasche
			_e(Vector2(0, 30), Vector2(98, 14), Color(0, 0, 0, 0.18))
			draw_rect(Rect2(-92, -14, 184, 46), Color(0.15, 0.3, 0.65))
			draw_rect(Rect2(-92, -14, 184, 6), Color(0.25, 0.42, 0.8))
			for k in 3:
				draw_line(Vector2(-92 + (k + 1) * 46, -14), Vector2(-92 + (k + 1) * 46, 32), Color(0.1, 0.2, 0.45), 2.0)
			draw_rect(Rect2(40, -10, 44, 22), Color(0.97, 0.97, 0.95))
			draw_rect(Rect2(40, 2, 44, 4), Color(0.85, 0.15, 0.2))
			draw_rect(Rect2(-86, 16, 10, 22), Color(0.3, 0.75, 0.9))
			draw_rect(Rect2(-85, 12, 8, 5), Color(0.15, 0.15, 0.18))
		"neon":
			# Bett mit leuchtendem Neonrahmen in Pink und Türkis
			_e(Vector2(0, 20), Vector2(110, 36), Color(2.0, 0.4, 1.4, 0.12))
			draw_rect(Rect2(-92, -16, 184, 50), Color(0.12, 0.08, 0.22))
			draw_rect(Rect2(-92, -16, 184, 50), Color(2.2, 0.4, 1.6), false, 3.0)
			draw_rect(Rect2(-86, -10, 172, 38), Color(0.4, 1.8, 2.4, 0.9), false, 1.5)
			for k in 4:
				draw_line(Vector2(-80 + k * 50, 0), Vector2(-50 + k * 50, 22), Color(0.4, 1.8, 2.4, 0.35), 1.5)
		"hammock":
			# bunt gestreifte Hängematte zwischen zwei Pfosten
			for x: float in [-104.0, 104.0]:
				draw_line(Vector2(x, -30), Vector2(x, 40), Color(0.45, 0.3, 0.18), 6.0)
			_e(Vector2(0, 42), Vector2(96, 10), Color(0, 0, 0, 0.16))
			var stripes := [Color(0.1, 0.6, 0.3), Color(1.0, 0.85, 0.15), Color(0.15, 0.35, 0.8), Color(0.95, 0.3, 0.3)]
			for k in 4:
				var pts := PackedVector2Array()
				for i in 13:
					var u := i / 12.0
					pts.append(Vector2(-90 + u * 180, -10 + k * 9 + sin(u * PI) * 20.0 * (1.0 - k * 0.1)))
				draw_polyline(pts, stripes[k], 10.0, true)
			for x: float in [-1.0, 1.0]:
				draw_line(Vector2(x * 104, -24), Vector2(x * 88, -10), Color(0.9, 0.85, 0.7), 2.0)
				draw_line(Vector2(x * 104, -24), Vector2(x * 88, 18), Color(0.9, 0.85, 0.7), 2.0)
		"fur":
			# dickes Fell auf einem Eisblock
			draw_rect(Rect2(-92, 6, 184, 34), Color(0.7, 0.85, 0.95))
			draw_rect(Rect2(-92, 6, 184, 6), Color(0.85, 0.95, 1.0))
			_e(Vector2(0, 10), Vector2(86, 24), Color(0.78, 0.62, 0.45))
			_e(Vector2(0, 7), Vector2(78, 19), Color(0.88, 0.74, 0.56))
			for k in 10:
				var a := k * TAU / 10.0
				draw_line(Vector2(cos(a) * 70.0, 7.0 + sin(a) * 17.0), Vector2(cos(a) * 84.0, 7.0 + sin(a) * 23.0), Color(0.78, 0.62, 0.45), 3.0, true)
		"cloud":
			# Wolke als Bett: Wölkchen rundherum, in der Mitte weich und hell
			for k in 9:
				var a := PI + (k + 0.5) * PI / 9.0
				draw_circle(Vector2(cos(a) * 74.0, 16.0 + sin(a) * 26.0), 20.0, Color(0.78, 0.74, 0.95), true, -1.0, true)
			_e(Vector2(0, 16), Vector2(86, 28), Color(0.86, 0.84, 0.98))
			_e(Vector2(0, 11), Vector2(76, 22), Color(0.98, 0.97, 1.0))
			_e(Vector2(-22, 5), Vector2(34, 8), Color(1.1, 1.1, 1.15))
		"pillow":
			_e(Vector2(0, 14), Vector2(84, 30), Color(0.78, 0.78, 0.86))
			_e(Vector2(0, 10), Vector2(80, 26), Color(0.95, 0.95, 0.99))
			_e(Vector2(-20, 4), Vector2(44, 10), Color(1.0, 1.0, 1.0))
		_:
			_e(Vector2(0, 20), Vector2(78, 27), Color(0.4, 0.08, 0.16))
			_e(Vector2(0, 13), Vector2(72, 22), Color(0.6, 0.15, 0.26))
			_e(Vector2(-12, 8), Vector2(40, 9), Color(0.7, 0.22, 0.33))
			for c in [Vector2(-74, 14), Vector2(74, 14), Vector2(-46, 34), Vector2(46, 34)]:
				DrawUtil.dot(self, c, 4.0, Color(1.4, 1.05, 0.4))


## Teile des Schlafplatzes, die vor dem Kater liegen (Kartonwand, Korbrand).
func _draw_bed_front() -> void:
	match bed:
		"box":
			draw_rect(Rect2(-84, 18, 168, 26), Color(0.55, 0.39, 0.23))
			draw_line(Vector2(-84, 18), Vector2(84, 18), Color(0.66, 0.5, 0.3), 3.0)
			draw_rect(Rect2(-24, 24, 48, 12), Color(0.85, 0.8, 0.7))
			draw_string(ThemeDB.fallback_font, Vector2(-22, 34), "SPEEDY", HORIZONTAL_ALIGNMENT_CENTER, 44, 10, Color(0.3, 0.2, 0.1))
		"nest":
			# vorderer Nestrand aus Zweigen
			var r := RandomNumberGenerator.new()
			r.seed = 9
			for k in 14:
				var a := lerpf(0.25, PI - 0.25, k / 13.0)
				var c := Vector2(cos(a) * 84.0, 14.0 + sin(a) * 28.0)
				draw_line(c + Vector2(-14, r.randf_range(-3, 3)), c + Vector2(14, r.randf_range(-3, 3)), Color(0.4, 0.27, 0.13), 4.0, true)
		"cloud":
			for k in 7:
				var a := lerpf(0.3, PI - 0.3, k / 6.0)
				var c := Vector2(cos(a) * 78.0, 18.0 + sin(a) * 24.0)
				draw_circle(c + Vector2(0, 3), 15.0, Color(0.78, 0.74, 0.95), true, -1.0, true)
				draw_circle(c, 14.0, Color(0.98, 0.97, 1.0), true, -1.0, true)
		"basket":
			var rim := PackedVector2Array()
			for i in 17:
				var a := lerpf(0.15, PI - 0.15, i / 16.0)
				rim.append(Vector2(cos(a) * 84.0, 12.0 + sin(a) * 31.0))
			draw_polyline(rim, Color(0.5, 0.33, 0.16), 7.0, true)


func _draw_side() -> void:
	var restless := 1.0 - Game.sleep / Game.MAX_SLEEP
	var chest := sin(t * 1.7 - 0.5) * 1.3
	_e(Vector2(8, -12), Vector2(50, 26 + chest), RIM)
	_e(Vector2(8, -12), Vector2(48, 24 + chest), BLACK)
	if awake:
		# gesträubter Schwanz, steil in die Höhe
		var up := PackedVector2Array()
		for i in 8:
			up.append(Vector2(52 + sin(i * 0.5) * 8.0 + sin(t * 25.0 + i) * 1.2, -14.0 - i * 8.0))
		DrawUtil.stroke(self, up, RIM, 17.0)
		DrawUtil.stroke(self, up, BLACK, 14.0)
	else:
		# Schwanz um den Körper gewickelt: die Spitze schlägt ab und zu, unruhig öfter
		var flick := maxf(0.0, sin(t * (0.9 + restless * 1.5)) - 0.4) * sin(t * 9.0) * (6.0 + restless * 10.0)
		var tail := PackedVector2Array()
		for i in 14:
			var a := lerpf(-0.2, 2.35, i / 13.0)
			var end := maxf(0.0, (i - 8) / 5.0)
			var wiggle := sin(t * 2.0 - i * 0.4) * 3.0 * end - absf(flick) * end * end
			tail.append(Vector2(8 + cos(a) * 54 + flick * end * 0.3, -6 + sin(a) * 22 + wiggle))
		DrawUtil.stroke(self, tail, RIM, 13.0)
		DrawUtil.stroke(self, tail, BLACK, 10.0)
	# Pfote: zuckt und läuft im Traum
	var run := Vector2(sin(t * 16.0) * 5.0, -absf(cos(t * 16.0)) * 3.0) if dream_t > 0.0 else Vector2.ZERO
	if twitch_t > 0.0:
		run.x -= sin(twitch_t / 0.3 * PI) * 2.5
	_e(Vector2(-16, 6) + run, Vector2(12, 7), RIM)
	_e(Vector2(-16, 6) + run, Vector2(11, 6), BLACK)


func _draw_back() -> void:
	var tail := PackedVector2Array()
	for i in 9:
		tail.append(Vector2(40 + i * 4.5, -4 + sin(t * 1.8 - i * 0.6) * (1.0 + i * 0.7) - i * 0.8))
	DrawUtil.stroke(self, tail, RIM, 13.0)
	DrawUtil.stroke(self, tail, BLACK, 10.0)
	var paws := [
		[Vector2(-22, -20), Vector2(-28, -46)],
		[Vector2(-6, -24), Vector2(-6, -50)],
		[Vector2(16, -24), Vector2(20, -48)],
		[Vector2(30, -18), Vector2(40, -40)],
	]
	for i in paws.size():
		var base: Vector2 = paws[i][0]
		var tip: Vector2 = paws[i][1] + Vector2(sin(t * 2.0 + i) * 2.5, cos(t * 1.6 + i) * 1.5)
		if dream_t > 0.0:
			tip += Vector2(sin(t * 16.0 + i * PI * 0.5) * 8.0, maxf(0.0, cos(t * 16.0 + i * PI * 0.5)) * 7.0)
		var knee := (base + tip) * 0.5 + Vector2(3.0 + sin(t * 2.0 + i - 0.8) * 2.0, 0)
		var limb := PackedVector2Array([base, knee, tip])
		DrawUtil.stroke(self, limb, RIM, 13.0)
		DrawUtil.stroke(self, limb, BLACK, 10.0)
		DrawUtil.dot(self, tip, 3.5, PINK)
	var belly := sin(t * 1.7 - 0.6) * 1.6
	_e(Vector2(2, -8), Vector2(48, 21 + belly), RIM)
	_e(Vector2(2, -8), Vector2(46, 19 + belly), BLACK)
	_e(Vector2(0, -14 - belly), Vector2(28, 9 + belly * 0.5), Color(0.15, 0.15, 0.19))


## Kopf in eigenen Koordinaten (Mitte = 0/0, Scheitel oben); wird als Ganzes gedreht.
func _draw_head(restless: float, jolt: float) -> void:
	_e(Vector2.ZERO, Vector2(23, 21), RIM)
	var twitch := sin(twitch_t / 0.3 * PI) * 0.4 + sin(twitch_t * 60.0) * twitch_t * 0.3
	for side: float in [-1.0, 1.0]:
		var tall := Vector2(-2, -5) if awake else Vector2.ZERO
		var ear: Array
		var inner: Array
		if side < 0.0:
			ear = [Vector2(-17, -9), Vector2(-21, -33) + tall, Vector2(-3, -19)]
			inner = [Vector2(-15, -13), Vector2(-18, -27) + tall, Vector2(-7, -18)]
		else:
			ear = [Vector2(3, -19), Vector2(14, -35) + Vector2(-tall.x, tall.y), Vector2(19, -11)]
			inner = [Vector2(7, -18), Vector2(13, -29) + Vector2(-tall.x, tall.y), Vector2(16, -14)]
		# zucken abwechselnd, bei Treffern angelegt
		var rot := side * jolt * 0.55
		if (side > 0.0) == (int(t * 0.3) % 2 == 0):
			rot += twitch
		var pivot: Vector2 = (ear[0] + ear[2]) * 0.5
		for i in 3:
			ear[i] = pivot + (ear[i] - pivot).rotated(rot)
			inner[i] = pivot + (inner[i] - pivot).rotated(rot)
		DrawUtil.stroke(self, PackedVector2Array(ear + [ear[0]]), RIM, 3.0)
		_poly(ear, BLACK)
		_poly(inner, Color(0.55, 0.3, 0.35))
	_e(Vector2.ZERO, Vector2(21, 19), BLACK)
	var line := Color(0.75, 0.75, 0.9)
	var iris := Color(1.6, 2.0, 0.35)
	for ex: float in [-8.0, 8.0]:
		if awake:
			_e(Vector2(ex, -2), Vector2(5, 5.5), iris)
			_e(Vector2(ex, -2), Vector2(1.3, 4), BLACK)
			DrawUtil.line(self, Vector2(ex * 1.6, -11), Vector2(ex * 0.4, -7), line, 2.0)   # finster
		elif jolt > 0.0:
			# zugekniffen
			var out := signf(ex) * 4.0
			DrawUtil.line(self, Vector2(ex + out, -6), Vector2(ex - out, -3), line, 2.0)
			DrawUtil.line(self, Vector2(ex - out, -3), Vector2(ex + out, 0), line, 2.0)
		elif restless > 0.7 and ex > 0.0 and sin(t * 1.3) > 0.55:
			# ein Auge geht schon einen Spalt auf
			_e(Vector2(ex, -2), Vector2(4.5, 2.2), iris)
			_e(Vector2(ex + sin(t * 4.0) * 1.5, -2), Vector2(1.2, 2.0), BLACK)
		else:
			DrawUtil.arc(self, Vector2(ex, -3), 4.5, 0.25, PI - 0.25, 8, line, 2.0)
			if restless > 0.45:
				DrawUtil.line(self, Vector2(ex * 1.5, -11), Vector2(ex * 0.5, -8), line.darkened(0.3), 1.5)   # runzelt die Stirn
	_poly([Vector2(-3, 6), Vector2(3, 6), Vector2(0, 9)], PINK)
	var open := 1.5 if awake else snore_puff
	if open > 0.1:
		_e(Vector2(0, 11 + open), Vector2(2.4, 1.0 + open * 2.4), Color(0.6, 0.2, 0.3))
	# Schnurrhaare vibrieren beim Schnarchen
	var buzz := sin(t * 45.0) * snore_puff * 1.5 + sin(twitch_t / 0.3 * PI) * 1.5
	var hair := Color(0.8, 0.8, 0.9, 0.45)
	for k in 3:
		DrawUtil.line(self, Vector2(-8, 9 + k * 2.5), Vector2(-30, 5 + k * 4.5 + buzz), hair, 1.0)
		DrawUtil.line(self, Vector2(8, 9 + k * 2.5), Vector2(28, 5 + k * 4.5 - buzz), hair, 1.0)


