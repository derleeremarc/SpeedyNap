extends Node2D
## Hauptszene: lädt eine Karte, zeigt das Startmenü, steuert Wellen, Eingabe und Effekte.

## Wellen-Vorlagen: Liste von Gruppen [Gegnertyp, Anzahl, Abstand in Sekunden].
## "BOSS" wird beim Start der Welle durch einen zufälligen Endgegner ersetzt.
const WAVES := [
	[["mouse", 8, 0.9]],
	[["mouse", 10, 0.7], ["chicken", 2, 1.5], ["crow", 4, 1.0]],
	[["kitten", 10, 0.45], ["snail", 3, 1.5], ["crow", 6, 0.8], ["bees", 2, 2.0]],
	[["mouse", 10, 0.5], ["BOSS", 1, 1.0], ["duck", 3, 1.2], ["kitten", 8, 0.5]],
	[["raccoon", 4, 1.4], ["snail", 3, 1.2], ["mouse", 12, 0.5], ["bat", 6, 0.4], ["marmot", 3, 1.6], ["terrier", 2, 2.0], ["cow", 1, 1.0]],
	[["beaver", 3, 2.0], ["crow", 10, 0.6], ["cloud", 1, 1.0], ["cow", 1, 1.0], ["bees", 3, 1.5], ["kitten", 10, 0.4]],
	[["mouse", 12, 0.5], ["BOSS", 1, 1.0], ["raccoon", 4, 1.2], ["owl", 2, 2.0], ["bear", 1, 2.0], ["snail", 4, 1.0], ["marmot", 4, 1.2]],
	[["crow", 14, 0.5], ["chicken", 8, 0.5], ["marmot", 6, 1.0], ["raccoon", 6, 1.0], ["duck", 4, 1.0], ["cow", 2, 4.0], ["beaver", 4, 1.5], ["kitten", 12, 0.35]],
	[["snail", 5, 0.8], ["mouse", 26, 0.28], ["bat", 10, 0.3], ["terrier", 5, 1.4], ["cow", 2, 4.0], ["bees", 5, 1.0], ["raccoon", 4, 1.0]],
	[["terrier", 4, 1.2], ["BOSS", 1, 1.0], ["beaver", 5, 1.4], ["bear", 2, 2.0], ["cloud", 1, 1.0], ["crow", 10, 0.6], ["marmot", 6, 1.0]],
	[["kitten", 24, 0.25], ["duck", 6, 0.8], ["owl", 3, 1.6], ["raccoon", 10, 0.7], ["cow", 3, 3.5], ["marmot", 10, 0.6], ["bees", 6, 0.9], ["crow", 16, 0.35], ["terrier", 6, 1.0]],
	[["kitten", 12, 0.4], ["terrier", 6, 1.0], ["BOSS", 1, 1.0], ["marmot", 8, 0.7], ["bees", 6, 0.9],
		["crow", 18, 0.35], ["snail", 4, 0.8], ["raccoon", 8, 0.8], ["beaver", 4, 1.2]],
	[["snail", 8, 0.6], ["mouse", 30, 0.22], ["bat", 14, 0.25], ["chicken", 12, 0.35], ["cloud", 2, 4.0], ["owl", 3, 1.5], ["bear", 2, 1.8], ["cow", 3, 3.0], ["beaver", 6, 1.2], ["bees", 8, 0.7]],
	[["crow", 20, 0.3], ["BOSS", 1, 1.0], ["kitten", 20, 0.3], ["terrier", 8, 0.9], ["cow", 3, 3.0]],
	[["marmot", 14, 0.5], ["duck", 8, 0.6], ["raccoon", 12, 0.6], ["bear", 3, 1.5], ["snail", 8, 0.6], ["beaver", 8, 1.0], ["cow", 4, 2.5], ["bees", 8, 0.7]],
	[["mouse", 30, 0.2], ["BOSS", 1, 1.0], ["terrier", 10, 0.8], ["owl", 4, 1.2], ["crow", 20, 0.3], ["cow", 4, 2.5]],
	[["kitten", 30, 0.2], ["cloud", 2, 4.0], ["bat", 18, 0.2], ["chicken", 14, 0.3], ["snail", 10, 0.5], ["raccoon", 14, 0.5], ["cow", 5, 2.0], ["marmot", 14, 0.5],
		["bees", 10, 0.6], ["beaver", 8, 0.9]],
	[["terrier", 10, 0.7], ["BOSS", 1, 1.0], ["crow", 24, 0.25], ["bear", 3, 1.2], ["cow", 5, 2.0], ["BOSS", 1, 6.0],
		["raccoon", 12, 0.5], ["owl", 4, 1.0], ["duck", 10, 0.5], ["cloud", 2, 3.0], ["marmot", 12, 0.5], ["snail", 10, 0.5], ["bees", 10, 0.5]],
]
## Kurzes Spiel: Game.SKIPPED_BONUS vom Wert der übersprungenen Wellen gibt es als Bonus.
## Voll ausgezahlt schwimmt man in Leckerlis (auch "Schwer" wird geschenkt); ganz ohne
## reicht es nicht, denn die Gegner werden trotzdem so zäh wie in Welle 12.
## Welche Vorlagen bei welcher Spiellänge gespielt werden
const WAVE_PLANS := {
	6: [0, 2, 4, 6, 8, 11],
	12: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11],
	18: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17],
}
const BOSSES := ["robot", "postman", "mistress", "master", "doppelganger", "neighbor", "rasta", "witnesses", "kids"]
## Stufen: der erste Endgegner ist leicht, der zweite mittel, danach kommen die schweren.
const EASY_BOSSES := ["robot", "postman"]
const MEDIUM_BOSSES := ["kids", "neighbor", "rasta"]
const HARD_BOSSES := ["mistress", "master", "doppelganger", "witnesses"]
## Manche Karten bringen eigene Endgegner mit ("bosses" in Maps: mittel/schwer) - die
## kommen sicher dran - und tauschen Gegner aus ("swap", z.B. Rentiere statt Enten).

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


