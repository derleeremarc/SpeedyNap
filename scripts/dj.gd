class_name DJ
extends Node2D
## Ein gekaufter DJ: rollt mit seinem Pult neben Speedy, legt auf und alle Gegner
## tanzen (und kommen dabei kaum voran). Dazu Disco-Lichter überall.
## Danach packt er ein und rollt wieder davon. Er spielt 15 echte Sekunden lang,
## so lange wie seine Musik läuft - auch wenn das Spiel doppelt so schnell läuft.

const SETUP_TIME := 0.8
const FADE := 0.6

var spot := Vector2.ZERO
var t := 0.0
var phase := 0      ## 0 = kommt, 1 = legt auf, 2 = geht
var scratch := 0.0
var _from := Vector2.ZERO


func start(at: Vector2) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	spot = at
	_from = Vector2(1400, at.y)
	position = _from
	Sfx.play("swap", -4.0, 0.8, 0.0, 0.0)


func _process(delta: float) -> void:
	delta /= maxf(Engine.time_scale, 0.01)
	t += delta
	match phase:
		0:
			var k := clampf(t / SETUP_TIME, 0.0, 1.0)
			position = _from.lerp(spot, 1.0 - pow(1.0 - k, 3.0))
			if k >= 1.0:
				phase = 1
				t = 0.0
				Sfx.dj_start()
				Fx.float_text(Vector2(position.x, maxf(position.y - 120.0, 120.0)), L.t("DJ_SHOUT"), Color(2.2, 1.2, 2.4), 30, 50, 1.6)
				Fx.burst(position + Vector2(0, -40), Color(2.4, 1.0, 2.4), 30, 220.0, 0.6, 1.0)
		1:
			Game.disco_level = minf(1.0, t / FADE)
			if t >= Game.DJ_TIME or Game.over:
				phase = 2
				t = 0.0
				Sfx.dj_stop()
		2:
			Game.disco_level = maxf(0.0, 1.0 - t / FADE)
			if t > FADE:
				position = spot.lerp(_from, clampf((t - FADE) / SETUP_TIME, 0.0, 1.0))
			if t > FADE + SETUP_TIME:
				Game.disco_level = 0.0
				queue_free()
	scratch += delta
	queue_redraw()


func playing() -> bool:
	return phase == 1


func _draw() -> void:
	draw_colored_polygon(DrawUtil.ellipse(Vector2(0, 34), Vector2(70, 12)), Color(0, 0, 0, 0.3))
	var beat := Sfx.dj_beat() if phase == 1 else scratch * 2.0
	var squash := 0.0
	var lean := 0.0
	if phase == 1:
		# das ganze Pult pumpt im Takt
		squash = pow(absf(cos(beat * PI)), 4.0) * 0.07
		if t < 0.35:
			squash += sin(t / 0.35 * PI) * 0.16   # abgebremst
	elif phase == 0:
		lean = -0.14 * (1.0 - clampf(t / SETUP_TIME, 0.0, 1.0))   # lehnt sich in die Fahrt
	elif t > FADE:
		lean = 0.12
	else:
		squash = sin(t / FADE * PI) * 0.1   # verbeugt sich
	var foot := Vector2(0, 34)
	draw_set_transform_matrix(Transform2D(lean, Vector2(1.0 + squash * 0.7, 1.0 - squash), 0.0, foot) * Transform2D(0.0, -foot))
	paint(self, Vector2.ZERO, 1.0, beat, phase == 1)


