class_name Tower
extends Node2D
## Ein Verteidigungsturm. Jede Stufe wird ein bisschen verrückter.

## Grundwerte (zur Laufzeit veränderbar: Test-Einstellungen, siehe Tuning)
static var TYPES: Dictionary = {
	"yarn": {
		"name": "T_YARN",
		"desc": "T_YARN_DESC",
		"air": true, "ground": true,
		"levels": [
			{"title": "T_YARN", "cost": 50, "range": 170.0, "cooldown": 0.8, "damage": 14.0, "shots": 1},
			{"title": "T_YARN_2", "cost": 70, "range": 190.0, "cooldown": 0.6, "damage": 20.0, "shots": 1},
			{"title": "T_YARN_3", "cost": 150, "range": 210.0, "cooldown": 0.38, "damage": 22.0, "shots": 2},
		],
	},
	"snowball": {
		"name": "T_SNOWBALL",
		"desc": "T_SNOWBALL_DESC",
		"air": true, "ground": true,
		"levels": [
			{"title": "T_SNOWBALL", "cost": 60, "range": 165.0, "cooldown": 0.9, "damage": 11.0, "shots": 1, "slow": 0.75, "slow_time": 1.0},
			{"title": "T_SNOWBALL_2", "cost": 80, "range": 185.0, "cooldown": 0.7, "damage": 16.0, "shots": 1, "slow": 0.7, "slow_time": 1.2},
			{"title": "T_SNOWBALL_3", "cost": 160, "range": 205.0, "cooldown": 0.45, "damage": 18.0, "shots": 2, "slow": 0.65, "slow_time": 1.4},
		],
	},
	"dryer": {
		"name": "T_DRYER",
		"desc": "T_DRYER_DESC",
		"air": true, "ground": true,
		"levels": [
			{"title": "T_DRYER", "cost": 80, "range": 140.0, "cone": 0.5, "dps": 6.0, "slow": 0.65, "push": 45.0},
			{"title": "T_DRYER_2", "cost": 100, "range": 160.0, "cone": 0.55, "dps": 10.0, "slow": 0.55, "push": 60.0},
			{"title": "T_DRYER_3", "cost": 200, "range": 185.0, "cone": 0.62, "dps": 16.0, "slow": 0.45, "push": 80.0},
		],
	},
	"catnip": {
		"name": "T_CATNIP",
		"desc": "T_CATNIP_DESC",
		"air": false, "ground": false,
		"levels": [
			# der Duft wirkt auf alle Türme der Karte, je grösser die Plantage, desto stärker;
			# die Reichweite gilt nur fürs Verzücken der Katzen
			{"title": "T_CATNIP", "cost": 90, "range": 210.0, "boost": 1.12, "daze": 1.5, "daze_cd": 6.0},
			{"title": "T_CATNIP_2", "cost": 110, "range": 260.0, "boost": 1.24, "daze": 2.0, "daze_cd": 5.0},
			{"title": "T_CATNIP_3", "cost": 220, "range": 300.0, "boost": 1.38, "daze": 2.5, "daze_cd": 4.0},
		],
	},
	"bubbles": {
		"name": "T_BUBBLES",
		"desc": "T_BUBBLES_DESC",
		"air": true, "ground": true,
		"levels": [
			{"title": "T_BUBBLES", "cost": 70, "range": 175.0, "cooldown": 2.2, "damage": 4.0, "back": 150.0, "float": 1.4, "shots": 1},
			{"title": "T_BUBBLES_2", "cost": 90, "range": 195.0, "cooldown": 1.8, "damage": 6.0, "back": 210.0, "float": 1.6, "shots": 1},
			{"title": "T_BUBBLES_3", "cost": 180, "range": 215.0, "cooldown": 1.4, "damage": 9.0, "back": 280.0, "float": 1.8, "shots": 2},
		],
	},
	"portal": {
		"name": "T_PORTAL",
		"desc": "T_PORTAL_DESC",
		"air": true, "ground": true,
		"levels": [
			# Portalfalle: bleibt "open" Sekunden offen oder bis "cap" Gegner drin sind,
			# dann kommen alle "warp" Pixel weiter hinten heraus; "cooldown" zählt ab dem Schliessen
			{"title": "T_PORTAL", "cost": 120, "range": 190.0, "cooldown": 4.5, "damage": 10.0, "warp": 230.0, "open": 3.0, "cap": 4},
			{"title": "T_PORTAL_2", "cost": 140, "range": 210.0, "cooldown": 4.0, "damage": 16.0, "warp": 310.0, "open": 4.0, "cap": 7},
			{"title": "T_PORTAL_3", "cost": 280, "range": 235.0, "cooldown": 3.5, "damage": 25.0, "warp": 400.0, "open": 5.0, "cap": 12},
		],
	},
	# Popcorn-Flak: platzende Popcorn-Salven in der Luft, gegen Bodengegner kaum wirksam
	"flak": {
		"name": "T_FLAK",
		"desc": "T_FLAK_DESC",
		"air": true, "ground": true,
		"levels": [
			{"title": "T_FLAK", "cost": 80, "range": 220.0, "cooldown": 0.9, "damage": 26.0, "splash": 42.0, "shots": 1, "ground": 0.2},
			{"title": "T_FLAK_2", "cost": 100, "range": 245.0, "cooldown": 0.7, "damage": 40.0, "splash": 50.0, "shots": 1, "ground": 0.2},
			{"title": "T_FLAK_3", "cost": 210, "range": 270.0, "cooldown": 0.55, "damage": 55.0, "splash": 60.0, "shots": 2, "ground": 0.2},
		],
	},
	"gong": {
		"name": "T_GONG",
		"desc": "T_GONG_DESC",
		"air": true, "ground": true,
		"levels": [
			{"title": "T_GONG", "cost": 90, "range": 150.0, "cooldown": 2.4, "damage": 16.0, "slow": 0.6, "slow_time": 1.6},
			{"title": "T_GONG_2", "cost": 110, "range": 170.0, "cooldown": 2.0, "damage": 26.0, "slow": 0.5, "slow_time": 1.9},
			{"title": "T_GONG_3", "cost": 230, "range": 195.0, "cooldown": 1.6, "damage": 40.0, "slow": 0.4, "slow_time": 2.2},
		],
	},
	# Murmelschleuder: Murmeln rollen dem Weg entlang den Gegnern entgegen (keine Reichweite)
	"marbles": {
		"name": "T_MARBLES",
		"desc": "T_MARBLES_DESC",
		"air": false, "ground": true,
		"levels": [
			{"title": "T_MARBLES", "cost": 70, "range": 0.0, "cooldown": 1.4, "damage": 22.0, "pierce": 1, "speed": 240.0},
			{"title": "T_MARBLES_2", "cost": 90, "range": 0.0, "cooldown": 1.15, "damage": 28.0, "pierce": 1, "speed": 260.0},
			{"title": "T_MARBLES_3", "cost": 190, "range": 0.0, "cooldown": 0.9, "damage": 34.0, "pierce": 1, "speed": 290.0},
		],
	},
	"sprinkler": {
		"name": "T_SPRINKLER",
		"desc": "T_SPRINKLER_DESC",
		"air": false, "ground": true,
		"levels": [
			{"title": "T_SPRINKLER", "cost": 60, "range": 105.0, "cooldown": 1.3, "damage": 8.0, "slow": 0.55, "slow_time": 1.5},
			{"title": "T_SPRINKLER_2", "cost": 75, "range": 125.0, "cooldown": 1.0, "damage": 13.0, "slow": 0.45, "slow_time": 1.8},
			{"title": "T_SPRINKLER_3", "cost": 160, "range": 150.0, "cooldown": 0.75, "damage": 22.0, "slow": 0.3, "slow_time": 2.2},
		],
	},
	"cucumber": {
		"name": "T_CUCUMBER",
		"desc": "T_CUCUMBER_DESC",
		"air": false, "ground": true,
		"levels": [
			{"title": "T_CUCUMBER", "cost": 70, "range": 170.0, "cooldown": 2.2, "damage": 40.0, "blast": 55.0, "mines": 3, "per_shot": 1},
			{"title": "T_CUCUMBER_2", "cost": 90, "range": 190.0, "cooldown": 1.7, "damage": 65.0, "blast": 65.0, "mines": 4, "per_shot": 1},
			{"title": "T_CUCUMBER_3", "cost": 180, "range": 215.0, "cooldown": 1.5, "damage": 90.0, "blast": 75.0, "mines": 7, "per_shot": 3},
		],
	},
	"chili": {
		"name": "T_CHILI",
		"desc": "T_CHILI_DESC",
		"air": true, "ground": true,
		"levels": [
			{"title": "T_CHILI", "cost": 90, "range": 115.0, "dps": 34.0, "burn": 6.0, "cone": 0.45},
			{"title": "T_CHILI_2", "cost": 110, "range": 132.0, "dps": 58.0, "burn": 10.0, "cone": 0.5},
			{"title": "T_CHILI_3", "cost": 220, "range": 150.0, "dps": 92.0, "burn": 16.0, "cone": 0.6},
		],
	},
	"laser": {
		"name": "T_LASER",
		"desc": "T_LASER_DESC",
		"air": true, "ground": true,
		"levels": [
			{"title": "T_LASER", "cost": 120, "range": 190.0, "dps": 28.0, "beams": 1},
			{"title": "T_LASER_2", "cost": 130, "range": 210.0, "dps": 48.0, "beams": 1},
			{"title": "T_LASER_3", "cost": 260, "range": 230.0, "dps": 60.0, "beams": 3},
		],
	},
	"waffle": {
		"name": "T_WAFFLE",
		"desc": "T_WAFFLE_DESC",
		"air": true, "ground": true,
		"levels": [
			{"title": "T_WAFFLE", "cost": 110, "range": 270.0, "cooldown": 2.6, "hit": 18.0, "dps": 16.0, "time": 5.0, "shots": 1},
			{"title": "T_WAFFLE_2", "cost": 130, "range": 300.0, "cooldown": 2.2, "hit": 28.0, "dps": 26.0, "time": 6.0, "shots": 1},
			{"title": "T_WAFFLE_3", "cost": 260, "range": 330.0, "cooldown": 1.9, "hit": 40.0, "dps": 40.0, "time": 7.0, "shots": 2},
		],
	},
	"bricks": {
		"name": "T_BRICKS",
		"desc": "T_BRICKS_DESC",
		"air": true, "ground": true,
		"levels": [
			{"title": "T_BRICKS", "cost": 100, "range": 185.0, "salvo": 8, "pause": 2.0, "damage": 8.0, "lie_damage": 3.0, "life": 5.0},
			{"title": "T_BRICKS_2", "cost": 120, "range": 205.0, "salvo": 12, "pause": 1.8, "damage": 9.5, "lie_damage": 4.0, "life": 6.0},
			{"title": "T_BRICKS_3", "cost": 240, "range": 225.0, "salvo": 18, "pause": 1.5, "damage": 11.0, "lie_damage": 5.0, "life": 7.0},
		],
	},
}

