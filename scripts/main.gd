extends Node2D
## Hauptszene: baut das Level auf, steuert Wellen, Eingabe und Effekte.

const PATH_POINTS := [
	Vector2(-220, 140), Vector2(250, 140), Vector2(250, 560), Vector2(560, 560),
	Vector2(560, 200), Vector2(880, 200), Vector2(880, 480), Vector2(1095, 480),
]
const SPOT_POSITIONS := [
	Vector2(150, 230), Vector2(340, 300), Vector2(160, 420), Vector2(405, 470),
	Vector2(470, 330), Vector2(650, 110), Vector2(720, 300), Vector2(650, 430),
	Vector2(790, 380), Vector2(980, 300), Vector2(960, 590), Vector2(1000, 120),
]
const SPEEDY_POS := Vector2(1165, 462)

## Jede Welle: Liste von Gruppen [Gegnertyp, Anzahl, Abstand in Sekunden]
const WAVES := [
	[["mouse", 8, 0.9]],
	[["mouse", 10, 0.7], ["crow", 4, 1.0]],
	[["kitten", 10, 0.45], ["crow", 6, 0.8]],
	[["raccoon", 4, 1.4], ["mouse", 12, 0.5], ["terrier", 2, 2.0]],
	[["mouse", 10, 0.5], ["robot", 1, 1.0], ["kitten", 8, 0.5]],
	[["crow", 14, 0.5], ["raccoon", 6, 1.0], ["kitten", 12, 0.35]],
	[["mouse", 26, 0.28], ["terrier", 5, 1.4], ["raccoon", 4, 1.0]],
	[["terrier", 8, 1.2], ["crow", 16, 0.4], ["raccoon", 8, 0.8]],
	[["kitten", 24, 0.25], ["raccoon", 10, 0.7], ["crow", 16, 0.35], ["terrier", 6, 1.0]],
	[["kitten", 12, 0.4], ["terrier", 6, 1.0], ["doppelganger", 1, 1.0], ["crow", 18, 0.35], ["raccoon", 8, 0.8]],
]

const VIGNETTE_SHADER := """
shader_type canvas_item;
uniform float intensity = 0.4;
uniform vec4 tint : source_color = vec4(0.05, 0.0, 0.15, 1.0);
void fragment() {
	vec2 uv = UV - vec2(0.5);
	uv.x *= 1.5;
	float d = length(uv);
	float wobble = 0.03 * sin(TIME * 1.3 + atan(uv.y, uv.x) * 3.0);
	float v = smoothstep(0.5 + wobble, 1.05, d);
	COLOR = vec4(tint.rgb, clamp(v * intensity, 0.0, 1.0));
}
"""


class SpotLayer extends Node2D:
	var main
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		for i in main.spots.size():
			var s: Dictionary = main.spots[i]
			var p: Vector2 = s["pos"]
			draw_colored_polygon(DrawUtil.ellipse(p + Vector2(0, 10), Vector2(30, 14)), Color(0.22, 0.17, 0.12))
			draw_colored_polygon(DrawUtil.ellipse(p + Vector2(0, 8), Vector2(27, 12)), Color(0.3, 0.24, 0.17))
			if s["tower"] != null:
				continue
			var a := 0.35 + 0.25 * sin(t * 3.0 + i)
			draw_polyline(DrawUtil.closed(DrawUtil.ellipse(p + Vector2(0, 8), Vector2(31, 16))), Color(1.2, 1.1, 1.6, a), 2.0, true)
			draw_line(p + Vector2(-7, 6), p + Vector2(7, 6), Color(1, 1, 1, a + 0.2), 3.0, true)
			draw_line(p + Vector2(0, -1), p + Vector2(0, 13), Color(1, 1, 1, a + 0.2), 3.0, true)


class SelectionLayer extends Node2D:
	var main
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		if main.selected_spot < 0:
			return
		var s: Dictionary = main.spots[main.selected_spot]
		var p: Vector2 = s["pos"]
		if s["tower"] != null:
			var r: float = s["tower"].stats()["range"]
			draw_circle(p, r, Color(1, 1, 1, 0.06), true, -1.0, true)
			draw_arc(p, r, 0.0, TAU, 72, Color(1.0, 1.0, 1.4, 0.55), 2.0, true)
		var pulse := 1.0 + sin(t * 6.0) * 0.06
		draw_arc(p + Vector2(0, 8), 34.0 * pulse, 0.0, TAU, 40, Color(2.2, 1.8, 0.6), 3.0, true)


