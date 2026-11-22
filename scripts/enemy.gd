class_name Enemy
extends Node2D
## Ein Störenfried auf dem Weg zu Speedy.
## Bodengegner folgen dem Gartenweg, Vögel fliegen in einem Bogen direkt zu Speedy.

const TYPES := {
	"mouse": {"name": "E_MOUSE", "hp": 22.0, "speed": 115.0, "reward": 3, "disturb": 4.0, "flying": false, "radius": 13.0},
	"crow": {"name": "E_CROW", "hp": 20.0, "speed": 74.0, "reward": 5, "disturb": 4.0, "flying": true, "radius": 16.0},
	"kitten": {"name": "E_KITTEN", "hp": 18.0, "speed": 100.0, "reward": 2, "disturb": 3.0, "flying": false, "radius": 11.0, "family": "cat"},
	"raccoon": {"name": "E_RACCOON", "hp": 75.0, "speed": 68.0, "reward": 8, "disturb": 8.0, "flying": false, "radius": 18.0},
	"marmot": {"name": "E_MARMOT", "hp": 55.0, "speed": 62.0, "reward": 6, "disturb": 6.0, "flying": false, "radius": 15.0},
	"bees": {"name": "E_BEES", "hp": 42.0, "speed": 95.0, "reward": 6, "disturb": 7.0, "flying": true, "radius": 20.0},
	"beaver": {"name": "E_BEAVER", "hp": 120.0, "speed": 50.0, "reward": 10, "disturb": 9.0, "flying": false, "radius": 19.0},
	"terrier": {"name": "E_TERRIER", "hp": 170.0, "speed": 52.0, "reward": 12, "disturb": 12.0, "flying": false, "radius": 22.0},
	"robot": {"name": "E_ROBOT", "hp": 880.0, "speed": 34.0, "reward": 100, "disturb": 60.0, "flying": false, "radius": 42.0, "boss": true},
	"postman": {"name": "E_POSTMAN", "hp": 860.0, "speed": 46.0, "reward": 100, "disturb": 60.0, "flying": false, "radius": 34.0, "boss": true},
	"mistress": {"name": "E_MISTRESS", "hp": 1600.0, "speed": 30.0, "reward": 150, "disturb": 70.0, "flying": false, "radius": 34.0, "boss": true},
	"master": {"name": "E_MASTER", "hp": 2600.0, "speed": 20.0, "reward": 200, "disturb": 90.0, "flying": false, "radius": 36.0, "boss": true},
	"doppelganger": {"name": "E_DOPPELGANGER", "hp": 2000.0, "speed": 36.0, "reward": 200, "disturb": 100.0, "flying": false, "radius": 28.0, "family": "cat", "boss": true},
	"chicken": {"name": "E_CHICKEN", "hp": 34.0, "speed": 85.0, "reward": 4, "disturb": 4.0, "flying": false, "radius": 13.0},
	"duck": {"name": "E_DUCK", "hp": 48.0, "speed": 82.0, "reward": 5, "disturb": 5.0, "flying": true, "radius": 15.0},
	"cloud": {"name": "E_CLOUD", "hp": 170.0, "speed": 55.0, "reward": 15, "disturb": 0.0, "flying": true, "radius": 30.0},
	"cow": {"name": "E_COW", "hp": 320.0, "speed": 38.0, "reward": 16, "disturb": 14.0, "flying": false, "radius": 26.0},
	"snail": {"name": "E_SNAIL", "hp": 85.0, "speed": 30.0, "reward": 7, "disturb": 5.0, "flying": false, "radius": 15.0},
	"neighbor": {"name": "E_NEIGHBOR", "hp": 1840.0, "speed": 26.0, "reward": 170, "disturb": 80.0, "flying": false, "radius": 34.0, "boss": true},
	"rasta": {"name": "E_RASTA", "hp": 1040.0, "speed": 80.0, "reward": 170, "disturb": 80.0, "flying": false, "radius": 26.0, "boss": true},
	"kids": {"name": "E_KIDS", "hp": 1520.0, "speed": 32.0, "reward": 180, "disturb": 85.0, "flying": false, "radius": 32.0, "boss": true},
	"witnesses": {"name": "E_WITNESSES", "hp": 2600.0, "speed": 24.0, "reward": 200, "disturb": 90.0, "flying": false, "radius": 40.0, "boss": true},
	# nur in der Weihnachtsstube
	"reindeer": {"name": "E_REINDEER", "hp": 110.0, "speed": 70.0, "reward": 9, "disturb": 9.0, "flying": false, "radius": 20.0},
	"santa": {"name": "E_SANTA", "hp": 1250.0, "speed": 28.0, "reward": 180, "disturb": 85.0, "flying": false, "radius": 32.0, "boss": true},
	"krampus": {"name": "E_KRAMPUS", "hp": 2300.0, "speed": 22.0, "reward": 200, "disturb": 95.0, "flying": false, "radius": 34.0, "boss": true},
}

## Zeichen-Massstab und Höhe des Lebensbalkens für grosse Figuren
const DRAW_SCALE := {"robot": 1.4, "master": 1.4, "mistress": 1.4, "bees": 1.35, "neighbor": 1.35, "rasta": 1.35, "witnesses": 1.3, "kids": 1.35, "postman": 1.35, "santa": 1.35, "krampus": 1.4}
const BAR_TOP := {"master": 128.0, "mistress": 112.0, "neighbor": 136.0, "rasta": 128.0, "witnesses": 124.0, "kids": 102.0, "postman": 108.0, "santa": 132.0, "krampus": 158.0}
## Weltraumhauben auf dem Mond: [Mittelpunkt, Radien] je Kopf (in Zeichen-Koordinaten)
const HEADS := {
	"mouse": [[Vector2(12, -6), Vector2(14, 13)]],
	"crow": [[Vector2(18, -5), Vector2(15, 13)]],
	"kitten": [[Vector2(10, -12), Vector2(14, 14)]],
	"raccoon": [[Vector2(19, -14), Vector2(15, 15)]],
	"marmot": [[Vector2(17, -9), Vector2(13, 12)]],
	"bees": [[Vector2(0, -4), Vector2(26, 22)]],
	"beaver": [[Vector2(20, -9), Vector2(14, 13)]],
	"terrier": [[Vector2(26, -17), Vector2(18, 18)]],
	"robot": [[Vector2(0, -4), Vector2(36, 24)]],
	"postman": [[Vector2(0, -54), Vector2(16, 16)]],
	"reindeer": [[Vector2(21, -27), Vector2(11, 10)]],
	"krampus": [[Vector2(6, -80), Vector2(16, 15)]],
	"master": [[Vector2(6, -72), Vector2(20, 20)]],
	"mistress": [[Vector2(13, -65), Vector2(18, 18)]],
	"doppelganger": [[Vector2(27, -22), Vector2(21, 21)]],
	"cow": [[Vector2(35, -24), Vector2(21, 21)]],
	"chicken": [[Vector2(12, -14), Vector2(12, 12)]],
	"duck": [[Vector2(16, -5), Vector2(12, 12)]],
	"snail": [[Vector2(22, -15), Vector2(13, 14)]],
	"neighbor": [[Vector2(10, -82), Vector2(17, 17)]],
	"rasta": [[Vector2(10, -74), Vector2(18, 18)]],
	"witnesses": [[Vector2(8, -76), Vector2(16, 16)], [Vector2(-22, -74), Vector2(16, 16)]],
	"kids": [[Vector2(10, -53), Vector2(16, 16)], [Vector2(-18, -46), Vector2(15, 15)]],
}
## Höhe, auf der klebende Waffeln am Körper sitzen
const WAFFLE_Y := {"master": -50.0, "mistress": -45.0, "neighbor": -48.0, "rasta": -45.0, "witnesses": -45.0, "kids": -28.0,
	"doppelganger": -8.0, "robot": -2.0, "cow": -10.0, "postman": -28.0, "santa": -32.0, "krampus": -42.0, "reindeer": -10.0}

## Figuren mit der neuen, weicheren Animation (Squash & Stretch, Treffer, Blinzeln, Abgang)
const ANIMATED := ["mouse", "kitten", "reindeer", "santa"]
## Bodenlinie je Figur (Zeichen-Koordinaten): um diesen Punkt wird gestaucht und gestreckt
const GROUND_Y := {"mouse": 9.0, "kitten": 9.0, "reindeer": 14.0, "santa": 14.0}

const BLACK := Color(0.06, 0.06, 0.08)
const RIM := Color(0.34, 0.32, 0.46)
const KITTEN_COATS := [Color(1.0, 0.6, 0.25), Color(0.92, 0.9, 0.88), Color(0.55, 0.55, 0.6), Color(0.45, 0.32, 0.24)]

var type_id := "mouse"
var display_name := ""
var family := ""
var boss := false
var max_hp := 10.0
var hp := 10.0
var speed := 100.0
var reward := 1
var disturb_amount := 1.0
var flying := false
var radius := 14.0
var curve: Curve2D
var path_length := 1.0
var progress := 0.0
var lateral := 0.0
var slow_factor := 1.0
var slow_time := 0.0
var knock_t := 0.0
var knock_v := 0.0
var facing := 1.0
var anim_t := 0.0
var flash := 0.0
var ability_t := 2.0
var bark_t := 0.0
var disguised := false
var dead := false
var coat := Color.WHITE
var burrowed := false   ## Murmeltier unter der Erde: unangreifbar, schneller
var burn_t := 0.0
var burn_dps := 0.0
var pause_t := 0.0     ## Biber knabbert: steht still
var slap_t := 3.0      ## Biber: Zeit bis zum nächsten Schwanzschlag
var slap_anim := 0.0
var sprint_t := 0.0    ## Frauchen: Sprint auf dem Indoor-Bike
var shout_anim := 0.0  ## Herrchen: Mund offen beim Rufen
var pedal := 0.0
var enraged := false   ## Kuh: ab halbem Leben wütend und doppelt so schnell
var shell_t := 0.0     ## Schnecke: im Häuschen (fast unverwundbar, steht still)
var shell_cd := 0.0
var slime_d := 0.0     ## Schnecke: Strecke seit dem letzten Schleimfleck
var halo_t := 0.0      ## Zeugen: Heiligenschein
var waffles: Array = []   ## klebende Waffeln: {dps, t, a}
var headless := false  ## Huhn: Kopf ab, flattert jetzt direkt zu Speedy
var fall_t := 0.0      ## Ente: Absturz-Animation
var crash_from := Vector2.ZERO
var hovering := false  ## Gewitterwolke: steht über Speedy
var zap_t := 0.0
var zap_show := 0.0
var rain_on := false
var leap_t := 0.0      ## Rentier: im Sprung (fliegt kurz)
var prep_t := 0.0      ## Rentier: geht vor dem Sprung in die Knie
var land_t := 0.0      ## Rentier: federt nach der Landung
# --- Animation (Pilot: Maus, Kätzchen, Rentier, Weihnachtsmann)
var hit_t := 0.0       ## Treffer: kurz zusammenzucken
var blink_t := 0.0
var blink_cd := 2.0
var ear_t := 0.0       ## Kätzchen: Ohr zuckt
var ear_cd := 3.0
var head_off := Vector2.ZERO   ## Kopfbewegung, damit Mützen/Hauben mitgehen
var spawn_mult := [1.0, 1.0]   ## Leben/Tempo-Faktor, für Begleiter (Rentiere des Weihnachtsmanns)
var play_text_t := 0.0 ## Kinder: Zeit bis zum nächsten Spruch über die Bausteine


func setup(id: String, path_curve: Curve2D, hp_mult: float, speed_mult: float = 1.0) -> void:
	var d: Dictionary = TYPES[id]
	type_id = id
	display_name = L.t(d["name"])
	family = d.get("family", "")
	boss = d.get("boss", false)
	max_hp = float(d["hp"]) * hp_mult
	spawn_mult = [hp_mult, speed_mult]
	hp = max_hp
	speed = float(d["speed"]) * speed_mult * (1.0 if boss else randf_range(0.92, 1.08))
	reward = int(d["reward"])
	disturb_amount = float(d["disturb"])
	flying = bool(d["flying"])
	radius = float(d["radius"])
	curve = path_curve
	path_length = curve.get_baked_length()
	lateral = 0.0 if (flying or boss) else randf_range(-12.0, 12.0)
	anim_t = randf() * 10.0
	ability_t = randf_range(1.5, 3.0)
	coat = KITTEN_COATS.pick_random()
	position = _sample(0.0)
	add_to_group("enemies")
	match type_id:
		"mouse":
			if randf() < 0.35:
				Sfx.play("squeak", -10.0, 1.1, 0.15, 0.4)
		"kitten": Sfx.play("meow", -8.0, 1.25, 0.12, 0.6)
		"crow": Sfx.play("crow", -8.0, 1.0, 0.1, 0.7)
		"raccoon": Sfx.play("raccoon_laugh", -6.0, 1.0, 0.08, 0.8)
		"robot": Sfx.vacuum_start()
		"reindeer":
			ability_t = randf_range(2.0, 4.0)
			Sfx.loop_start("reindeer")
		"santa":
			ability_t = 4.0
			Sfx.play("santa_intro", -2.0, 1.0, 0.0, 0.0)
			Sfx.loop_start("sleigh")
		"krampus":
			ability_t = 3.5
			Sfx.play("krampus", 0.0, 1.0, 0.05, 0.0)
		"postman":
			ability_t = 3.5
			Sfx.loop_start("scooter")
		"doppelganger": Sfx.play("laugh", 0.0, 0.95, 0.0, 0.0)
		"bees": Sfx.bees_start()
		"master": ability_t = 0.5
		"mistress":
			ability_t = 4.0
			Sfx.bike_start()
		"cow": Sfx.play("moo", -6.0, 1.0, 0.08, 1.0)
		"chicken": Sfx.play("chicken", -11.0, 1.0, 0.1, 1.5)
		"duck": Sfx.play("duck", -8.0, 1.0, 0.1, 0.7)
		"snail": Sfx.play("slime", -10.0, 1.0, 0.1, 0.8)
		"neighbor":
			ability_t = 3.0
			Sfx.loop_start("lawnmower")
		"rasta":
			ability_t = 4.0
			Sfx.play("hey", 0.0, 1.0, 0.0, 0.0)
			Sfx.reggae_start()
		"witnesses": ability_t = 3.5
		"kids":
			ability_t = 3.0
			Sfx.loop_start("giggle")


func remaining() -> float:
	return path_length - progress


func is_targetable(air: bool, ground: bool) -> bool:
	if dead or disguised or burrowed:
		return false
	return air if flying else ground


func _sample(p: float) -> Vector2:
	var pos := curve.sample_baked(p)
	var ahead := curve.sample_baked(minf(p + 4.0, path_length))
	var dir := (ahead - pos).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	var normal := Vector2(-dir.y, dir.x)
	var off := lateral
	if flying and type_id != "reindeer":
		off = sin(anim_t * (9.0 if headless else 3.0)) * (28.0 if headless else 18.0)
	elif type_id == "kitten":
		off = sin(anim_t * 4.0) * 15.0  # verspieltes Zickzack
	elif type_id == "kids":
		off = sin(anim_t * 2.2) * 14.0  # Kinder rennen kreuz und quer
	return pos + normal * off


func _process(delta: float) -> void:
	if dead:
		return
	anim_t += delta
	hit_t = maxf(0.0, hit_t - delta)
	land_t = maxf(0.0, land_t - delta)
	blink_t = maxf(0.0, blink_t - delta)
	ear_t = maxf(0.0, ear_t - delta)
	blink_cd -= delta
	if blink_cd <= 0.0:
		blink_cd = randf_range(2.5, 5.0)
		blink_t = 0.13
	ear_cd -= delta
	if ear_cd <= 0.0:
		ear_cd = randf_range(1.5, 4.0)
		ear_t = 0.25
	if slow_time > 0.0:
		slow_time -= delta
		if slow_time <= 0.0:
			slow_factor = 1.0
	if knock_t > 0.0:
		knock_t -= delta
		progress = maxf(0.0, progress - knock_v * delta)
	else:
		var mult := 2.4 if burrowed else 1.0
		if pause_t > 0.0:
			pause_t -= delta
			mult = 0.0
		if sprint_t > 0.0:
			sprint_t -= delta
			mult *= 2.3
		if enraged:
			mult *= 2.0
		if leap_t > 0.0:
			mult *= 1.5
		elif prep_t > 0.0:
			mult *= 0.35
		if shell_t > 0.0:
			mult = 0.0
		# Auf der Schleimspur rutschen alle anderen Bodengegner schneller
		if not flying and type_id != "snail" and Game.slime != null and Game.slime.is_slimy(progress):
			mult *= SlimeTrail.BOOST
		var step := speed * slow_factor * mult * Game.disco_speed() * delta
		progress += step
		if type_id == "snail" and Game.slime != null:
			slime_d += step
			if slime_d >= 10.0:
				slime_d = 0.0
				Game.slime.add(progress, position)
	if burn_t > 0.0:
		burn_t -= delta
		take_damage(burn_dps * delta, false)
		if dead:
			return
	if not waffles.is_empty():
		for w in waffles:
			w["t"] -= delta
			take_damage(float(w["dps"]) * delta, false)
		if dead:
			return
		waffles = waffles.filter(func(w): return w["t"] > 0.0)
	halo_t = maxf(0.0, halo_t - delta)
	play_text_t = maxf(0.0, play_text_t - delta)
	var old := position
	position = _sample(progress)
	if fall_t > 0.0:
		fall_t -= delta
		var k := clampf(1.0 - fall_t / 0.45, 0.0, 1.0)
		position = crash_from.lerp(position, k * k)
	var dx := position.x - old.x
	if absf(dx) > 0.05 and knock_t <= 0.0:
		facing = signf(dx)
	flash = maxf(0.0, flash - delta)
	bark_t = maxf(0.0, bark_t - delta)
	_ability(delta)
	if progress >= path_length:
		if type_id == "cloud":
			progress = path_length
			if not hovering:
				hovering = true
				zap_t = 0.8
				rain_on = true
				Sfx.loop_start("rain")
				Fx.float_text(position + Vector2(0, -50), L.t("STORM"), Color(1.6, 1.6, 2.4), 20, 35, 1.6)
		else:
			_reach_speedy()
			return
	queue_redraw()


