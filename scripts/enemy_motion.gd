class_name EnemyMotion
## Bewegungslehre der Gegner (nur Optik, keine Spielregeln): Stauchen und Strecken,
## Neigen, Ausholen, Landen, Treffer und die Abgänge. Die Einzelteile (Köpfe, Schwänze,
## Ohren) animiert jede Figur in ihrer Zeichenfunktion in enemy.gd.

## So lange vor einer Aktion holt eine Figur aus, so lange schwingt sie danach aus
const WIND_TIME := 0.45
const ACT_TIME := 0.7
const HIT_TIME := 0.18
const LAND_TIME := 0.22

## Bodenlinie je Figur (Zeichen-Koordinaten): um diesen Punkt wird gekippt und gestaucht
const GROUND := {"mouse": 9.0, "kitten": 9.0, "raccoon": 15.0, "marmot": 13.0, "beaver": 14.0, "terrier": 18.0,
	"chicken": 14.0, "duck": 12.0, "cow": 25.0, "snail": 11.0, "reindeer": 14.0, "robot": 20.0, "postman": 18.0,
	"mistress": 22.0, "master": 22.0, "doppelganger": 22.0, "neighbor": 20.0, "rasta": 20.0, "kids": 18.0,
	"witnesses": 20.0, "santa": 14.0, "krampus": 14.0, "skier": 14.0, "snowcat": 22.0, "trex": 20.0, "teacher": 16.0,
	"alphorn": 16.0, "dragon": 16.0, "dragon_seg": 16.0, "bear": 16.0, "guitarist": 16.0, "drummer": 16.0, "panda": 16.0, "gnome": 15.0, "horseman": 18.0,
	"waitress": 16.0, "pirate": 16.0, "knight": 18.0, "sandman": 16.0, "crab": 18.0, "polarbear": 18.0, "penguin": 13.0,
	"gymbro": 18.0, "retrobot": 17.0, "capoeira": 15.0}

## Wie ein besiegter Gegner abgeht
const EXITS := {"mouse": "tumble", "kitten": "tumble", "raccoon": "tumble", "marmot": "tumble", "beaver": "tumble",
	"terrier": "tumble", "reindeer": "tumble", "chicken": "tumble",
	"crow": "fall", "duck": "fall", "ptero": "fall", "skier": "tumble",
	"snowcat": "flee", "teacher": "flee", "trex": "topple",
	"bees": "puff", "cloud": "puff",
	"cow": "topple", "snail": "topple",
	"robot": "break",
	"postman": "flee", "mistress": "flee", "master": "flee", "doppelganger": "flee", "neighbor": "flee",
	"rasta": "flee", "kids": "flee", "witnesses": "flee",
	"santa": "fly", "ufo": "fly",
	"bat": "fall", "owl": "fall", "alphorn": "flee", "dragon": "flee", "dragon_seg": "flee",
	"bear": "tumble", "panda": "tumble", "gnome": "puff", "horseman": "flee", "clownfish": "belly_up", "parrotfish": "belly_up", "angler": "belly_up",
	"shark": "flee", "whale": "inflate", "guitarist": "flee", "drummer": "flee",
	"krampus": "sink", "waitress": "flee", "pirate": "flee", "knight": "flee", "sandman": "puff", "pig": "fall",
	"crab": "flee", "polarbear": "flee", "penguin": "tumble", "gymbro": "flee", "retrobot": "break", "capoeira": "flee"}
const EXIT_TIME := {"tumble": 0.55, "fall": 0.7, "puff": 0.5, "topple": 0.9, "break": 0.9, "flee": 1.4, "fly": 1.5, "sink": 1.0, "inflate": 1.5, "belly_up": 1.8}