## So lange dauert eine Salve der Klötzlikanone (passend zum Sound)
const SALVO_TIME := 1.2

const YARN_COLORS := [Color(1.0, 0.45, 0.65), Color(0.45, 0.75, 1.0), Color(1.0, 0.85, 0.35), Color(0.6, 1.0, 0.5)]


class BeamDrawer extends Node2D:
	var beams: Array = []

	func _draw() -> void:
		for b in beams:
			var from: Vector2 = b[0]
			var to: Vector2 = b[1]
			var c: Color = b[2]
			DrawUtil.line(self, from, to, Color(c.r, c.g, c.b, 0.3), 10.0)
			DrawUtil.line(self, from, to, c, 3.5)
			DrawUtil.line(self, from, to, Color(3, 3, 3), 1.2)
			DrawUtil.dot(self, to, 6.0, c)


var type_id := "yarn"
var level := 0
var invested := 0
var cooldown := 0.0
var aim := -PI / 2.0
var anim_t := 0.0
var recoil := 0.0
var pulse := 0.0
var spark_t := 0.0
var beam: BeamDrawer
var mines: Array = []
var last_target_id := 0
var flames: CPUParticles2D
var stunned_t := 0.0   ## vom Biber-Schwanz betaeubt
var firing := false
var ko_time := 0.0     ## vom Biber k.o. gehauen: Sekunden seit dem Schlag
var ko_dir := 0.0      ## in diese Richtung kippt er (0 = steht)
var salvo_left := 0    ## Klötzlikanone: Steine, die in dieser Salve noch kommen
var barrel_spin := 0.0
var snow_t := 0.0      ## vom Pistenbully eingeschneit
var boost := 1.0       ## Katzenminze in der Nähe: arbeitet so viel schneller
var boost_t := 0.0
var abduct_t := 0.0    ## vom Ufo hochgehoben
var abduct_len := 0.0
var home := Vector2.ZERO   ## da steht der Turm eigentlich (während er schwebt)
var owl_t := 0.0       ## eine Eule sitzt darauf: so lange ist er blockiert
var show_pips := true  ## Punkte für die Stufe (im Menü-Bild nicht nötig)
var trap: PortalTrap   ## Portal-Kanone: das gerade offene Portal
var _trap_spot := -1.0 ## Portal-Kanone: Stelle auf dem Weg (für diese Reichweite)
var _trap_range := -1.0


func setup(id: String) -> void:
	type_id = id
	add_to_group("towers")
	# gezeichnet wird mit DrawUtil (texturierte Vierecke): so landet der ganze Turm in einem Stapel
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	level = 0
	invested = int(TYPES[id]["levels"][0]["cost"])
	anim_t = randf() * 5.0
	if type_id == "chili":
		flames = _make_flames()
		add_child(flames)
	if type_id == "laser":
		beam = BeamDrawer.new()
		beam.z_index = 20
		add_child(beam)


## Turm kurzzeitig ausser Gefecht setzen (Biber-Schwanzschlag).
func stun(duration: float) -> void:
	stunned_t = maxf(stunned_t, duration)


## Eule setzt sich darauf: blockiert, solange sie sitzt (ohne Sterne, sie hält ihn ja nur fest).
func owl_perch(duration: float) -> void:
	stun(duration)
	owl_t = duration


## Eule fliegt weg (oder wurde verjagt): der Turm arbeitet sofort wieder.
func owl_leave() -> void:
	if owl_t <= 0.0:
		return
	owl_t = 0.0
	if snow_t <= 0.0 and abduct_t <= 0.0 and ko_dir == 0.0:
		stunned_t = 0.0


## Pistenbully: unter einem Schneehaufen begraben, bis er weggeschmolzen ist.
func bury(duration: float) -> void:
	stun(duration)
	snow_t = maxf(snow_t, duration)


## Ufo-Traktorstrahl: der Turm schwebt eine Weile in der Luft und kann nicht schiessen.
func abduct(duration: float) -> void:
	if abduct_t <= 0.0:
		home = position
	stun(duration)
	abduct_t = duration
	abduct_len = duration


## Höhe über dem Boden beim Schweben: steigt, schaukelt, plumpst zurück.
func abduct_lift() -> float:
	if abduct_t <= 0.0:
		return 0.0
	var el := abduct_len - abduct_t
	var up := smoothstep(0.0, 0.7, el) * 46.0
	if abduct_t < 0.25:
		up *= abduct_t / 0.25
	return up + sin(anim_t * 3.0) * 4.0 * minf(1.0, el)


func _process_abduct(delta: float) -> void:
	abduct_t -= delta
	if abduct_t <= 0.0:
		abduct_t = 0.0
		position = home
		rotation = 0.0
		Sfx.play("bonk", -8.0, 1.2, 0.1, 0.2)
		Fx.burst(position + Vector2(0, 12), Color(1.2, 1.1, 1.0, 0.7), 12, 120.0, 0.4, 0.4)
		return
	position = home + Vector2(sin(anim_t * 2.0) * 3.0, -abduct_lift())
	rotation = sin(anim_t * 2.6) * 0.18 * minf(1.0, (abduct_len - abduct_t) / 0.5)


## Schwanzschlag: plattgedrückt, dann liegt der Turm k.o. schief, bis er sich aufrappelt.
func knock_out(duration: float, dir: float) -> void:
	stun(duration)
	ko_time = 0.0
	ko_dir = dir


func _animate_ko(delta: float) -> void:
	if ko_dir == 0.0:
		return
	if stunned_t <= 0.0:
		ko_dir = 0.0
		rotation = 0.0
		scale = Vector2.ONE
		self_modulate = Color.WHITE
		return
	ko_time += delta
	var flat := maxf(0.0, 1.0 - ko_time / 0.28)
	var tilt := 0.6 * clampf(ko_time / 0.2, 0.0, 1.0) + sin(ko_time * 16.0) * 0.2 * exp(-ko_time * 3.0)
	if stunned_t < 0.35:
		# rappelt sich auf, mit Überschwingen
		var k := stunned_t / 0.35
		tilt = 0.6 * k * cos((1.0 - k) * PI * 1.5)
	rotation = tilt * ko_dir
	scale = Vector2(1.0 + 0.4 * flat, 1.0 - 0.5 * flat)
	self_modulate = Color(0.68, 0.66, 0.75)


func info() -> Dictionary:
	return TYPES[type_id]


func stats() -> Dictionary:
	return TYPES[type_id]["levels"][level]


func can_upgrade() -> bool:
	return level < TYPES[type_id]["levels"].size() - 1


func upgrade_cost() -> int:
	return int(TYPES[type_id]["levels"][level + 1]["cost"])


func upgrade() -> void:
	invested += upgrade_cost()
	level += 1
	Sfx.play("upgrade_1" if level == 1 else "upgrade_2", -3.0, 1.0, 0.0, 0.0)
	Fx.ring(global_position, Color(2.2, 1.8, 0.6), 70.0, 0.5, 5.0)
	Fx.burst(global_position, Color(2.2, 1.8, 0.7), 34, 240.0, 0.6, 0.7)
	Fx.float_text(global_position + Vector2(0, -40), L.t(stats()["title"]) + "!", Color(2.2, 1.9, 0.6), 20, 50, 1.4)
	queue_redraw()


func sell_value() -> int:
	return int(invested * Game.SELL_REFUND)


func _find_targets(count: int) -> Array:
	var s := stats()
	var r: float = s["range"]
	var air: bool = info()["air"]
	var ground: bool = info()["ground"]
	var list: Array = []
	for n in Game.enemies():
		var e := n as Enemy
		if e == null or not e.is_targetable(air, ground):
			continue
		if e.global_position.distance_to(global_position) <= r + e.radius:
			list.append(e)
	list.sort_custom(func(a, b): return a.remaining() < b.remaining())
	return list.slice(0, count)


func _process(delta: float) -> void:
	anim_t += delta
	snow_t = maxf(0.0, snow_t - delta)
	owl_t = maxf(0.0, owl_t - delta)
	if abduct_t > 0.0:
		_process_abduct(delta)
	if stunned_t > 0.0:
		stunned_t -= delta
		_animate_ko(delta)
		firing = false
		if flames != null:
			flames.emitting = false
		if beam != null:
			beam.beams.clear()
			beam.queue_redraw()
		queue_redraw()
		return
	var s := stats()
	# Katzenminze in der Nähe: alles läuft schneller (Nachladen, Dauerschaden)
	if boost_t > 0.0:
		boost_t -= delta
		delta *= boost
	else:
		boost = 1.0
	match type_id:
		"dryer": _process_dryer(delta, s)
		"catnip": _process_catnip(delta, s)
		"bubbles": _process_bubbles(delta, s)
		"portal": _process_portal(delta, s)
		"gong": _process_gong(delta, s)
		"flak": _process_flak(delta, s)
		"sprinkler": _process_sprinkler(delta, s)
		"yarn", "snowball": _process_yarn(delta, s)
		"cucumber": _process_cucumber(delta, s)
		"chili": _process_chili(delta, s)
		"laser": _process_laser(delta, s)
		"waffle": _process_waffle(delta, s)
		"bricks": _process_bricks(delta, s)
		"marbles": _process_marbles(delta, s)
	queue_redraw()