func _speedy_near(dist: float) -> bool:
	return Game.speedy != null and position.distance_to(Game.speedy.global_position) < dist


func _ability(delta: float) -> void:
	_ability_new(delta)
	match type_id:
		"terrier":
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(2.5, 3.5)
				bark_t = 0.35
				Sfx.play("bark", -5.0, 1.0, 0.1, 0.25)
				Fx.float_text(position + Vector2(0, -44), L.t("WOOF"), Color(1.8, 1.3, 0.5), 20, 30, 0.7)
				Fx.ring(position, Color(1.6, 1.2, 0.5, 0.8), 110.0, 0.45, 3.0)
				if _speedy_near(380.0):
					Game.disturb(1.5)
					Game.speedy.flinch()
		"marmot":
			ability_t -= delta
			if ability_t <= 0.0:
				if burrowed:
					_pop_up()
					ability_t = randf_range(3.0, 5.0)
				else:
					burrowed = true
					ability_t = 1.3
					Fx.burst(position, Color(0.5, 0.38, 0.25), 14, 120.0, 0.5, 0.5, 200.0)
		"beaver":
			slap_anim = maxf(0.0, slap_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0 and pause_t <= 0.0:
				ability_t = randf_range(4.0, 6.0)
				pause_t = 1.4
				Sfx.play("gnaw", -4.0, 1.0, 0.1, 0.6)
				Fx.burst(position + Vector2(facing * 22.0, -4), Color(0.75, 0.55, 0.3), 12, 90.0, 0.3, 0.6, 160.0)
				if randf() < 0.5:
					Fx.float_text(position + Vector2(0, -40), L.t("GNAW"), Color(1.6, 1.3, 0.9), 15, 25, 0.9)
			slap_t -= delta
			if slap_t <= 0.0:
				slap_t = 0.5
				var target := _nearest_tower(120.0)
				if target != null:
					slap_t = randf_range(5.5, 7.0)
					slap_anim = 0.4
					target.stun(3.0)
					Sfx.play("bonk", -3.0, 1.0, 0.08, 0.2)
					Fx.float_text(target.global_position + Vector2(0, -50), L.t("THWACK"), Color(2.2, 1.6, 0.6), 18, 30, 1.0)
					Fx.ring(target.global_position, Color(2.0, 1.6, 0.6), 60.0, 0.35, 4.0)
		"master":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(4.5, 6.0)
				shout_anim = 1.2
				Sfx.play("bad_kitty", 0.0, 1.0, 0.0, 1.0)
				Fx.float_text(position + Vector2(0, -110), L.t("BAD_KITTY"), Color(2.4, 0.8, 0.5), 28, 40, 1.6)
				Fx.ring(position + Vector2(0, -60), Color(2.2, 0.7, 0.4, 0.8), 200.0, 0.6, 5.0)
				Game.shake(0.25)
				if _speedy_near(560.0):
					Game.disturb(3.0)
					Game.speedy.flinch()
		"mistress":
			pedal += (14.0 if sprint_t > 0.0 else 6.0) * delta
			Sfx.bike_speed(1.5 if sprint_t > 0.0 else 1.0)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(5.5, 7.5)
				sprint_t = 1.6
				Fx.float_text(position + Vector2(0, -100), L.arr("MISTRESS_LINES").pick_random(), Color(2.0, 1.2, 1.6), 20, 35, 1.3)
			if sprint_t > 0.0 and randf() < 0.3:
				Fx.burst(position + Vector2(facing * 8.0, -66), Color(0.8, 1.4, 2.2), 1, 80.0, 0.2, 0.5, 300.0)
		"robot":
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = 3.0
				Fx.float_text(position + Vector2(0, -60), "BRRRMMMMM", Color(0.6, 1.6, 2.2), 22, 30, 0.9)
				Fx.ring(position, Color(0.5, 1.4, 2.2, 0.7), 160.0, 0.6, 4.0)
				if _speedy_near(460.0):
					Game.disturb(2.0)
					Game.speedy.flinch()
		"postman":
			# Hält immer wieder an und klingelt Sturm - laut genug, um Speedy zu stören
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(4.0, 5.0)
				pause_t = 1.4
				Sfx.play("doorbell", -2.0, 1.0, 0.03, 0.0)
				Fx.float_text(position + Vector2(0, -140), L.arr("POSTMAN_LINES").pick_random(), Color(2.2, 1.9, 0.5), 20, 35, 1.3)
				Fx.ring(position, Color(2.2, 1.8, 0.4, 0.7), 160.0, 0.6, 4.0)
				if _speedy_near(460.0):
					Game.disturb(2.0)
					Game.speedy.flinch()
		"reindeer":
			# Grosser Sprung: kurz in der Luft (nur Lufttürme treffen) und schneller
			if leap_t > 0.0:
				leap_t -= delta
				if leap_t <= 0.0:
					flying = false
					land_t = 0.22
			elif prep_t > 0.0:
				prep_t -= delta
				if prep_t <= 0.0:
					leap_t = 1.1
					flying = true
			else:
				ability_t -= delta
				if ability_t <= 0.0:
					ability_t = randf_range(3.0, 5.0)
					prep_t = 0.22
		"santa":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(9.0, 10.5)
				shout_anim = 1.4
				Sfx.play("santa_intro", -4.0, 1.0, 0.03, 1.0)
				Fx.float_text(position + Vector2(0, -172), L.arr("SANTA_LINES").pick_random(), Color(2.4, 0.9, 0.8), 22, 35, 1.4)
				if _speedy_near(460.0):
					Game.disturb(2.0)
					Game.speedy.flinch()
				# ein (zierliches) Rentier eilt ihm voraus
				var r := Enemy.new()
				r.setup("reindeer", curve, float(spawn_mult[0]) * 0.5, spawn_mult[1])
				r.progress = minf(progress + 70.0, path_length - 40.0)
				r.position = _sample(r.progress)
				get_parent().add_child(r)
				Fx.burst(r.position + Vector2(0, -10), Color(1.6, 1.6, 2.0), 5, 90.0, 0.35, 0.4)
		"krampus":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				shout_anim = 1.2
				pause_t = 1.2   # bleibt für den Rutenschlag stehen
				Sfx.play("krampus", 0.0, 1.0, 0.05, 1.0)
				Fx.float_text(position + Vector2(0, -170), L.arr("KRAMPUS_LINES").pick_random(), Color(2.4, 0.6, 0.4), 22, 35, 1.4)
				Fx.ring(position, Color(2.0, 0.4, 0.3, 0.8), 125.0, 0.6, 5.0)
				Game.shake(0.25)
				if _speedy_near(500.0):
					Game.disturb(2.5)
					Game.speedy.flinch()
				# Die Rute: alle Türme in der Nähe sind kurz ausser Gefecht
				for t in get_tree().get_nodes_in_group("towers"):
					if t.global_position.distance_to(global_position) < 125.0:
						t.stun(1.4)
						Fx.float_text(t.global_position + Vector2(0, -50), L.t("RODDED"), Color(2.2, 1.0, 0.8), 16, 30, 1.2)
		"doppelganger":
			ability_t -= delta
			if not disguised and ability_t <= 0.0:
				disguised = true
				ability_t = 2.2
				Sfx.play("laugh", -6.0, 1.2, 0.05, 2.0)
				Fx.float_text(position + Vector2(0, -60), L.arr("CAT_LINES").pick_random(), Color(1.6, 1.6, 0.6), 18, 30, 1.6)
				Fx.burst(position, Color(1.2, 1.2, 1.6), 20, 140.0, 0.5)
				modulate = Color(1, 1, 1, 0.45)
			elif disguised and ability_t <= 0.0:
				disguised = false
				ability_t = randf_range(4.0, 6.0)
				modulate = Color(1, 1, 1, 1)


func _ability_new(delta: float) -> void:
	match type_id:
		"cloud":
			zap_show = maxf(0.0, zap_show - delta)
			if hovering and Game.speedy != null:
				zap_t -= delta * Game.disco_speed()
				if zap_t <= 0.0:
					zap_t = randf_range(1.2, 1.6)
					zap_show = 0.2
					Game.disturb(1.8)
					Game.speedy.flinch()
					Sfx.play("thunder", -6.0, 1.0, 0.1, 0.4)
					Fx.burst(Game.speedy.global_position + Vector2(-20, -20), Color(2.4, 2.4, 1.0), 12, 160.0, 0.35, 0.4)
					if randf() < 0.3:
						Fx.float_text(Game.speedy.global_position + Vector2(-20, -70), L.t("ZAP"), Color(2.6, 2.4, 0.8), 20, 30, 0.8)
		"snail":
			shell_cd = maxf(0.0, shell_cd - delta)
			if shell_t > 0.0:
				shell_t -= delta
				if shell_t <= 0.0:
					Fx.burst(position + Vector2(0, -6), Color(0.9, 1.6, 0.9), 8, 70.0, 0.3)
		"cow":
			if enraged and randf() < 0.15:
				Fx.burst(position + Vector2(facing * 50.0, -14), Color(1.6, 1.6, 1.7, 0.7), 1, 60.0, 0.4, 0.5, -60.0)
		"neighbor":
			if randf() < 0.3:
				Fx.burst(position + Vector2(facing * 70.0, 18), Color(0.4, 1.3, 0.4), 1, 120.0, 0.35, 0.4, 200.0)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(5.0, 7.0)
				Fx.float_text(position + Vector2(0, -130), L.arr("NEIGHBOR_LINES").pick_random(), Color(0.9, 2.0, 0.8), 20, 35, 1.6)
				Fx.burst(position + Vector2(facing * 60.0, 10), Color(0.4, 1.5, 0.4), 26, 220.0, 0.5, 0.6, 250.0)
				Fx.ring(position, Color(0.6, 1.8, 0.6, 0.7), 170.0, 0.6, 4.0)
				if _speedy_near(480.0):
					Game.disturb(2.0)
					Game.speedy.flinch()
		"rasta":
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(5.0, 7.0)
				Sfx.play("hey", -2.0, 1.0, 0.06, 1.0)
				var line: String = L.t("HEY") if randf() < 0.5 else L.arr("RASTA_LINES").pick_random()
				Fx.float_text(position + Vector2(0, -125), line, Color(2.2, 2.0, 0.4), 22, 35, 1.4)
				Fx.ring(position + Vector2(0, -50), Color(2.0, 1.8, 0.3, 0.8), 150.0, 0.5, 4.0)
				if _speedy_near(420.0):
					Game.disturb(1.5)
					Game.speedy.flinch()
		"kids":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(5.0, 7.0)
				shout_anim = 1.6
				sprint_t = 1.2
				Sfx.play("kids_scream", 0.0, 1.0, 0.04, 1.0)
				Fx.float_text(position + Vector2(0, -110), L.t("KIDS_SCREAM"), Color(2.4, 1.0, 1.6), 30, 40, 1.4)
				Fx.ring(position + Vector2(0, -40), Color(2.2, 0.9, 1.5, 0.8), 260.0, 0.6, 6.0)
				Fx.ring(position + Vector2(0, -40), Color(2.2, 0.9, 1.5, 0.5), 160.0, 0.45, 4.0)
				Game.shake(0.3)
				# So laut, dass Speedy es auch von weiter weg hört
				if _speedy_near(700.0):
					Game.disturb(3.0)
					Game.speedy.flinch()
			elif randf() < delta * 0.35:
				Fx.float_text(position + Vector2(0, -95), L.arr("KIDS_LINES").pick_random(), Color(2.2, 1.4, 1.8), 18, 30, 1.2)
		"witnesses":
			ability_t -= delta
			if ability_t <= 0.0 and pause_t <= 0.0:
				ability_t = randf_range(6.5, 8.5)
				pause_t = 1.8
				halo_t = 3.0
				Sfx.play("erwachet", 0.0, 1.0, 0.0, 1.0)
				Sfx.play("holy", -6.0, 1.0, 0.0, 1.0)
				Fx.float_text(position + Vector2(0, -130), L.t("AWAKE"), Color(2.4, 2.2, 1.0), 30, 40, 1.8)
				Fx.ring(position + Vector2(0, -50), Color(2.2, 1.9, 0.9, 0.7), 240.0, 0.8, 5.0)
				Fx.burst(position + Vector2(0, -90), Color(1.5, 1.4, 0.9), 12, 160.0, 0.45, 0.6, -80.0)
				Game.shake(0.2)
				if _speedy_near(600.0):
					Game.disturb(3.0)
					Game.speedy.flinch()
				# Eine Zeitschrift für den nächsten Turm: der ist erstmal mit Lesen beschäftigt
				var target := _nearest_tower(170.0)
				if target != null:
					target.stun(2.5)
					Fx.float_text(target.global_position + Vector2(0, -50), L.t("READING"), Color(2.0, 2.0, 1.4), 16, 30, 1.6)


func _nearest_tower(max_dist: float) -> Node2D:
	var best: Node2D = null
	var best_d := max_dist
	for t in get_tree().get_nodes_in_group("towers"):
		if t.stunned_t > 0.0:
			continue
		var d: float = t.global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best = t
	return best


## Murmeltier: taucht an einer beliebigen Stelle des Weges aus dem Boden auf.
func emerge_at(at_progress: float) -> void:
	progress = at_progress
	position = _sample(progress)
	ability_t = randf_range(2.5, 4.0)
	_pop_up()


func _pop_up() -> void:
	burrowed = false
	knock_t = 0.0
	Sfx.play("marmot", -6.0, 1.0, 0.08, 0.5)
	Fx.burst(position, Color(0.55, 0.42, 0.28), 22, 180.0, 0.55, 0.6, 300.0)
	Fx.ring(position, Color(0.8, 0.65, 0.45, 0.7), 50.0, 0.35, 3.0)
	if randf() < 0.4:
		Fx.float_text(position + Vector2(0, -40), L.t("WHISTLE"), Color(1.8, 1.6, 1.0), 16, 30, 0.8)


func apply_burn(dps: float, duration: float) -> void:
	burn_dps = maxf(burn_dps if burn_t > 0.0 else 0.0, dps)
	burn_t = maxf(burn_t, duration)


## Treffer der Klötzlikanone, direkt oder durch liegende Steine.
## Kinder nehmen davon nie Schaden: sie wollen spielen und werden langsamer.
func hit_by_brick(amount: float) -> void:
	if type_id != "kids":
		take_damage(amount)
		return
	apply_slow(0.4, 1.5)
	if play_text_t <= 0.0:
		play_text_t = 3.0
		Fx.float_text(position + Vector2(0, -80), L.t("KIDS_BRICKS"), Color(1.6, 2.2, 0.8), 18, 30, 1.2)


func take_damage(amount: float, do_flash: bool = true) -> void:
	if dead:
		return
	if type_id == "snail":
		if shell_t > 0.0:
			amount *= 0.15
		elif shell_cd <= 0.0 and hp - amount < max_hp * 0.85 and hp - amount > 0.0:
			_hide_in_shell()
	hp -= amount
	if do_flash:
		flash = 0.08
		hit_t = 0.16
	if hp <= 0.0:
		_die()
	elif type_id == "cow" and not enraged and hp <= max_hp * 0.5:
		_enrage()
	elif type_id == "chicken" and not headless:
		_lose_head()
	elif type_id == "duck" and flying and hp < max_hp * 0.6:
		_crash()


## Huhn: Kopf weg - flattert jetzt kopflos und im Zickzack direkt zu Speedy (nur noch Luftziel).
func _lose_head() -> void:
	headless = true
	flying = true
	lateral = 0.0
	speed *= 1.2
	var c := Curve2D.new()
	var end := position + Vector2(300, 0)
	if Game.speedy != null:
		end = Game.speedy.global_position + Vector2(-30, -20)
	c.add_point(position, Vector2.ZERO, Vector2(randf_range(-120.0, 120.0), randf_range(-180.0, -60.0)))
	c.add_point(end)
	curve = c
	path_length = c.get_baked_length()
	progress = 0.0
	Sfx.play("chicken", -6.0, 1.35, 0.1, 0.3)
	Fx.burst(position + Vector2(0, -14), Color(1.8, 1.8, 1.7), 14, 150.0, 0.4, 0.6, 120.0)
	if randf() < 0.6:
		Fx.float_text(position + Vector2(0, -34), L.t("HEADLESS"), Color(2.0, 1.8, 1.4), 16, 30, 0.9)


## Ente: stürzt auf den Weg und watschelt von dort weiter (nur noch Bodenziel).
func _crash() -> void:
	flying = false
	crash_from = position
	fall_t = 0.45
	pause_t = 1.2
	curve = Game.path_curve
	path_length = curve.get_baked_length()
	progress = curve.get_closest_offset(position)
	lateral = randf_range(-10.0, 10.0)
	Sfx.play("bonk", -6.0, 1.3, 0.1, 0.2)
	Sfx.play("duck", -4.0, 1.25, 0.1, 0.2)
	Fx.burst(position, Color(1.3, 1.1, 0.8), 10, 120.0, 0.35, 0.5, 200.0)
	Fx.float_text(position + Vector2(0, -30), L.t("SPLAT"), Color(2.0, 1.6, 0.8), 16, 30, 0.9)


## Kuh: wütend mit roten Augen, ab jetzt doppelt so schnell.
func _enrage() -> void:
	enraged = true
	Sfx.play("moo_angry", -2.0, 1.0, 0.06, 0.3)
	Fx.float_text(position + Vector2(0, -60), L.t("MOO_ANGRY"), Color(2.4, 0.6, 0.4), 22, 40, 1.3)
	Fx.ring(position, Color(2.4, 0.5, 0.3, 0.8), 90.0, 0.4, 4.0)
	Fx.burst(position + Vector2(facing * 40.0, -20), Color(1.8, 1.8, 1.9, 0.8), 14, 120.0, 0.5)


## Schnecke: zieht sich kurz ins Häuschen zurück.
func _hide_in_shell() -> void:
	shell_t = 2.2
	shell_cd = 7.0
	Sfx.play("slime", -8.0, 1.3, 0.1, 0.3)
	if randf() < 0.5:
		Fx.float_text(position + Vector2(0, -40), L.t("SHELL"), Color(1.4, 1.8, 1.4), 15, 25, 1.0)


## Waffel klebt am Gegner und schadet kontinuierlich (höchstens 4 gleichzeitig).
func stick_waffle(dps: float, duration: float) -> void:
	if waffles.size() >= 4:
		var oldest := 0
		for i in waffles.size():
			if waffles[i]["t"] < waffles[oldest]["t"]:
				oldest = i
		waffles.remove_at(oldest)
	waffles.append({"dps": dps, "t": duration, "a": randf_range(-1.2, 1.2) + (PI if randf() < 0.4 else 0.0)})


func heal(fraction: float) -> void:
	hp = minf(max_hp, hp + max_hp * fraction)
	Fx.burst(position, Color(0.6, 1.8, 0.6), 10, 90.0, 0.35)


func apply_slow(factor: float, duration: float) -> void:
	if type_id == "rasta":
		factor = lerpf(factor, 1.0, 0.6)  # der Trailrunner lässt sich kaum bremsen
	slow_factor = minf(slow_factor, factor)
	slow_time = maxf(slow_time, duration)


## Schreckhafter Sprung nach hinten (z.B. Katzen vor Gurken).
func knockback(distance: float) -> void:
	if boss or flying:
		return
	knock_t = 0.35
	knock_v = distance / knock_t


func _die() -> void:
	dead = true
	remove_from_group("enemies")
	Game.add_treats(reward)
	Game.register_kill(reward * 10)
	var big := boss or type_id == "terrier"
	match type_id:
		"mouse": Sfx.play("squeak", -12.0, 1.4, 0.15, 0.15)
		"crow": Sfx.play("crow", -10.0, 1.3, 0.1, 0.3)
		"raccoon": Sfx.play("raccoon", -8.0, 1.1, 0.1, 0.3)
		"kitten": Sfx.play("meow", -10.0, 1.4, 0.1, 0.3)
		"cow": Sfx.play("moo", -8.0, 1.3, 0.08, 0.3)
		"snail": Sfx.play("slime", -8.0, 0.8, 0.1, 0.3)
	_stop_loops()
	if boss:
		Sfx.play("explosion", 0.0, 0.7, 0.0, 0.0)
	if type_id == "kitten":
		Fx.burst(position, Color(2.0, 0.8, 1.3), 14, 120.0, 0.45)
		Fx.float_text(position + Vector2(0, -30), L.arr("KITTEN_LINES").pick_random(), Color(1.8, 1.1, 1.5), 16, 40, 1.2)
	else:
		Fx.burst(position, Color(1.8, 1.5, 0.9), 34 if big else 16, 260.0 if big else 180.0, 0.6)
	Fx.float_text(position + Vector2(0, -12), "+%d" % reward, Color(2.0, 1.6, 0.4), 22 if big else 18, 45, 0.9)
	if boss:
		Fx.ring(position, Color(2.0, 1.6, 0.6), 200.0, 0.7, 7.0)
		Fx.burst(position, Color(2.2, 1.9, 0.8), 60, 380.0, 0.8, 1.0)
		var line: String = {"doppelganger": L.t("BOSS_LEAVES"), "robot": L.t("ROBOT_DIES"), "postman": L.t("POSTMAN_LEAVES"), "santa": L.t("SANTA_LEAVES"), "krampus": L.t("KRAMPUS_LEAVES"),
			"master": L.t("MASTER_LEAVES"), "mistress": L.t("MISTRESS_LEAVES"), "neighbor": L.t("NEIGHBOR_LEAVES"),
			"rasta": L.t("RASTA_LEAVES"), "witnesses": L.t("WITNESSES_LEAVES"), "kids": L.t("KIDS_LEAVES")}.get(type_id, "")
		Fx.float_text(position + Vector2(0, -70), line, Color(1.4, 1.4, 1.6), 22, 40, 2.2)
		Game.shake(0.7)
	_vanish()


## Abgang: Pilot-Figuren purzeln davon (der Weihnachtsmann fliegt davon), die anderen verschwinden sofort.
func _vanish() -> void:
	if not ANIMATED.has(type_id):
		queue_free()
		return
	flash = 0.0
	hit_t = 0.0
	queue_redraw()   # ohne Lebensbalken
	var start := position
	var dir := -facing
	var tw := create_tween()
	if type_id == "santa":
		tw.tween_method(func(k: float):
			position = start + Vector2(sin(k * 10.0) * 16.0, -k * k * 460.0)
			rotation = sin(k * 10.0) * 0.15
			scale = Vector2.ONE * (1.0 - k * 0.5)
			modulate.a = 1.0 - k * k, 0.0, 1.0, 1.5)
	else:
		tw.tween_method(func(k: float):
			position = start + Vector2(dir * 46.0 * k, -sin(k * PI) * 38.0)
			rotation = dir * k * TAU * 0.8
			scale = Vector2.ONE * (1.0 - k * 0.55)
			modulate.a = 1.0 - k * k * k, 0.0, 1.0, 0.5)
	tw.tween_callback(queue_free)


## Dauerschleifen und Musik, die dieser Gegner mitgebracht hat, wieder abstellen.
func _stop_loops() -> void:
	match type_id:
		"robot": Sfx.vacuum_stop()
		"postman": Sfx.loop_stop("scooter")
		"reindeer": Sfx.loop_stop("reindeer")
		"santa": Sfx.loop_stop("sleigh")
		"bees": Sfx.bees_stop()
		"mistress": Sfx.bike_stop()
		"neighbor": Sfx.loop_stop("lawnmower")
		"rasta": Sfx.reggae_stop()
		"kids": Sfx.loop_stop("giggle")
		"cloud":
			if rain_on:
				rain_on = false
				Sfx.loop_stop("rain")


func _reach_speedy() -> void:
	dead = true
	remove_from_group("enemies")
	Game.disturb(disturb_amount)
	if Game.speedy != null:
		Game.speedy.hit()
	_stop_loops()
	if type_id == "raccoon":
		Sfx.play("raccoon_laugh", -2.0, 1.1, 0.05, 0.3)
		var stolen := mini(Game.treats, 15)
		if stolen > 0:
			Game.add_treats(-stolen)
			Fx.float_text(position + Vector2(0, -50), L.t("STOLEN") % stolen, Color(2.0, 0.7, 0.5), 18, 40, 1.4)
	elif type_id == "kitten":
		Fx.float_text(position + Vector2(0, -40), L.t("SNUGGLE"), Color(1.8, 1.1, 1.5), 16, 30, 1.0)
	Fx.burst(position, Color(2.4, 0.5, 0.5), 22, 200.0, 0.6)
	Game.shake(0.35 + disturb_amount * 0.01)
	queue_free()


# ---------------------------------------------------------------- Zeichnen

func _c(c: Color) -> Color:
	if flash > 0.0:
		return c.lerp(Color(1.5, 1.45, 1.4, c.a), 0.45)  # sanft, damit Bosse unter Beschuss erkennbar bleiben
	return c


func _e(center: Vector2, r: Vector2, col: Color, rot: float = 0.0) -> void:
	draw_colored_polygon(DrawUtil.ellipse(center, r, rot), _c(col))


func _poly(pts: Array, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array(pts), _c(col))


func _draw() -> void:
	var hop := 0.0
	if knock_t > 0.0:
		hop = -sin(knock_t / 0.35 * PI) * 18.0
	elif type_id == "kitten":
		hop = -absf(sin(anim_t * 10.0)) * 7.0
	elif leap_t > 0.0:
		hop = -sin((1.0 - leap_t / 1.1) * PI) * 46.0
	if burrowed:
		_draw_mound()
		return
	# Schatten
	if flying:
		draw_colored_polygon(DrawUtil.ellipse(Vector2(0, 36), Vector2(radius * 0.8, radius * 0.25)), Color(0, 0, 0, 0.22))
	else:
		draw_colored_polygon(DrawUtil.ellipse(Vector2(0, radius * 0.7), Vector2(radius * 1.1, radius * 0.35)), Color(0, 0, 0, 0.3))
	var s: float = DRAW_SCALE.get(type_id, 1.0)
	var tilt := 0.0
	if Game.disco_level > 0.0:
		# Disco: alle hüpfen im Takt und wiegen sich hin und her
		var beat := Sfx.dj_beat() + float(get_instance_id() % 4) * 0.5
		hop -= absf(sin(beat * PI)) * (12.0 if boss else 8.0) * Game.disco_level
		tilt = sin(beat * PI * 0.5) * 0.28 * Game.disco_level
	var sq := Vector2.ONE
	if ANIMATED.has(type_id):
		sq = _squash()
		var hk := hit_t / 0.16
		sq *= Vector2(1.0 + 0.16 * hk, 1.0 - 0.16 * hk)
		tilt += -0.16 * hk * facing + _rock()
		hop += float(GROUND_Y.get(type_id, 0.0)) * s * (1.0 - sq.y)
	draw_set_transform(Vector2(0, hop), tilt, Vector2(facing * sq.x, sq.y) * s)
	match type_id:
		"mouse": _draw_mouse()
		"crow": _draw_crow()
		"kitten": _draw_kitten()
		"raccoon": _draw_raccoon()
		"terrier": _draw_terrier()
		"marmot": _draw_marmot()
		"bees": _draw_bees()
		"beaver": _draw_beaver()
		"master": _draw_master()
		"mistress": _draw_mistress()
		"robot": _draw_robot()
		"postman": _draw_postman()
		"reindeer": _draw_reindeer()
		"santa": _draw_santa()
		"krampus": _draw_krampus()
		"doppelganger": _draw_cat()
		"cow": _draw_cow()
		"snail": _draw_snail()
		"neighbor": _draw_neighbor()
		"rasta": _draw_rasta()
		"witnesses": _draw_witnesses()
		"kids": _draw_kids()
		"chicken": _draw_chicken()
		"duck": _draw_duck()
		"cloud": _draw_cloud()
	if Game.space or Game.xmas:
		_draw_helmets()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if zap_show > 0.0:
		_draw_bolt()
	if burn_t > 0.0:
		_draw_flames()
	if not waffles.is_empty():
		_draw_waffles(s)
	if (hp < max_hp or boss) and not dead:
		var w := radius * (3.4 if boss else 2.4)
		var y: float = -BAR_TOP.get(type_id, radius * 2.0 + 14.0)
		if Game.space or Game.xmas:
			y -= 10.0
		var ratio := clampf(hp / max_hp, 0.0, 1.0)
		draw_rect(Rect2(-w / 2.0 - 1, y - 1, w + 2, 7), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-w / 2.0, y, w * ratio, 5), Color(1.6, 0.3, 0.3).lerp(Color(0.4, 1.6, 0.5), ratio))
		if boss:
			draw_string(ThemeDB.fallback_font, Vector2(-100, y - 6), display_name, HORIZONTAL_ALIGNMENT_CENTER, 200, 15, Color(1.0, 0.85, 0.5))
	if disguised:
		draw_string(ThemeDB.fallback_font, Vector2(-6, -radius * 2.0 - 26.0), "?", HORIZONTAL_ALIGNMENT_CENTER, -1, 26, Color(2, 2, 0.8))