const DREAM_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
void fragment() {
	vec2 uv = SCREEN_UV;
	float t = TIME;
	vec2 off = vec2(sin(uv.y * 11.0 + t * 1.1), cos(uv.x * 9.0 + t * 0.8)) * 0.0038;
	off += vec2(sin((uv.x + uv.y) * 23.0 + t * 1.7), cos((uv.x - uv.y) * 19.0 - t * 1.3)) * 0.0016;
	vec3 c;
	c.r = texture(screen_tex, uv + off * 1.4).r;
	c.g = texture(screen_tex, uv + off).g;
	c.b = texture(screen_tex, uv + off * 0.6).b;
	float w = 0.5 + 0.5 * sin(t * 0.35 + uv.x * 2.5 - uv.y * 1.5);
	c *= mix(vec3(1.06, 0.94, 1.08), vec3(0.94, 1.02, 1.1), w);
	COLOR = vec4(c, 1.0);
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
			DrawUtil.disc(self, p + Vector2(0, 10), Vector2(30, 14), Color(0, 0, 0, 0.3), 0.0)
			DrawUtil.disc(self, p + Vector2(0, 8), Vector2(27, 12), Color(0.3, 0.24, 0.17, 0.85), 0.0)
			if s["tower"] != null:
				continue
			var a := 0.35 + 0.25 * sin(t * 3.0 + i)
			DrawUtil.stroke(self, DrawUtil.closed(DrawUtil.ellipse(p + Vector2(0, 8), Vector2(31, 16))), Color(1.2, 1.1, 1.6, a), 2.0)
			DrawUtil.line(self, p + Vector2(-7, 6), p + Vector2(7, 6), Color(1, 1, 1, a + 0.2), 3.0)
			DrawUtil.line(self, p + Vector2(0, -1), p + Vector2(0, 13), Color(1, 1, 1, a + 0.2), 3.0)


class SelectionLayer extends Node2D:
	var main
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		# Goldene Pfeile über Türmen, deren Upgrade man sich leisten kann
		for s in main.spots:
			var tw = s["tower"]
			if tw != null and is_instance_valid(tw) and tw.can_upgrade() and Game.treats >= tw.upgrade_cost():
				var top: Vector2 = s["pos"] + Vector2(0, -52 + sin(t * 4.0) * 4.0)
				var arrow := PackedVector2Array([top + Vector2(0, -10), top + Vector2(10, 2), top + Vector2(4, 2),
					top + Vector2(4, 10), top + Vector2(-4, 10), top + Vector2(-4, 2), top + Vector2(-10, 2)])
				DrawUtil.fill(self, arrow, Color(2.2, 1.8, 0.4))
		if main.selected_spot < 0:
			return
		var sel: Dictionary = main.spots[main.selected_spot]
		var p: Vector2 = sel["pos"]
		if sel["tower"] != null:
			var r: float = sel["tower"].stats()["range"]
			DrawUtil.dot(self, p, r, Color(1, 1, 1, 0.06))
			DrawUtil.arc(self, p, r, 0.0, TAU, 72, Color(1.0, 1.0, 1.4, 0.55), 2.0)
		var pulse := 1.0 + sin(t * 6.0) * 0.06
		DrawUtil.arc(self, p + Vector2(0, 8), 34.0 * pulse, 0.0, TAU, 40, Color(2.2, 1.8, 0.6), 3.0)


var map: Dictionary
var curve: Curve2D
var speedy_pos := Vector2.ZERO
var spots: Array = []
var selected_spot := -1
var spawn_queue: Array = []
var spawn_t := 0.0
var wave_active := false
var hp_mult := 1.0
var auto_t := -1.0
var upgrade_cycle := -1
var shake := 0.0
var hit_pulse := 0.0
var last_sleep := Game.MAX_SLEEP
var sheep_active := false
var dj_active := false
var endless_active := false
var endless_acc := 0.0
var endless_boss_t := 0.0
var endless_shown := -1

## Endlos-Phase: Gewichtung der normalen Gegner und die möglichen Endgegner
const ENDLESS_MIX := {"mouse": 3.0, "kitten": 3.0, "crow": 2.0, "raccoon": 2.0, "marmot": 2.0,
	"terrier": 1.5, "beaver": 1.5, "bees": 1.5, "snail": 1.5, "cow": 0.8,
	"chicken": 2.0, "duck": 1.5, "cloud": 0.35, "bat": 2.0, "owl": 0.8, "bear": 0.8}
var boss_bag: Array = []   ## gemischte Endgegner, damit sich keiner wiederholt, bevor alle dran waren
var template := 0          ## Vorlage der aktuellen Welle

var world: Node2D
var fx: Node2D
var speedy: Speedy
var camera: Camera2D
var view_center := Vector2(640, 360)   ## Kameramitte (siehe _fit_view)
var view_zoom := 1.0
var hud: Hud
var vignette_mat: ShaderMaterial


func _ready() -> void:
	# Karte: in der Kampagne die des Levels, sonst die zuletzt gewählte (Tests geben eine vor)
	Game.map_id = Game.pending_map if Game.pending_map != "" else Game.free_map
	if Game.campaign:
		Game.map_id = Campaign.level(Game.campaign_level)["map"]
	Game.pending_map = ""
	map = Maps.get_map(Game.map_id)
	RenderingServer.set_default_clear_color(map["clear"])
	curve = Maps.build_curve(map["path"])
	Game.path_curve = curve
	speedy_pos = map["speedy"]
	for p in map["spots"]:
		spots.append({"pos": p, "tower": null})
	_fit_view()

	_add_background()

	var spot_layer := SpotLayer.new()
	spot_layer.main = self
	spot_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(spot_layer)

	var slime := SlimeTrail.new()
	slime.curve = curve
	add_child(slime)
	Game.slime = slime
	var bricks := BrickField.new()
	add_child(bricks)
	Game.bricks = bricks
	Game.space = map.get("space", false)
	Game.xmas = map.get("xmas", false)
	Game.scarf = map.get("scarf", false)
	Game.swiss = map.get("swiss", false)
	Game.lantern = map.get("lantern", false)
	Game.facepaint = map.get("facepaint", false)
	Game.diving = map.get("diving", false)
	Game.rock = map.get("rock", false)
	Game.irish = map.get("irish", false)
	Game.tyrolean = map.get("tyrolean", false)
	Game.pirate_hat = map.get("pirate_hat", false)
	Game.musketeer = map.get("musketeer", false)
	Game.dream = map.get("dream", false)
	Game.beach = map.get("beach", false)
	Game.glacier = map.get("glacier", false)
	Game.gym = map.get("gym", false)
	Game.retro = map.get("retro", false)
	Game.carnival = map.get("carnival", false)
	Sfx.set_variant(Game.space, Game.diving, Game.dream)
	Sfx.set_music(map.get("music", "lullaby"))

	speedy = Speedy.new()
	speedy.position = speedy_pos
	speedy.bed = map["bed"]
	add_child(speedy)

	world = Node2D.new()
	world.y_sort_enabled = true
	add_child(world)

	var selection := SelectionLayer.new()
	selection.main = self
	selection.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	selection.z_index = 40
	add_child(selection)

	fx = Node2D.new()
	fx.z_index = 50
	add_child(fx)

	_add_particles(map["particles"])

	var disco := DiscoLights.new()
	disco.z_index = 44
	add_child(disco)

	camera = Camera2D.new()
	camera.position = view_center
	camera.zoom = Vector2(view_zoom, view_zoom)
	add_child(camera)

	_add_environment()
	if Game.dream:
		_add_dream_filter()
	_add_vignette()

	hud = Hud.new()
	add_child(hud)
	hud.start_wave_pressed.connect(_start_wave)
	hud.speed_pressed.connect(_toggle_speed)
	hud.sound_pressed.connect(_toggle_sound)
	hud.sheep_pressed.connect(_buy_sheep)
	hud.dj_pressed.connect(_buy_dj)
	hud.upgrades_pressed.connect(_next_upgrade)
	hud.build_pressed.connect(_on_build)
	hud.upgrade_pressed.connect(_on_upgrade)
	hud.sell_pressed.connect(_on_sell)
	hud.close_pressed.connect(_deselect)
	hud.restart_pressed.connect(_restart)
	hud.next_pressed.connect(_campaign_next)
	hud.retry_pressed.connect(_campaign_retry)
	hud.setup_map.connect(_on_setup_map)
	hud.setup_difficulty.connect(_on_setup_difficulty)
	hud.setup_language.connect(_on_setup_language)
	hud.setup_mode.connect(_on_setup_mode)
	hud.setup_privacy.connect(_on_setup_privacy)
	hud.menu_page.connect(_on_menu_page)
	hud.campaign_pick.connect(_on_campaign_pick)
	hud.loadout_play.connect(_on_loadout_play)
	hud.loadout_open.connect(func(): hud.show_loadout())
	hud.loadout_done.connect(_on_loadout_done)
	hud.abort_pressed.connect(_restart)
	hud.quit_pressed.connect(func(): get_tree().quit())

	Game.fx_layer = fx
	Game.speedy = speedy
	Game.game_over.connect(_on_game_over)
	Game.shake_requested.connect(func(a: float): shake = maxf(shake, a))
	Game.sleep_changed.connect(_on_sleep_changed)
	Game.treats_changed.connect(func(_v: int):
		_refresh_sheep()
		_refresh_upgrades())
	Game.reset()
	Sfx.reset_loops()
	Sfx.purr_sleep()
	Sfx.music_start()
	hud.set_sound(not Sfx.muted)
	hud.set_wave_button(true, 1)
	_refresh_sheep()
	_refresh_upgrades()
	if Game.show_setup:
		_show_setup()
	else:
		_start_banner()


## Der Kartenhintergrund ändert sich nie. Statt seine Tausende Formen jedes Bild neu an die
## Grafikkarte zu schicken (das macht Handys heiss), wird er einmal in ein Bild gezeichnet -
## in voller Bildschirmauflösung und mit HDR, damit Kanten und Leuchten gleich bleiben.
## Bewegte Teile (Rauch, Fahne, Laternen ...) bleiben eigene Knoten und laufen weiter.
var bg_view: SubViewport
var bg_sprite: Sprite2D

func _add_background() -> void:
	var bg: MapBackground = load(map["script"]).new()
	bg.curve = curve
	bg.spot_positions = map["spots"]
	bg.speedy_pos = speedy_pos
	if OS.get_environment("SN_NOBAKE") != "":
		add_child(bg)   # zum Vergleichen: ungebacken
		return
	bg_view = SubViewport.new()
	bg_view.use_hdr_2d = true
	bg_view.msaa_2d = get_viewport().msaa_2d
	bg_view.transparent_bg = false
	bg_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(bg_view)
	bg_view.add_child(bg)
	bg_sprite = Sprite2D.new()
	bg_sprite.centered = false
	bg_sprite.texture = bg_view.get_texture()
	add_child(bg_sprite)
	var live := Node2D.new()
	add_child(live)
	for c in bg.get_children():
		c.reparent(live, false)
	_bake_background()
	get_viewport().size_changed.connect(_bake_background)


## Manche Karten haben Bauplätze nah am oberen oder unteren Rand: dann zoomt die Kamera
## gerade so weit heraus, dass jeder Bauplatz ganz zu sehen ist (auch auf dem Handy).
func _fit_view() -> void:
	var lo := 0.0
	var hi := 720.0
	for s in spots:
		lo = minf(lo, s["pos"].y - 90.0)   # oben liegt die Anzeigeleiste
		hi = maxf(hi, s["pos"].y + 46.0)
	view_zoom = 720.0 / (hi - lo)
	view_center = Vector2(640.0, (lo + hi) / 2.0)


func _bake_background() -> void:
	if bg_view == null:
		return
	var vis := get_viewport().get_visible_rect().size
	var win := Vector2(DisplayServer.window_get_size())
	var s := clampf(maxf(win.x / vis.x, win.y / vis.y), 1.0, 4.0)
	# sichtbarer Ausschnitt um die Kamera, mit Rand fürs Bildschirmwackeln
	var area := Rect2(view_center - vis / view_zoom / 2.0, vis / view_zoom).grow(24.0)
	s = minf(s, minf(4096.0 / area.size.x, 4096.0 / area.size.y))
	bg_view.size = Vector2i((area.size * s).ceil())
	bg_view.canvas_transform = Transform2D(0.0, Vector2(s, s), 0.0, -area.position * s)
	bg_sprite.position = area.position
	bg_sprite.scale = Vector2.ONE / s
	bg_view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _add_particles(kind: String) -> void:
	var p := CPUParticles2D.new()
	p.texture = Fx.dot_texture()
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(820, 420)
	p.position = Vector2(640, 360)
	p.gravity = Vector2.ZERO
	p.spread = 180.0
	p.z_index = 45
	var col := Color(2.0, 2.4, 0.8)
	match kind:
		"fireflies":
			p.amount = 30
			p.lifetime = 7.0
			p.direction = Vector2(1, -0.3)
			p.initial_velocity_min = 5.0
			p.initial_velocity_max = 22.0
			p.scale_amount_min = 0.12
			p.scale_amount_max = 0.3
		"dust":
			col = Color(1.5, 1.25, 0.9, 0.6)
			p.amount = 40
			p.lifetime = 10.0
			p.direction = Vector2(0.3, -1)
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 8.0
			p.scale_amount_min = 0.05
			p.scale_amount_max = 0.12
		"snow":
			# Glitzer, der wie Schnee langsam herunterrieselt
			col = Color(1.8, 1.8, 2.1, 0.7)
			p.amount = 45
			p.lifetime = 12.0
			p.direction = Vector2(0.15, 1)
			p.initial_velocity_min = 8.0
			p.initial_velocity_max = 18.0
			p.scale_amount_min = 0.05
			p.scale_amount_max = 0.13
		"embers":
			# Glut und Asche vom Vulkan steigen auf
			col = Color(2.4, 1.0, 0.35, 0.8)
			p.amount = 30
			p.lifetime = 9.0
			p.direction = Vector2(-0.2, -1)
			p.initial_velocity_min = 6.0
			p.initial_velocity_max = 18.0
			p.scale_amount_min = 0.04
			p.scale_amount_max = 0.1
		"pollen":
			# Blütenstaub und kleine Falter über der Alpwiese
			col = Color(2.0, 2.0, 1.2, 0.7)
			p.amount = 35
			p.lifetime = 9.0
			p.direction = Vector2(1, -0.2)
			p.initial_velocity_min = 4.0
			p.initial_velocity_max = 14.0
			p.scale_amount_min = 0.04
			p.scale_amount_max = 0.1
		"mist":
			# feiner Nieselregen und Nebeltröpfchen
			col = Color(1.6, 1.7, 1.8, 0.45)
			p.amount = 50
			p.lifetime = 8.0
			p.direction = Vector2(0.3, 1)
			p.initial_velocity_min = 30.0
			p.initial_velocity_max = 50.0
			p.scale_amount_min = 0.03
			p.scale_amount_max = 0.07
		"confetti":
			# Konfetti und Bühnennebel-Funkeln
			col = Color(2.2, 1.4, 2.2, 0.8)
			p.amount = 45
			p.lifetime = 9.0
			p.direction = Vector2(0.2, 1)
			p.initial_velocity_min = 10.0
			p.initial_velocity_max = 24.0
			p.scale_amount_min = 0.05
			p.scale_amount_max = 0.11
			p.hue_variation_min = -0.5
			p.hue_variation_max = 0.5
		"bubbles":
			# Luftblasen steigen auf
			col = Color(1.3, 1.7, 2.2, 0.6)
			p.amount = 40
			p.lifetime = 10.0
			p.direction = Vector2(0.05, -1)
			p.initial_velocity_min = 12.0
			p.initial_velocity_max = 30.0
			p.scale_amount_min = 0.05
			p.scale_amount_max = 0.14
		"spray":
			# Gischt weht übers Deck
			col = Color(1.6, 1.9, 2.2, 0.5)
			p.amount = 40
			p.lifetime = 6.0
			p.direction = Vector2(1, 0.15)
			p.initial_velocity_min = 25.0
			p.initial_velocity_max = 55.0
			p.scale_amount_min = 0.03
			p.scale_amount_max = 0.08
		"lights":
			# goldene Lichtpunkte der Festbeleuchtung
			col = Color(2.4, 1.9, 0.9, 0.7)
			p.amount = 35
			p.lifetime = 8.0
			p.direction = Vector2(0.2, -1)
			p.initial_velocity_min = 3.0
			p.initial_velocity_max = 10.0
			p.scale_amount_min = 0.04
			p.scale_amount_max = 0.1
		"sun":
			# Sonnenglitzern über Sand und Wasser
			col = Color(2.4, 2.2, 1.4, 0.7)
			p.amount = 30
			p.lifetime = 5.0
			p.direction = Vector2(0.3, -1)
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 6.0
			p.scale_amount_min = 0.03
			p.scale_amount_max = 0.08
		"chalk":
			# Magnesia-Staub schwebt im Licht der Hallenlampen
			col = Color(1.8, 1.8, 1.8, 0.4)
			p.amount = 30
			p.lifetime = 9.0
			p.direction = Vector2(0.4, -0.3)
			p.initial_velocity_min = 3.0
			p.initial_velocity_max = 9.0
			p.scale_amount_min = 0.03
			p.scale_amount_max = 0.08
		"neon":
			# Neon-Funken in Pink und Türkis
			col = Color(1.6, 1.2, 2.4, 0.75)
			p.amount = 40
			p.lifetime = 7.0
			p.direction = Vector2(0, -1)
			p.initial_velocity_min = 6.0
			p.initial_velocity_max = 16.0
			p.scale_amount_min = 0.03
			p.scale_amount_max = 0.08
			p.hue_variation_min = -0.25
			p.hue_variation_max = 0.25
		"dream":
			# bunte Glitzerpunkte schweben langsam nach oben
			col = Color(2.0, 1.5, 2.2, 0.7)
			p.amount = 45
			p.lifetime = 9.0
			p.direction = Vector2(0.1, -1)
			p.initial_velocity_min = 4.0
			p.initial_velocity_max = 12.0
			p.scale_amount_min = 0.04
			p.scale_amount_max = 0.11
			p.hue_variation_min = -0.5
			p.hue_variation_max = 0.5
		"petals":
			# Kirschblüten rieseln herab
			col = Color(2.2, 1.3, 1.6, 0.8)
			p.amount = 40
			p.lifetime = 11.0
			p.direction = Vector2(0.4, 1)
			p.initial_velocity_min = 8.0
			p.initial_velocity_max = 20.0
			p.scale_amount_min = 0.05
			p.scale_amount_max = 0.12
		"stars":
			col = Color(1.5, 1.6, 2.2, 0.8)
			p.amount = 40
			p.lifetime = 6.0
			p.direction = Vector2(1, 0.2)
			p.initial_velocity_min = 1.0
			p.initial_velocity_max = 5.0
			p.scale_amount_min = 0.04
			p.scale_amount_max = 0.1
		_:
			col = Color(1.1, 1.3, 2.0, 0.7)
			p.amount = 30
			p.lifetime = 10.0
			p.direction = Vector2(0.2, 1)
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 7.0
			p.scale_amount_min = 0.06
			p.scale_amount_max = 0.14
	p.preprocess = p.lifetime
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(col.r, col.g, col.b, 0.0), col, Color(col.r, col.g, col.b, 0.0)])
	p.color_ramp = g
	add_child(p)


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