## Grundhaltung des ganzen Körpers als Transformation (lift = Höhe über dem Weg).
static func base(e: Enemy, lift: float, shift: Vector2, dance: float, draw_scale: float) -> Transform2D:
	var sq := _squash(e)
	var rot := _lean(e) * e.facing + dance
	if e.hit_t > 0.0:
		# Zusammenzucken und nach hinten kippen; Endgegner zucken weniger
		var k := sin(e.hit_t / HIT_TIME * PI) * (0.4 if e.boss else 1.0)
		sq *= Vector2(1.0 + 0.17 * k, 1.0 - 0.17 * k)
		rot -= 0.18 * k * e.facing
	if e.land_t > 0.0:
		var k := e.land_t / LAND_TIME
		sq *= Vector2(1.0 + 0.18 * k, 1.0 - 0.2 * k)
	var g := 0.0 if e.flying else float(GROUND.get(e.type_id, 0.0))
	var pivot := shift + Vector2(0.0, lift + g * draw_scale)
	return Transform2D(rot, Vector2(e.facing * sq.x, sq.y) * draw_scale, 0.0, pivot) * Transform2D(0.0, Vector2(0.0, -g))


## Wie hoch die Figur gerade über dem Weg ist (negativ = oben).
static func lift(e: Enemy) -> float:
	if e.bubble_t > 0.0:
		return -18.0 + sin(e.anim_t * 4.0) * 4.0   # schwebt in der Blase
	if e.knock_t > 0.0:
		return -sin(e.knock_t / 0.35 * PI) * 18.0
	if e.leap_t > 0.0:
		return -sin((1.0 - e.leap_t / 1.1) * PI) * 46.0
	var act := e.act_amount()
	match e.type_id:
		"owl":
			if e.perch_state == 1:
				return -30.0 * smoothstep(0.0, 1.0, clampf(e.swoop_t / 0.6, 0.0, 1.0))
			if e.perch_state == 2:
				return -30.0
			return cos(e.gait_t * 10.0) * 3.0
		"bat":
			return cos(e.gait_t * 24.0) * 2.5
		"panda":
			if e.perch_state == 1:
				return -22.0 * smoothstep(0.0, 1.0, clampf(e.swoop_t / 0.6, 0.0, 1.0))
			if e.perch_state == 2:
				return -22.0
			if e.perch_state == 4:
				var f := clampf(e.swoop_t / 0.4, 0.0, 1.0)
				return -22.0 * (1.0 - f * f) - sin(f * PI) * 10.0   # kippt ab und plumpst
			return -absf(sin(e.gait_t * 8.0)) * 2.0
		"horseman", "knight":
			return -absf(sin(e.gait_t * (14.0 if e.sprint_t > 0.0 else 9.0))) * 4.0
		"bear":
			if e.perch_state == 1:
				return -22.0 * smoothstep(0.0, 1.0, clampf(e.swoop_t / 0.6, 0.0, 1.0))
			if e.perch_state == 2:
				return -22.0
			if e.perch_state == 4:
				return -22.0 * (1.0 - smoothstep(0.0, 1.0, clampf(e.swoop_t / 0.5, 0.0, 1.0)))
			return -absf(sin(e.gait_t * 8.0)) * 2.0
		"clownfish", "parrotfish", "angler":
			return sin(e.anim_t * 2.5) * 4.0
		"shark", "whale":
			return -22.0 + sin(e.anim_t * 1.3) * 5.0
		"kitten":
			return -absf(sin(e.gait_t * 10.0)) * 7.0
		"crow":
			return cos(e.gait_t * 14.0) * 3.5
		"pig":
			return cos(e.gait_t * 12.0) * 3.0
		"penguin":
			return 0.0 if e.sprint_t > 0.0 else -absf(sin(e.gait_t * 10.0)) * 2.0   # beim Abschlag steigt der Körper
		"duck":
			return cos(e.gait_t * 16.0) * 3.0 if e.flying else 0.0
		"bees":
			return sin(e.anim_t * 4.0) * 5.0
		"ufo":
			return -24.0 + sin(e.anim_t * 2.2) * 6.0 - _arc(act) * 10.0
		"cloud":
			return sin(e.anim_t * 1.8) * 4.0
		"chicken":
			if e.headless:
				return -absf(sin(e.gait_t * 9.0)) * 8.0
		"marmot":
			return -_arc(act) * 20.0   # springt aus dem Loch
		"cow":
			return -_arc(act) * 16.0   # bäumt sich auf
		"rasta":
			return -_arc(act) * 14.0   # hüpft beim "Hey!"
		"robot":
			return -_arc(act) * 7.0
	return 0.0