func _draw_mouse() -> void:
	var cyc := anim_t * 22.0
	var sniff := sin(anim_t * 31.0) * 0.8
	head_off = Vector2(0, -absf(sin(cyc)) * 1.2)
	var hd := head_off
	# Schwanz: Welle läuft nach hinten, die Spitze schwingt stärker
	var tail := PackedVector2Array()
	for i in 9:
		tail.append(Vector2(-12.0 - i * 3.6, 2.0 + sin(anim_t * 9.0 - i * 0.7) * (1.0 + i * 0.45)))
	draw_polyline(tail, _c(Color(0.85, 0.55, 0.6)), 2.0, true)
	# Füsse trippeln abwechselnd
	for k in 2:
		var ph := cyc + k * PI
		var foot := Vector2([-5.0, 6.0][k] + cos(ph) * 3.0, 8.0 - maxf(0.0, sin(ph)) * 3.0)
		_e(foot, Vector2(3.5, 2), Color(0.85, 0.55, 0.6))
	_e(Vector2.ZERO, Vector2(15.5, 10.5), RIM)
	_e(Vector2.ZERO, Vector2(14, 9), Color(0.58, 0.58, 0.64))
	_e(Vector2(12, -3) + hd, Vector2(8, 6.5), Color(0.64, 0.64, 0.7))
	# Ohr wippt verzögert nach
	var ear_rot := sin(cyc - 1.2) * 0.25
	_e(Vector2(7, -10) + hd, Vector2(5.5, 5.5), Color(0.64, 0.64, 0.7), ear_rot)
	_e(Vector2(7, -10) + hd, Vector2(3.5, 3.5), Color(0.95, 0.6, 0.68), ear_rot)
	if blink_t > 0.0:
		draw_line(Vector2(13.5, -5) + hd, Vector2(16.5, -5) + hd, _c(Color(0.02, 0.02, 0.02)), 1.2, true)
	else:
		_e(Vector2(15, -5) + hd, Vector2(1.7, 1.7), Color(0.02, 0.02, 0.02))
	# Schnüffelnase und zuckende Schnurrhaare
	_e(Vector2(20 + sniff * 0.4, -2) + hd, Vector2(2.2, 2.0), Color(1.0, 0.55, 0.65))
	for k in 2:
		draw_line(Vector2(18, -1 + k * 2) + hd, Vector2(27, -3 + k * 5 + sniff) + hd, Color(0.9, 0.9, 0.9, 0.5), 1.0, true)


func _draw_crow() -> void:
	var flap := sin(anim_t * 14.0) * 0.5 + 0.5
	_poly([Vector2(-14, -2), Vector2(-30, -7), Vector2(-30, 7), Vector2(-14, 3)], Color(0.1, 0.1, 0.13))
	_e(Vector2.ZERO, Vector2(17.5, 10.5), RIM)
	_e(Vector2.ZERO, Vector2(16, 9), Color(0.09, 0.09, 0.12))
	_e(Vector2(14, -5), Vector2(9.5, 9.5), RIM)
	_e(Vector2(14, -5), Vector2(8, 8), Color(0.09, 0.09, 0.12))
	_poly([Vector2(20, -8), Vector2(31, -3), Vector2(20, -1)], Color(1.0, 0.65, 0.15))
	_e(Vector2(16, -7), Vector2(2.2, 2.2), Color(1.8, 1.5, 0.3))
	_poly([Vector2(-6, -3), Vector2(8, -3), Vector2(-2, -8 - 24 * flap), Vector2(-16, -6 - 16 * flap)], Color(0.18, 0.18, 0.24))