## Traumland: das ganze Bild (ohne Bedienoberfläche) wabert leicht, die Farben laufen
## minimal auseinander und schimmern langsam zwischen rosa und blau.
func _add_dream_filter() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = DREAM_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	rect.material = mat
	layer.add_child(rect)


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


# ---------------------------------------------------------------- Startmenü

## Startmenü: Startseite, Kampagnenkarte, Wellenmodus oder Turmwahl vor dem Spiel.
func _show_setup() -> void:
	Game.set_idle(true)
	match Game.menu_page:
		"campaign":
			hud.show_campaign_map(Game.campaign_level, Game.campaign_diff)
		"waves":
			hud.show_waves(L.t(map["name"]), Game.difficulty)
		"loadout":
			hud.show_start_loadout()
		_:
			hud.show_home()


## Wechsel zwischen den Menüseiten. Der Wellenmodus braucht seine eigene Karte im Hintergrund.
func _on_menu_page(page: String) -> void:
	Game.menu_page = page
	if page == "waves" and Game.campaign:
		Game.set_campaign(false)
		Game.wave_changed.emit(0, Game.total_waves())
		if Game.map_id != Game.free_map:
			get_tree().reload_current_scene()
			return
	_show_setup()


## Auf der Kampagnenkarte ein Level gewählt: weiter zur Turmwahl - oder gleich los,
## wenn es noch nichts zu wählen gibt.
func _on_campaign_pick(level: int, diff_index: int) -> void:
	Game.campaign_diff = diff_index
	Game.campaign_level = level
	Game.set_campaign(true)
	Game.wave_changed.emit(0, Game.total_waves())
	var choose := Game.available_towers().size() > Game.max_towers()
	Game.menu_page = "loadout" if choose else "campaign"
	if Game.map_id != Campaign.level(level)["map"]:
		Game.show_setup = choose
		get_tree().reload_current_scene()
		return
	if choose:
		_show_setup()
	else:
		_on_setup_play()


