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
	"robot": {"name": "E_ROBOT", "hp": 1100.0, "speed": 34.0, "reward": 100, "disturb": 60.0, "flying": false, "radius": 42.0, "boss": true},
	"mistress": {"name": "E_MISTRESS", "hp": 1600.0, "speed": 30.0, "reward": 150, "disturb": 70.0, "flying": false, "radius": 34.0, "boss": true},
	"master": {"name": "E_MASTER", "hp": 2600.0, "speed": 20.0, "reward": 200, "disturb": 90.0, "flying": false, "radius": 36.0, "boss": true},
	"doppelganger": {"name": "E_DOPPELGANGER", "hp": 2000.0, "speed": 36.0, "reward": 200, "disturb": 100.0, "flying": false, "radius": 28.0, "family": "cat", "boss": true},
}

## Zeichen-Massstab und Höhe des Lebensbalkens für grosse Figuren
const DRAW_SCALE := {"robot": 1.4, "master": 1.4, "mistress": 1.4, "bees": 1.35}
const BAR_TOP := {"master": 128.0, "mistress": 112.0}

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


func setup(id: String, path_curve: Curve2D, hp_mult: float, speed_mult: float = 1.0) -> void:
	var d: Dictionary = TYPES[id]
	type_id = id
	display_name = L.t(d["name"])
	family = d.get("family", "")
	boss = d.get("boss", false)
	max_hp = float(d["hp"]) * hp_mult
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
		"doppelganger": Sfx.play("laugh", 0.0, 0.95, 0.0, 0.0)
		"bees": Sfx.bees_start()
		"master": ability_t = 0.5
		"mistress":
			ability_t = 4.0
			Sfx.bike_start()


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
	if flying:
		off = sin(anim_t * 3.0) * 18.0
	elif type_id == "kitten":
		off = sin(anim_t * 4.0) * 15.0  # verspieltes Zickzack
	return pos + normal * off


func _process(delta: float) -> void:
	if dead:
		return
	anim_t += delta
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
		progress += speed * slow_factor * mult * delta
	if burn_t > 0.0:
		burn_t -= delta
		take_damage(burn_dps * delta, false)
		if dead:
			return
	var old := position
	position = _sample(progress)
	var dx := position.x - old.x
	if absf(dx) > 0.05 and knock_t <= 0.0:
		facing = signf(dx)
	flash = maxf(0.0, flash - delta)
	bark_t = maxf(0.0, bark_t - delta)
	_ability(delta)
	if progress >= path_length:
		_reach_speedy()
		return
	queue_redraw()


func _speedy_near(dist: float) -> bool:
	return Game.speedy != null and position.distance_to(Game.speedy.global_position) < dist


func _ability(delta: float) -> void:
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


func take_damage(amount: float, do_flash: bool = true) -> void:
	if dead:
		return
	hp -= amount
	if do_flash:
		flash = 0.08
	if hp <= 0.0:
		_die()


func heal(fraction: float) -> void:
	hp = minf(max_hp, hp + max_hp * fraction)
	Fx.burst(position, Color(0.6, 1.8, 0.6), 10, 90.0, 0.35)


func apply_slow(factor: float, duration: float) -> void:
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
		"robot": Sfx.vacuum_stop()
		"bees": Sfx.bees_stop()
		"mistress": Sfx.bike_stop()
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
		var line: String = {"doppelganger": L.t("BOSS_LEAVES"), "robot": L.t("ROBOT_DIES"),
			"master": L.t("MASTER_LEAVES"), "mistress": L.t("MISTRESS_LEAVES")}.get(type_id, "")
		Fx.float_text(position + Vector2(0, -70), line, Color(1.4, 1.4, 1.6), 22, 40, 2.2)
		Game.shake(0.7)
	queue_free()