func _draw_kitten() -> void:
	var light := coat.lightened(0.25)
	var h := absf(sin(anim_t * 10.0))   # Höhe im Hüpfer (0 = am Boden)
	head_off = Vector2(0, cos(anim_t * 10.0) * 1.3)   # Kopf federt etwas hinterher
	var hd := head_off
	# Schwanz: schwingt verzögert, die Spitze ringelt sich
	var tail := PackedVector2Array()
	for i in 7:
		var t := i / 6.0
		tail.append(Vector2(-10.0 - t * 7.0 + sin(anim_t * 5.0 - t * 2.2) * t * 4.0,
			-2.0 - t * 15.0 + sin(anim_t * 6.0 - t * 1.8) * (1.0 + t * 3.0)))
	draw_polyline(tail, _c(coat.darkened(0.2)), 4.0, true)
	# Pfoten: am Boden gestreckt, in der Luft angezogen
	for x: float in [-6.0, 6.0]:
		_e(Vector2(x + (1.5 if x > 0.0 else -1.5) * h, 8.0 - h * 3.0), Vector2(3, 2.5), coat.darkened(0.15))
	_e(Vector2.ZERO, Vector2(12.5, 9), coat.darkened(0.3))
	_e(Vector2.ZERO, Vector2(11, 7.5), coat)
	_e(Vector2(10, -8) + hd, Vector2(10, 9), coat.darkened(0.3))
	_e(Vector2(10, -8) + hd, Vector2(9, 8), light)
	# Ohren: ab und zu zuckt eines
	var flick := sin(ear_t / 0.25 * PI) * 0.5 if ear_t > 0.0 else 0.0
	var e1 := [Vector2(3, -13), Vector2(3, -23), Vector2(9, -15)]
	var e2 := [Vector2(11, -15), Vector2(17, -23), Vector2(18, -12)]
	var piv := Vector2(14, -14)
	for i in 3:
		e2[i] = piv + (e2[i] - piv).rotated(flick)
	_poly([e1[0] + hd, e1[1] + hd, e1[2] + hd], coat)
	_poly([e2[0] + hd, e2[1] + hd, e2[2] + hd], coat)
	_poly([Vector2(4, -15) + hd, Vector2(4.5, -20) + hd, Vector2(7.5, -15.5) + hd], Color(1.0, 0.6, 0.7))
	var in2 := [Vector2(13, -15), Vector2(16, -20), Vector2(16.5, -14)]
	for i in 3:
		in2[i] = piv + (in2[i] - piv).rotated(flick) + hd
	_poly(in2, Color(1.0, 0.6, 0.7))
	# Grosse Kulleraugen, die blinzeln
	for ex: float in [7.0, 14.0]:
		if blink_t > 0.0:
			draw_line(Vector2(ex - 2.5, -9) + hd, Vector2(ex + 2.5, -9) + hd, _c(Color(0.05, 0.05, 0.08)), 1.5, true)
		else:
			_e(Vector2(ex, -9) + hd, Vector2(2.8, 3.2), Color(0.05, 0.05, 0.08))
			_e(Vector2(ex + 0.8, -10.2) + hd, Vector2(1.0, 1.0), Color(2.0, 2.0, 2.0))
	_e(Vector2(11, -4.5) + hd, Vector2(1.3, 1.0), Color(1.0, 0.5, 0.6))


func _draw_raccoon() -> void:
	var bob := absf(sin(anim_t * 11.0)) * 2.0
	var grey := Color(0.48, 0.47, 0.5)
	# Geringelter Schwanz
	for i in 5:
		var p := Vector2(-18.0 - i * 5.0, -6.0 - i * 3.0 + sin(anim_t * 5.0 + i * 0.6) * 2.0 - bob)
		_e(p, Vector2(5, 5), grey if i % 2 == 0 else Color(0.15, 0.15, 0.17))
	for i in 4:
		var x: float = [-12.0, -5.0, 6.0, 13.0][i]
		var swing := sin(anim_t * 11.0 + i * PI * 0.5) * 3.0
		draw_line(Vector2(x, 4 - bob), Vector2(x + swing, 15), _c(Color(0.18, 0.18, 0.2)), 5.0, true)
	_e(Vector2(0, -bob), Vector2(20.5, 13), RIM)
	_e(Vector2(0, -bob), Vector2(19, 11.5), grey)
	_e(Vector2(17, -11 - bob), Vector2(11, 9.5), RIM)
	_e(Vector2(17, -11 - bob), Vector2(10, 8.5), Color(0.78, 0.77, 0.78))
	_poly([Vector2(10, -17 - bob), Vector2(11, -26 - bob), Vector2(17, -19 - bob)], grey)
	_poly([Vector2(19, -19 - bob), Vector2(24, -26 - bob), Vector2(25, -16 - bob)], grey)
	# Die typische Räubermaske
	_e(Vector2(18, -12 - bob), Vector2(9, 3.6), Color(0.1, 0.1, 0.12))
	_e(Vector2(15, -12.5 - bob), Vector2(1.6, 1.6), Color(1.8, 1.6, 0.8))
	_e(Vector2(22, -12.5 - bob), Vector2(1.6, 1.6), Color(1.8, 1.6, 0.8))
	_e(Vector2(28, -8 - bob), Vector2(2.4, 2.0), Color(0.05, 0.05, 0.05))


## Wandernder Erdhügel, solange das Murmeltier unter der Erde gräbt.
func _draw_mound() -> void:
	var wob := sin(anim_t * 18.0) * 1.5
	draw_colored_polygon(DrawUtil.ellipse(Vector2(0, 4), Vector2(22, 9)), Color(0, 0, 0, 0.3))
	draw_colored_polygon(DrawUtil.ellipse(Vector2(0, wob * 0.3), Vector2(20, 10 + wob)), Color(0.36, 0.26, 0.17))
	draw_colored_polygon(DrawUtil.ellipse(Vector2(-3, -3), Vector2(12, 5)), Color(0.48, 0.36, 0.24))
	for k in 4:
		var a := anim_t * 6.0 + k * 1.7
		draw_circle(Vector2(cos(a) * 16.0, -4.0 + sin(a * 1.3) * 5.0), 2.2, Color(0.42, 0.31, 0.2), true, -1.0, true)


func _draw_flames() -> void:
	for k in 3:
		var x := (k - 1) * radius * 0.6
		var h := radius * (1.0 + 0.4 * sin(anim_t * 20.0 + k * 2.0))
		var base := Vector2(x, -radius * 0.4)
		draw_colored_polygon(PackedVector2Array([base + Vector2(-5, 0), base + Vector2(0, -h), base + Vector2(5, 0)]), Color(2.6, 1.0, 0.2, 0.85))
		draw_colored_polygon(PackedVector2Array([base + Vector2(-2.5, 0), base + Vector2(0, -h * 0.55), base + Vector2(2.5, 0)]), Color(3.0, 2.4, 0.8, 0.9))


func _draw_marmot() -> void:
	var bob := absf(sin(anim_t * 10.0)) * 2.0
	var fur := Color(0.56, 0.43, 0.3)
	var dark := Color(0.36, 0.26, 0.17)
	for i in 4:
		var x: float = [-10.0, -4.0, 6.0, 12.0][i]
		var swing := sin(anim_t * 10.0 + i * PI * 0.5) * 3.0
		draw_line(Vector2(x, 4 - bob), Vector2(x + swing, 13), _c(dark), 5.0, true)
	_e(Vector2(-17, -1 - bob), Vector2(6, 4), dark, 0.4)  # kurzer Schwanz
	_e(Vector2(0, -bob), Vector2(18.5, 12.5), RIM)
	_e(Vector2(0, -bob), Vector2(17, 11), fur)
	_e(Vector2(3, 3 - bob), Vector2(10, 6), Color(0.72, 0.6, 0.45))  # heller Bauch
	_e(Vector2(15, -8 - bob), Vector2(10.5, 9.5), RIM)
	_e(Vector2(15, -8 - bob), Vector2(9.5, 8.5), fur)
	_e(Vector2(10, -16 - bob), Vector2(3.2, 3), dark)  # Ohr
	_e(Vector2(21, -6 - bob), Vector2(5.5, 4.5), Color(0.72, 0.6, 0.45))  # Schnauze
	_e(Vector2(25, -7 - bob), Vector2(2.2, 1.8), Color(0.08, 0.06, 0.05))  # Nase
	_e(Vector2(16, -11 - bob), Vector2(1.8, 1.8), Color(0.05, 0.04, 0.04))  # Auge
	draw_rect(Rect2(21, -3 - bob, 3, 4), _c(Color(1.0, 0.98, 0.9)))  # Nagezähne


func _draw_bees() -> void:
	draw_texture_rect(Fx.dot_texture(), Rect2(-30, -26, 60, 48), false, Color(1.6, 1.3, 0.3, 0.18))
	for i in 8:
		var a := anim_t * 2.6 + i * TAU / 8.0 + sin(anim_t * 4.0 + i) * 0.6
		var r := 11.0 + 7.0 * sin(anim_t * 1.7 + i * 1.3)
		var p := Vector2(cos(a) * r, sin(a) * r * 0.7 - 4.0)
		var flap := absf(sin(anim_t * 40.0 + i))
		draw_colored_polygon(DrawUtil.ellipse(p + Vector2(-1, -3), Vector2(3, 2 + flap * 2), -0.5), Color(1.6, 1.7, 2.0, 0.55))
		draw_colored_polygon(DrawUtil.ellipse(p, Vector2(4.5, 3)), _c(Color(1.0, 0.78, 0.1)))
		draw_line(p + Vector2(-1, -2.6), p + Vector2(-1, 2.6), _c(Color(0.08, 0.06, 0.04)), 1.4)
		draw_line(p + Vector2(1.6, -2.4), p + Vector2(1.6, 2.4), _c(Color(0.08, 0.06, 0.04)), 1.4)
		draw_circle(p + Vector2(4, 0), 1.6, _c(Color(0.1, 0.08, 0.05)), true, -1.0, true)


func _draw_beaver() -> void:
	var bob := 0.0 if pause_t > 0.0 else absf(sin(anim_t * 9.0)) * 2.0
	var fur := Color(0.46, 0.3, 0.17)
	var dark := Color(0.28, 0.19, 0.12)
	# Paddelschwanz, beim Schlag hochgerissen
	var tail_rot := -1.1 * (slap_anim / 0.4) if slap_anim > 0.0 else 0.15
	draw_set_transform(Vector2(-18.0 * facing, 2 - bob), tail_rot * facing, Vector2(facing, 1.0))
	draw_colored_polygon(DrawUtil.ellipse(Vector2(-12, 0), Vector2(14, 6)), _c(Color(0.2, 0.16, 0.13)))
	for k in 3:
		draw_line(Vector2(-22 + k * 7, -4), Vector2(-18 + k * 7, 4), _c(Color(0.3, 0.25, 0.2)), 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))
	for i in 4:
		var x: float = [-10.0, -4.0, 7.0, 13.0][i]
		var swing := 0.0 if pause_t > 0.0 else sin(anim_t * 9.0 + i * PI * 0.5) * 3.0
		draw_line(Vector2(x, 4 - bob), Vector2(x + swing, 14), _c(dark), 5.0, true)
	_e(Vector2(0, -bob), Vector2(21.5, 14), RIM)
	_e(Vector2(0, -bob), Vector2(20, 12.5), fur)
	_e(Vector2(18, -8 - bob), Vector2(10.5, 9.5), RIM)
	_e(Vector2(18, -8 - bob), Vector2(9.5, 8.5), fur)
	_e(Vector2(12, -16 - bob), Vector2(3, 2.6), dark)
	_e(Vector2(24, -6 - bob), Vector2(5.5, 4.5), Color(0.55, 0.38, 0.24))
	_e(Vector2(28, -8 - bob), Vector2(2.4, 2.0), Color(0.06, 0.05, 0.04))
	_e(Vector2(19, -11 - bob), Vector2(1.8, 1.8), Color(0.05, 0.04, 0.04))
	draw_rect(Rect2(24, -3 - bob, 4, 5), _c(Color(1.0, 0.62, 0.15)))
	if pause_t > 0.0:
		var wob := sin(anim_t * 30.0) * 1.0
		draw_colored_polygon(DrawUtil.ellipse(Vector2(32, 2 + wob), Vector2(9, 5), 0.3), _c(Color(0.55, 0.38, 0.2)))
		draw_colored_polygon(DrawUtil.ellipse(Vector2(39, 4 + wob), Vector2(2.5, 4), 0.3), _c(Color(0.85, 0.7, 0.45)))


## Herrchen: glatzkoepfig, an Kruecken, linkes Bein im roten Gips.
func _draw_master() -> void:
	var step := sin(anim_t * 3.0)
	var bob := absf(step) * 3.0
	var skin := Color(0.95, 0.78, 0.65)
	var metal := Color(0.72, 0.74, 0.8)
	var jeans := Color(0.22, 0.3, 0.5)
	draw_line(Vector2(-2, -50 - bob), Vector2(-8 - step * 8.0, 22), _c(metal.darkened(0.3)), 3.5, true)
	draw_line(Vector2(-2, -14 - bob), Vector2(-4 + step * 4.0, 18), _c(jeans.darkened(0.15)), 10.0, true)
	_e(Vector2(-2 + step * 4.0, 20), Vector2(8, 4), Color(0.12, 0.1, 0.1))
	_e(Vector2(2, -36 - bob), Vector2(19.5, 25), RIM)
	_e(Vector2(2, -36 - bob), Vector2(18, 23.5), Color(0.3, 0.52, 0.36))
	_e(Vector2(6, -28 - bob), Vector2(12, 12), Color(0.34, 0.58, 0.4))
	var lift := 5.0 + absf(step) * 3.0
	draw_line(Vector2(6, -14 - bob), Vector2(10, 0 - lift * 0.5), _c(jeans), 11.0, true)
	draw_line(Vector2(10, -2 - lift * 0.5), Vector2(13, 16 - lift), _c(Color(0.86, 0.12, 0.12)), 13.0, true)
	draw_line(Vector2(7, 2 - lift * 0.5), Vector2(15, 4 - lift * 0.5), _c(Color(1.0, 0.35, 0.35)), 1.5, true)
	draw_line(Vector2(8, 8 - lift * 0.6), Vector2(16, 10 - lift * 0.6), _c(Color(1.0, 0.35, 0.35)), 1.5, true)
	for k in 3:
		draw_circle(Vector2(16 + k * 2.5, 17 - lift), 1.8, _c(skin), true, -1.0, true)
	var crutch_top := Vector2(10, -50 - bob)
	var crutch_foot := Vector2(24 + step * 8.0, 22)
	draw_line(crutch_top, crutch_foot, _c(metal), 4.0, true)
	draw_line(crutch_top + Vector2(-6, 0), crutch_top + Vector2(6, 0), _c(Color(0.25, 0.25, 0.3)), 5.0, true)
	var grip := crutch_top.lerp(crutch_foot, 0.38)
	draw_line(Vector2(8, -52 - bob), grip, _c(skin.darkened(0.1)), 7.0, true)
	draw_line(grip + Vector2(-4, 0), grip + Vector2(5, 0), _c(Color(0.2, 0.2, 0.25)), 4.0, true)
	var head := Vector2(6, -72 - bob)
	draw_circle(head, 15.0, _c(RIM), true, -1.0, true)
	draw_circle(head, 13.5, _c(skin), true, -1.0, true)
	_e(head + Vector2(-4, -8), Vector2(5, 3), Color(1.6, 1.5, 1.45), -0.4)
	_e(head + Vector2(-11, 2), Vector2(3, 4.5), skin.darkened(0.1))
	draw_arc(head + Vector2(-9, 4), 8.0, 1.6, 3.2, 8, _c(Color(0.45, 0.35, 0.3)), 3.0, true)
	draw_line(head + Vector2(4, -4), head + Vector2(11, -2), _c(Color(0.3, 0.2, 0.15)), 2.5, true)
	draw_circle(head + Vector2(8, 0), 1.8, _c(Color(0.1, 0.08, 0.08)), true, -1.0, true)
	_e(head + Vector2(13, 3), Vector2(2.5, 3.5), skin.darkened(0.12))
	if shout_anim > 0.0:
		_e(head + Vector2(9, 9), Vector2(3.5, 3 + 2.0 * absf(sin(anim_t * 14.0))), Color(0.4, 0.08, 0.1))
	else:
		draw_line(head + Vector2(6, 9), head + Vector2(11, 8), _c(Color(0.4, 0.15, 0.12)), 2.0, true)