## Zeichnet DJ samt Pult (auch fürs Icon im HUD, dann ohne Figur-Bewegung).
static func paint(ci: CanvasItem, o: Vector2, s: float, beat: float, live: bool) -> void:
	var bob := -absf(sin(beat * PI)) * 5.0 if live else 0.0
	var sway := sin(beat * PI * 0.5) * 0.12 if live else 0.0
	var skin := Color(0.55, 0.36, 0.24)
	var dark := Color(0.1, 0.08, 0.12)
	# --- Figur hinter dem Pult
	var head := o + Vector2(0, -62 + bob) * s
	var body := o + Vector2(0, -24 + bob * 0.5) * s
	# Hemd (Hawaii-pink) mit Blümchen
	ci.draw_colored_polygon(DrawUtil.ellipse(body, Vector2(25, 22) * s, sway), Color(1.0, 0.35, 0.65))
	for p: Vector2 in [Vector2(-12, -8), Vector2(10, -2), Vector2(-4, 8), Vector2(14, -14)]:
		ci.draw_circle(body + p.rotated(sway) * s, 3.2 * s, Color(1.6, 1.5, 0.5), true, -1.0, true)
	# Goldkette
	var chain := sin(beat * PI - 1.0) * 0.35 if live else 0.0
	ci.draw_arc(body + Vector2(0, -16) * s, 10.0 * s, 0.3 + chain, PI - 0.3 + chain, 12, Color(2.2, 1.7, 0.4), 2.2 * s, true)
	# Arme: einer am Plattenteller (scratcht), einer in der Luft
	var scratch_x := sin(beat * PI * 2.0) * 6.0 if live else 0.0
	ci.draw_line(body + Vector2(-18, -6) * s, o + Vector2(-30 + scratch_x, 2) * s, skin, 7.0 * s, true)
	var up := o + Vector2(28, -78 + sin(beat * PI) * 8.0) * s if live else o + Vector2(32, 0) * s
	ci.draw_line(body + Vector2(18, -8) * s, up, skin, 7.0 * s, true)
	ci.draw_circle(up, 5.0 * s, skin, true, -1.0, true)
	# Kopf mit riesigem Afro
	for p: Vector2 in [Vector2(-16, -10), Vector2(16, -10), Vector2(0, -20), Vector2(-10, -22), Vector2(10, -22), Vector2(-20, 2), Vector2(20, 2)]:
		# der Afro wabbelt dem Takt hinterher
		var wobble := Vector2(sin(beat * PI * 0.5 - 0.7), absf(sin(beat * PI - 1.0))) * 2.5 if live else Vector2.ZERO
		ci.draw_circle(head + (p.rotated(sway) + wobble * (-p.y / 22.0)) * s, 14.0 * s, Color(0.16, 0.1, 0.08), true, -1.0, true)
	ci.draw_colored_polygon(DrawUtil.ellipse(head, Vector2(15, 17) * s, sway), skin)
	# Sonnenbrille
	var eye_y := head + Vector2(0, -3).rotated(sway) * s
	for side: float in [-1.0, 1.0]:
		ci.draw_colored_polygon(DrawUtil.ellipse(eye_y + Vector2(side * 7, 0).rotated(sway) * s, Vector2(6.5, 4.5) * s, sway), dark)
		ci.draw_line(eye_y + Vector2(side * 7 - 3, -2).rotated(sway) * s, eye_y + Vector2(side * 7, -2.5).rotated(sway) * s,
			Color(1.8, 1.8, 2.2, 0.8), 1.2 * s, true)
	ci.draw_line(eye_y + Vector2(-1, -1).rotated(sway) * s, eye_y + Vector2(1, -1).rotated(sway) * s, dark, 2.0 * s, true)
	# breites Grinsen
	ci.draw_arc(head + Vector2(0, 5).rotated(sway) * s, 7.0 * s, 0.35 + sway, PI - 0.35 + sway, 12, Color(1.0, 0.95, 0.9), 3.0 * s, true)
	# Kopfhörer
	ci.draw_arc(head, 19.0 * s, PI + 0.35 + sway, TAU - 0.35 + sway, 18, Color(0.2, 0.2, 0.25), 4.0 * s, true)
	for side: float in [-1.0, 1.0]:
		ci.draw_colored_polygon(DrawUtil.ellipse(head + Vector2(side * 17, 1).rotated(sway) * s, Vector2(5, 8) * s, sway), Color(0.25, 0.25, 0.3))
		ci.draw_circle(head + Vector2(side * 18.5, 1).rotated(sway) * s, 2.2 * s, Color(2.4, 0.6, 2.0), true, -1.0, true)
	DrawUtil.headwear(ci, head + Vector2(0, -6) * s, Vector2(34, 32) * s, sin(beat * PI * 0.5 - 1.0) * 0.4, true)
	# --- Pult
	var desk := Rect2(o + Vector2(-58, -6) * s, Vector2(116, 40) * s)
	ci.draw_rect(desk, Color(0.14, 0.12, 0.18))
	ci.draw_rect(Rect2(desk.position, Vector2(desk.size.x, 7 * s)), Color(0.3, 0.28, 0.36))
	# Plattenteller
	for side: float in [-1.0, 1.0]:
		var c := o + Vector2(side * 30, -3) * s
		ci.draw_colored_polygon(DrawUtil.ellipse(c, Vector2(20, 6) * s), Color(0.05, 0.05, 0.06))
		ci.draw_colored_polygon(DrawUtil.ellipse(c, Vector2(6, 2) * s), Color(2.0, 0.5, 0.4) if side < 0 else Color(0.5, 1.4, 2.2))
		var a := beat * PI * 0.7 * side
		ci.draw_line(c, c + Vector2(cos(a) * 17, sin(a) * 5) * s, Color(0.35, 0.35, 0.4), 1.2 * s, true)
	# Lämpchen vorne, blinken im Takt
	var on := int(floor(beat)) if live else -1
	for i in 6:
		var col := Color.from_hsv(i / 6.0, 0.8, 1.0)
		var lit := live and (i + on) % 3 == 0
		ci.draw_circle(o + Vector2(-40 + i * 16, 20) * s, 3.5 * s, col * (2.4 if lit else 0.55), true, -1.0, true)
	ci.draw_string(ThemeDB.fallback_font, o + Vector2(-58, 15) * s, "DJ", HORIZONTAL_ALIGNMENT_CENTER, 116 * s,
		int(16 * s), Color(2.2, 1.9, 0.6) if live else Color(1.0, 0.85, 0.4))