var curve: Curve2D
var spots: Array = []
var selected_spot := -1
var spawn_queue: Array = []
var spawn_t := 0.0
var wave_active := false
var hp_mult := 1.0
var shake := 0.0
var hit_pulse := 0.0
var last_sleep := Game.MAX_SLEEP

var world: Node2D
var fx: Node2D
var speedy: Speedy
var camera: Camera2D
var hud: Hud
var vignette_mat: ShaderMaterial


func _ready() -> void:
	curve = _build_curve()
	Game.path_curve = curve
	for p in SPOT_POSITIONS:
		spots.append({"pos": p, "tower": null})

	var garden := Garden.new()
	garden.curve = curve
	garden.spot_positions = SPOT_POSITIONS
	add_child(garden)

	var spot_layer := SpotLayer.new()
	spot_layer.main = self
	add_child(spot_layer)

	speedy = Speedy.new()
	speedy.position = SPEEDY_POS
	add_child(speedy)

	world = Node2D.new()
	world.y_sort_enabled = true
	add_child(world)

	var selection := SelectionLayer.new()
	selection.main = self
	selection.z_index = 40
	add_child(selection)

	fx = Node2D.new()
	fx.z_index = 50
	add_child(fx)

	_add_fireflies()

	camera = Camera2D.new()
	camera.position = Vector2(640, 360)
	add_child(camera)

	_add_environment()
	_add_vignette()

	hud = Hud.new()
	add_child(hud)
	hud.start_wave_pressed.connect(_start_wave)
	hud.speed_pressed.connect(_toggle_speed)
	hud.sound_pressed.connect(_toggle_sound)
	hud.food_pressed.connect(_buy_food)
	hud.build_pressed.connect(_on_build)
	hud.upgrade_pressed.connect(_on_upgrade)
	hud.sell_pressed.connect(_on_sell)
	hud.close_pressed.connect(_deselect)
	hud.restart_pressed.connect(_restart)

	Game.fx_layer = fx
	Game.speedy = speedy
	Game.game_over.connect(_on_game_over)
	Game.shake_requested.connect(func(a: float): shake = maxf(shake, a))
	Game.sleep_changed.connect(_on_sleep_changed)
	Game.treats_changed.connect(func(_v: int): _refresh_food())
	Game.reset()
	Sfx.reset_loops()
	Sfx.purr_sleep()
	Sfx.music_start()
	hud.set_sound(not Sfx.muted)
	hud.set_wave_button(true, 1)
	_refresh_food()
	hud.banner("Psst... Speedy schläft.", Color(0.85, 0.8, 1.0), 40)


func _build_curve() -> Curve2D:
	var c := Curve2D.new()
	var r := 60.0
	c.add_point(PATH_POINTS[0])
	for i in range(1, PATH_POINTS.size() - 1):
		var p: Vector2 = PATH_POINTS[i]
		var prev: Vector2 = PATH_POINTS[i - 1]
		var next: Vector2 = PATH_POINTS[i + 1]
		var din := (p - prev).normalized()
		var dout := (next - p).normalized()
		c.add_point(p - din * r, Vector2.ZERO, din * r * 0.55)
		c.add_point(p + dout * r, -dout * r * 0.55, Vector2.ZERO)
	c.add_point(PATH_POINTS[PATH_POINTS.size() - 1])
	return c


func _add_fireflies() -> void:
	var ff := CPUParticles2D.new()
	ff.texture = Fx.dot_texture()
	ff.amount = 30
	ff.lifetime = 7.0
	ff.preprocess = 7.0
	ff.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	ff.emission_rect_extents = Vector2(820, 420)
	ff.position = Vector2(640, 360)
	ff.gravity = Vector2.ZERO
	ff.direction = Vector2(1, -0.3)
	ff.spread = 180.0
	ff.initial_velocity_min = 5.0
	ff.initial_velocity_max = 22.0
	ff.scale_amount_min = 0.12
	ff.scale_amount_max = 0.3
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(2.0, 2.4, 0.8, 0.0), Color(2.0, 2.4, 0.8, 1.0), Color(2.0, 2.4, 0.8, 0.0)])
	ff.color_ramp = g
	ff.z_index = 45
	add_child(ff)