## Frauchen: braune, mittellange Haare, strampelt auf dem Indoor-Bike.
func _draw_mistress() -> void:
	var frame := Color(0.18, 0.18, 0.22)
	var skin := Color(0.96, 0.8, 0.68)
	var hair := Color(0.45, 0.27, 0.14)
	var legs_col := Color(0.25, 0.18, 0.35)
	var lean := 3.0 if sprint_t > 0.0 else 0.0
	draw_line(Vector2(-30, 22), Vector2(32, 22), _c(frame), 6.0, true)
	draw_line(Vector2(-22, 22), Vector2(-8, -20), _c(frame), 5.0, true)
	draw_line(Vector2(-4, 4), Vector2(24, -28), _c(frame), 5.0, true)
	draw_line(Vector2(24, 22), Vector2(24, 4), _c(frame), 5.0, true)
	draw_circle(Vector2(24, 4), 13.0, _c(Color(0.3, 0.3, 0.36)), true, -1.0, true)
	draw_circle(Vector2(24, 4), 9.0, _c(Color(0.62, 0.64, 0.7)), true, -1.0, true)
	for k in 3:
		var a := pedal * 2.0 + k * TAU / 3.0
		draw_line(Vector2(24, 4), Vector2(24, 4) + Vector2.from_angle(a) * 9.0, _c(Color(0.25, 0.25, 0.3)), 2.0, true)
	draw_rect(Rect2(-16, -24, 18, 5), _c(Color(0.12, 0.12, 0.14)))
	draw_line(Vector2(22, -30), Vector2(32, -32), _c(Color(0.12, 0.12, 0.14)), 4.0, true)
	var crank := Vector2(-2, 6)
	var hip := Vector2(-6, -26)
	for side in [0.0, PI]:
		var pedal_pos: Vector2 = crank + Vector2.from_angle(pedal + side) * 9.0
		var mid: Vector2 = (hip + pedal_pos) / 2.0
		var knee: Vector2 = mid + (pedal_pos - hip).normalized().orthogonal() * -12.0
		var shade: float = 1.0 if side == 0.0 else 0.75
		var lc := Color(legs_col.r * shade, legs_col.g * shade, legs_col.b * shade)
		draw_line(hip, knee, _c(lc), 8.0, true)
		draw_line(knee, pedal_pos, _c(lc), 7.0, true)
		_e(pedal_pos + Vector2(3, 1), Vector2(6, 3), Color(0.95 * shade, 0.95 * shade, 1.0 * shade))
	var shoulder := Vector2(10 + lean, -52)
	draw_line(hip, shoulder, _c(Color(0.92, 0.35, 0.55)), 16.0, true)
	draw_line(shoulder, Vector2(24, -32), _c(skin), 5.5, true)
	var head := Vector2(16 + lean, -66)
	var sway := sin(pedal * 2.0) * 1.5
	draw_colored_polygon(PackedVector2Array([head + Vector2(-13, -6), head + Vector2(2, -13), head + Vector2(6, -6),
		head + Vector2(-2, 2), head + Vector2(-6 + sway, 15), head + Vector2(-15 + sway, 14)]), _c(hair))
	draw_circle(head, 10.5, _c(skin), true, -1.0, true)
	draw_colored_polygon(PackedVector2Array([head + Vector2(-11, -2), head + Vector2(-6, -11), head + Vector2(6, -11),
		head + Vector2(10, -5), head + Vector2(0, -6)]), _c(hair))
	draw_line(head + Vector2(-9, -6), head + Vector2(9, -7), _c(Color(0.95, 0.3, 0.5)), 2.5, true)
	draw_circle(head + Vector2(5, 0), 1.6, _c(Color(0.1, 0.08, 0.08)), true, -1.0, true)
	draw_line(head + Vector2(4, 5), head + Vector2(8, 5), _c(Color(0.6, 0.2, 0.25)), 1.8, true)


func _draw_terrier() -> void:
	var bob := absf(sin(anim_t * 12.0)) * 3.0
	var leg_col := Color(0.9, 0.88, 0.82)
	var legs := [-15.0, -8.0, 8.0, 15.0]
	for i in legs.size():
		var x: float = legs[i]
		var swing := sin(anim_t * 12.0 + i * PI * 0.5) * 4.0
		draw_line(Vector2(x, 4 - bob), Vector2(x + swing, 18), _c(leg_col), 5.0, true)
	var wag := sin(anim_t * 20.0) * 5.0
	draw_line(Vector2(-20, -8 - bob), Vector2(-28 + wag, -24 - bob), _c(Color(0.95, 0.93, 0.88)), 4.0, true)
	_e(Vector2(0, -bob), Vector2(23.5, 14.5), RIM)
	_e(Vector2(0, -bob), Vector2(22, 13), Color(0.95, 0.93, 0.88))
	_e(Vector2(-7, -6 - bob), Vector2(9, 7), Color(0.6, 0.38, 0.2))
	_e(Vector2(20, -14 - bob), Vector2(12.5, 12.5), RIM)
	_e(Vector2(20, -14 - bob), Vector2(11, 11), Color(0.95, 0.93, 0.88))
	_poly([Vector2(13, -22 - bob), Vector2(17, -34 - bob), Vector2(24, -23 - bob)], Color(0.6, 0.38, 0.2))
	_e(Vector2(30, -11 - bob), Vector2(8, 5.5), Color(0.98, 0.96, 0.92))
	_e(Vector2(37, -12 - bob), Vector2(3, 3), Color(0.05, 0.05, 0.05))
	_e(Vector2(23, -17 - bob), Vector2(2.2, 2.2), Color(0.05, 0.05, 0.05))
	if bark_t > 0.0:
		_poly([Vector2(26, -8 - bob), Vector2(37, -7 - bob), Vector2(30, -1 - bob)], Color(0.7, 0.1, 0.15))


## Postbote auf dem dreirädrigen Elektro-Töffli: hinten die Paketkiste, vorne der Briefkorb.
func _draw_postman() -> void:
	var stopped := pause_t > 0.0
	var bump := 0.0 if stopped else absf(sin(anim_t * 9.0)) * 1.2
	var yellow := Color(1.0, 0.8, 0.12)
	var dark := Color(0.16, 0.16, 0.2)
	# Räder: hinten zwei (leicht versetzt), vorne eines
	for w: Vector2 in [Vector2(-27, 9), Vector2(-21, 10), Vector2(25, 10)]:
		_e(w, Vector2(9, 9), dark)
		_e(w, Vector2(4, 4), Color(0.6, 0.6, 0.66))
		if not stopped:
			var a := anim_t * 14.0
			draw_line(w + Vector2.from_angle(a) * 7.0, w - Vector2.from_angle(a) * 7.0, _c(Color(0.45, 0.45, 0.5)), 1.5, true)
	var b := Vector2(0, -bump)
	# Trittbrett / Rahmen
	_poly([b + Vector2(-34, -2), b + Vector2(22, -2), b + Vector2(26, 4), b + Vector2(-34, 4)], Color(0.85, 0.66, 0.08))
	# Paketkiste hinten
	_poly([b + Vector2(-40, -34), b + Vector2(-12, -34), b + Vector2(-12, -2), b + Vector2(-40, -2)], yellow)
	_poly([b + Vector2(-40, -34), b + Vector2(-12, -34), b + Vector2(-12, -30), b + Vector2(-40, -30)], Color(0.82, 0.62, 0.06))
	# Briefsymbol auf der Kiste
	_poly([b + Vector2(-34, -24), b + Vector2(-18, -24), b + Vector2(-18, -13), b + Vector2(-34, -13)], Color(0.97, 0.97, 1.0))
	draw_polyline(PackedVector2Array([b + Vector2(-34, -24), b + Vector2(-26, -17), b + Vector2(-18, -24)]), _c(Color(0.3, 0.3, 0.4)), 1.5, true)
	# Lenksäule und Lenker
	draw_line(b + Vector2(22, -2), b + Vector2(16, -40), _c(dark), 3.5, true)
	draw_line(b + Vector2(12, -41), b + Vector2(21, -43), _c(dark), 3.0, true)
	# Briefkorb vorne mit Briefen
	_poly([b + Vector2(20, -24), b + Vector2(36, -24), b + Vector2(34, -10), b + Vector2(22, -10)], Color(0.3, 0.3, 0.36))
	for i in 3:
		_poly([b + Vector2(22 + i * 4, -30 + i), b + Vector2(30 + i * 4, -31 + i), b + Vector2(31 + i * 4, -22), b + Vector2(23 + i * 4, -22)],
			[Color(0.97, 0.97, 1.0), Color(0.95, 0.9, 0.75), Color(0.8, 0.9, 1.0)][i])
	# Scheinwerfer
	_e(b + Vector2(24, -34), Vector2(3.5, 3), Color(2.4, 2.2, 1.4))
	# Sitz
	_poly([b + Vector2(-12, -18), b + Vector2(2, -18), b + Vector2(2, -14), b + Vector2(-12, -14)], dark)
	# --- Postbote
	var p := b + Vector2(-4, 0)
	var skin := Color(0.96, 0.78, 0.62)
	# Beine (dunkelblaue Hose) aufs Trittbrett
	draw_line(p + Vector2(-2, -16), p + Vector2(10, -16), _c(Color(0.15, 0.2, 0.38)), 7.0, true)
	draw_line(p + Vector2(10, -16), p + Vector2(10, -3), _c(Color(0.15, 0.2, 0.38)), 6.0, true)
	_e(p + Vector2(13, -2), Vector2(5, 2.5), BLACK)
	# Oberkörper: gelbe Jacke mit Leuchtstreifen
	_poly([p + Vector2(-8, -18), p + Vector2(6, -18), p + Vector2(8, -42), p + Vector2(-6, -44)], yellow)
	draw_line(p + Vector2(-7, -28), p + Vector2(7, -28), _c(Color(1.9, 1.9, 1.9)), 2.5, true)
	# Umhängetasche
	draw_line(p + Vector2(-5, -43), p + Vector2(6, -22), _c(Color(0.4, 0.26, 0.14)), 2.5, true)
	_poly([p + Vector2(-12, -26), p + Vector2(-2, -26), p + Vector2(-2, -16), p + Vector2(-12, -16)], Color(0.45, 0.3, 0.16))
	# Arm: beim Fahren am Lenker, beim Klingeln mit Paket in die Höhe
	if stopped:
		var hand := p + Vector2(24, -64)
		draw_line(p + Vector2(4, -40), hand, _c(yellow.darkened(0.1)), 5.5, true)
		_poly([hand + Vector2(-10, -20), hand + Vector2(12, -20), hand + Vector2(12, 0), hand + Vector2(-10, 0)], Color(0.72, 0.5, 0.28))
		_poly([hand + Vector2(-10, -20), hand + Vector2(12, -20), hand + Vector2(12, -16), hand + Vector2(-10, -16)], Color(0.6, 0.4, 0.2))
		draw_line(hand + Vector2(1, -20), hand + Vector2(1, 0), _c(Color(0.95, 0.85, 0.55)), 2.0, true)
		_e(hand + Vector2(-2, 1), Vector2(3, 3), skin)
	else:
		draw_line(p + Vector2(4, -40), b + Vector2(17, -41), _c(yellow.darkened(0.1)), 5.5, true)
		_e(b + Vector2(17, -41), Vector2(3, 3), skin)
	# Kopf mit Helm und Schnauz
	var h := p + Vector2(4, -52)
	_e(h, Vector2(9, 10), skin)
	_e(h + Vector2(7, 1), Vector2(2.5, 2.2), Color(0.9, 0.62, 0.5))
	_e(h + Vector2(4, -2), Vector2(1.6, 1.6), BLACK)
	_poly([h + Vector2(1, 4), h + Vector2(10, 3), h + Vector2(8, 6), h + Vector2(2, 6)], Color(0.35, 0.22, 0.14))
	if stopped:
		_e(h + Vector2(6, 7.5), Vector2(2.5, 2), Color(0.4, 0.1, 0.12))
	# Helm
	var dome := PackedVector2Array()
	for i in 13:
		var a := lerpf(PI, TAU, i / 12.0)
		dome.append(h + Vector2(cos(a) * 11.0, sin(a) * 10.0 - 3.0))
	draw_colored_polygon(dome, _c(Color(0.95, 0.95, 0.98)))
	draw_line(h + Vector2(-11, -3), h + Vector2(14, -3), _c(Color(0.25, 0.25, 0.3)), 2.5, true)
	draw_line(h + Vector2(-3, -12), h + Vector2(3, -12.5), _c(yellow), 3.0, true)


# ---------------------------------------------------------------- Weihnachtsgegner

## Rentier mit Glöckchen-Halsband: galoppiert, geht vor dem Sprung in die Knie,
## streckt sich im Flug und federt bei der Landung.
func _draw_reindeer() -> void:
	var fur := Color(0.55, 0.36, 0.2)
	var dark := Color(0.36, 0.22, 0.12)
	var leaping := leap_t > 0.0
	var g := anim_t * 11.0
	head_off = Vector2(0, sin(g + PI) * 1.6) if not leaping else Vector2.ZERO
	var hd := head_off
	# Beine: Galopp (vorne und hinten versetzt), beim Sprung weit gestreckt
	for i in 4:
		var x: float = [-13.0, -7.0, 8.0, 14.0][i]
		var front := i >= 2
		var foot: Vector2
		if leaping:
			foot = Vector2(x + (12.0 if front else -12.0), 6.0 if front else 8.0)
		elif prep_t > 0.0:
			foot = Vector2(x + (3.0 if front else -3.0), 12.0)
		else:
			var ph := g + (0.0 if front else PI * 0.6) + (i % 2) * 0.5
			foot = Vector2(x + sin(ph) * 7.0, 14.0 - maxf(0.0, cos(ph)) * 4.0)
		var knee := (Vector2(x, -4) + foot) / 2.0 + Vector2(-2.0 if front else 2.0, 0)
		draw_polyline(PackedVector2Array([Vector2(x, -4), knee, foot]), _c(dark), 3.5, true)
		_e(foot, Vector2(2.5, 1.6), BLACK)
	# Körper, Bauch, wippender Schwanz
	_e(Vector2(0, -10), Vector2(20, 11), fur)
	_e(Vector2(0, -5), Vector2(13, 5), Color(0.82, 0.7, 0.55))
	_e(Vector2(-20, -16), Vector2(4, 3), Color(0.95, 0.92, 0.88), sin(g * 2.0) * 0.5)
	# Hals und Kopf (federn gegen den Körper)
	_poly([Vector2(10, -16), Vector2(16, -30) + hd, Vector2(24, -26) + hd, Vector2(18, -10)], fur)
	_e(Vector2(21, -26) + hd, Vector2(8, 6.5), fur, 0.2)
	_e(Vector2(28, -22) + hd, Vector2(5, 4), Color(0.75, 0.6, 0.45), 0.2)
	_e(Vector2(32, -22) + hd, Vector2(2.4, 2.2), BLACK)
	if blink_t > 0.0:
		draw_line(Vector2(19.5, -28) + hd, Vector2(22.5, -28) + hd, _c(BLACK), 1.2, true)
	else:
		_e(Vector2(21, -28) + hd, Vector2(1.6, 1.6), BLACK)
	_e(Vector2(15, -31) + hd, Vector2(4, 2), dark, -0.6 + sin(g - 1.0) * 0.3)
	# Geweih
	var ac := _c(Color(0.78, 0.66, 0.46))
	draw_polyline(PackedVector2Array([Vector2(18, -31) + hd, Vector2(15, -40) + hd, Vector2(10, -48) + hd]), ac, 2.5, true)
	draw_line(Vector2(15, -40) + hd, Vector2(20, -46) + hd, ac, 2.0, true)
	draw_line(Vector2(12, -45) + hd, Vector2(7, -44) + hd, ac, 2.0, true)
	draw_polyline(PackedVector2Array([Vector2(22, -31) + hd, Vector2(23, -41) + hd, Vector2(20, -50) + hd]), ac, 2.5, true)
	draw_line(Vector2(23, -41) + hd, Vector2(28, -46) + hd, ac, 2.0, true)
	# rotes Halsband mit bimmelndem Glöckchen
	draw_line(Vector2(12, -19) + hd * 0.5, Vector2(19, -14) + hd * 0.5, _c(Color(0.85, 0.1, 0.12)), 3.0, true)
	var bell := Vector2(16, -13) + hd * 0.5 + Vector2(sin(g - 1.4) * 1.8, absf(sin(g - 1.4)) * 1.2)
	_e(bell, Vector2(3, 3), Color(2.0, 1.6, 0.4))