## x = Breite, y = Höhe; 1 = normal.
static func _squash(e: Enemy) -> Vector2:
	var act := e.act_amount()
	var wind := e.wind_amount()
	match e.type_id:
		"mouse":
			return _stretch(-sin(e.gait_t * 22.0) * 0.05)
		"kitten":
			# am Boden gestaucht, in der Luft gestreckt
			return _stretch(absf(sin(e.gait_t * 10.0)) * 0.22 - 0.12)
		"reindeer", "skier":
			if e.prep_t > 0.0:
				return _stretch(-0.2 * (1.0 - e.prep_t / 0.22))
			if e.leap_t > 0.0:
				return _stretch(0.12 * e.leap_t / 1.1)
			return _stretch(sin(e.gait_t * 22.0) * 0.03)
		"crow":
			return _stretch(cos(e.gait_t * 14.0) * 0.06)
		"bat":
			return _stretch(cos(e.gait_t * 24.0) * 0.07)
		"owl":
			if e.perch_state == 2:
				return _stretch(sin(e.anim_t * 2.0) * 0.03)
			return _stretch(cos(e.gait_t * 10.0) * 0.06)
		"alphorn", "guitarist", "drummer", "waitress", "pirate", "sandman", "gymbro":
			return _stretch(cos(e.gait_t * 12.0) * 0.02 + wind * 0.07 - _arc(act) * 0.05)
		"bear", "panda":
			return _stretch(cos(e.gait_t * 16.0) * 0.04 - wind * 0.1 + _arc(act) * 0.1)
		"gnome":
			return _stretch(cos(e.gait_t * 20.0) * 0.05 - wind * 0.12 + _arc(act) * 0.15)
		"whale":
			return _stretch(sin(e.anim_t * 1.4) * 0.03 - wind * 0.06 + _arc(act) * 0.08)
		"ptero":
			return _stretch(cos(e.gait_t * 11.0) * 0.06)
		"ufo":
			return _stretch(sin(e.anim_t * 3.0) * 0.03 - wind * 0.08 + _arc(act) * 0.1)
		"snowcat":
			return _stretch(-wind * 0.06 + _arc(act) * 0.08)
		"trex":
			return _stretch(cos(e.gait_t * 6.0) * 0.03 + wind * 0.1 - _arc(act) * 0.06)
		"teacher":
			return _stretch(cos(e.gait_t * 12.0) * 0.02 + wind * 0.08 - _arc(act) * 0.05)
		"raccoon":
			return _stretch(cos(e.gait_t * 22.0) * 0.06)
		"marmot":
			return _stretch(cos(e.gait_t * 20.0) * 0.05 - wind * 0.2 + _arc(act) * 0.25)
		"bees":
			return _stretch(sin(e.anim_t * 5.0) * 0.12)
		"beaver":
			if e.slap_anim > 0.0:
				return _stretch(_slap_stretch(e.slap_elapsed()))
			return _stretch(cos(e.gait_t * 18.0) * 0.05)
		"terrier":
			return _stretch(cos(e.gait_t * 24.0) * 0.06 - wind * 0.17 + _arc(act) * 0.14)
		"chicken":
			return _stretch(cos(e.gait_t * (18.0 if e.headless else 26.0)) * 0.07 + _arc(act) * 0.25)
		"duck":
			return _stretch(cos(e.gait_t * 18.0) * (0.03 if e.flying else 0.06))
		"cloud":
			return _stretch(sin(e.anim_t * 2.0) * 0.04 - wind * 0.15 + _arc(act) * 0.18)
		"cow":
			return _stretch(cos(e.gait_t * 14.0) * 0.035 + _arc(act) * 0.12)
		"snail":
			if e.shell_t > 0.0:
				return _stretch(-_arc(act) * 0.3)
			# zieht sich zusammen und schiebt sich vor
			var w := sin(e.gait_t * 5.0) * 0.13
			return Vector2(1.0 + w, 1.0 - w * 0.6)
		"robot":
			return _stretch(-wind * 0.14 + _arc(act) * 0.12)
		"postman":
			return _stretch(sin(e.gait_t * 18.0) * 0.015 - _arc(act) * 0.06)
		"mistress":
			return _stretch(-wind * 0.07 + _arc(act) * 0.05)
		"master":
			return _stretch(cos(e.gait_t * 6.0) * 0.025 + wind * 0.08 - _arc(act) * 0.07)
		"doppelganger":
			return _stretch(cos(e.gait_t * 14.0) * 0.035 - wind * 0.14 + _arc(act) * 0.1)
		"neighbor":
			return _stretch(cos(e.gait_t * 8.0) * 0.025 + wind * 0.07 - _arc(act) * 0.05)
		"rasta":
			return _stretch(cos(e.gait_t * 26.0) * 0.04 - wind * 0.14 + _arc(act) * 0.12)
		"kids":
			return _stretch(-wind * 0.1 + _arc(act) * 0.1)
		"witnesses":
			return _stretch(cos(e.gait_t * 8.0) * 0.02 + wind * 0.08 - _arc(act) * 0.06)
		"santa":
			return _stretch(-absf(sin(e.gait_t * 5.0)) * 0.03 + wind * 0.09 - _arc(act) * 0.06)
		"krampus":
			return _stretch(-absf(sin(e.gait_t * 4.0)) * 0.035 + wind * 0.1 - act * 0.16)
	return Vector2.ONE