func _on_loadout_play(types: Array) -> void:
	Game.set_loadout(types)
	_on_setup_play()


func _on_setup_map(step: int) -> void:
	Game.free_map = Maps.next_id(Game.map_id, step)
	Game.save_settings()
	get_tree().reload_current_scene()


func _on_setup_difficulty(index: int) -> void:
	Game.set_difficulty(index)
	_show_setup()


func _on_setup_privacy() -> void:
	var url := "https://speedynap.sabineundmarc.ch/" + ("datenschutz/" if L.lang == "de" else "en/privacy/")
	OS.shell_open(url)


## Wellenmodus: 6, 12 oder 18 Wellen, 0 = Endlos.
func _on_setup_mode(waves: int) -> void:
	Game.endless = waves == 0
	if waves > 0:
		Game.wave_count = waves
	Game.set_campaign(false)
	Game.wave_changed.emit(0, Game.total_waves())
	_show_setup()


func _on_setup_language(code: String) -> void:
	if code == L.lang:
		return
	L.lang = code
	Game.save_settings()
	get_tree().reload_current_scene()


## Neue Turmauswahl. Schon gebaute Türme, die nicht mehr dabei sind, gibt es voll zurück
## (geht nur vor der ersten Welle).
func _on_loadout_done(types: Array) -> void:
	Game.set_loadout(types)
	for s in spots:
		var t = s["tower"]
		if t != null and is_instance_valid(t) and not Game.loadout.has(t.type_id):
			Game.add_treats(t.invested)
			Fx.float_text(t.position + Vector2(0, -30), L.t("REFUND") % t.invested, Color(2.0, 1.6, 0.4), 18)
			Fx.burst(t.position, Color(2.0, 1.6, 0.5), 20, 180.0, 0.5)
			t.queue_free()
			s["tower"] = null
	if Game.show_setup:
		_show_setup()
	else:
		_deselect()
	_refresh_upgrades()