## Weihnachtsmann mit Geschenkesack: watschelt, Bauch und Bart wippen nach,
## beim "Ho ho ho" lehnt er sich zurück und der Bauch bebt.
func _draw_santa() -> void:
	var red := Color(0.82, 0.08, 0.1)
	var fur := Color(0.96, 0.96, 1.0)
	var skin := Color(0.98, 0.78, 0.66)
	var w := anim_t * 5.0
	var walk := sin(w)
	var waving := shout_anim > 0.0
	var laugh := clampf(shout_anim / 1.4, 0.0, 1.0) if shout_anim < 1.2 else 0.0
	var shake := sin(anim_t * 38.0) * 2.5 * laugh
	# Stiefel: abwechselnd anheben
	for side: float in [-1.0, 1.0]:
		var lift := maxf(0.0, sin(w * side)) * 4.0
		var f := Vector2(side * 9.0 + walk * side * 4.0, 12.0 - lift)
		draw_line(Vector2(side * 8, -10), f, _c(red.darkened(0.2)), 9.0, true)
		_e(f + Vector2(3, 2), Vector2(8, 4), BLACK)
	# Sack hinten: hüpft verzögert mit
	var sack_y := -absf(sin(w - 0.7)) * 3.0
	var sack_rot := -0.3 + sin(w - 0.9) * 0.08
	_e(Vector2(-22, -50 + sack_y), Vector2(17, 20), Color(0.55, 0.4, 0.25), sack_rot)
	_e(Vector2(-14, -68 + sack_y), Vector2(6, 4), Color(0.45, 0.32, 0.18))
	_poly([Vector2(-26, -60 + sack_y), Vector2(-18, -66 + sack_y), Vector2(-14, -60 + sack_y), Vector2(-22, -56 + sack_y)], Color(0.2, 0.55, 0.3))
	# Mantel mit wippendem Bauch
	var belly := Vector2(22 + shake * 0.4, 26 + sin(w * 2.0 - 0.8) * 1.2 + shake)
	_e(Vector2(0, -32), belly, red)
	_e(Vector2(0, -8), Vector2(22, 5), fur)
	draw_line(Vector2(4, -56), Vector2(4, -8), _c(fur), 5.0, true)
	draw_rect(Rect2(-21, -33 + shake * 0.5, 42, 7), _c(BLACK))
	draw_rect(Rect2(-2, -34 + shake * 0.5, 10, 9), _c(Color(2.0, 1.6, 0.4)))
	draw_rect(Rect2(1, -31 + shake * 0.5, 4, 3), _c(BLACK))
	# Arme: einer hält den Sack, einer winkt beim "Ho ho ho" (sonst schwingt er mit)
	draw_line(Vector2(-12, -50), Vector2(-16, -64 + sack_y), _c(red), 7.0, true)
	var hand := Vector2(26, -78 + sin(anim_t * 14.0) * 4.0) if waving else Vector2(22 + walk * -3.0, -30)
	draw_line(Vector2(14, -50), hand, _c(red), 7.0, true)
	_e(hand, Vector2(4.5, 4.5), Color(0.15, 0.15, 0.15))
	# Kopf mit Bart, der verzögert schwingt
	var h := Vector2(4, -66 + absf(sin(w)) * -1.5 + shake * 0.3)
	var sway := sin(w - 1.0) * 2.2
	_e(h, Vector2(10, 10), skin)
	_poly([h + Vector2(-10, 0), h + Vector2(12, 0), h + Vector2(8 + sway, 16), h + Vector2(1 + sway * 1.4, 22 + laugh * 2.0), h + Vector2(-7 + sway, 16)], fur)
	_e(h + Vector2(5, 3), Vector2(6, 2.5), fur)
	_e(h + Vector2(8, 0), Vector2(2.6, 2.2), Color(0.95, 0.5, 0.5))
	if blink_t > 0.0 or laugh > 0.0:
		draw_arc(h + Vector2(5, -2), 2.0, PI + 0.3, TAU - 0.3, 6, _c(BLACK), 1.4, true)   # Lachfältchen
	else:
		_e(h + Vector2(5, -3), Vector2(1.6, 1.6), BLACK)
	_e(h + Vector2(1, 0), Vector2(2.5, 1.5), Color(1.0, 0.6, 0.6, 0.7))
	if waving:
		_e(h + Vector2(5, 8), Vector2(3, 2.5 + laugh * 1.5), Color(0.4, 0.1, 0.12))
	DrawUtil.santa_hat(self, h + Vector2(0, -3), Vector2(13, 12), sin(w - 1.6) * 0.3 + shake * 0.05)


## Krampus: zottelig, mit Hörnern, Kette, Rute und Kraxe auf dem Rücken.
func _draw_krampus() -> void:
	var fur := Color(0.4, 0.27, 0.19)
	var fur2 := Color(0.55, 0.4, 0.28)
	var walk := sin(anim_t * 4.0)
	var roaring := shout_anim > 0.0
	# Bocksbeine mit Hufen
	for side: float in [-1.0, 1.0]:
		var knee := Vector2(side * 9.0 + 6.0, -2)
		var hoof := Vector2(side * 9.0 + walk * side * 5.0, 13)
		draw_polyline(PackedVector2Array([Vector2(side * 8, -18), knee, hoof]), _c(fur), 8.0, true)
		_e(hoof + Vector2(1, 1), Vector2(5, 3), BLACK)
	# Kraxe (Korb) auf dem Rücken
	_poly([Vector2(-34, -78), Vector2(-14, -78), Vector2(-14, -32), Vector2(-34, -32)], Color(0.5, 0.36, 0.2))
	for y in range(-74, -32, 8):
		draw_line(Vector2(-34, y), Vector2(-14, y), _c(Color(0.38, 0.26, 0.14)), 1.5, true)
	# zotteliger Körper
	for p: Vector2 in [Vector2(-8, -24), Vector2(8, -24), Vector2(-10, -42), Vector2(10, -42), Vector2(0, -56), Vector2(-8, -62), Vector2(10, -60)]:
		_e(p, Vector2(15.5, 14.5), Color(0.2, 0.12, 0.08))
	for p: Vector2 in [Vector2(-8, -24), Vector2(8, -24), Vector2(-10, -42), Vector2(10, -42), Vector2(0, -56), Vector2(-8, -62), Vector2(10, -60)]:
		_e(p, Vector2(14, 13), fur)
	for p: Vector2 in [Vector2(-4, -30), Vector2(6, -48), Vector2(-6, -52)]:
		_e(p, Vector2(6, 9), fur2)
	# Kette quer über die Brust
	for i in 7:
		var c := Vector2(-14 + i * 5, -60 + i * 6)
		draw_arc(c, 2.6, 0.0, TAU, 8, _c(Color(0.65, 0.65, 0.7)), 1.6, true)
	_e(Vector2(2, -16), Vector2(4, 4), Color(1.6, 1.3, 0.4))   # Glocke am Gürtel
	# Arm mit Rute (beim Brüllen erhoben)
	var hand := Vector2(26, -96) if roaring else Vector2(26, -44)
	draw_line(Vector2(10, -56), hand, _c(fur), 8.0, true)
	_e(hand, Vector2(5, 5), Color(0.18, 0.1, 0.08))
	for k in 5:
		var a := -1.2 + k * 0.12 + (0.0 if roaring else 0.9)
		draw_line(hand, hand + Vector2.from_angle(a) * 34.0, _c(Color(0.5, 0.36, 0.22)), 1.6, true)
	# Kopf
	var h := Vector2(6, -76)
	_e(h, Vector2(13, 13), fur)
	_e(h + Vector2(4, 3), Vector2(9, 8), Color(0.55, 0.2, 0.15))
	# Hörner
	var horn := _c(Color(0.85, 0.8, 0.7))
	draw_polyline(PackedVector2Array([h + Vector2(-6, -9), h + Vector2(-14, -20), h + Vector2(-12, -30), h + Vector2(-4, -34)]), horn, 4.5, true)
	draw_polyline(PackedVector2Array([h + Vector2(6, -10), h + Vector2(12, -22), h + Vector2(20, -28), h + Vector2(26, -26)]), horn, 4.5, true)
	# glühende Augen
	_e(h + Vector2(1, -2), Vector2(2.6, 2), Color(2.6, 2.0, 0.3))
	_e(h + Vector2(9, -2), Vector2(2.6, 2), Color(2.6, 2.0, 0.3))
	# Maul mit langer Zunge
	_poly([h + Vector2(0, 6), h + Vector2(12, 6), h + Vector2(10, 10), h + Vector2(2, 10)], Color(0.15, 0.03, 0.03))
	var tongue := 14.0 if roaring else 8.0
	_poly([h + Vector2(5, 8), h + Vector2(9, 8), h + Vector2(10, 8 + tongue), h + Vector2(6, 10 + tongue)], Color(0.9, 0.25, 0.35))
	for x: float in [2.0, 10.0]:
		_poly([h + Vector2(x, 6), h + Vector2(x + 2, 6), h + Vector2(x + 1, 9)], Color(0.95, 0.95, 0.9))


## Stauchen/Strecken je Figur (x = Breite, y = Höhe; 1 = normal).
func _squash() -> Vector2:
	match type_id:
		"mouse":
			var m := sin(anim_t * 22.0) * 0.05
			return Vector2(1.0 + m, 1.0 - m)
		"kitten":
			# am Boden gestaucht, in der Luft gestreckt
			var y := 0.88 + absf(sin(anim_t * 10.0)) * 0.22
			return Vector2(1.0 + (1.0 - y) * 0.8, y)
		"reindeer":
			if prep_t > 0.0:
				var k := 1.0 - prep_t / 0.22
				return Vector2(1.0 + 0.14 * k, 1.0 - 0.18 * k)
			if leap_t > 0.0:
				var k := 1.0 - leap_t / 1.1
				var st := 0.12 * (1.0 - k)
				return Vector2(1.0 - st * 0.6, 1.0 + st)
			if land_t > 0.0:
				var k := land_t / 0.22
				return Vector2(1.0 + 0.14 * k, 1.0 - 0.16 * k)
			var g := sin(anim_t * 22.0) * 0.03
			return Vector2(1.0 - g, 1.0 + g)
		"santa":
			var b := absf(sin(anim_t * 5.0)) * 0.03
			if shout_anim >= 1.2:
				return Vector2(1.06, 0.94)   # holt Luft
			return Vector2(1.0 + b * 0.5, 1.0 - b)
	return Vector2.ONE


## Kippen je Figur (Bogenmass).
func _rock() -> float:
	match type_id:
		"reindeer":
			if leap_t > 0.0:
				return lerpf(-0.28, 0.22, 1.0 - leap_t / 1.1) * facing
			return sin(anim_t * 11.0) * 0.06 * facing
		"santa":
			if shout_anim >= 1.2:
				return -0.14 * facing   # lehnt sich zurück
			return sin(anim_t * 5.0) * 0.05
	return 0.0


func _draw_robot() -> void:
	var vib := sin(anim_t * 50.0) * 0.8
	# Seitenbürste vorne
	var brush_c := Vector2(30, 8)
	for k in 3:
		var a := anim_t * 18.0 + k * TAU / 3.0
		draw_line(brush_c, brush_c + Vector2.from_angle(a) * 13.0, _c(Color(0.75, 0.72, 0.6)), 2.0, true)
	_e(Vector2(0, 4 + vib), Vector2(34, 19), RIM)
	_e(Vector2(0, 4 + vib), Vector2(32, 17), Color(0.22, 0.22, 0.27))
	_e(Vector2(0, -2 + vib), Vector2(30, 14), Color(0.42, 0.43, 0.5))
	_e(Vector2(0, -3 + vib), Vector2(24, 10), Color(0.32, 0.33, 0.4))
	# Leuchtender LED-Ring
	var pulse := 0.6 + 0.4 * sin(anim_t * 5.0)
	draw_arc(Vector2(0, -4 + vib), 9.0, 0.0, TAU, 24, _c(Color(0.4 * pulse * 3.0, 1.2 * pulse * 2.0, 2.4 * pulse)), 2.5, true)
	_e(Vector2(0, -4 + vib), Vector2(5, 3.5), Color(0.5, 0.5, 0.58))
	# Böse rote Sensor-Augen
	_e(Vector2(20, -3 + vib), Vector2(3, 1.6), Color(2.6, 0.35, 0.3))
	_e(Vector2(26, -2 + vib), Vector2(2.4, 1.4), Color(2.6, 0.35, 0.3))
	draw_arc(Vector2(0, 4 + vib), 33.0, -0.5, 0.9, 12, _c(Color(0.45, 0.45, 0.5)), 3.0, true)


func _draw_cat() -> void:
	var leg_t := anim_t * 7.0
	for i in 4:
		var x: float = [-20.0, -10.0, 12.0, 22.0][i]
		var swing := sin(leg_t + i * PI * 0.5) * 5.0
		draw_line(Vector2(x, 4), Vector2(x + swing, 22), _c(BLACK), 7.0, true)
	var tail := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		tail.append(Vector2(-26.0 - t * 14.0 + sin(anim_t * 3.0 + t * 3.0) * 6.0 * t, -4.0 - t * 36.0))
	draw_polyline(tail, _c(RIM), 11.0, true)
	draw_polyline(tail, _c(BLACK), 8.0, true)
	_e(Vector2.ZERO, Vector2(30, 16), RIM)
	_e(Vector2.ZERO, Vector2(28, 14), BLACK)
	_e(Vector2(26, -14), Vector2(14.5, 14.5), RIM)
	_e(Vector2(26, -14), Vector2(13, 13), BLACK)
	_poly([Vector2(16, -22), Vector2(18, -39), Vector2(28, -26)], BLACK)
	_poly([Vector2(27, -26), Vector2(36, -39), Vector2(38, -21)], BLACK)
	_poly([Vector2(19, -25), Vector2(20, -34), Vector2(25, -27)], Color(0.55, 0.3, 0.35))
	_poly([Vector2(31, -26), Vector2(35, -34), Vector2(36, -24)], Color(0.55, 0.3, 0.35))
	_e(Vector2(22, -15), Vector2(3.4, 2.6), Color(1.4, 1.9, 0.35))
	_e(Vector2(32, -15), Vector2(3.4, 2.6), Color(1.4, 1.9, 0.35))
	_e(Vector2(22, -15), Vector2(1.0, 2.4), BLACK)
	_e(Vector2(32, -15), Vector2(1.0, 2.4), BLACK)
	# Das einzige Unterscheidungsmerkmal: das rote Halsband mit Glöckchen
	draw_line(Vector2(17, -3), Vector2(35, -3), _c(Color(0.85, 0.12, 0.15)), 4.0, true)
	_e(Vector2(27, 1), Vector2(3.5, 3.5), Color(1.8, 1.4, 0.3))


# ---------------------------------------------------------------- Weltraumhauben & Waffeln

func _draw_helmets() -> void:
	if type_id == "snail" and shell_t > 0.0:
		DrawUtil.headwear(self, Vector2(-2, -6), Vector2(18, 17))
		return
	if type_id == "chicken" and headless:
		return
	if type_id == "cloud":
		if Game.xmas:
			DrawUtil.santa_hat(self, Vector2(6, -14), Vector2(26, 24))
		return
	if type_id == "duck" and not flying:
		DrawUtil.headwear(self, Vector2(11, -15), Vector2(12, 12))
		return
	for h in HEADS.get(type_id, []):
		DrawUtil.headwear(self, h[0] + head_off, h[1])


func _draw_waffles(s: float) -> void:
	var cy: float = WAFFLE_Y.get(type_id, -radius * 0.35) * s
	for w in waffles:
		var a: float = w["a"]
		var p := Vector2(cos(a) * radius * 0.55, cy + sin(a * 1.7) * radius * 0.3)
		var alpha := clampf(float(w["t"]) / 0.5, 0.0, 1.0)
		Waffle.paint(self, p, 0.75, a * 0.4, alpha)


# ---------------------------------------------------------------- Neue Gegner

## Kuh: schwarz-weiss gefleckt mit Glocke. Wütend: rote Glühaugen und Dampf.
func _draw_cow() -> void:
	var spd := 15.0 if enraged else 7.0
	var bob := absf(sin(anim_t * spd)) * 2.0
	var white := Color(0.95, 0.94, 0.9)
	if enraged:
		white = white.lerp(Color(1.0, 0.75, 0.72), 0.3)
	var black := Color(0.1, 0.1, 0.12)
	var pink := Color(0.98, 0.68, 0.72)
	for i in 4:
		var x: float = [-21.0, -13.0, 13.0, 21.0][i]
		var swing := sin(anim_t * spd + i * PI * 0.5) * 4.0
		draw_line(Vector2(x, 4 - bob), Vector2(x + swing, 21), _c(white.darkened(0.12)), 6.0, true)
		draw_line(Vector2(x + swing, 20), Vector2(x + swing, 25), _c(black), 6.5, true)
	var tail := PackedVector2Array()
	for i in 7:
		var t := i / 6.0
		tail.append(Vector2(-31.0 - t * 6.0 + sin(anim_t * 4.0 + t * 2.0) * 4.0 * t, -12.0 - bob + t * 22.0))
	draw_polyline(tail, _c(white.darkened(0.15)), 3.0, true)
	_e(tail[tail.size() - 1] + Vector2(0, 3), Vector2(3.5, 5), black)
	_e(Vector2(-2, 7 - bob), Vector2(8, 5), pink)
	_e(Vector2(0, -8 - bob), Vector2(33.5, 19.5), RIM)
	_e(Vector2(0, -8 - bob), Vector2(32, 18), white)
	_e(Vector2(-14, -14 - bob), Vector2(10, 7), black, 0.3)
	_e(Vector2(7, -3 - bob), Vector2(8, 6.5), black, -0.2)
	_e(Vector2(-23, 0 - bob), Vector2(5, 4), black)
	_e(Vector2(17, -17 - bob), Vector2(6, 4), black)
	var h := Vector2(36, -18 - bob)
	if enraged:
		h += Vector2(4, 4)  # Kopf gesenkt, Hörner voran
	var horn := Color(0.95, 0.9, 0.72)
	_poly([h + Vector2(-7, -9), h + Vector2(-13, -22), h + Vector2(-2, -11)], horn)
	_poly([h + Vector2(3, -11), h + Vector2(8, -24), h + Vector2(9, -9)], horn)
	_e(h + Vector2(-13, -5), Vector2(7, 3.5), white.darkened(0.08), -0.5)
	_e(h, Vector2(13.5, 12.5), RIM)
	_e(h, Vector2(12, 11), white)
	_e(h + Vector2(-3, -5), Vector2(6, 5), black)
	_e(h + Vector2(8, 5), Vector2(9, 7), pink)
	_e(h + Vector2(5, 5), Vector2(1.5, 2), pink.darkened(0.45))
	_e(h + Vector2(11, 5), Vector2(1.5, 2), pink.darkened(0.45))
	var eye := h + Vector2(2, -3)
	if enraged:
		draw_texture_rect(Fx.dot_texture(), Rect2(eye - Vector2(9, 9), Vector2(18, 18)), false, Color(2.5, 0.3, 0.2, 0.6))
		_e(eye, Vector2(3.2, 2.6), Color(3.2, 0.3, 0.2))
		draw_line(eye + Vector2(-4, -6), eye + Vector2(4, -3), _c(black), 2.5, true)
		var puff := fmod(anim_t * 3.0, 1.0)
		for k in 2:
			draw_circle(h + Vector2(14 + puff * 12.0, 4 - puff * 8.0 + k * 4.0), 2.5 + puff * 4.0, Color(1.6, 1.6, 1.7, 0.5 * (1.0 - puff)), true, -1.0, true)
	else:
		_e(eye, Vector2(2.8, 3.0), Color(1, 1, 1))
		_e(eye + Vector2(0.6, 0.3), Vector2(1.6, 2.0), black)
	draw_line(h + Vector2(-8, 7), h + Vector2(-5, 12), _c(Color(0.45, 0.28, 0.15)), 3.0, true)
	_e(h + Vector2(-5, 15), Vector2(3.5, 4), Color(1.8, 1.4, 0.4))