## Neigung des ganzen Körpers (positiv = nach vorne).
static func _lean(e: Enemy) -> float:
	var act := e.act_amount()
	var wind := e.wind_amount()
	match e.type_id:
		"reindeer":
			if e.leap_t > 0.0:
				return lerpf(-0.28, 0.22, 1.0 - e.leap_t / 1.1)
			return sin(e.gait_t * 11.0) * 0.06
		"skier":
			if e.leap_t > 0.0:
				return lerpf(-0.2, 0.18, 1.0 - e.leap_t / 1.1)
			return 0.08
		"crow":
			return sin(e.gait_t * 14.0) * 0.07
		"alphorn", "guitarist", "drummer", "waitress", "pirate", "sandman", "gymbro":
			return sin(e.gait_t * 6.0) * 0.03 - wind * 0.12
		"shark":
			return sin(e.anim_t * 1.6) * 0.05 + (0.1 if e.sprint_t > 0.0 else 0.0)
		"panda":
			if e.perch_state == 4:
				return clampf(e.swoop_t / 0.4, 0.0, 1.0) * 1.4   # dreht sich beim Fallen
			return 0.0
		"horseman", "knight":
			return sin(e.gait_t * 9.0) * 0.04 + (0.08 if e.sprint_t > 0.0 else 0.0)
		"whale":
			return sin(e.anim_t * 0.8) * 0.05
		"ufo":
			return sin(e.anim_t * 1.6) * 0.1 + wind * 0.12 - _arc(act) * 0.1
		"trex":
			return sin(e.gait_t * 3.0) * 0.03 - wind * 0.12 + _arc(act) * 0.08
		"raccoon":
			return sin(e.gait_t * 11.0) * 0.07
		"marmot":
			return sin(e.gait_t * 10.0) * 0.05 + wind * 0.45 - _arc(act) * 0.3
		"bees":
			return sin(e.anim_t * 3.0) * 0.12
		"beaver":
			if e.slap_anim > 0.0:
				return _slap_lean(e.slap_elapsed())
			return sin(e.gait_t * 9.0) * 0.05
		"terrier":
			return sin(e.gait_t * 12.0) * 0.07 + wind * 0.22 - _arc(act) * 0.28
		"chicken":
			return sin(e.gait_t * (9.0 if e.headless else 13.0)) * (0.2 if e.headless else 0.06)
		"duck":
			if e.fall_t > 0.0:
				return (1.0 - e.fall_t / 0.45) * TAU   # trudelt ab
			return sin(e.gait_t * 16.0) * 0.05 if e.flying else sin(e.gait_t * 9.0) * 0.18
		"cow":
			return sin(e.gait_t * 7.0) * 0.03 - _arc(act) * 0.3 + (0.07 if e.enraged else 0.0)
		"robot":
			return sin(e.gait_t * 3.0) * 0.06 + sin(e.anim_t * 45.0) * wind * 0.05
		"postman":
			# nickt beim Bremsen ein
			return sin(e.gait_t * 9.0) * 0.02 - wind * 0.05 + _arc(act) * 0.12
		"mistress":
			return sin(e.pedal) * 0.025 - wind * 0.07
		"master":
			return sin(e.gait_t * 3.0) * 0.07 - wind * 0.2 + _arc(act) * 0.16
		"doppelganger":
			return sin(e.gait_t * 7.0) * 0.035 + wind * 0.1
		"neighbor":
			return sin(e.gait_t * 4.0) * 0.035 - wind * 0.1 + _arc(act) * 0.08
		"rasta":
			return 0.07 + sin(e.gait_t * 13.0) * 0.03 - _arc(act) * 0.15
		"kids":
			return -wind * 0.12 + _arc(act) * 0.1
		"witnesses":
			return sin(e.gait_t * 4.0) * 0.025 - wind * 0.1 + _arc(act) * 0.06
		"santa":
			return sin(e.gait_t * 5.0) * 0.05 - wind * 0.17 + _arc(act) * 0.05
		"krampus":
			return sin(e.gait_t * 4.0) * 0.06 - wind * 0.26 + act * 0.25
	return 0.0