func _on_setup_play() -> void:
	Game.show_setup = false
	Game.reset()
	_refresh_sheep()
	hud.hide_setup()
	_start_banner()


func _start_banner() -> void:
	Game.set_idle(false)
	if Game.campaign:
		hud.banner(L.t("STORY_%d" % (Game.campaign_level + 1)), Color(0.85, 0.8, 1.0), 26)
	else:
		hud.banner(L.t("BANNER_START"), Color(0.85, 0.8, 1.0), 40)


## Kampagne: nächstes Level - zuerst die Turmwahl (sofern es etwas zu wählen gibt).
func _campaign_next() -> void:
	Engine.time_scale = 1.0
	Game.campaign_level = mini(Game.campaign_level + 1, Game.playable_level())
	Game.save_settings()
	Game.show_setup = Game.available_towers().size() > Game.max_towers()
	Game.menu_page = "loadout" if Game.show_setup else "campaign"
	get_tree().reload_current_scene()


## Kampagne: dasselbe Level gleich nochmal.
func _campaign_retry() -> void:
	Engine.time_scale = 1.0
	Game.show_setup = false
	get_tree().reload_current_scene()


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

	if endless_active and not Game.over:
		_process_endless(delta)

	# Automatischer Start der nächsten Welle (Mittel/Schwer)
	if auto_t > 0.0 and not wave_active and not Game.over:
		var before := ceili(auto_t)
		auto_t -= delta
		if auto_t <= 0.0:
			auto_t = -1.0
			_start_wave()
		elif ceili(auto_t) != before:
			hud.set_wave_button(true, Game.wave + 1, ceili(auto_t))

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
	if wave_active or Game.over or Game.wave >= Game.total_waves() or Game.show_setup:
		return
	auto_t = -1.0
	Game.wave += 1
	Game.wave_changed.emit(Game.wave, Game.total_waves())
	template = _plan()[Game.wave - 1]
	hp_mult = Campaign.wave_hp(template) * float(Game.diff()["hp"])
	spawn_queue.clear()
	var first := true
	var boss_names: Array = []
	var groups: Array = Campaign.wave_groups(Game.campaign_level, Game.wave, WAVES) if Game.campaign else WAVES[template]
	groups = Campaign.scale_groups(groups, template)
	for group in groups:
		var type_id: String = group[0]
		if type_id == "BOSS":
			type_id = _next_boss()
		if Enemy.TYPES[type_id].get("boss", false):
			boss_names.append(L.t(Enemy.TYPES[type_id]["name"]))
		for i in int(group[1]):
			var delay: float = group[2]
			if i == 0:
				delay = 0.5 if first else maxf(2.0, delay)
			spawn_queue.append([type_id, delay])
		first = false
	spawn_t = spawn_queue[0][1]
	wave_active = true
	hud.set_wave_button(false, Game.wave)
	_refresh_sheep()
	if not boss_names.is_empty():
		hud.banner(L.t("BANNER_BOSS") % [Game.wave, " & ".join(boss_names)], Color(1.0, 0.5, 0.45))
	else:
		hud.banner(L.t("BANNER_WAVE") % Game.wave, Color(0.85, 0.8, 1.0))


func _plan() -> Array:
	if Game.campaign:
		return Campaign.templates(Game.campaign_level)
	return WAVE_PLANS[Game.total_waves()]


## Zufälliger Endgegner aus dem Beutel: jeder kommt einmal, bevor sich einer wiederholt.
## Erste Runde: zwei leichte, dann zwei starke, danach die übrigen gemischt.
## Ist der Beutel leer (Endlosmodus), kommen alle gemischt.
var _boss_round := 0
var bosses_seen := 0   ## so viele Endgegner sind in diesem Spiel schon gekommen