## Schnecke: Spiralhäuschen und Fühleraugen. Im Häuschen nur das Gehäuse.
func _draw_snail() -> void:
	var stretch := 1.0 + 0.08 * sin(anim_t * 3.0)
	var body := Color(0.74, 0.66, 0.5)
	var shell_c := Vector2(-2, -8)
	if shell_t > 0.0:
		shell_c = Vector2(-2, -4) + Vector2(sin(anim_t * 30.0) * 0.8, 0)
	else:
		_e(Vector2(4 * stretch, 6), Vector2(21 * stretch, 6.5), body.darkened(0.25))
		_e(Vector2(4 * stretch, 5), Vector2(20 * stretch, 5.5), body)
		var head := Vector2(22 * stretch, -10)
		draw_line(Vector2(15 * stretch, 4), head + Vector2(0, 3), _c(body), 9.0, true)
		_e(head, Vector2(6.5, 5.5), body)
		for k in 2:
			var tip := head + Vector2(-3 + k * 7, -15 + sin(anim_t * 2.5 + k) * 1.5)
			draw_line(head + Vector2(-1 + k * 3, -3), tip, _c(body.darkened(0.1)), 2.2, true)
			draw_circle(tip, 2.6, _c(Color(0.12, 0.1, 0.1)), true, -1.0, true)
			draw_circle(tip + Vector2(0.7, -0.8), 0.9, Color(1.8, 1.8, 1.8), true, -1.0, true)
		draw_arc(head + Vector2(3, 1), 2.5, 0.2, 2.2, 6, _c(Color(0.35, 0.22, 0.2)), 1.3, true)
	_e(shell_c, Vector2(16, 15), RIM)
	_e(shell_c, Vector2(15, 14), Color(0.5, 0.27, 0.12))
	_e(shell_c + Vector2(0, -1), Vector2(13, 12), Color(0.85, 0.5, 0.22))
	var spiral := PackedVector2Array()
	for i in 30:
		var t := i / 29.0
		var a := t * TAU * 2.2
		spiral.append(shell_c + Vector2(cos(a) * 11.0 * (1.0 - t), sin(a) * 10.0 * (1.0 - t)))
	draw_polyline(spiral, _c(Color(0.45, 0.22, 0.1)), 2.0, true)
	_e(shell_c + Vector2(-5, -7), Vector2(4, 2), Color(1.2, 1.0, 0.8, 0.6))


## Nachbar: schlaksiger Rentner mit Mütze, Brille, Schnauz, Socken in Sandalen - und Rasenmäher.
func _draw_neighbor() -> void:
	var step := sin(anim_t * 4.0)
	var bob := absf(step) * 2.0
	var skin := Color(0.95, 0.78, 0.66)
	var trousers := Color(0.48, 0.4, 0.3)
	var shirt := Color(0.62, 0.72, 0.86)
	var vib := sin(anim_t * 60.0) * 0.8
	# Rasenmäher vorne
	var m := Vector2(46, 10 + vib)
	draw_circle(m + Vector2(-15, 10), 6.0, _c(Color(0.12, 0.12, 0.14)), true, -1.0, true)
	draw_circle(m + Vector2(16, 10), 6.0, _c(Color(0.12, 0.12, 0.14)), true, -1.0, true)
	_poly([m + Vector2(-21, 8), m + Vector2(23, 8), m + Vector2(19, -6), m + Vector2(-17, -6)], Color(0.8, 0.16, 0.12))
	_e(m + Vector2(0, -6), Vector2(15, 5), Color(0.95, 0.28, 0.2))
	draw_rect(Rect2(m + Vector2(-6, -17), Vector2(14, 10)), _c(Color(0.25, 0.25, 0.28)))
	draw_rect(Rect2(m + Vector2(-34, -12), Vector2(13, 18)), _c(Color(0.2, 0.48, 0.25)))
	var hands := Vector2(18, -44 - bob)
	draw_line(m + Vector2(-17, -4), hands, _c(Color(0.25, 0.25, 0.28)), 3.0, true)
	draw_line(hands + Vector2(-2, -4), hands + Vector2(2, 4), _c(Color(0.15, 0.15, 0.17)), 4.0, true)
	# Lange dünne Beine
	var hip := Vector2(0, -34 - bob)
	for side in [-1.0, 1.0]:
		var foot := Vector2(side * step * 10.0, 20)
		var shade := 1.0 if side > 0.0 else 0.8
		draw_line(hip, foot + Vector2(0, -6), _c(Color(trousers.r * shade, trousers.g * shade, trousers.b * shade)), 6.0, true)
		draw_line(foot + Vector2(0, -7), foot + Vector2(0, -1), _c(Color(0.97, 0.97, 0.97)), 5.0, true)
		_e(foot + Vector2(3, 1), Vector2(7, 2.8), Color(0.45, 0.3, 0.18))
	# Oberkörper leicht vorgebeugt
	var shoulder := Vector2(7, -64 - bob)
	draw_line(hip, shoulder, _c(shirt), 14.0, true)
	_e(Vector2(4, -42 - bob), Vector2(8, 7), shirt.darkened(0.05))
	draw_line(hip + Vector2(-6, 0), hip + Vector2(7, 0), _c(Color(0.3, 0.2, 0.12)), 3.0, true)
	draw_line(shoulder, hands, _c(skin), 4.5, true)
	draw_line(shoulder + Vector2(-4, 2), hands + Vector2(-3, 2), _c(skin.darkened(0.1)), 4.0, true)
	var head := Vector2(10, -80 - bob)
	draw_line(shoulder, head + Vector2(-1, 6), _c(skin), 5.0, true)
	draw_circle(head, 11.5, _c(RIM), true, -1.0, true)
	draw_circle(head, 10.0, _c(skin), true, -1.0, true)
	_e(head + Vector2(-9, 1), Vector2(3, 4.5), skin.darkened(0.1))
	# Schiebermütze
	_poly([head + Vector2(-11, -2), head + Vector2(-8, -12), head + Vector2(6, -13), head + Vector2(12, -6), head + Vector2(17, -4), head + Vector2(10, -2)],
		Color(0.55, 0.48, 0.38))
	draw_line(head + Vector2(-9, -4), head + Vector2(12, -4), _c(Color(0.4, 0.34, 0.26)), 1.5, true)
	# Brille, Schnauz
	draw_arc(head + Vector2(5, 0), 3.2, 0.0, TAU, 12, _c(Color(0.2, 0.2, 0.22)), 1.3, true)
	draw_line(head + Vector2(8, 0), head + Vector2(11, 0), _c(Color(0.2, 0.2, 0.22)), 1.3, true)
	draw_circle(head + Vector2(5, 0), 1.2, _c(Color(0.1, 0.08, 0.08)), true, -1.0, true)
	_e(head + Vector2(8, 5.5), Vector2(4.5, 2), Color(0.82, 0.82, 0.85))
	draw_line(head + Vector2(6, 8.5), head + Vector2(10, 8), _c(Color(0.5, 0.2, 0.2)), 1.5, true)


## Trailrunner: gelbes Shirt, Rastalocken, Bart, Laufweste und Neon-Schuhe.
func _draw_rasta() -> void:
	var run := anim_t * 13.0
	var bob := absf(sin(run)) * 4.0
	var skin := Color(0.8, 0.6, 0.45)
	var hair := Color(0.3, 0.2, 0.12)
	var shirt := Color(1.0, 0.85, 0.12)
	var hip := Vector2(-2, -30 - bob)
	var shoulder := Vector2(9, -60 - bob)
	# hinterer Arm
	var arm_b := shoulder + Vector2(-sin(run) * 13.0, 14)
	draw_line(shoulder, arm_b, _c(skin.darkened(0.2)), 5.0, true)
	draw_line(arm_b, arm_b + Vector2(8, -6), _c(skin.darkened(0.2)), 4.5, true)
	for side in [PI, 0.0]:
		var ph: float = run + side
		var shade := 1.0 if side == 0.0 else 0.75
		var foot := Vector2(sin(ph) * 18.0, 20.0 - maxf(0.0, cos(ph)) * 9.0)
		var knee := (hip + foot) / 2.0 + Vector2(7, -2)
		var lc := Color(skin.r * shade, skin.g * shade, skin.b * shade)
		draw_line(hip, knee, _c(lc), 6.5, true)
		draw_line(knee, foot, _c(lc), 5.5, true)
		_e(foot + Vector2(4, 0), Vector2(7, 3.5), Color(0.3 * shade, 1.7 * shade, 1.0 * shade))
	draw_line(hip + Vector2(-2, -4), hip + Vector2(3, 7), _c(Color(0.12, 0.12, 0.16)), 14.0, true)
	draw_line(hip, shoulder, _c(shirt), 16.0, true)
	draw_line(hip + Vector2(1, -8), shoulder + Vector2(-4, 3), _c(Color(0.2, 0.4, 0.9)), 3.0, true)
	draw_line(hip + Vector2(6, -8), shoulder + Vector2(2, 3), _c(Color(0.2, 0.4, 0.9)), 3.0, true)
	var head := Vector2(12, -74 - bob)
	# Rastalocken fliegen nach hinten
	for k in 7:
		var start := head + Vector2(-5, -8 + k * 2.6)
		var pts := PackedVector2Array()
		for j in 6:
			var wave := sin(anim_t * 10.0 + k * 0.9 + j * 0.7) * 2.5 * j / 5.0
			pts.append(start + Vector2(-j * 5.5, j * 3.6 + wave))
		draw_polyline(pts, _c(hair), 3.6, true)
	draw_line(shoulder, head + Vector2(-1, 6), _c(skin), 6.0, true)
	draw_circle(head, 10.5, _c(skin), true, -1.0, true)
	_poly([head + Vector2(-10, 2), head + Vector2(-9, -8), head + Vector2(0, -12), head + Vector2(9, -8), head + Vector2(8, -4), head + Vector2(-2, -6)], hair)
	# Stirnband rot-gelb-grün
	for k in 3:
		draw_line(head + Vector2(-9, -5 + k * 1.6), head + Vector2(9, -6 + k * 1.6),
			_c([Color(0.9, 0.15, 0.1), Color(1.0, 0.85, 0.1), Color(0.1, 0.6, 0.2)][k]), 1.6, true)
	_poly([head + Vector2(-5, 3), head + Vector2(10, 3), head + Vector2(9, 11), head + Vector2(2, 15), head + Vector2(-5, 9)], hair)
	draw_circle(head + Vector2(5, -1), 1.5, _c(Color(0.1, 0.08, 0.08)), true, -1.0, true)
	draw_line(head + Vector2(4, 6), head + Vector2(9, 5), _c(Color(1.6, 1.6, 1.6)), 2.0, true)
	# vorderer Arm
	var arm_f := shoulder + Vector2(sin(run) * 13.0, 14)
	draw_line(shoulder, arm_f, _c(skin), 5.0, true)
	draw_line(arm_f, arm_f + Vector2(8, -6), _c(skin), 4.5, true)


## Zeugen: sie im klassischen Kleid, er im Kurzarmhemd mit Krawatte, dazu ein Trolley voller Zeitschriften.
func _draw_witnesses() -> void:
	var step := sin(anim_t * 4.0) if pause_t <= 0.0 else 0.0
	var bob := absf(step) * 2.0
	var skin := Color(0.95, 0.8, 0.68)
	# Trolley
	var tr := Vector2(40, 0)
	var metal := Color(0.55, 0.57, 0.62)
	draw_circle(tr + Vector2(-5, 18), 5.0, _c(Color(0.12, 0.12, 0.14)), true, -1.0, true)
	draw_circle(tr + Vector2(10, 18), 5.0, _c(Color(0.12, 0.12, 0.14)), true, -1.0, true)
	draw_line(tr + Vector2(-8, 16), tr + Vector2(-13, -38), _c(metal), 3.0, true)
	draw_rect(Rect2(tr + Vector2(-8, -30), Vector2(23, 44)), _c(Color(0.32, 0.32, 0.38)))
	var covers := [Color(0.95, 0.82, 0.3), Color(0.45, 0.72, 0.95), Color(0.95, 0.55, 0.45)]
	for i in 3:
		var r := Rect2(tr + Vector2(-6, -28 + i * 14), Vector2(19, 12))
		draw_rect(r, _c(covers[i]))
		draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(15, 3)), _c(Color(1, 1, 1, 0.9)))
	# Frau (hinten)
	var w := Vector2(-22, 0)
	for side in [-1.0, 1.0]:
		var f := w + Vector2(side * 4.0 + side * step * 5.0, 19)
		draw_line(w + Vector2(side * 4.0, 4), f, _c(skin.darkened(0.05)), 4.0, true)
		_e(f + Vector2(2, 1), Vector2(5, 2.5), Color(0.15, 0.1, 0.12))
	_poly([w + Vector2(-8, -60 - bob), w + Vector2(8, -60 - bob), w + Vector2(15, 7), w + Vector2(-15, 7)], Color(0.28, 0.34, 0.6))
	draw_line(w + Vector2(-9, -42 - bob), w + Vector2(9, -42 - bob), _c(Color(0.2, 0.24, 0.45)), 3.0, true)
	_poly([w + Vector2(-6, -61 - bob), w + Vector2(6, -61 - bob), w + Vector2(0, -54 - bob)], Color(0.97, 0.97, 0.97))
	draw_line(w + Vector2(6, -57 - bob), w + Vector2(12, -36 - bob), _c(skin), 4.0, true)
	draw_rect(Rect2(w + Vector2(8, -38 - bob), Vector2(12, 10)), _c(Color(0.5, 0.3, 0.18)))
	var wh := w + Vector2(1, -72 - bob)
	draw_line(w + Vector2(0, -60 - bob), wh + Vector2(0, 6), _c(skin), 4.5, true)
	draw_circle(wh + Vector2(-6, -6), 6.0, _c(Color(0.55, 0.45, 0.38)), true, -1.0, true)
	draw_circle(wh, 10.0, _c(skin), true, -1.0, true)
	_poly([wh + Vector2(-10, 2), wh + Vector2(-9, -7), wh + Vector2(0, -11), wh + Vector2(9, -6), wh + Vector2(2, -5)], Color(0.55, 0.45, 0.38))
	draw_circle(wh + Vector2(5, -1), 1.4, _c(Color(0.1, 0.08, 0.08)), true, -1.0, true)
	draw_arc(wh + Vector2(5, 4), 3.0, 0.3, 2.6, 6, _c(Color(0.7, 0.25, 0.3)), 1.4, true)
	# Mann (vorne, zieht den Trolley)
	var m := Vector2(8, 0)
	var mhip := m + Vector2(0, -28 - bob)
	for side in [-1.0, 1.0]:
		var f := m + Vector2(side * step * 9.0, 20)
		var shade := 1.0 if side > 0.0 else 0.8
		draw_line(mhip, f, _c(Color(0.35 * shade, 0.36 * shade, 0.4 * shade)), 7.0, true)
		_e(f + Vector2(3, 1), Vector2(6, 2.6), Color(0.08, 0.08, 0.1))
	var msh := m + Vector2(2, -60 - bob)
	draw_line(mhip, msh, _c(Color(0.96, 0.96, 0.98)), 18.0, true)
	_poly([msh + Vector2(-1, 2), msh + Vector2(3, 2), msh + Vector2(3, 20), msh + Vector2(1, 24), msh + Vector2(-1, 20)], Color(0.2, 0.25, 0.6))
	_e(msh + Vector2(7, 5), Vector2(5, 4), Color(0.96, 0.96, 0.98))
	draw_line(msh + Vector2(8, 7), tr + Vector2(-13, -38), _c(skin), 4.5, true)
	draw_line(msh + Vector2(-5, 6), msh + Vector2(-9, 18), _c(skin), 4.5, true)
	draw_rect(Rect2(msh + Vector2(-15, 14), Vector2(10, 13)), _c(covers[0]))
	var mh := msh + Vector2(1, -14)
	draw_line(msh, mh + Vector2(0, 6), _c(skin), 5.0, true)
	draw_circle(mh, 10.5, _c(skin), true, -1.0, true)
	_poly([mh + Vector2(-10, 0), mh + Vector2(-9, -8), mh + Vector2(2, -12), mh + Vector2(10, -6), mh + Vector2(9, -4), mh + Vector2(-2, -7)], Color(0.3, 0.22, 0.15))
	draw_circle(mh + Vector2(5, -1), 1.5, _c(Color(0.1, 0.08, 0.08)), true, -1.0, true)
	if halo_t > 0.0:
		_e(mh + Vector2(5, 6), Vector2(2.5, 2.5), Color(0.45, 0.1, 0.12))
	else:
		draw_arc(mh + Vector2(5, 4), 3.0, 0.3, 2.6, 6, _c(Color(0.5, 0.2, 0.2)), 1.4, true)
	# Heiligenschein
	if halo_t > 0.0:
		var a := clampf(halo_t, 0.0, 1.0)
		for hc in [mh, wh]:
			var c: Vector2 = hc + Vector2(0, -17)
			draw_texture_rect(Fx.dot_texture(), Rect2(c - Vector2(22, 12), Vector2(44, 24)), false, Color(2.0, 1.7, 0.7, 0.3 * a))
			draw_polyline(DrawUtil.closed(DrawUtil.ellipse(c, Vector2(11, 3.5))), Color(3.0, 2.6, 0.9, a), 3.0, true)