## Volumen bleibt gleich: was höher wird, wird schmaler.
static func _stretch(amount: float) -> Vector2:
	var a := clampf(amount, -0.35, 0.35)
	return Vector2(1.0 - a * 0.7, 1.0 + a)


## Kurzer Bogen am Anfang des Ausschwingens (act läuft von 1 nach 0).
static func _arc(act: float) -> float:
	if act <= 0.0:
		return 0.0
	return sin(sqrt(1.0 - act) * PI)


# ---------------------------------------------------------------- Biber-Schwanzschlag

static func _slap_stretch(el: float) -> float:
	if el < 0.22:
		return -0.22 * el / 0.22                 # duckt sich
	if el < Enemy.SLAP_HIT:
		return 0.18                              # gestreckt im Flug
	if el < Enemy.SLAP_BACK:
		return -0.25 * (1.0 - (el - Enemy.SLAP_HIT) / (Enemy.SLAP_BACK - Enemy.SLAP_HIT))
	return 0.08


static func _slap_lean(el: float) -> float:
	if el < Enemy.SLAP_HIT - 0.12:
		return 0.3 * minf(1.0, el / 0.3)         # vornüber, Schwanz nach oben
	if el < Enemy.SLAP_BACK:
		return -0.25                             # wirft sich nach hinten in den Schlag
	return 0.0


# ---------------------------------------------------------------- Abgänge

static func exit(e: Enemy) -> void:
	var style: String = EXITS.get(e.type_id, "tumble")
	if e.type_id == "chicken" and e.headless:
		style = "fall"
	e.gone_style = style
	var start := e.position
	var dir := -e.facing
	var tw := e.create_tween()
	if style == "break":
		Fx.burst(start, Color(0.7, 1.5, 2.6), 20, 240.0, 0.8, 0.35, 320.0)
	elif style == "sink":
		Fx.burst(start, Color(1.2, 0.35, 0.2), 26, 120.0, 0.9, 1.0, -90.0)
	tw.tween_method(_exit_step.bind(e, style, start, dir, e.progress), 0.0, 1.0, float(EXIT_TIME[style]))
	tw.tween_callback(e.queue_free)