func _next_boss() -> String:
	if boss_bag.is_empty():
		if _boss_round == 0:
			var easy: Array = EASY_BOSSES.duplicate()
			var medium: Array = MEDIUM_BOSSES.duplicate()
			var hard: Array = HARD_BOSSES.duplicate()
			easy.shuffle()
			medium.shuffle()
			hard.shuffle()
			var own: Dictionary = map.get("bosses", {})
			for b in own.get("medium", []):
				medium.push_front(b)
			for b in own.get("hard", []):
				hard.push_front(b)
			var rest: Array = easy.slice(1) + medium.slice(1) + hard.slice(2)
			rest.shuffle()
			boss_bag = [easy[0], medium[0]] + hard.slice(0, 2) + rest
		else:
			boss_bag = BOSSES + _map_bosses()
			boss_bag.shuffle()
		_boss_round += 1
	return boss_bag.pop_front()


func _map_bosses() -> Array:
	var own: Dictionary = map.get("bosses", {})
	return own.get("medium", []) + own.get("hard", [])


func _spawn(type_id: String) -> void:
	type_id = map.get("swap", {}).get(type_id, type_id)
	var e := Enemy.new()
	var c := curve
	if type_id == "cloud":
		c = _flight_curve(Vector2(randf_range(-40.0, 30.0), -120.0))  # bleibt über Speedy stehen
	elif Enemy.TYPES[type_id]["flying"] and not Enemy.PATH_FLYERS.has(type_id):
		c = _flight_curve()   # Ufo, Hai und Wal ziehen dem Weg entlang
	var hp := hp_mult
	if Enemy.TYPES[type_id].get("boss", false):
		# Spätere Endgegner werden auf Mittel und Schwer immer zäher
		hp *= 1.0 + float(Game.diff()["boss_ramp"]) * mini(bosses_seen, Game.BOSS_RAMP_MAX)
		if Game.campaign:
			hp *= Campaign.boss_scale(Game.campaign_level, type_id, Game.wave)
		bosses_seen += 1
	e.setup(type_id, c, hp, float(Game.diff()["speed"]))
	if not e.boss and not endless_active:
		e.reward = maxi(1, int(round(e.reward * Campaign.reward_scale(template))))
	world.add_child(e)
	if type_id == "marmot":
		e.emerge_at(curve.get_baked_length() * randf_range(0.12, 0.6))
	match type_id:
		"doppelganger":
			Fx.float_text(Vector2(640, 170), L.t("IS_THAT_SPEEDY"), Color(1.6, 1.6, 0.6), 24, 40, 2.2)
			Game.shake(0.4)
		"robot":
			Fx.float_text(Vector2(640, 170), L.t("ROBOT_START"), Color(0.6, 1.6, 2.2), 24, 40, 2.2)
			Game.shake(0.4)
		"postman":
			Fx.float_text(Vector2(640, 170), L.t("POSTMAN_START"), Color(2.2, 1.9, 0.5), 24, 40, 2.2)
			Game.shake(0.4)
		"santa":
			Fx.float_text(Vector2(640, 170), L.t("SANTA_START"), Color(2.4, 0.9, 0.8), 24, 40, 2.2)
			Game.shake(0.4)
		"krampus":
			Fx.float_text(Vector2(640, 170), L.t("KRAMPUS_START"), Color(2.4, 0.6, 0.4), 24, 40, 2.2)
			Game.shake(0.6)
		"master":
			Game.shake(0.4)
		"mistress":
			Fx.float_text(Vector2(640, 170), L.t("MISTRESS_START"), Color(2.0, 1.2, 1.6), 24, 40, 2.2)
			Game.shake(0.4)
		"neighbor":
			Fx.float_text(Vector2(640, 170), L.t("NEIGHBOR_START"), Color(0.8, 2.0, 0.7), 24, 40, 2.2)
			Game.shake(0.4)
		"rasta":
			Fx.float_text(Vector2(640, 170), L.t("RASTA_START"), Color(2.2, 2.0, 0.4), 24, 40, 2.2)
			Game.shake(0.4)
		"witnesses":
			Fx.float_text(Vector2(640, 170), L.t("WITNESSES_START"), Color(2.2, 2.0, 1.2), 24, 40, 2.2)
			Game.shake(0.4)
		"kids":
			Fx.float_text(Vector2(640, 170), L.t("KIDS_START"), Color(2.4, 1.2, 1.8), 24, 40, 2.2)
			Game.shake(0.4)
		"skier":
			Fx.float_text(Vector2(640, 170), L.t("SKIER_START"), Color(1.0, 1.8, 2.4), 24, 40, 2.2)
			Game.shake(0.4)
		"snowcat":
			Fx.float_text(Vector2(640, 170), L.t("SNOWCAT_START"), Color(2.4, 1.3, 0.4), 24, 40, 2.2)
			Game.shake(0.6)
		"trex":
			Fx.float_text(Vector2(640, 170), L.t("TREX_START"), Color(1.4, 2.2, 0.6), 26, 40, 2.2)
			Game.shake(0.8)
		"teacher":
			Fx.float_text(Vector2(640, 170), L.t("TEACHER_START"), Color(2.2, 1.6, 1.0), 24, 40, 2.2)
			Game.shake(0.4)
		"ufo":
			Fx.float_text(Vector2(640, 170), L.t("UFO_START"), Color(0.8, 2.4, 0.9), 24, 40, 2.2)
			Game.shake(0.4)
		"alphorn":
			Fx.float_text(Vector2(640, 170), L.t("ALPHORN_START"), Color(2.2, 1.6, 1.0), 24, 40, 2.2)
			Game.shake(0.4)
		"dragon":
			Fx.float_text(Vector2(640, 170), L.t("DRAGON_START"), Color(2.4, 1.5, 0.4), 24, 40, 2.2)
			Game.shake(0.5)
		"shark":
			Fx.float_text(Vector2(640, 170), L.t("SHARK_START"), Color(1.4, 1.8, 2.4), 24, 40, 2.2)
			Game.shake(0.4)
		"whale":
			Fx.float_text(Vector2(640, 170), L.t("WHALE_START"), Color(1.4, 1.9, 2.6), 26, 40, 2.2)
			Game.shake(0.6)
		"guitarist":
			Fx.float_text(Vector2(640, 170), L.t("GUITARIST_START"), Color(2.4, 1.2, 2.0), 24, 40, 2.2)
			Game.shake(0.4)
		"drummer":
			Fx.float_text(Vector2(640, 170), L.t("DRUMMER_START"), Color(2.4, 1.6, 0.6), 24, 40, 2.2)
			Game.shake(0.5)
		"gnome":
			Fx.float_text(Vector2(640, 170), L.t("GNOME_START"), Color(1.0, 2.2, 0.8), 24, 40, 2.2)
			Game.shake(0.3)
		"horseman":
			Fx.float_text(Vector2(640, 170), L.t("HORSEMAN_START"), Color(2.4, 1.2, 0.4), 26, 40, 2.2)
			Game.shake(0.6)
		"waitress":
			Fx.float_text(Vector2(640, 170), L.t("WAITRESS_START"), Color(2.4, 2.0, 0.8), 24, 40, 2.2)
			Game.shake(0.3)
		"pirate":
			Fx.float_text(Vector2(640, 170), L.t("PIRATE_START"), Color(2.2, 2.2, 2.2), 24, 40, 2.2)
			Game.shake(0.5)
		"knight":
			Fx.float_text(Vector2(640, 170), L.t("KNIGHT_START"), Color(1.6, 1.8, 2.6), 26, 40, 2.2)
			Game.shake(0.6)
		"sandman":
			Fx.float_text(Vector2(640, 170), L.t("SANDMAN_START"), Color(1.6, 1.6, 2.4), 24, 40, 2.2)
			Game.shake(0.3)
		"crab":
			Fx.float_text(Vector2(640, 170), L.t("CRAB_START"), Color(2.4, 1.0, 0.7), 24, 40, 2.2)
			Game.shake(0.4)
		"polarbear":
			Fx.float_text(Vector2(640, 170), L.t("POLARBEAR_START"), Color(1.4, 2.0, 2.6), 26, 40, 2.2)
			Game.shake(0.6)
		"gymbro":
			Fx.float_text(Vector2(640, 170), L.t("GYMBRO_START"), Color(2.4, 0.9, 0.7), 26, 40, 2.2)
			Game.shake(0.5)
		"retrobot":
			Fx.float_text(Vector2(640, 170), L.t("RETROBOT_START"), Color(0.8, 2.2, 2.6), 24, 40, 2.2)
			Game.shake(0.4)
		"capoeira":
			Fx.float_text(Vector2(640, 170), L.t("CAPOEIRA_START"), Color(2.4, 2.0, 0.6), 24, 40, 2.2)
			Game.shake(0.4)