## Nichte (5) und Neffe (7): beide blond, er mit Plüschteddy. Hüpfen herum und schreien.
func _draw_kids() -> void:
	var spd := 16.0 if sprint_t > 0.0 else 9.0
	var hop := absf(sin(anim_t * spd)) * 5.0
	var hop2 := absf(sin(anim_t * spd + 1.3)) * 5.0
	var skin := Color(0.98, 0.83, 0.71)
	var blond := Color(1.0, 0.85, 0.42)
	var blond_dark := Color(0.85, 0.66, 0.28)
	var screaming := shout_anim > 0.0
	# Nichte (5): hinten, kleiner, rosa Kleid, zwei Zöpfe
	var g := Vector2(-18, -hop2)
	for side in [-1.0, 1.0]:
		var sw: float = sin(anim_t * spd + (0.0 if side < 0.0 else PI)) * 4.0
		draw_line(g + Vector2(side * 3.0, -10), g + Vector2(side * 3.0 + sw, 17), _c(skin), 3.5, true)
		_e(g + Vector2(side * 3.0 + sw + 1.5, 18), Vector2(4, 2.2), Color(1.0, 0.45, 0.65))
	_poly([g + Vector2(-5, -33), g + Vector2(5, -33), g + Vector2(11, -8), g + Vector2(-11, -8)], Color(1.0, 0.5, 0.72))
	for d in [Vector2(-4, -18), Vector2(3, -13), Vector2(5, -24), Vector2(-6, -11)]:
		draw_circle(g + d, 1.4, _c(Color(1.0, 0.95, 0.97)), true, -1.0, true)
	var wave := sin(anim_t * 12.0) * 5.0
	draw_line(g + Vector2(4, -30), g + Vector2(12, -40 + wave), _c(skin), 3.2, true)
	draw_line(g + Vector2(-4, -30), g + Vector2(-11, -38 - wave), _c(skin), 3.2, true)
	var gh := g + Vector2(0, -44)
	for side in [-1.0, 1.0]:
		draw_circle(gh + Vector2(side * 11.0, 1), 4.2, _c(blond), true, -1.0, true)
		draw_circle(gh + Vector2(side * 9.0, -3), 1.8, _c(Color(0.95, 0.2, 0.3)), true, -1.0, true)
	draw_circle(gh, 9.5, _c(skin), true, -1.0, true)
	_poly([gh + Vector2(-10, -1), gh + Vector2(-8, -8), gh + Vector2(0, -11), gh + Vector2(8, -8), gh + Vector2(10, -1), gh + Vector2(4, -6), gh + Vector2(-4, -6)], blond)
	_kid_face(gh, screaming)
	# Neffe (7): vorne, grösser, blaues Shirt, Plüschteddy im Arm
	var b := Vector2(10, -hop)
	for side in [-1.0, 1.0]:
		var sw: float = sin(anim_t * spd + (PI if side < 0.0 else 0.0)) * 5.0
		draw_line(b + Vector2(side * 4.0, -14), b + Vector2(side * 4.0 + sw, 17), _c(skin), 4.2, true)
		_e(b + Vector2(side * 4.0 + sw + 2.0, 18), Vector2(5, 2.6), Color(0.9, 0.2, 0.15))
	draw_rect(Rect2(b + Vector2(-7, -21), Vector2(14, 9)), _c(Color(0.2, 0.22, 0.4)))
	_poly([b + Vector2(-7, -40), b + Vector2(7, -40), b + Vector2(8, -19), b + Vector2(-8, -19)], Color(0.25, 0.6, 0.95))
	draw_line(b + Vector2(-8, -30), b + Vector2(8, -30), _c(Color(1.0, 0.9, 0.3)), 3.0, true)
	draw_line(b + Vector2(-6, -37), b + Vector2(-12, -27 - wave * 0.5), _c(skin), 4.0, true)
	# Teddy, baumelt am Arm
	var swing := sin(anim_t * spd * 0.5) * 0.35
	var hand := b + Vector2(14, -28)
	draw_line(b + Vector2(6, -37), hand, _c(skin), 4.0, true)
	var t := hand + Vector2.from_angle(PI / 2.0 + swing) * 9.0
	var bear := Color(0.62, 0.42, 0.25)
	_e(t, Vector2(6, 7), bear)
	_e(t + Vector2(0, 2), Vector2(3.5, 4), bear.lightened(0.3))
	var th := t + Vector2(1, -9)
	draw_circle(th + Vector2(-4, -4), 2.3, _c(bear), true, -1.0, true)
	draw_circle(th + Vector2(4, -4), 2.3, _c(bear), true, -1.0, true)
	draw_circle(th, 5.0, _c(bear), true, -1.0, true)
	_e(th + Vector2(1, 1.5), Vector2(2.5, 1.8), bear.lightened(0.35))
	draw_circle(th + Vector2(-1.5, -1), 0.9, _c(Color(0.05, 0.05, 0.05)), true, -1.0, true)
	draw_circle(th + Vector2(2.5, -1), 0.9, _c(Color(0.05, 0.05, 0.05)), true, -1.0, true)
	draw_line(hand + Vector2(-2, 0), hand + Vector2(2, 0), _c(skin), 4.0, true)
	var bh := b + Vector2(0, -51)
	draw_circle(bh, 10.5, _c(skin), true, -1.0, true)
	var hair := PackedVector2Array([bh + Vector2(-11, 0), bh + Vector2(-11, -6), bh + Vector2(-8, -12), bh + Vector2(-4, -10),
		bh + Vector2(-1, -14), bh + Vector2(3, -10), bh + Vector2(7, -13), bh + Vector2(9, -7), bh + Vector2(11, -2),
		bh + Vector2(6, -5), bh + Vector2(-3, -6)])
	_poly(hair, blond)
	draw_line(bh + Vector2(-6, -8), bh + Vector2(-2, -11), _c(blond_dark), 1.2, true)
	_kid_face(bh, screaming)


func _kid_face(h: Vector2, screaming: bool) -> void:
	if screaming:
		draw_line(h + Vector2(1, -3), h + Vector2(5, -2), _c(Color(0.1, 0.08, 0.08)), 1.6, true)
		_e(h + Vector2(4, 4), Vector2(3.2, 3.5 + absf(sin(anim_t * 20.0)) * 1.5), Color(0.45, 0.08, 0.12))
	else:
		draw_circle(h + Vector2(4, -1.5), 1.5, _c(Color(0.1, 0.08, 0.08)), true, -1.0, true)
		draw_arc(h + Vector2(4, 2), 3.0, 0.2, 2.6, 6, _c(Color(0.65, 0.2, 0.25)), 1.5, true)
	_e(h + Vector2(-1, 2), Vector2(2.2, 1.5), Color(1.0, 0.55, 0.55, 0.7))


## Huhn: weiss mit rotem Kamm. Kopflos flattert es wild.
func _draw_chicken() -> void:
	var run := anim_t * (20.0 if headless else 13.0)
	var bob := absf(sin(run)) * 2.0
	var white := Color(0.97, 0.95, 0.9)
	var orange := Color(1.0, 0.6, 0.15)
	var red := Color(0.9, 0.12, 0.12)
	if flying:
		draw_line(Vector2(-3, 5), Vector2(-7, 14), _c(orange), 2.5, true)
		draw_line(Vector2(3, 5), Vector2(1, 14), _c(orange), 2.5, true)
	else:
		for i in 2:
			var sw := sin(run + i * PI) * 5.0
			draw_line(Vector2(-2 + i * 5, 4 - bob), Vector2(-2 + i * 5 + sw, 14), _c(orange), 2.5, true)
	_poly([Vector2(-11, -4 - bob), Vector2(-20, -16 - bob), Vector2(-15, -2 - bob)], white.darkened(0.12))
	_e(Vector2(0, -2 - bob), Vector2(13.5, 10.5), RIM)
	_e(Vector2(0, -2 - bob), Vector2(12, 9), white)
	var flap := (sin(anim_t * 32.0) * 0.5 + 0.5) if flying else 0.1
	_poly([Vector2(-5, -4 - bob), Vector2(7, -4 - bob), Vector2(1, -5 - bob - 15.0 * flap), Vector2(-9, -5 - bob - 9.0 * flap)], white.darkened(0.08))
	if headless:
		_e(Vector2(9, -9 - bob), Vector2(4, 4.5), white)
		_e(Vector2(9, -13 - bob), Vector2(3, 1.4), Color(0.95, 0.75, 0.6))
		# Federn wirbeln um den fehlenden Kopf
		for k in 3:
			var a := anim_t * 7.0 + k * TAU / 3.0
			_e(Vector2(9, -22) + Vector2(cos(a) * 8.0, sin(a) * 3.0), Vector2(3, 1.3), white, a)
	else:
		_e(Vector2(10, -12 - bob), Vector2(6.5, 7), white)
		_poly([Vector2(7, -17 - bob), Vector2(9, -23 - bob), Vector2(11, -19 - bob), Vector2(13, -23 - bob), Vector2(15, -17 - bob)], red)
		_poly([Vector2(15, -13 - bob), Vector2(21, -11 - bob), Vector2(15, -9 - bob)], Color(1.0, 0.8, 0.2))
		_e(Vector2(15, -7 - bob), Vector2(2, 3), red)
		draw_circle(Vector2(12, -13 - bob), 1.4, _c(Color(0.05, 0.05, 0.05)), true, -1.0, true)


## Ente (Stockente): fliegt mit Flügelschlag, nach dem Absturz watschelt sie benommen.
func _draw_duck() -> void:
	var brown := Color(0.55, 0.42, 0.3)
	var green := Color(0.1, 0.5, 0.3)
	var orange := Color(1.0, 0.6, 0.15)
	if flying:
		var flap := sin(anim_t * 16.0)
		_poly([Vector2(-12, -2), Vector2(-20, -7), Vector2(-18, 2)], brown.darkened(0.25))
		_e(Vector2.ZERO, Vector2(15.5, 8.5), RIM)
		_e(Vector2.ZERO, Vector2(14, 7), brown)
		_e(Vector2(2, 3), Vector2(9, 3), brown.lightened(0.3))
		draw_line(Vector2(9, -3), Vector2(13, -5), _c(Color(0.95, 0.95, 0.95)), 2.0, true)
		_e(Vector2(15, -5), Vector2(6.5, 5.5), green)
		_poly([Vector2(20, -6), Vector2(28, -4), Vector2(20, -2)], orange)
		draw_circle(Vector2(16, -7), 1.3, _c(Color(0.05, 0.05, 0.05)), true, -1.0, true)
		_poly([Vector2(-6, -2), Vector2(6, -2), Vector2(0, -2 - 18.0 * flap), Vector2(-10, -2 - 12.0 * flap)], brown.lightened(0.15))
		draw_line(Vector2(-4, -2), Vector2(2, -2 - 8.0 * flap), _c(Color(0.3, 0.4, 0.95)), 2.0, true)
		return
	var sway := sin(anim_t * 9.0) * 0.18
	draw_set_transform(Vector2.ZERO, sway * facing, Vector2(facing, 1.0))
	var step := sin(anim_t * 9.0) * 3.0
	_e(Vector2(-4 + step, 12), Vector2(5, 2.5), orange)
	_e(Vector2(5 - step, 12), Vector2(5, 2.5), orange)
	_poly([Vector2(-11, -4), Vector2(-19, -12), Vector2(-15, 0)], brown.darkened(0.25))
	_e(Vector2(0, 0), Vector2(15, 11), RIM)
	_e(Vector2(0, 0), Vector2(13.5, 9.5), brown)
	_e(Vector2(-2, -2), Vector2(8, 5), brown.lightened(0.15))
	draw_line(Vector2(8, -6), Vector2(10, -11), _c(green), 6.0, true)
	draw_line(Vector2(7, -7), Vector2(11, -8), _c(Color(0.95, 0.95, 0.95)), 2.0, true)
	var h := Vector2(11, -15)
	_e(h, Vector2(6.5, 6), green)
	_poly([h + Vector2(5, -1), h + Vector2(13, 1), h + Vector2(5, 3)], orange)
	if pause_t > 0.0:
		draw_line(h + Vector2(0, -3), h + Vector2(4, 1), _c(Color(0.05, 0.05, 0.05)), 1.5, true)
		draw_line(h + Vector2(0, 1), h + Vector2(4, -3), _c(Color(0.05, 0.05, 0.05)), 1.5, true)
		for k in 3:
			var a := anim_t * 6.0 + k * TAU / 3.0
			var c := h + Vector2(cos(a) * 11.0, -12.0 + sin(a) * 3.0)
			draw_circle(c, 2.5, Color(2.4, 2.0, 0.5), true, -1.0, true)
	else:
		draw_circle(h + Vector2(2, -1), 1.3, _c(Color(0.05, 0.05, 0.05)), true, -1.0, true)


## Gewitterwolke: dunkle Wolke mit bösen Augen und Regen.
func _draw_cloud() -> void:
	var breath := sin(anim_t * 2.0) * 1.5
	var puffs := [[Vector2(-22, 2), 14.0], [Vector2(-9, -9), 16.0], [Vector2(9, -11), 17.0], [Vector2(24, -1), 13.0],
		[Vector2(4, 5), 16.0], [Vector2(-12, 7), 13.0], [Vector2(17, 7), 13.0]]
	if hovering:
		for k in 9:
			var x := -26.0 + k * 6.5
			var y := 14.0 + fmod(anim_t * 220.0 + k * 37.0, 70.0)
			draw_line(Vector2(x, y), Vector2(x - 2, y + 9), Color(0.6, 0.8, 1.6, 0.55), 1.5, true)
	for pf in puffs:
		draw_circle(pf[0], pf[1] + breath + 1.5, _c(Color(0.22, 0.22, 0.3)), true, -1.0, true)
	for pf in puffs:
		draw_circle(pf[0], pf[1] + breath, _c(Color(0.36, 0.36, 0.46)), true, -1.0, true)
	for pf in puffs:
		draw_circle(pf[0] + Vector2(-2, -4), (pf[1] + breath) * 0.6, _c(Color(0.46, 0.46, 0.58)), true, -1.0, true)
	if zap_show > 0.0:
		draw_texture_rect(Fx.dot_texture(), Rect2(-40, -36, 80, 64), false, Color(2.4, 2.4, 3.0, 0.6))
	var glow_c := Color(2.4, 2.3, 0.7)
	_e(Vector2(4, -2), Vector2(3.2, 2.4), glow_c)
	_e(Vector2(15, -2), Vector2(3.2, 2.4), glow_c)
	draw_line(Vector2(0, -8), Vector2(7, -5), _c(Color(0.12, 0.12, 0.16)), 2.5, true)
	draw_line(Vector2(19, -8), Vector2(12, -5), _c(Color(0.12, 0.12, 0.16)), 2.5, true)
	draw_arc(Vector2(10, 7), 5.0, PI + 0.4, TAU - 0.4, 8, _c(Color(0.12, 0.12, 0.16)), 2.0, true)


## Blitz von der Wolke zu Speedy.
func _draw_bolt() -> void:
	if Game.speedy == null:
		return
	var to := to_local(Game.speedy.global_position) + Vector2(-20, -20)
	var pts := PackedVector2Array([Vector2(0, 12)])
	for i in range(1, 6):
		var p := Vector2(0, 12).lerp(to, i / 6.0)
		pts.append(p + Vector2(randf_range(-14.0, 14.0), randf_range(-4.0, 4.0)))
	pts.append(to)
	draw_polyline(pts, Color(1.4, 1.5, 3.0, 0.45), 9.0, true)
	draw_polyline(pts, Color(3.0, 3.0, 1.4), 3.0, true)