func _make_flames() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = Fx.dot_texture()
	p.emitting = false
	p.amount = 70
	p.lifetime = 0.42
	p.local_coords = false
	p.spread = 14.0
	p.gravity = Vector2(0, -60)
	p.initial_velocity_min = 220.0
	p.initial_velocity_max = 300.0
	p.damping_min = 120.0
	p.damping_max = 200.0
	p.scale_amount_min = 0.25
	p.scale_amount_max = 0.45
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.4))
	curve.add_point(Vector2(0.6, 1.0))
	curve.add_point(Vector2(1.0, 1.4))
	p.scale_amount_curve = curve
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
	g.colors = PackedColorArray([Color(3.2, 2.6, 1.0, 1.0), Color(3.0, 1.2, 0.25, 0.95),
		Color(1.4, 0.25, 0.05, 0.6), Color(0.25, 0.2, 0.2, 0.0)])
	p.color_ramp = g
	p.z_index = 15
	return p


## Chili-Flammenwerfer: Flammenkegel in Zielrichtung, Schaden an allen im Kegel + Brand.
func _process_chili(delta: float, s: Dictionary) -> void:
	var targets := _find_targets(1)
	firing = not targets.is_empty()
	if flames != null:
		flames.emitting = firing
	if not firing:
		return
	var first: Enemy = targets[0]
	aim = lerp_angle(aim, (first.global_position - global_position).angle(), minf(1.0, delta * 10.0))
	var dir := Vector2.from_angle(aim)
	var nozzle := Vector2(0, -12) + dir * 24.0
	flames.position = nozzle
	flames.direction = dir
	var speed_scale: float = float(s["range"]) / 115.0
	flames.initial_velocity_min = 220.0 * speed_scale
	flames.initial_velocity_max = 300.0 * speed_scale
	Sfx.flame_ping()
	var r: float = s["range"]
	var cone: float = s["cone"]
	for n in Game.enemies():
		var e := n as Enemy
		if e == null or not e.is_targetable(true, true):
			continue
		var to := e.global_position - (global_position + nozzle)
		if to.length() > r + e.radius:
			continue
		if absf(angle_difference(aim, to.angle())) > cone and to.length() > e.radius + 10.0:
			continue
		e.take_damage(float(s["dps"]) * delta, false)
		e.apply_burn(float(s["burn"]), 2.0)


func _process_cucumber(delta: float, s: Dictionary) -> void:
	cooldown -= delta
	recoil = maxf(0.0, recoil - delta * 3.0)
	mines = mines.filter(func(m): return is_instance_valid(m))
	var max_mines: int = s["mines"]
	if cooldown > 0.0 or mines.size() >= max_mines:
		return
	cooldown = s["cooldown"]
	var shots := mini(int(s["per_shot"]), max_mines - mines.size())
	Sfx.play("shot", -10.0, 0.55, 0.08, 0.1)
	for k in shots:
		var spot := _pick_mine_spot(s["range"])
		if spot == Vector2.INF:
			return
		var m := CucumberMine.new()
		m.damage = s["damage"]
		m.blast = s["blast"]
		get_parent().add_child(m)
		var origin := position + Vector2(0, -14) + Vector2.from_angle(aim) * 18.0
		m.launch(origin, spot)
		mines.append(m)
		aim = (spot - position).angle()
		recoil = 1.0


## Sucht eine Stelle auf dem Weg in Reichweite - bevorzugt kurz vor dem nächsten Bodengegner.
func _pick_mine_spot(r: float) -> Vector2:
	var c: Curve2D = Game.path_curve
	if c == null:
		return Vector2.INF
	var length := c.get_baked_length()
	var offsets: Array = []
	var off := 0.0
	while off < length:
		if c.sample_baked(off).distance_to(position) < r - 10.0:
			offsets.append(off)
		off += 12.0
	if offsets.is_empty():
		return Vector2.INF
	var goal := -1.0
	for n in Game.enemies():
		var e := n as Enemy
		if e == null or e.flying or e.curve != c:
			continue
		if e.global_position.distance_to(global_position) < r + 120.0:
			goal = maxf(goal, e.progress + 90.0)
	for attempt in 6:
		var pick: float = offsets.pick_random()
		if goal >= 0.0 and attempt < 3:
			pick = offsets[0]
			for o in offsets:
				if absf(o - goal) < absf(pick - goal):
					pick = o
			pick += randf_range(-30.0, 30.0)
		var p := c.sample_baked(clampf(pick, 0.0, length)) + Vector2(randf_range(-14, 14), randf_range(-14, 14))
		var free := true
		for m in mines:
			if is_instance_valid(m) and m.position.distance_to(p) < 26.0:
				free = false
		if free:
			return p
	return Vector2.INF


## Waffeleisen: wirft selten, aber weit. Endgegner zuerst, sonst die zähesten Gegner.
func _process_waffle(delta: float, s: Dictionary) -> void:
	cooldown -= delta
	recoil = maxf(0.0, recoil - delta * 1.5)
	if cooldown > 0.0:
		return
	var r: float = s["range"]
	var list: Array = []
	for n in Game.enemies():
		var e := n as Enemy
		if e == null or not e.is_targetable(true, true):
			continue
		if e.global_position.distance_to(global_position) <= r + e.radius:
			list.append(e)
	if list.is_empty():
		return
	list.sort_custom(func(a, b):
		if a.boss != b.boss:
			return a.boss
		return a.hp > b.hp)
	cooldown = s["cooldown"]
	recoil = 1.0
	Sfx.play("shot", -12.0, 0.7, 0.08, 0.1)
	for i in int(s["shots"]):
		var tgt: Enemy = list[mini(i, list.size() - 1)]
		var w := Waffle.new()
		w.hit = s["hit"]
		w.dps = s["dps"]
		w.duration = s["time"]
		w.z_index = 12
		get_parent().add_child(w)
		w.launch(position + Vector2(i * 10.0 - 5.0, -26), tgt)
		aim = (tgt.global_position - global_position).angle()


## Klötzlikanone: schiesst in Salven, dazwischen eine Pause.
func _process_bricks(delta: float, s: Dictionary) -> void:
	cooldown -= delta
	barrel_spin += delta * (26.0 if salvo_left > 0 else 1.0)
	recoil = maxf(0.0, recoil - delta * 10.0)
	var targets := _find_targets(1)
	if targets.is_empty():
		if salvo_left > 0:
			salvo_left = 0
			cooldown = float(s["pause"]) * 0.5   # abgebrochene Salve: kürzere Pause
		return
	var tgt: Enemy = targets[0]
	var to_target := (tgt.global_position - global_position).angle()
	aim = lerp_angle(aim, to_target, minf(1.0, delta * 14.0))
	if cooldown > 0.0:
		return
	if salvo_left <= 0:
		salvo_left = int(s["salvo"])
		cooldown = 0.0
		aim = to_target
		Sfx.play("bricks", -7.0, 1.0, 0.04, 0.35)
	var gap := SALVO_TIME / float(s["salvo"])
	while cooldown <= 0.0 and salvo_left > 0:
		cooldown += gap
		salvo_left -= 1
		var b := Brick.new()
		b.damage = s["damage"]
		b.lie_damage = s["lie_damage"]
		b.life = s["life"]
		b.z_index = 11
		get_parent().add_child(b)
		b.launch(position + Vector2(0, -12) + Vector2.from_angle(aim) * 30.0, tgt)
		recoil = 1.0
	if salvo_left <= 0:
		cooldown += float(s["pause"])


func _process_sprinkler(delta: float, s: Dictionary) -> void:
	cooldown -= delta
	pulse = maxf(0.0, pulse - delta * 2.0)
	if cooldown > 0.0:
		return
	var targets := _find_targets(99)
	if targets.is_empty():
		return
	cooldown = s["cooldown"]
	pulse = 1.0
	for e in targets:
		e.take_damage(s["damage"])
		e.apply_slow(s["slow"], s["slow_time"])
	var r: float = s["range"]
	Sfx.play("sprinkler", -8.0 + level * 2.0, 1.0, 0.12, 0.15)
	Fx.ring(global_position, Color(0.5, 1.3, 2.4, 0.9), r, 0.45, 5.0)
	Fx.burst(global_position, Color(0.6, 1.4, 2.6), 26 + level * 10, r * 2.0, 0.45, 0.55)


## Föhn: warmer Luftkegel. Bodengegner kommen kaum voran, Fliegendes wird
## zurückgeblasen (auch die Gewitterwolke von Speedy weg), dazu etwas Schaden.
func _process_dryer(delta: float, s: Dictionary) -> void:
	var targets := _find_targets(1)
	firing = not targets.is_empty()
	if not firing:
		return
	var first: Enemy = targets[0]
	aim = lerp_angle(aim, (first.global_position - global_position).angle(), minf(1.0, delta * 8.0))
	Sfx.dryer_ping()
	var nozzle := Vector2(0, -14) + Vector2.from_angle(aim) * 26.0
	var r: float = s["range"]
	var cone: float = s["cone"]
	for n in Game.enemies():
		var e := n as Enemy
		if e == null or not e.is_targetable(true, true):
			continue
		var to := e.global_position - (global_position + nozzle)
		if to.length() > r + e.radius:
			continue
		if absf(angle_difference(aim, to.angle())) > cone and to.length() > e.radius + 10.0:
			continue
		e.take_damage(float(s["dps"]) * delta, false)
		if e.flying:
			e.blow(float(s["push"]))
		else:
			e.apply_slow(float(s["slow"]), 0.25)