# ---------------------------------------------------------------- Endlos-Phase

## Nach Welle 12 im Endlosmodus: keine Wellen mehr, sondern ein stetig
## anschwellender Strom aus Gegnern und immer häufigeren Endgegnern.
func _start_endless() -> void:
	endless_active = true
	Game.endless_time = 0.0
	endless_acc = 0.0
	endless_boss_t = 25.0
	hud.set_endless(0)
	hud.banner(L.t("BANNER_ENDLESS"), Color(1.0, 0.5, 0.45), 38)
	Game.shake(0.5)
	_refresh_sheep()


func _process_endless(delta: float) -> void:
	Game.endless_time += delta
	var t := Game.endless_time
	# Zähigkeit wächst weiter: alle 25 s so viel wie eine weitere Welle
	hp_mult = (1.0 + float(Campaign.CURVE["endless_hp"]) * (Game.ENDLESS_AFTER - 1 + t / 25.0)) * float(Game.diff()["hp"])
	# Gegner pro Sekunde: startet bei 1,2 und steigt langsam (max. 7)
	var rate := minf(1.2 + t / 45.0, 7.0)
	endless_acc += rate * delta
	while endless_acc >= 1.0:
		endless_acc -= 1.0
		_spawn(_endless_pick())
	# Endgegner: anfangs alle 45 s, später alle 14 s, ab 2,5 Min. mehrere gleichzeitig
	endless_boss_t -= delta
	if endless_boss_t <= 0.0:
		endless_boss_t = maxf(14.0, 45.0 - t / 8.0)
		var count := mini(1 + int(t / 150.0), 4)
		var names: Array = []
		for i in count:
			var b: String = _next_boss()
			_spawn(b)
			names.append(L.t(Enemy.TYPES[b]["name"]))
		hud.banner(L.t("BANNER_ENDLESS_BOSS") % ", ".join(names), Color(1.0, 0.5, 0.45), 34)
	var sec := int(t)
	if sec != endless_shown:
		endless_shown = sec
		hud.set_endless(sec)


func _endless_pick() -> String:
	var total := 0.0
	for k in ENDLESS_MIX:
		total += float(ENDLESS_MIX[k])
	var r := randf() * total
	for k in ENDLESS_MIX:
		r -= float(ENDLESS_MIX[k])
		if r <= 0.0:
			return k
	return "mouse"


func _flight_curve(end_offset: Vector2 = Vector2(-30, -20)) -> Curve2D:
	var start: Vector2
	var entry: Vector2 = curve.get_point_position(0)
	if randf() < 0.75:
		# meistens von dort, wo auch der Weg beginnt: Flugbahnen sind so besser planbar
		if entry.y < 0.0:
			start = Vector2(clampf(entry.x + randf_range(-180, 180), 60, 950), -60)
		else:
			start = Vector2(-60, clampf(entry.y + randf_range(-180, 180), 60, 680))
	elif randf() < 0.5:
		start = Vector2(-60, randf_range(60, 680))
	else:
		start = Vector2(randf_range(100, 950), -60)
	var c := Curve2D.new()
	c.add_point(start, Vector2.ZERO, Vector2(randf_range(-150, 250), randf_range(-150, 200)))
	c.add_point(speedy_pos + end_offset)
	return c


func _wave_done() -> void:
	wave_active = false
	var bonus := 20 + (template + 1) * 5
	# Kurzes Spiel: ein Teil der Belohnungen der übersprungenen Vorlagen kommt als Bonus dazu
	if Game.wave < Game.total_waves():
		var next_template: int = _plan()[Game.wave]
		for skipped in range(template + 1, next_template):
			bonus += int(_template_value(skipped) * Game.SKIPPED_BONUS)
	Game.add_treats(bonus)
	if Game.wave >= Game.total_waves():
		if Game.endless:
			_start_endless()
			return
		Engine.time_scale = 1.0
		_deselect()
		speedy.snore()
		var score := Game.final_score()
		if Game.campaign:
			score.merge(Game.campaign_win(int(score["total"])), true)
		hud.show_end(true, score)
		return
	var auto: float = Game.diff()["auto"]
	if auto > 0.0:
		auto_t = auto
		hud.set_wave_button(true, Game.wave + 1, ceili(auto_t))
	else:
		hud.set_wave_button(true, Game.wave + 1)
	hud.banner(L.t("BANNER_CLEARED") % bonus, Color(1.0, 0.85, 0.4), 36)
	_refresh_sheep()