static func _exit_step(k: float, e: Enemy, style: String, start: Vector2, dir: float, from_progress: float) -> void:
	e.gone_k = k
	e.anim_t += 1.0 / 60.0
	match style:
		"tumble":
			e.position = start + Vector2(dir * 52.0 * k, -sin(k * PI) * 40.0)
			e.rotation = dir * k * TAU * 0.8
			e.scale = Vector2.ONE * (1.0 - k * 0.5)
			e.modulate.a = 1.0 - k * k * k
		"fall":
			e.position = start + Vector2(dir * 30.0 * k + sin(k * 12.0) * 8.0, -50.0 * k + 100.0 * k * k)
			e.rotation = dir * k * TAU * 1.2
			e.modulate.a = 1.0 - k * k * k
		"puff":
			e.scale = Vector2.ONE * (1.0 + k * 0.7)
			e.position = start + Vector2(0.0, -24.0 * k)
			e.modulate.a = 1.0 - k
		"topple":
			# kippt um, federt einmal nach, bleibt kurz liegen
			var fall := minf(1.0, k / 0.35)
			var bounce := sin(clampf((k - 0.35) / 0.2, 0.0, 1.0) * PI) * 0.18
			e.rotation = dir * (fall * fall * 1.5 - bounce)
			e.position = start + Vector2(dir * 18.0 * fall, -sin(fall * PI) * 14.0 + fall * 6.0)
			e.modulate.a = 1.0 - clampf((k - 0.65) / 0.35, 0.0, 1.0)
		"break":
			e.position = start + Vector2(sin(k * 90.0) * 5.0 * (1.0 - k), -sin(k * PI) * 30.0)
			e.rotation = dir * k * k * TAU * 2.0
			e.scale = Vector2.ONE * (1.0 - k * k * 0.7)
			e.modulate.a = 1.0 - k * k * k
		"flee":
			# erschrickt, dreht um und rennt den Weg zurück
			e.gait_t += 2.4 / 60.0
			e.pedal += 14.0 / 60.0
			if k < 0.18:
				e.position = start + Vector2(0.0, -sin(k / 0.18 * PI) * 20.0)
			else:
				var run := (k - 0.18) / 0.82
				var old := e.position
				e.progress = maxf(0.0, from_progress - run * run * 280.0 - run * 30.0)
				e.position = e.path_position(e.progress)
				if absf(e.position.x - old.x) > 0.05:
					e.facing = signf(e.position.x - old.x)
			e.modulate.a = 1.0 - clampf((k - 0.55) / 0.45, 0.0, 1.0)
		"fly":
			e.position = start + Vector2(sin(k * 10.0) * 16.0, -k * k * 460.0)
			e.rotation = sin(k * 10.0) * 0.15
			e.scale = Vector2.ONE * (1.0 - k * 0.5)
			e.modulate.a = 1.0 - k * k
		"belly_up":
			# Fisch dreht sich auf den Rücken und treibt langsam nach oben
			var turn := smoothstep(0.0, 0.3, k)
			e.rotation = dir * turn * PI * 0.95 + sin(k * 9.0) * 0.08 * turn
			e.position = start + Vector2(sin(k * 5.0) * 10.0, -k * k * 160.0 - turn * 6.0)
			e.modulate.a = 1.0 - clampf((k - 0.6) / 0.4, 0.0, 1.0)
		"inflate":
			# bläht sich auf, zittert ... und platzt
			if k < 0.75:
				var u := k / 0.75
				e.scale = Vector2.ONE * (1.0 + u * u * 0.9) * (1.0 + sin(u * 50.0) * 0.03 * u)
			else:
				if not e.has_meta("popped"):
					e.set_meta("popped", true)
					Sfx.play("explosion", 2.0, 0.8, 0.0, 0.0)
					Fx.ring(e.position, Color(1.0, 1.6, 2.4), 260.0, 0.8, 8.0)
					Fx.burst(e.position, Color(0.8, 1.4, 2.4), 70, 440.0, 0.9, 1.0)
					Fx.burst(e.position, Color(2.2, 2.0, 1.4), 30, 300.0, 0.6, 0.8)
					Fx.float_text(e.position + Vector2(0, -80), L.t("WHALE_POP"), Color(1.6, 2.0, 2.6), 30, 50, 2.2)
					Game.shake(1.0)
				e.modulate.a = 0.0
		"sink":
			# versinkt strampelnd in einer Rauchwolke
			e.position = start + Vector2(sin(k * 30.0) * 4.0, 22.0 * k)
			e.scale = Vector2(1.0 + 0.2 * k, maxf(0.05, 1.0 - k))
			e.modulate.a = 1.0 - k * k
	e.queue_redraw()