func _add_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_strength = 1.0
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.set_glow_level(1, 1.0)
	env.set_glow_level(2, 1.0)
	env.set_glow_level(3, 1.0)
	env.set_glow_level(4, 0.6)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func _add_vignette() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = VIGNETTE_SHADER
	vignette_mat = ShaderMaterial.new()
	vignette_mat.shader = sh
	rect.material = vignette_mat
	layer.add_child(rect)


# ---------------------------------------------------------------- Ablauf

func _process(delta: float) -> void:
	if wave_active and not Game.over:
		spawn_t -= delta
		while spawn_t <= 0.0 and not spawn_queue.is_empty():
			var entry: Array = spawn_queue.pop_front()
			_spawn(entry[0])
			if not spawn_queue.is_empty():
				spawn_t += float(spawn_queue[0][1])
		if spawn_queue.is_empty() and get_tree().get_nodes_in_group("enemies").is_empty():
			_wave_done()

	# Bildschirmwackeln (unabhängig vom Spieltempo)
	var real_delta := delta / maxf(Engine.time_scale, 0.01)
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 14.0
	shake = move_toward(shake, 0.0, real_delta * 2.5)

	# Traum-Vignette: je unruhiger Speedy schläft, desto röter
	hit_pulse = move_toward(hit_pulse, 0.0, real_delta * 1.5)
	var unrest := 1.0 - Game.sleep / Game.MAX_SLEEP
	vignette_mat.set_shader_parameter("intensity", 0.25 + unrest * 0.55 + hit_pulse)
	vignette_mat.set_shader_parameter("tint", Color(0.05, 0.0, 0.15).lerp(Color(0.4, 0.0, 0.05), clampf(unrest + hit_pulse, 0.0, 1.0)))


func _start_wave() -> void:
	if wave_active or Game.over or Game.wave >= Game.TOTAL_WAVES:
		return
	Game.wave += 1
	Game.wave_changed.emit(Game.wave, Game.TOTAL_WAVES)
	hp_mult = 1.0 + 0.15 * (Game.wave - 1)
	spawn_queue.clear()
	var first := true
	for group in WAVES[Game.wave - 1]:
		for i in int(group[1]):
			var delay: float = group[2]
			if i == 0:
				delay = 0.5 if first else 2.0
			spawn_queue.append([group[0], delay])
		first = false
	spawn_t = spawn_queue[0][1]
	wave_active = true
	hud.set_wave_button(false, Game.wave)
	_refresh_food()
	var boss_name := ""
	for group in WAVES[Game.wave - 1]:
		if Enemy.TYPES[group[0]].get("boss", false):
			boss_name = Enemy.TYPES[group[0]]["name"]
	if boss_name != "":
		hud.banner("Welle %d - ENDGEGNER: %s!" % [Game.wave, boss_name], Color(1.0, 0.5, 0.45))
	else:
		hud.banner("Welle %d" % Game.wave, Color(0.85, 0.8, 1.0))


func _spawn(type_id: String) -> void:
	var e := Enemy.new()
	var c := curve
	if Enemy.TYPES[type_id]["flying"]:
		c = _flight_curve()
	e.setup(type_id, c, hp_mult)
	world.add_child(e)
	match type_id:
		"doppelganger":
			Fx.float_text(Vector2(300, 90), "Ist das... Speedy?!", Color(1.6, 1.6, 0.6), 24, 40, 2.2)
			Game.shake(0.4)
		"robot":
			Fx.float_text(Vector2(300, 90), "*piep* Reinigung gestartet.", Color(0.6, 1.6, 2.2), 24, 40, 2.2)
			Game.shake(0.4)


func _flight_curve() -> Curve2D:
	var start: Vector2
	if randf() < 0.5:
		start = Vector2(-60, randf_range(60, 680))
	else:
		start = Vector2(randf_range(100, 950), -60)
	var c := Curve2D.new()
	c.add_point(start, Vector2.ZERO, Vector2(randf_range(-150, 250), randf_range(-150, 200)))
	c.add_point(SPEEDY_POS + Vector2(-30, -20))
	return c