## Katzenminze: schiesst nicht. Türme in der Nähe arbeiten schneller,
## Katzen in der Nähe bleiben ab und zu verzückt stehen.
func _process_catnip(delta: float, s: Dictionary) -> void:
	pulse = maxf(0.0, pulse - delta * 1.5)
	var r: float = s["range"]
	for t in get_tree().get_nodes_in_group("towers"):
		if t == self or t.type_id == "catnip":
			continue
		t.boost = maxf(t.boost if t.boost_t > 0.0 else 1.0, float(s["boost"]))
		t.boost_t = 0.3
	cooldown -= delta
	if cooldown > 0.0:
		return
	var dazed := 0
	for n in Game.enemies():
		var e := n as Enemy
		if e != null and not e.dead and e.family == "cat" and e.global_position.distance_to(global_position) < r + e.radius:
			e.catnip(float(s["daze"]))
			dazed += 1
	if dazed > 0:
		cooldown = s["daze_cd"]
		pulse = 1.0
		Sfx.play("catnip", -6.0, 1.0, 0.08, 1.5)
		Fx.ring(global_position, Color(0.6, 2.0, 0.8, 0.6), r, 0.6, 3.0)
	else:
		cooldown = 0.3


## Gong: ein Schlag dröhnt rundum - alle Gegner in Reichweite (auch in der Luft)
## nehmen Schaden und kommen eine Weile nur noch langsam voran.
func _process_gong(delta: float, s: Dictionary) -> void:
	cooldown -= delta
	pulse = maxf(0.0, pulse - delta * 0.8)
	recoil = maxf(0.0, recoil - delta * 3.0)
	if cooldown > 0.0:
		return
	var targets := _find_targets(99)
	if targets.is_empty():
		return
	cooldown = s["cooldown"]
	pulse = 1.0
	recoil = 1.0
	for e in targets:
		e.take_damage(s["damage"])
		e.apply_slow(s["slow"], s["slow_time"])
	var r: float = s["range"]
	Sfx.play("gong", -9.0 + level * 1.5, 1.0 - level * 0.06, 0.04, 0.25)
	Fx.ring(global_position + Vector2(0, -18), Color(2.4, 1.8, 0.6, 0.9), r, 0.55, 5.0)
	Fx.ring(global_position + Vector2(0, -18), Color(2.0, 1.4, 0.5, 0.6), r * 0.6, 0.4, 3.0)


## Popcorn-Flak: zielt zuerst auf alles, was fliegt oder schwimmt; das Popcorn platzt am Ziel
## und trifft alle in der Nähe - in der Luft voll, am Boden nur ein bisschen.
func _process_flak(delta: float, s: Dictionary) -> void:
	cooldown -= delta
	recoil = maxf(0.0, recoil - delta * 5.0)
	var all := _find_targets(99)
	if all.is_empty():
		return
	var air: Array = all.filter(func(e): return e.flying)
	var targets: Array = air if not air.is_empty() else all
	var first: Enemy = targets[0]
	aim = lerp_angle(aim, (first.global_position - global_position).angle(), minf(1.0, delta * 12.0))
	if cooldown > 0.0:
		return
	cooldown = s["cooldown"]
	recoil = 1.0
	for i in int(s["shots"]):
		var tgt: Enemy = targets[mini(i, targets.size() - 1)]
		var p := Projectile.new()
		p.target = tgt
		p.target_pos = tgt.global_position
		p.damage = s["damage"]
		p.flak = true
		p.splash = s["splash"]
		p.ground_mult = s["ground"]
		p.speed = 620.0
		p.color = Color(1.6, 1.5, 1.1)
		p.position = position + Vector2(0, -26) + Vector2.from_angle(aim) * 26.0 + Vector2(i * 8.0, 0)
		p.z_index = 10
		get_parent().add_child(p)


## Seifenblasen: langsame Blasen. Kleine Gegner schweben darin ein Stück
## zurück, grosse kleben kurz im Schaum.
func _process_bubbles(delta: float, s: Dictionary) -> void:
	cooldown -= delta
	recoil = maxf(0.0, recoil - delta * 2.0)
	var targets := _find_targets(int(s["shots"]))
	if targets.is_empty():
		return
	var first: Enemy = targets[0]
	aim = lerp_angle(aim, (first.global_position - global_position).angle(), minf(1.0, delta * 8.0))
	if cooldown > 0.0:
		return
	cooldown = s["cooldown"]
	recoil = 1.0
	Sfx.play("bubbles", -8.0, 1.0, 0.1, 0.25)
	for i in int(s["shots"]):
		var tgt: Enemy = targets[mini(i, targets.size() - 1)]
		var p := Projectile.new()
		p.target = tgt
		p.target_pos = tgt.global_position
		p.damage = s["damage"]
		p.bubble = true
		p.back = s["back"]
		p.float_time = s["float"]
		p.speed = 260.0
		p.color = Color(0.75, 0.9, 1.3, 0.55)
		p.position = position + Vector2(0, -20) + Vector2.from_angle(aim) * 24.0 + Vector2(0, i * 10.0)
		p.z_index = 10
		get_parent().add_child(p)


## Portal-Kanone: lädt lange und schiesst dann ein Portal auf den vordersten Gegner.
## Der fällt hinein und kommt weiter hinten auf dem Weg wieder heraus.
## Portal-Kanone: legt ein Portal auf den Weg, möglichst weit vorne in der Reichweite.
## Solange es offen ist, wird kein neues geschossen; nachgeladen wird ab dem Schliessen.
func _process_portal(delta: float, s: Dictionary) -> void:
	recoil = maxf(0.0, recoil - delta * 2.5)
	var c: Curve2D = Game.path_curve
	if c == null:
		return
	if trap != null and is_instance_valid(trap):
		aim = lerp_angle(aim, (c.sample_baked(trap.at) - position).angle(), minf(1.0, delta * 6.0))
		return
	trap = null
	cooldown -= delta
	var spot := _portal_spot(float(s["range"]))
	if spot < 0.0:
		return
	aim = lerp_angle(aim, (c.sample_baked(spot) - position).angle(), minf(1.0, delta * 6.0))
	if cooldown > 0.0:
		return
	# nur, wenn Bodengegner in der Reichweite noch vor dem Portal sind
	var coming := false
	for e in _find_targets(99):
		if not e.flying and e.curve == c and e.progress < spot - 10.0:
			coming = true
			break
	if not coming:
		return
	recoil = 1.0
	Sfx.play("portal", -6.0, 1.0, 0.06, 0.3)
	trap = PortalTrap.new()
	trap.curve = c
	trap.at = spot
	trap.life = s["open"]
	trap.cap = int(s["cap"])
	trap.back = s["warp"]
	trap.damage = s["damage"]
	trap.closed.connect(_on_trap_closed)
	get_parent().add_child(trap)
	Fx.burst(c.sample_baked(spot), Color(2.6, 1.2, 0.3), 12, 140.0, 0.3, 0.4)


func _on_trap_closed() -> void:
	cooldown = float(stats()["cooldown"])


## Die Stelle des Wegs in Reichweite, die am weitesten vorne liegt (-1: keine).
func _portal_spot(r: float) -> float:
	if r == _trap_range:
		return _trap_spot
	_trap_range = r
	_trap_spot = -1.0
	var c: Curve2D = Game.path_curve
	var length := c.get_baked_length()
	var d := 0.0
	while d < length:
		if c.sample_baked(d).distance_to(position) <= r * 0.85:
			_trap_spot = d
		d += 8.0
	return _trap_spot


func _process_yarn(delta: float, s: Dictionary) -> void:
	cooldown -= delta
	recoil = maxf(0.0, recoil - delta * 4.0)
	var targets := _find_targets(int(s["shots"]))
	if targets.is_empty():
		return
	var first: Enemy = targets[0]
	aim = lerp_angle(aim, (first.global_position - global_position).angle(), minf(1.0, delta * 12.0))
	if cooldown > 0.0:
		return
	cooldown = s["cooldown"]
	recoil = 1.0
	if type_id == "snowball":
		Sfx.play("snowball_throw", -8.0, 1.0, 0.12, 0.07)
	else:
		Sfx.play("shot", -16.0, 1.9, 0.12, 0.07)
	for i in int(s["shots"]):
		var tgt: Enemy = targets[mini(i, targets.size() - 1)]
		_launch(tgt, s["damage"], i)


func _launch(tgt: Enemy, dmg: float, idx: int) -> void:
	var p := Projectile.new()
	p.target = tgt
	p.target_pos = tgt.global_position
	p.damage = dmg
	p.color = YARN_COLORS[randi() % YARN_COLORS.size()]
	if type_id == "snowball":
		p.snow = true
		p.color = Color(0.95, 0.97, 1.05)
		p.slow = float(stats()["slow"])
		p.slow_time = float(stats()["slow_time"])
		p.speed = 480.0
	p.position = position + Vector2(0, -6) + Vector2.from_angle(aim) * 26.0 + Vector2(0, idx * 8.0)
	p.z_index = 10
	get_parent().add_child(p)


## Murmelschleuder: schiesst, sobald Bodengegner unterwegs sind, die noch nicht vorbei sind.
## Die Murmel startet am nächsten Punkt des Wegs und rollt ihn zurück.
func _process_marbles(delta: float, s: Dictionary) -> void:
	cooldown -= delta
	recoil = maxf(0.0, recoil - delta * 3.0)
	var c: Curve2D = Game.path_curve
	if c == null:
		return
	var start := c.get_closest_offset(position)
	var back := c.sample_baked(maxf(0.0, start - 60.0))
	aim = lerp_angle(aim, (back - position).angle(), minf(1.0, delta * 8.0))
	if cooldown > 0.0:
		return
	var coming := false
	for n in Game.enemies():
		var e := n as Enemy
		if e != null and e.curve == c and e.progress < start + 20.0 and e.is_targetable(false, true):
			coming = true
			break
	if not coming:
		return
	cooldown = s["cooldown"]
	recoil = 1.0
	Sfx.play("marble", -9.0, 1.0, 0.1, 0.25)
	var m := Marble.new()
	m.curve = c
	m.offset = start
	m.speed = s["speed"]
	m.damage = s["damage"]
	m.pierce = int(s["pierce"])
	get_parent().add_child(m)