func _reach_speedy() -> void:
	dead = true
	remove_from_group("enemies")
	Game.disturb(disturb_amount)
	if Game.speedy != null:
		Game.speedy.hit()
	if type_id == "robot":
		Sfx.vacuum_stop()
	if type_id == "bees":
		Sfx.bees_stop()
	if type_id == "mistress":
		Sfx.bike_stop()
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
		hop = -absf(sin(anim_t * 10.0)) * 5.0
	if burrowed:
		_draw_mound()
		return
	# Schatten
	if flying:
		draw_colored_polygon(DrawUtil.ellipse(Vector2(0, 36), Vector2(radius * 0.8, radius * 0.25)), Color(0, 0, 0, 0.22))
	else:
		draw_colored_polygon(DrawUtil.ellipse(Vector2(0, radius * 0.7), Vector2(radius * 1.1, radius * 0.35)), Color(0, 0, 0, 0.3))
	var s: float = DRAW_SCALE.get(type_id, 1.0)
	draw_set_transform(Vector2(0, hop), 0.0, Vector2(facing, 1.0) * s)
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
		"doppelganger": _draw_cat()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if burn_t > 0.0:
		_draw_flames()
	if hp < max_hp or boss:
		var w := radius * (3.4 if boss else 2.4)
		var y: float = -BAR_TOP.get(type_id, radius * 2.0 + 14.0)
		var ratio := clampf(hp / max_hp, 0.0, 1.0)
		draw_rect(Rect2(-w / 2.0 - 1, y - 1, w + 2, 7), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-w / 2.0, y, w * ratio, 5), Color(1.6, 0.3, 0.3).lerp(Color(0.4, 1.6, 0.5), ratio))
		if boss:
			draw_string(ThemeDB.fallback_font, Vector2(-100, y - 6), display_name, HORIZONTAL_ALIGNMENT_CENTER, 200, 15, Color(1.0, 0.85, 0.5))
	if disguised:
		draw_string(ThemeDB.fallback_font, Vector2(-6, -radius * 2.0 - 26.0), "?", HORIZONTAL_ALIGNMENT_CENTER, -1, 26, Color(2, 2, 0.8))


func _draw_mouse() -> void:
	var bob := sin(anim_t * 22.0) * 1.5
	var tail := PackedVector2Array()
	for i in 7:
		tail.append(Vector2(-12.0 - i * 4.0, 2.0 + sin(anim_t * 9.0 + i * 0.8) * 3.0))
	draw_polyline(tail, _c(Color(0.85, 0.55, 0.6)), 2.0, true)
	_e(Vector2(-5, 8 + bob), Vector2(3.5, 2), Color(0.85, 0.55, 0.6))
	_e(Vector2(6, 8 - bob), Vector2(3.5, 2), Color(0.85, 0.55, 0.6))
	_e(Vector2.ZERO, Vector2(15.5, 10.5), RIM)
	_e(Vector2.ZERO, Vector2(14, 9), Color(0.58, 0.58, 0.64))
	_e(Vector2(12, -3), Vector2(8, 6.5), Color(0.64, 0.64, 0.7))
	_e(Vector2(7, -10), Vector2(5.5, 5.5), Color(0.64, 0.64, 0.7))
	_e(Vector2(7, -10), Vector2(3.5, 3.5), Color(0.95, 0.6, 0.68))
	_e(Vector2(15, -5), Vector2(1.7, 1.7), Color(0.02, 0.02, 0.02))
	_e(Vector2(20, -2), Vector2(2.2, 2.0), Color(1.0, 0.55, 0.65))
	for k in 2:
		draw_line(Vector2(18, -1 + k * 2), Vector2(27, -3 + k * 5), Color(0.9, 0.9, 0.9, 0.5), 1.0, true)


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
	var tail := PackedVector2Array()
	for i in 6:
		var t := i / 5.0
		tail.append(Vector2(-10.0 - t * 6.0, -2.0 - t * 14.0 + sin(anim_t * 6.0 + t * 2.0) * 3.0))
	draw_polyline(tail, _c(coat.darkened(0.2)), 4.0, true)
	for x in [-6.0, 6.0]:
		_e(Vector2(x, 8), Vector2(3, 2.5), coat.darkened(0.15))
	_e(Vector2.ZERO, Vector2(12.5, 9), coat.darkened(0.3))
	_e(Vector2.ZERO, Vector2(11, 7.5), coat)
	_e(Vector2(10, -8), Vector2(10, 9), coat.darkened(0.3))
	_e(Vector2(10, -8), Vector2(9, 8), light)
	_poly([Vector2(3, -13), Vector2(3, -23), Vector2(9, -15)], coat)
	_poly([Vector2(11, -15), Vector2(17, -23), Vector2(18, -12)], coat)
	_poly([Vector2(4, -15), Vector2(4.5, -20), Vector2(7.5, -15.5)], Color(1.0, 0.6, 0.7))
	_poly([Vector2(13, -15), Vector2(16, -20), Vector2(16.5, -14)], Color(1.0, 0.6, 0.7))
	# Große Kulleraugen
	for ex in [7.0, 14.0]:
		_e(Vector2(ex, -9), Vector2(2.8, 3.2), Color(0.05, 0.05, 0.08))
		_e(Vector2(ex + 0.8, -10.2), Vector2(1.0, 1.0), Color(2.0, 2.0, 2.0))
	_e(Vector2(11, -4.5), Vector2(1.3, 1.0), Color(1.0, 0.5, 0.6))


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