## Ungefährer Leckerli-Wert einer Wellen-Vorlage (Abschüsse + Wellenbonus).
func _template_value(index: int) -> int:
	var value := 20 + (index + 1) * 5
	for group in Campaign.scale_groups(WAVES[index], index):
		var reward: float = 160.0 if group[0] == "BOSS" else Enemy.TYPES[group[0]]["reward"] * Campaign.reward_scale(index)
		value += int(reward * int(group[1]) * 0.8)
	return value


func _refresh_sheep() -> void:
	if hud != null:
		hud.set_sheep(_sheep_available(), Game.sheep_cost())
		hud.set_dj(_dj_available(), Game.dj_cost())


## Den DJ gibt es nur, wenn Gegner unterwegs sind (sonst tanzt ja keiner), und nur einen aufs Mal.
func _dj_available() -> bool:
	return not Game.over and not Game.show_setup and not dj_active \
		and (wave_active or endless_active) and Game.treats >= Game.dj_cost()


## Platz fürs DJ-Pult in Speedys Nähe, möglichst weit weg von Weg und Bauplätzen.
func _dj_spot() -> Vector2:
	var best := speedy_pos + Vector2(-20, 150)
	var best_score := -1.0
	var pts: PackedVector2Array = curve.get_baked_points()
	for off: Vector2 in [Vector2(-20, 170), Vector2(-20, -170), Vector2(-190, 120), Vector2(-190, -120),
			Vector2(-210, 0), Vector2(-120, 190), Vector2(-120, -190), Vector2(40, 190), Vector2(40, -190),
			Vector2(-300, 60), Vector2(-300, -60), Vector2(-60, 240), Vector2(-60, -240), Vector2(30, 260)]:
		var p := speedy_pos + off
		if p.x < 80.0 or p.x > 1210.0 or p.y < 190.0 or p.y > 600.0:
			continue
		var d := 1000.0
		for s in spots:
			d = minf(d, p.distance_to(s["pos"]) * 0.7)
		for k: Vector2 in map.get("keep_free", []):
			d = minf(d, p.distance_to(k) * 0.7)
		for q in pts:
			d = minf(d, p.distance_to(q))
		if d > best_score:
			best_score = d
			best = p
	return best


func _buy_dj() -> void:
	if not _dj_available():
		return
	Game.spend(Game.dj_cost())
	Game.dj_bought += 1
	dj_active = true
	var dj := DJ.new()
	dj.z_index = 30
	add_child(dj)
	dj.start(_dj_spot())
	dj.tree_exited.connect(func():
		dj_active = false
		if is_inside_tree():
			_refresh_sheep())
	_refresh_sheep()


## Schafe gibt es jederzeit (auch während einer Welle), aber immer nur eines aufs Mal.
func _sheep_available() -> bool:
	return not Game.over and not Game.show_setup and not sheep_active \
		and Game.sleep < Game.MAX_SLEEP and Game.treats >= Game.sheep_cost()


func _buy_sheep() -> void:
	if not _sheep_available():
		return
	Game.spend(Game.sheep_cost())
	Game.sheep_bought += 1
	sheep_active = true
	var sh := Sheep.new()
	sh.z_index = 30
	add_child(sh)
	sh.start(speedy_pos, Game.sheep_bought)
	sh.tree_exited.connect(func():
		sheep_active = false
		if is_inside_tree():
			_refresh_sheep())
	_refresh_sheep()


func _on_sleep_changed(value: float) -> void:
	if value < last_sleep:
		hit_pulse = 0.35
	last_sleep = value
	_refresh_sheep()


func _on_game_over() -> void:
	wave_active = false
	endless_active = false
	auto_t = -1.0
	Engine.time_scale = 1.0
	hud.set_speed(1)
	_deselect()
	world.process_mode = Node.PROCESS_MODE_DISABLED
	Sfx.music_stop()
	Sfx.reset_loops()
	speedy.wake_up()
	Game.shake(1.0)
	await get_tree().create_timer(1.6).timeout
	hud.show_end(false, Game.final_score())


## Zurück ins Menü: Kampagne auf die Karte, Wellenmodus in sein Menü.
func _restart() -> void:
	Engine.time_scale = 1.0
	Game.show_setup = true
	Game.menu_page = "campaign" if Game.campaign else "waves"
	Game.pending_map = ""
	get_tree().reload_current_scene()


func _toggle_speed() -> void:
	# mit dem Test-Cheat geht es bis x5
	var top := 5.0 if Game.cheat else 2.0
	Engine.time_scale = Engine.time_scale + 1.0 if Engine.time_scale < top - 0.5 else 1.0
	hud.set_speed(Engine.time_scale)


func _toggle_sound() -> void:
	Sfx.set_muted(not Sfx.muted)
	hud.set_sound(not Sfx.muted)
	Game.save_settings()


# ---------------------------------------------------------------- Upgrades

func _affordable_upgrades() -> Array:
	var list: Array = []
	for i in spots.size():
		var t = spots[i]["tower"]
		if t != null and is_instance_valid(t) and t.can_upgrade() and Game.treats >= t.upgrade_cost():
			list.append(i)
	return list


func _refresh_upgrades() -> void:
	if hud != null:
		hud.set_upgrades(_affordable_upgrades().size())


## Upgrade-Knopf: springt reihum zum nächsten Turm, den man sich leisten kann.
func _next_upgrade() -> void:
	var list := _affordable_upgrades()
	if list.is_empty():
		return
	var pick: int = list[0]
	for i in list:
		if i > upgrade_cycle:
			pick = i
			break
	upgrade_cycle = pick
	selected_spot = pick
	hud.show_tower_menu(spots[pick]["tower"])


# ---------------------------------------------------------------- Eingabe & Bauen

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_tap(get_global_mouse_position())


func _on_tap(p: Vector2) -> void:
	if Game.over or Game.show_setup:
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
		hud.show_build_menu(Game.wave == 0 and not wave_active)
	else:
		hud.show_tower_menu(t)


func _deselect() -> void:
	selected_spot = -1
	hud.hide_menu()


func _on_build(type_id: String) -> void:
	if selected_spot < 0 or spots[selected_spot]["tower"] != null or not Game.loadout.has(type_id):
		return
	var cost: int = Tower.TYPES[type_id]["levels"][0]["cost"]
	var pos: Vector2 = spots[selected_spot]["pos"]
	if not Game.spend(cost):
		Fx.float_text(pos + Vector2(0, -40), L.t("TOO_POOR"), Color(2.0, 0.6, 0.5), 20)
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
	_refresh_upgrades()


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
	_refresh_upgrades()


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
	_refresh_upgrades()