func _process_laser(delta: float, s: Dictionary) -> void:
	beam.beams.clear()
	spark_t -= delta
	var targets := _find_targets(int(s["beams"]))
	if not targets.is_empty():
		var first: Enemy = targets[0]
		if first.get_instance_id() != last_target_id:
			last_target_id = first.get_instance_id()
			Sfx.play("laser", -12.0, 1.0 + level * 0.1, 0.1, 0.12)
		aim = lerp_angle(aim, (first.global_position - global_position).angle(), minf(1.0, delta * 18.0))
		var origin := Vector2(0, -12) + Vector2.from_angle(aim) * 20.0
		var do_spark := spark_t <= 0.0
		if do_spark:
			spark_t = 0.07
		for i in targets.size():
			var e: Enemy = targets[i]
			e.take_damage(float(s["dps"]) * delta, false)
			if e.family == "cat":
				e.apply_slow(0.3, 0.25)  # Katzen jagen den roten Punkt
			var col := Color(3.0, 0.35, 0.4)
			if int(s["beams"]) > 1:
				var h := Color.from_hsv(fmod(anim_t * 0.6 + i * 0.33, 1.0), 0.85, 1.0)
				col = Color(h.r * 2.6, h.g * 2.6, h.b * 2.6)
			beam.beams.append([origin, to_local(e.global_position), col])
			if do_spark:
				Fx.burst(e.global_position, col, 3, 110.0, 0.25, 0.25)
	beam.queue_redraw()


# ---------------------------------------------------------------- Zeichnen