func _wave_done() -> void:
	wave_active = false
	var bonus := 20 + Game.wave * 5
	Game.add_treats(bonus)
	if Game.wave >= Game.TOTAL_WAVES:
		Engine.time_scale = 1.0
		_deselect()
		speedy.snore()
		hud.show_end(true)
		return
	hud.set_wave_button(true, Game.wave + 1)
	hud.banner("Welle geschafft!  +%d Leckerlis" % bonus, Color(1.0, 0.85, 0.4), 36)
	_refresh_food()


func _food_available() -> bool:
	return not wave_active and not Game.over and not speedy.eating \
		and Game.sleep < Game.MAX_SLEEP and Game.treats >= Game.food_cost()


func _refresh_food() -> void:
	if hud != null:
		hud.set_food(_food_available(), Game.food_cost())


func _buy_food() -> void:
	if not _food_available():
		return
	Game.spend(Game.food_cost())
	Game.food_bought += 1
	speedy.eat(Game.FOOD_SLEEP)
	_refresh_food()
	await get_tree().create_timer(3.6).timeout
	_refresh_food()


func _on_sleep_changed(value: float) -> void:
	if value < last_sleep:
		hit_pulse = 0.35
	last_sleep = value
	_refresh_food()


func _on_game_over() -> void:
	wave_active = false
	Engine.time_scale = 1.0
	hud.set_speed(1)
	_deselect()
	world.process_mode = Node.PROCESS_MODE_DISABLED
	Sfx.music_stop()
	Sfx.reset_loops()
	speedy.wake_up()
	Game.shake(1.0)
	await get_tree().create_timer(1.6).timeout
	hud.show_end(false)


func _restart() -> void:
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()


func _toggle_speed() -> void:
	Engine.time_scale = 2.0 if Engine.time_scale < 1.5 else 1.0
	hud.set_speed(Engine.time_scale)


# ---------------------------------------------------------------- Eingabe & Bauen

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_tap(get_global_mouse_position())


func _on_tap(p: Vector2) -> void:
	if Game.over:
		return
	var best := -1
	var best_d := 48.0
	for i in spots.size():
		var d := p.distance_to(spots[i]["pos"])
		if d < best_d:
			best = i
			best_d = d
	if best == -1:
		_deselect()
		return
	selected_spot = best
	var t = spots[best]["tower"]
	if t == null:
		hud.show_build_menu()
	else:
		hud.show_tower_menu(t)


func _deselect() -> void:
	selected_spot = -1
	hud.hide_menu()


func _on_build(type_id: String) -> void:
	if selected_spot < 0 or spots[selected_spot]["tower"] != null:
		return
	var cost: int = Tower.TYPES[type_id]["levels"][0]["cost"]
	var pos: Vector2 = spots[selected_spot]["pos"]
	if not Game.spend(cost):
		Fx.float_text(pos + Vector2(0, -40), "Zu wenig Leckerlis!", Color(2.0, 0.6, 0.5), 20)
		return
	var t := Tower.new()
	t.setup(type_id)
	t.position = pos
	world.add_child(t)
	spots[selected_spot]["tower"] = t
	Sfx.play("build", -4.0, 1.0, 0.08, 0.0)
	Fx.burst(pos, Color(1.6, 1.4, 0.9), 26, 200.0, 0.5)
	Fx.ring(pos, Color(1.6, 1.4, 1.0), 60.0, 0.4, 4.0)
	hud.show_tower_menu(t)


func _on_upgrade() -> void:
	if selected_spot < 0:
		return
	var t: Tower = spots[selected_spot]["tower"]
	if t == null or not t.can_upgrade():
		return
	if not Game.spend(t.upgrade_cost()):
		return
	t.upgrade()
	hud.show_tower_menu(t)


func _on_sell() -> void:
	if selected_spot < 0:
		return
	var t: Tower = spots[selected_spot]["tower"]
	if t == null:
		return
	Game.add_treats(t.sell_value())
	Sfx.play("build", -8.0, 0.75, 0.05, 0.0)
	Fx.burst(t.position, Color(2.0, 1.6, 0.5), 20, 180.0, 0.5)
	Fx.float_text(t.position + Vector2(0, -30), "+%d" % t.sell_value(), Color(2.0, 1.6, 0.4), 20)
	t.queue_free()
	spots[selected_spot]["tower"] = null
	_deselect()


func _toggle_sound() -> void:
	Sfx.set_muted(not Sfx.muted)
	hud.set_sound(not Sfx.muted)