func _draw() -> void:
	if abduct_t > 0.0:
		# Schatten bleibt am Boden, wird kleiner, je höher der Turm schwebt
		var k := 1.0 - abduct_lift() / 90.0
		draw_set_transform((home - position).rotated(-rotation), -rotation, Vector2.ONE)
		DrawUtil.disc(self, Vector2(0, 14), Vector2(27, 10) * k, Color(0, 0, 0, 0.3), 0.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		DrawUtil.disc(self, Vector2(0, 14), Vector2(27, 10), Color(0, 0, 0, 0.35), 0.0)
	match type_id:
		"sprinkler": _draw_sprinkler()
		"yarn": _draw_yarn()
		"snowball": _draw_snowball()
		"dryer": _draw_dryer()
		"catnip": _draw_catnip()
		"bubbles": _draw_bubbles()
		"portal": _draw_portal()
		"gong": _draw_gong()
		"flak": _draw_flak()
		"cucumber": _draw_cucumber()
		"chili": _draw_chili()
		"laser": _draw_laser()
		"waffle": _draw_waffle()
		"bricks": _draw_bricks()
		"marbles": _draw_marbles()
	for i in (level + 1 if show_pips else 0):
		var x := (i - level * 0.5) * 11.0
		DrawUtil.dot(self, Vector2(x, 28), 3.5, Color(2.2, 1.8, 0.5))
	if boost_t > 0.0 and stunned_t <= 0.0:
		# Katzenminze wirkt: grüne Blättchen kreisen über dem Turm
		for k in 3:
			var a := anim_t * 3.0 + k * TAU / 3.0
			var c := Vector2(cos(a) * 14.0, -40.0 + sin(a) * 4.0)
			DrawUtil.disc(self, c, Vector2(4, 2), Color(0.5, 1.8, 0.6, 0.8), a)
	if snow_t > 0.0:
		_draw_buried()
	elif abduct_t > 0.0 or owl_t > 0.0:
		pass   # schwebt im Traktorstrahl bzw. eine Eule hält ihn fest: keine Sterne
	elif stunned_t > 0.0:
		# Benommen: kreisende Sterne
		for k in 3:
			var a := anim_t * 5.0 + k * TAU / 3.0
			var c := Vector2(cos(a) * 18.0, -44.0 + sin(a) * 6.0)
			var star := PackedVector2Array()
			for j in 10:
				var r := 6.0 if j % 2 == 0 else 2.6
				star.append(c + Vector2.from_angle(j * TAU / 10.0 - PI / 2.0) * r)
			DrawUtil.fill(self, star, Color(2.4, 2.0, 0.5))


func _draw_sprinkler() -> void:
	DrawUtil.dot(self, Vector2(0, 4), 21, Color(0.2, 0.24, 0.3))
	DrawUtil.dot(self, Vector2(0, 2), 17, Color(0.3, 0.36, 0.44))
	DrawUtil.dot(self, Vector2.ZERO, 10, Color(0.25, 0.5, 0.85))
	var spin := anim_t * (3.0 + level * 2.5)
	var arms := 1 + level
	for k in arms:
		var arm := Vector2.from_angle(spin + k * PI / arms) * (17.0 + level * 2.0)
		DrawUtil.line(self, -arm, arm, Color(0.85, 0.88, 0.95), 4.0)
		DrawUtil.dot(self, arm, 3.5, Color(0.6, 1.4, 2.6))
		DrawUtil.dot(self, -arm, 3.5, Color(0.6, 1.4, 2.6))
	if pulse > 0.0:
		DrawUtil.dot(self, Vector2.ZERO, 10.0 + 10.0 * pulse, Color(0.5, 1.2, 2.4, pulse * 0.5))


func _draw_yarn() -> void:
	DrawUtil.disc(self, Vector2(0, 4), Vector2(23, 15), Color(0.42, 0.28, 0.14), 0.0)
	DrawUtil.disc(self, Vector2(0, 3), Vector2(21, 13), Color(0.58, 0.4, 0.22), 0.0)
	for k in 4:
		var y := -4.0 + k * 4.5
		DrawUtil.line(self, Vector2(-17, y), Vector2(17, y), Color(0.44, 0.29, 0.15), 1.5)
	DrawUtil.dot(self, Vector2(-10, -4), 6, YARN_COLORS[0])
	DrawUtil.dot(self, Vector2(1, -7), 6, YARN_COLORS[1])
	DrawUtil.dot(self, Vector2(11, -3), 6, YARN_COLORS[2])
	var arms := 2 if level >= 2 else 1
	for k in arms:
		var base := Vector2(0, -6) + Vector2(0, k * 8.0 - (arms - 1) * 4.0)
		var arm_len := 24.0 + level * 4.0 - recoil * 9.0
		var tip := base + Vector2.from_angle(aim) * arm_len
		DrawUtil.line(self, base, tip, Color(0.4, 0.26, 0.14), 6.0)
		DrawUtil.dot(self, tip, 7, Color(0.32, 0.2, 0.1))
		DrawUtil.dot(self, base, 5, Color(0.32, 0.32, 0.36))


## Murmelschleuder: Kistchen voller Murmeln, darauf eine Astgabel-Schleuder, die zum Weg zielt.
func _draw_marbles() -> void:
	DrawUtil.disc(self, Vector2(0, 6), Vector2(23, 13), Color(0.45, 0.3, 0.16), 0.0)
	DrawUtil.disc(self, Vector2(0, 4), Vector2(20, 10), Color(0.3, 0.2, 0.1), 0.0)
	for k in 5:
		DrawUtil.dot(self, Vector2(-12 + k * 6, 4 + (k % 2) * 3), 3.4, Marble.COLORS[k])
		DrawUtil.dot(self, Vector2(-13 + k * 6, 3 + (k % 2) * 3), 1.0, Color(1.6, 1.6, 1.7))
	var right := cos(aim) >= 0.0
	draw_set_transform(Vector2(0, -10), aim, Vector2(1, 1 if right else -1))
	var wood: Color = [Color(0.55, 0.36, 0.18), Color(0.5, 0.32, 0.16), Color(1.3, 1.0, 0.35)][level]
	var band: Color = [Color(0.85, 0.2, 0.2), Color(0.25, 0.5, 0.95), Color(0.3, 0.85, 0.4)][level]
	var size := 1.35 + level * 0.15
	var tip_a := Vector2(16, -9) * size
	var tip_b := Vector2(16, 9) * size
	DrawUtil.line(self, Vector2(-12, 0), Vector2(4, 0), wood, 6.0)
	DrawUtil.line(self, Vector2(4, 0), tip_a, wood, 4.0)
	DrawUtil.line(self, Vector2(4, 0), tip_b, wood, 4.0)
	# Gummiband: vor dem Schuss gespannt, danach schnellt es nach vorne
	var pouch := Vector2(lerpf(0.0, 22.0 * size, recoil), 0)
	DrawUtil.line(self, tip_a, pouch, band, 2.0)
	DrawUtil.line(self, tip_b, pouch, band, 2.0)
	DrawUtil.dot(self, pouch, 4.0, Color(0.35, 0.22, 0.12))
	if recoil < 0.3:
		DrawUtil.dot(self, pouch, 4.6, Marble.COLORS[level])
		DrawUtil.dot(self, pouch + Vector2(-1.5, -1.5), 1.3, Color(1.6, 1.6, 1.7))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Schneeballwerfer: Schneemauer mit Vorrat an Schneebällen und einer Wurfschaufel.
func _draw_snowball() -> void:
	var snow := Color(0.9, 0.93, 1.0)
	var shade := Color(0.68, 0.74, 0.88)
	# halbrunde Schneemauer aus Blöcken
	DrawUtil.disc(self, Vector2(0, 5), Vector2(25, 15), shade, 0.0)
	DrawUtil.disc(self, Vector2(0, 3), Vector2(23, 13), snow, 0.0)
	for k in 5:
		var a := PI * 0.15 + k * PI * 0.175
		var p := Vector2(cos(a) * 20.0, 3.0 + sin(a) * 11.0)
		DrawUtil.line(self, p, p * 0.75 + Vector2(0, 1), shade, 1.5)
	# Vorrat: kleine Pyramide aus Schneebällen
	for b: Vector2 in [Vector2(-12, 2), Vector2(-4, 4), Vector2(-8, -4)]:
		DrawUtil.dot(self, b, 5.0, shade)
		DrawUtil.dot(self, b + Vector2(-1, -1), 4.2, snow)
	# Wurfschaufel(n) mit Schneeball, schnellt beim Wurf vor
	var arms := 2 if level >= 2 else 1
	for k in arms:
		var base := Vector2(6, -2) + Vector2(0, k * 8.0 - (arms - 1) * 4.0)
		var arm_len := 22.0 + level * 4.0 - recoil * 8.0
		var tip := base + Vector2.from_angle(aim) * arm_len
		DrawUtil.line(self, base, tip, Color(0.4, 0.55, 0.85), 5.0)
		DrawUtil.dot(self, tip, 7.0, Color(0.3, 0.45, 0.75))
		if recoil < 0.5:
			DrawUtil.dot(self, tip, 5.0, snow)
		DrawUtil.dot(self, base, 4.5, Color(0.3, 0.32, 0.4))
	# Stufe 3: Mütze mit Bommel auf der Mauer
	if level >= 2:
		DrawUtil.dot(self, Vector2(14, -10), 4.0, Color(0.85, 0.15, 0.2))


## Föhn auf einem Ständer, dreht sich zum Ziel; beim Blasen wehen Luftschlieren.
func _draw_dryer() -> void:
	var body_col: Color = [Color(0.95, 0.45, 0.65), Color(0.35, 0.8, 0.85), Color(0.75, 0.55, 0.95)][level]
	DrawUtil.disc(self, Vector2(0, 6), Vector2(16, 7), Color(0.3, 0.3, 0.36), 0.0)
	DrawUtil.line(self, Vector2(0, 6), Vector2(0, -12), Color(0.5, 0.5, 0.56), 4.0)
	var right := cos(aim) >= 0.0
	draw_set_transform(Vector2(0, -14), aim, Vector2(1, 1 if right else -1))
	# Griff, Gehäuse, Düse
	DrawUtil.fill(self, PackedVector2Array([Vector2(-4, 4), Vector2(4, 4), Vector2(2, 20), Vector2(-6, 20)]), body_col.darkened(0.25))
	DrawUtil.dot(self, Vector2(-4, 0), 12.0, body_col)
	DrawUtil.dot(self, Vector2(-6, 0), 6.0, body_col.darkened(0.3))
	for k in 3:
		DrawUtil.line(self, Vector2(-10, -4 + k * 4), Vector2(-2, -4 + k * 4), body_col.darkened(0.45), 1.5)
	var w := 7.0 + level * 2.0
	DrawUtil.fill(self, PackedVector2Array([Vector2(4, -7), Vector2(26, -w), Vector2(26, w), Vector2(4, 7)]), body_col.lightened(0.15))
	DrawUtil.box(self, Rect2(24, -w - 1, 5, w * 2 + 2), Color(0.25, 0.25, 0.3))
	if firing:
		# Luftschlieren laufen aus der Düse
		for k in 6:
			var u := fposmod(anim_t * 3.0 + k / 6.0, 1.0)
			var y := (k - 2.5) * 5.0 * (0.4 + u)
			var x := 32.0 + u * 70.0
			DrawUtil.line(self, Vector2(x, y), Vector2(x + 14.0, y + sin(anim_t * 20.0 + k) * 2.0), Color(1.6, 1.5, 1.2, 0.85 * (1.0 - u)), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Katzenminze: Tontopf mit wippenden Blättern; ab Stufe 2 mit Blüten.
func _draw_catnip() -> void:
	DrawUtil.fill(self, PackedVector2Array([Vector2(-15, -6), Vector2(15, -6), Vector2(11, 14), Vector2(-11, 14)]), Color(0.75, 0.4, 0.25))
	DrawUtil.box(self, Rect2(-17, -10, 34, 6), Color(0.68, 0.35, 0.2))
	DrawUtil.disc(self, Vector2(0, -8), Vector2(14, 3), Color(0.3, 0.2, 0.12), 0.0)
	var leaves := 7 + level * 3
	for k in leaves:
		var a := -PI / 2.0 + (k - (leaves - 1) / 2.0) * 0.32 + sin(anim_t * 2.0 + k) * 0.08
		var leaf_len := 16.0 + (k % 3) * 5.0 + level * 3.0
		var c := Vector2(0, -8) + Vector2.from_angle(a) * leaf_len * 0.6
		DrawUtil.disc(self, c, Vector2(leaf_len * 0.5, 4.0), Color(0.25, 0.6, 0.3).lerp(Color(0.45, 0.8, 0.4), (k % 2) * 0.6), a)
	if level >= 1:
		for k in 2 + level * 2:
			var a := -PI / 2.0 + (k - level) * 0.5
			DrawUtil.dot(self, Vector2(0, -8) + Vector2.from_angle(a) * (26.0 + level * 3.0), 3.0, Color(0.75, 0.6, 1.2))
	if pulse > 0.0:
		DrawUtil.arc(self, Vector2(0, -14), 18.0 + 22.0 * (1.0 - pulse), 0.0, TAU, 20, Color(0.6, 1.6, 0.8, pulse * 0.6), 2.5)


## Seifenblasen-Maschine: Kasten mit Lüfterrad, der Ring schwenkt zum Ziel,
## dazwischen steigen kleine Blasen auf.
func _draw_bubbles() -> void:
	var box := Color(0.3, 0.55, 0.9).lerp(Color(0.95, 0.45, 0.7), level * 0.5)
	DrawUtil.box(self, Rect2(-18, -14, 36, 26), box.darkened(0.3))
	DrawUtil.box(self, Rect2(-16, -12, 32, 22), box)
	DrawUtil.dot(self, Vector2(-6, -1), 8.0, Color(0.2, 0.22, 0.3))
	for k in 3:
		var a := anim_t * 12.0 + k * TAU / 3.0
		DrawUtil.line(self, Vector2(-6, -1), Vector2(-6, -1) + Vector2.from_angle(a) * 7.0, Color(0.8, 0.85, 0.95), 2.0)
	# Ring an einem Arm
	var tip := Vector2(6, -16) + Vector2.from_angle(aim) * (18.0 - recoil * 4.0)
	DrawUtil.line(self, Vector2(6, -12), tip, Color(0.85, 0.85, 0.9), 3.0)
	DrawUtil.arc(self, tip, 7.0 + level, 0.0, TAU, 16, Color(1.6, 1.4, 0.6), 2.0)
	# aufsteigende Blasen
	for k in 3 + level:
		var u := fposmod(anim_t * 0.5 + k * 0.29, 1.0)
		var p := Vector2(sin(anim_t * 2.0 + k * 1.7) * 10.0 + (k - 1) * 6.0, -24.0 - u * 34.0)
		DrawUtil.arc(self, p, 3.0 + (k % 2) * 2.0, 0.0, TAU, 12, Color(1.2, 1.4, 1.8, 0.6 * (1.0 - u)), 1.2)


## Portal-Kanone: weisser Sockel, Kanone mit Ring an der Mündung, der sich beim
## Laden immer heller füllt. Stufe 3 hat zwei Läufe (orange und blau).
func _draw_portal() -> void:
	var white := Color(0.88, 0.9, 0.94)
	var grey := Color(0.45, 0.48, 0.56)
	DrawUtil.disc(self, Vector2(0, 6), Vector2(22, 11), grey, 0.0)
	DrawUtil.disc(self, Vector2(0, 3), Vector2(20, 9), white, 0.0)
	DrawUtil.box(self, Rect2(-6, -16, 12, 18), grey)
	var cd: float = stats()["cooldown"]
	var charge := clampf(1.0 - cooldown / cd, 0.0, 1.0)
	var barrels := 2 if level >= 2 else 1
	for k in barrels:
		var col := Color(2.6, 1.2, 0.3) if k == 0 else Color(0.5, 1.4, 2.8)
		var right := cos(aim) >= 0.0
		draw_set_transform(Vector2(0, -18 + k * 9.0 - (barrels - 1) * 4.5), aim, Vector2(1, 1 if right else -1))
		var back := -recoil * 7.0
		# Gehäuse und Lauf
		DrawUtil.fill(self, PackedVector2Array([Vector2(-12 + back, -8), Vector2(14 + back, -6), Vector2(14 + back, 6), Vector2(-12 + back, 8)]), white)
		DrawUtil.box(self, Rect2(-12 + back, -2, 26, 4), grey)
		DrawUtil.box(self, Rect2(14 + back, -4, 8 + level * 2, 8), Color(0.3, 0.32, 0.38))
		# Ring an der Mündung: lädt sich auf
		var tip := Vector2(24 + level * 2 + back, 0)
		DrawUtil.disc(self, tip, Vector2(4, 8), Color(col.r, col.g, col.b, 0.15 + charge * 0.5), 0.0)
		DrawUtil.arc(self, tip, 7.5, 0.0, TAU, 18, Color(col.r * charge, col.g * charge, col.b * charge, 0.4 + charge * 0.6), 2.0)
		# Ladeanzeige am Gehäuse
		DrawUtil.box(self, Rect2(-8 + back, -5, 16 * charge, 3), col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if charge >= 1.0:
		var pulse_a := 0.5 + sin(anim_t * 8.0) * 0.3
		DrawUtil.arc(self, Vector2(0, -16), 24.0, 0.0, TAU, 24, Color(2.6, 1.2, 0.3, pulse_a * 0.4), 1.5)


## Gong: Holzgestell mit hängendem Bronzegong, ein Schlegel schlägt zu.
## Stufe 2: rot lackiert mit Goldbeschlägen, Stufe 3: Dach mit Drachenköpfen.
func _draw_gong() -> void:
	var wood: Color = [Color(0.45, 0.28, 0.14), Color(0.62, 0.12, 0.1), Color(0.55, 0.08, 0.08)][level]
	var gold := Color(1.6, 1.15, 0.35)
	var r := 13.0 + level * 2.5
	var top := -36.0 - level * 3.0
	# Sockel und Pfosten
	DrawUtil.box(self, Rect2(-24, 4, 48, 8), wood.darkened(0.3))
	for x: float in [-20.0, 20.0]:
		DrawUtil.line(self, Vector2(x, 6), Vector2(x, top), wood, 5.0)
	DrawUtil.line(self, Vector2(-27, top), Vector2(27, top), wood, 6.0)
	if level >= 1:
		for x: float in [-27.0, 27.0]:
			DrawUtil.dot(self, Vector2(x, top), 4.0, gold)
	if level >= 2:
		# geschwungenes Dach mit Drachenköpfen an den Enden
		DrawUtil.fill(self, PackedVector2Array([Vector2(-34, top - 2), Vector2(-24, top - 12), Vector2(24, top - 12),
			Vector2(34, top - 2), Vector2(0, top - 6)]), Color(0.2, 0.18, 0.2))
		for side: float in [-1.0, 1.0]:
			DrawUtil.dot(self, Vector2(side * 34, top - 4), 4.5, Color(0.25, 0.65, 0.35))
			DrawUtil.dot(self, Vector2(side * 36, top - 5), 1.4, gold)
	# der Gong schwingt nach dem Schlag und vibriert
	var swing := sin(anim_t * 9.0) * 0.12 * pulse
	var c := Vector2(sin(swing) * 6.0, top + 6.0 + r)
	var wob := 1.0 + sin(anim_t * 40.0) * 0.04 * pulse
	DrawUtil.line(self, Vector2(-6, top), c + Vector2(-r * 0.5, -r * 0.8), Color(0.25, 0.2, 0.15), 1.5)
	DrawUtil.line(self, Vector2(6, top), c + Vector2(r * 0.5, -r * 0.8), Color(0.25, 0.2, 0.15), 1.5)
	DrawUtil.disc(self, c, Vector2(r, r) * wob, Color(0.62, 0.4, 0.14), 0.0)
	DrawUtil.disc(self, c, Vector2(r, r) * 0.84 * wob, Color(0.85, 0.6, 0.22).lerp(Color(2.2, 1.7, 0.6), pulse * 0.6), 0.0)
	DrawUtil.arc(self, c, r * 0.55, 0.0, TAU, 20, Color(0.6, 0.38, 0.12), 1.5)
	DrawUtil.dot(self, c, r * 0.22, Color(0.7, 0.46, 0.16))
	DrawUtil.arc(self, c, r * 0.7, -2.4, -1.5, 6, Color(1.8, 1.6, 1.0, 0.6), 1.5)   # Glanz
	# Schlegel: holt aus und schlägt zu
	var ang := lerpf(0.9, -0.2, recoil) if recoil > 0.0 else 0.9 - sin(anim_t * 1.5) * 0.05
	var pivot := Vector2(22, -4)
	var head := pivot + Vector2.from_angle(PI + ang) * 22.0
	DrawUtil.line(self, pivot, head, Color(0.5, 0.35, 0.2), 3.0)
	DrawUtil.dot(self, head, 5.0, Color(0.9, 0.85, 0.75))
	DrawUtil.dot(self, head, 3.0, Color(0.8, 0.2, 0.2))
	# Schallwellen kurz nach dem Schlag
	if pulse > 0.0:
		for k in 2:
			var w := (1.0 - pulse) * 30.0 + k * 9.0
			DrawUtil.arc(self, c, r + w, -0.8, 0.8, 8, Color(2.2, 1.7, 0.6, pulse * 0.7), 2.0)
			DrawUtil.arc(self, c, r + w, PI - 0.8, PI + 0.8, 8, Color(2.2, 1.7, 0.6, pulse * 0.7), 2.0)


## Popcorn-Flak: rot-weiss gestreifter Popcornwagen mit Glaskasten voller Popcorn und
## einem Lauf obendrauf. Stufe 2: zwei Läufe, Stufe 3: Leuchtschild und dickere Läufe.
func _draw_flak() -> void:
	var red := Color(0.85, 0.12, 0.12)
	var white := Color(0.95, 0.93, 0.9)
	# Wagen mit Rädern
	for x: float in [-14.0, 14.0]:
		DrawUtil.dot(self, Vector2(x, 12), 5.0, Color(0.15, 0.15, 0.18))
		DrawUtil.dot(self, Vector2(x, 12), 2.0, Color(0.7, 0.7, 0.75))
	DrawUtil.box(self, Rect2(-20, -4, 40, 14), red)
	for k in 4:
		DrawUtil.box(self, Rect2(-20 + k * 10, -4, 5, 14), white)
	# Glaskasten voller Popcorn
	DrawUtil.box(self, Rect2(-16, -24, 32, 20), Color(0.7, 0.85, 1.1, 0.35))
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for k in 14:
		DrawUtil.dot(self, Vector2(r.randf_range(-13, 13), r.randf_range(-12, -6)), r.randf_range(2.2, 3.4), Color(1.25, 1.15, 0.8))
	DrawUtil.box(self, Rect2(-18, -27, 36, 4), red.darkened(0.2))
	if level >= 2:
		DrawUtil.box(self, Rect2(-14, -38, 28, 9), Color(0.2, 0.1, 0.25))
		for k in 5:
			DrawUtil.dot(self, Vector2(-10 + k * 5, -33.5), 1.6, Color(2.4, 2.0, 0.6) if int(anim_t * 4.0 + k) % 2 == 0 else Color(0.8, 0.6, 0.3))
	# Lauf bzw. Läufe, zum Ziel gedreht, mit Rückstoss
	var barrels := 2 if level >= 1 else 1
	var base := Vector2(0, -28 - (10 if level >= 2 else 0))
	draw_set_transform(base, aim, Vector2(1, 1 if cos(aim) >= 0.0 else -1))
	for k in barrels:
		var y := (k - (barrels - 1) * 0.5) * 7.0
		var back := -recoil * 6.0
		DrawUtil.line(self, Vector2(back, y), Vector2(22 + level * 3 + back, y), Color(0.35, 0.35, 0.4), 6.0 + level)
		DrawUtil.dot(self, Vector2(22 + level * 3 + back, y), 3.5 + level * 0.5, Color(0.2, 0.2, 0.24))
		if recoil > 0.6:
			DrawUtil.dot(self, Vector2(28 + level * 3, y), 4.0, Color(2.4, 2.2, 1.4))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	DrawUtil.dot(self, base, 6.0, Color(0.45, 0.45, 0.5))


## Eingeschneit: Schneehaufen über dem Turm, schmilzt zum Schluss zusammen.
func _draw_buried() -> void:
	var k := clampf(snow_t / 0.6, 0.0, 1.0)
	var h := 30.0 * k
	DrawUtil.disc(self, Vector2(0, 6), Vector2(32, 14 + h * 0.3), Color(0.7, 0.76, 0.9), 0.0)
	DrawUtil.disc(self, Vector2(0, 2 - h * 0.5), Vector2(30, 10 + h * 0.6), Color(0.92, 0.95, 1.0), 0.0)
	DrawUtil.dot(self, Vector2(-10, -4 - h * 0.7), 9.0 * k + 2.0, Color(0.95, 0.97, 1.0))
	DrawUtil.dot(self, Vector2(9, -2 - h * 0.6), 8.0 * k + 2.0, Color(0.95, 0.97, 1.0))


func _draw_cucumber() -> void:
	var wood := Color(0.5, 0.33, 0.18)
	var dark_wood := Color(0.36, 0.23, 0.12)
	# Sockel mit Rädern
	DrawUtil.box(self, Rect2(-20, 0, 40, 10), dark_wood)
	DrawUtil.box(self, Rect2(-18, -2, 36, 8), wood)
	for x in [-14.0, 14.0]:
		DrawUtil.dot(self, Vector2(x, 11), 6.0, Color(0.25, 0.17, 0.1))
		DrawUtil.dot(self, Vector2(x, 11), 2.0, Color(0.6, 0.6, 0.62))
	# A-Gestell
	DrawUtil.line(self, Vector2(-10, 0), Vector2(0, -16), dark_wood, 4.0)
	DrawUtil.line(self, Vector2(10, 0), Vector2(0, -16), dark_wood, 4.0)
	# Wurfarm (schnellt nach dem Schuss nach vorne)
	var dir := 1.0 if cos(aim) >= 0.0 else -1.0
	var arm_angle := lerpf(-0.5, -2.2, recoil) if dir > 0.0 else lerpf(-PI + 0.5, -PI + 2.2, recoil)
	var pivot := Vector2(0, -16)
	var tip := pivot + Vector2.from_angle(arm_angle) * (24.0 + level * 3.0)
	var back := pivot - Vector2.from_angle(arm_angle) * 10.0
	DrawUtil.line(self, back, tip, wood, 5.0)
	DrawUtil.dot(self, pivot, 3.5, Color(0.6, 0.6, 0.62))
	DrawUtil.dot(self, tip, 7.0, dark_wood)
	if cooldown < 0.4:
		DrawUtil.disc(self, tip + Vector2(0, -4), Vector2(9, 4), Color(0.28, 0.62, 0.22), arm_angle)
	# Gurkenvorrat
	for k in mini(level + 1, 3):
		DrawUtil.disc(self, Vector2(-12 + k * 6, -5 - k * 2), Vector2(7, 3), Color(0.25, 0.55, 0.2), 0.3)


func _draw_chili() -> void:
	# Tontopf als Sockel
	DrawUtil.fill(self, PackedVector2Array([Vector2(-17, -2), Vector2(17, -2), Vector2(12, 18), Vector2(-12, 18)]), Color(0.62, 0.3, 0.18))
	DrawUtil.box(self, Rect2(-19, -6, 38, 7), Color(0.72, 0.36, 0.22))
	DrawUtil.disc(self, Vector2(0, -4), Vector2(15, 4), Color(0.25, 0.16, 0.1), 0.0)
	# Schote: rot -> orange (Habanero) -> dunkelrot (Carolina Reaper)
	var colors := [Color(0.88, 0.12, 0.08), Color(1.0, 0.45, 0.05), Color(0.62, 0.02, 0.06)]
	var col: Color = colors[level]
	var length := 34.0 + level * 4.0
	var pts_top := PackedVector2Array()
	var pts_bot := PackedVector2Array()
	for i in 11:
		var t := i / 10.0
		var x := -12.0 + t * length
		var bend := -sin(t * PI) * 3.0 + t * t * 4.0
		var w := lerpf(8.0 + level, 1.2, pow(t, 1.4))
		pts_top.append(Vector2(x, bend - w))
		pts_bot.append(Vector2(x, bend + w))
	pts_bot.reverse()
	var body := pts_top + pts_bot
	draw_set_transform(Vector2(0, -12), aim, Vector2.ONE)
	DrawUtil.fill(self, body, col.darkened(0.35))
	var inner := PackedVector2Array()
	for p in body:
		inner.append(p * Vector2(0.96, 0.8))
	DrawUtil.fill(self, inner, col)
	DrawUtil.line(self, Vector2(-6, -4), Vector2(12, -3), col.lightened(0.45), 2.0)  # Glanzlicht
	if level >= 2:
		for k in 3:
			DrawUtil.arc(self, Vector2(-2 + k * 8, 0), 3.0, 0.5, 2.6, 5, col.darkened(0.45), 1.2)  # Runzeln
	# Grüner Stiel hinten
	DrawUtil.disc(self, Vector2(-13, 0), Vector2(4, 7 + level), Color(0.2, 0.5, 0.15), 0.0)
	DrawUtil.line(self, Vector2(-15, 0), Vector2(-22, -4), Color(0.25, 0.55, 0.18), 3.0)
	if firing:
		DrawUtil.dot(self, Vector2(length - 12.0, 0), 5.0, Color(3.0, 1.8, 0.5))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_laser() -> void:
	DrawUtil.dot(self, Vector2(0, 4), 20, Color(0.13, 0.13, 0.18))
	DrawUtil.dot(self, Vector2(0, 2), 15, Color(0.25, 0.25, 0.32))
	DrawUtil.line(self, Vector2(0, 2), Vector2(0, -12), Color(0.4, 0.4, 0.48), 5.0)
	draw_set_transform(Vector2(0, -12), aim, Vector2.ONE)
	DrawUtil.box(self, Rect2(-8, -5, 28, 10), Color(0.18, 0.18, 0.24))
	DrawUtil.box(self, Rect2(-8, -5, 28, 3), Color(0.38, 0.38, 0.48))
	if level >= 1:
		for k in 3:
			DrawUtil.line(self, Vector2(-4 + k * 6, -9), Vector2(-4 + k * 6, 9), Color(0.5, 0.5, 0.6), 2.0)
	DrawUtil.dot(self, Vector2(20, 0), 3.5, Color(3.0, 0.4, 0.45))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if level >= 2:
		var c := Vector2(0, -38)
		DrawUtil.line(self, Vector2(0, -16), c, Color(0.6, 0.6, 0.7), 2.0)
		DrawUtil.dot(self, c, 10, Color(0.75, 0.75, 0.85))
		for k in 8:
			var a := anim_t * 2.0 + k * TAU / 8.0
			var p := c + Vector2(cos(a) * 6.5, sin(a) * 4.0)
			var h := Color.from_hsv(fmod(k / 8.0 + anim_t * 0.3, 1.0), 0.6, 1.0)
			DrawUtil.dot(self, p, 2.0, Color(h.r * 2.5, h.g * 2.5, h.b * 2.5))


## Waffeleisen: rundes rotes Belgier-Eisen, klappt beim Wurf auf.
## Stufe 2: zwei Eisen, Stufe 3: goldenes Profi-Eisen mit Dampf.
func _draw_waffle() -> void:
	if level == 1:
		_waffle_iron(Vector2(-13, 4), 0.72, 0)
		_waffle_iron(Vector2(13, 2), 0.72, 1)
	else:
		_waffle_iron(Vector2(0, 2), 1.0 + level * 0.08, 0)
	if level >= 2:
		for k in 3:
			var t := fmod(anim_t * 0.8 + k * 0.33, 1.0)
			DrawUtil.dot(self, Vector2(-10 + k * 10 + sin(anim_t * 3.0 + k) * 3.0, -22 - t * 26.0), 3.0 + t * 4.0, Color(1.6, 1.6, 1.7, 0.35 * (1.0 - t)))


func _waffle_iron(o: Vector2, sc: float, idx: int) -> void:
	var gold := level >= 2
	var shell := Color(0.95, 0.75, 0.25) if gold else Color(0.82, 0.18, 0.14)
	var dark := shell.darkened(0.4)
	var chrome := Color(0.85, 0.86, 0.9)
	var open := clampf(recoil * 1.4, 0.0, 1.0) * 0.9 + 0.05 * sin(anim_t * 2.0 + idx)
	var r := Vector2(20, 11) * sc
	# Fuss und Unterteil
	DrawUtil.disc(self, o + Vector2(0, 10) * sc, r * Vector2(0.8, 0.6), Color(0.12, 0.12, 0.14), 0.0)
	DrawUtil.disc(self, o + Vector2(0, 4) * sc, r, dark, 0.0)
	DrawUtil.disc(self, o + Vector2(0, 2) * sc, r, shell, 0.0)
	DrawUtil.stroke(self, DrawUtil.closed(DrawUtil.ellipse(o + Vector2(0, 2) * sc, r)), chrome, 1.5)
	# Glühende Platte mit Waffel darin
	DrawUtil.disc(self, o + Vector2(0, 1) * sc, r * 0.78, Color(2.0, 0.9, 0.3) if recoil > 0.3 else Color(0.95, 0.62, 0.22), 0.0)
	for k in [-1.0, 0.0, 1.0]:
		DrawUtil.line(self, o + Vector2(k * 6.0, -6) * sc, o + Vector2(k * 6.0, 8) * sc, Color(0.6, 0.35, 0.1), 1.2)
		DrawUtil.line(self, o + Vector2(-13, 1 + k * 3.5) * sc, o + Vector2(13, 1 + k * 3.5) * sc, Color(0.6, 0.35, 0.1), 1.2)
	# Deckel, hinten angeschlagen, klappt nach oben
	var lid_c := o + Vector2(0, -2 - open * 14.0) * sc
	var lid_r := Vector2(r.x, r.y * (1.0 - open * 0.55))
	DrawUtil.disc(self, lid_c + Vector2(0, 3) * sc, lid_r, dark, 0.0)
	DrawUtil.disc(self, lid_c, lid_r, shell, 0.0)
	DrawUtil.disc(self, lid_c + Vector2(-4, -2) * sc, lid_r * Vector2(0.45, 0.35), shell.lightened(0.35), 0.0)
	DrawUtil.stroke(self, DrawUtil.closed(DrawUtil.ellipse(lid_c, lid_r)), chrome, 1.5)
	# Griff
	DrawUtil.line(self, lid_c + Vector2(r.x - 2, 0), lid_c + Vector2(r.x + 12 * sc, -3 * sc), chrome, 3.0)
	DrawUtil.line(self, lid_c + Vector2(r.x + 6 * sc, -2 * sc), lid_c + Vector2(r.x + 16 * sc, -4 * sc), Color(0.1, 0.1, 0.12), 5.0 * sc)
	DrawUtil.dot(self, o + Vector2(-r.x + 4 * sc, 6 * sc), 2.0 * sc, Color(0.4, 2.4, 0.6))


## Klötzlikanone: Gatling aus Bausteinen, mit jeder Stufe mehr Läufe.
func _draw_bricks() -> void:
	var cols: Array = Brick.COLORS
	# Sockel aus Steinen
	for row in 2:
		for k in 3 - row:
			var w := 16.0
			var at := Vector2((k - (2 - row) * 0.5) * w - w / 2.0, 6.0 - row * 10.0)
			var c: Color = cols[(k + row * 2) % cols.size()]
			DrawUtil.box(self, Rect2(at, Vector2(w - 1.0, 10)), c.darkened(0.15))
			DrawUtil.box(self, Rect2(at + Vector2(0, 8), Vector2(w - 1.0, 2)), c.darkened(0.45))
			for x in [4.0, 11.0]:
				DrawUtil.dot(self, at + Vector2(x, 0), 2.2, c.lightened(0.2))
	# Drehendes Laufbündel
	var barrels := 3 + level
	var length := 28.0 + level * 4.0 - recoil * 3.0
	draw_set_transform(Vector2(0, -14), aim, Vector2.ONE)
	for k in barrels:
		var a := barrel_spin + k * TAU / barrels
		var y := sin(a) * (6.0 + level)
		var c: Color = cols[k % cols.size()]
		if cos(a) < 0.0:
			c = c.darkened(0.3)
		DrawUtil.line(self, Vector2(-6, y), Vector2(length, y), c, 4.0)
		DrawUtil.dot(self, Vector2(length, y), 2.4, Color(0.12, 0.12, 0.15))
	DrawUtil.box(self, Rect2(-10, -8 - level, 12, 16 + level * 2), cols[2])
	for x in [-7.0, -1.0]:
		DrawUtil.dot(self, Vector2(x, -8 - level), 2.2, cols[2].lightened(0.3))
	DrawUtil.box(self, Rect2(length - 9, -8 - level, 3, 16 + level * 2), Color(0.25, 0.25, 0.3))
	if recoil > 0.6:
		DrawUtil.dot(self, Vector2(length + 4, 0), 4.0, Color(2.6, 2.2, 0.8))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
