extends Node
## Soundsystem (Autoload "Sfx").
## Spielt kurze Effekte über einen Pool von Playern, mit zufälliger Tonhöhe und
## Mindestabstand pro Sound, damit bei vielen Gegnern keine Geräuschlawine entsteht.
## Dazu Dauerschleifen (Schnurren, Staubsauger, Rasenmäher ...) und die Hintergrundmusik.
## Auf dem Mond werden alle Effekte durch "Weltraum"-Varianten ersetzt (assets/sounds/space/),
## unter Wasser durch dumpfe "Unterwasser"-Varianten (assets/sounds/water/),
## im Traumland durch leiernde, schwebende "Traum"-Varianten (assets/sounds/dream/).

const SOUNDS := {
	"meow": ["meow_1", "meow_2", "meow_3"],
	"speedy_meow": ["speedy_meow"],
	"raccoon_laugh": ["raccoon_laugh_1", "raccoon_laugh_2", "raccoon_laugh_3"],
	"munch": ["munch"],
	"slap": ["slap"],
	"sheep": ["sheep"],
	"boing": ["boing"],
	"marmot": ["marmot_1", "marmot_2", "marmot_3"],
	"gnaw": ["gnaw_1"],
	"bonk": ["bonk"],
	"bad_kitty": ["bad_kitty"],
	"snore": ["snore_1", "snore_2"],
	"crow": ["crow_1", "crow_2", "crow_3"],
	"build": ["build"],
	"upgrade_1": ["upgrade_1"],
	"upgrade_2": ["upgrade_2"],
	"swap": ["swap"],
	"bricks": ["bricks_1", "bricks_2"],
	"chicken": ["chicken"],
	"duck": ["duck"],
	"thunder": ["thunder_1", "thunder_2", "thunder_3"],
	"laugh": ["laugh"],
	"raccoon": ["raccoon_1", "raccoon_2"],
	"squeak": ["squeak"],
	"laser": ["laser"],
	"bark": ["bark"],
	"sprinkler": ["sprinkler"],
	"shot": ["shot"],
	"explosion": ["explosion"],
	"moo": ["moo"],
	"moo_angry": ["moo_angry"],
	"waffle": ["waffle"],
	"slime": ["slime_1", "slime_2", "slime_3"],
	"hey": ["hey"],
	"erwachet": ["erwachet"],
	"holy": ["holy"],
	"kids_scream": ["kids_scream"],
	"doorbell": ["doorbell"],
	"santa_intro": ["santa_intro"],
	"krampus": ["krampus_1", "krampus_2", "krampus_3"],
	"skier_yeah": ["skier_yeah"],
	"trex": ["trex"],
	"ptero": ["ptero"],
	"telefono": ["telefono"],
	"snowball_throw": ["snowball_throw"],
	"snowball_hit": ["snowball_hit"],
	"bubbles": ["bubbles"],
	"catnip": ["catnip"],
	"portal": ["portal"],
	"bat": ["bat"],
	"owl": ["owl_1", "owl_2"],
	"gong": ["gong"],
	"alphorn": ["alphorn_1", "alphorn_2"],
	"bear": ["bear"],
	"clownfish": ["clownfish"],
	"parrotfish": ["parrotfish"],
	"splash": ["splash"],
	"whale": ["whale"],
	"riff": ["riff"],
	"guitar_yeah": ["guitar_yeah"],
	"panda": ["panda"],
	"popcorn": ["popcorn_1", "popcorn_2", "popcorn_3"],
	"gnome": ["gnome_1", "gnome_2"],
	"neigh": ["neigh"],
	"snort": ["snort"],
	"krug": ["krug"],
	"jo_freili": ["jo_freili_1", "jo_freili_2"],
	"arrr": ["arrr"],
	"sword": ["sword_1", "sword_2"],
	"king": ["king"],
	"marble": ["marble"],
	"tower_off": ["tower_off"],
	"tower_select": ["tower_select"],
	"map_select": ["map_select"],
	"marble_hit": ["marble_hit_1", "marble_hit_2"],
	"tractor": ["tractor"],
	"pig": ["pig"],
	"sandman": ["sandman"],
	"crab": ["crab_1", "crab_2"],
	"penguin": ["penguin_1", "penguin_2"],
	"polarbear": ["polarbear"],
	"gymbro": ["gymbro"],
	"retrobot": ["retrobot"],
	"capoeira": ["capoeira_1", "capoeira_2"],
}
## Dauerschleifen: Lautstärke, wenn sie laufen. Mehrere gleiche Quellen teilen sich eine Schleife.
const LOOPS := {"vacuum": -8.0, "bees": -10.0, "bike": -3.0, "lawnmower": -9.0, "giggle": -6.0, "rain": -12.0, "scooter": -9.0, "reindeer": -15.0, "sleigh": -11.0, "ski": -12.0, "snowcat": -10.0, "ufo": -10.0, "dragon": -9.0, "shark": -9.0, "drums": -8.0, "angler": -12.0, "gallop": -8.0}
const MUSIC_TRACKS := {"lullaby": "lullaby", "city": "music_city", "moon": "music_moon", "xmas": "music_xmas", "mountain": "music_mountain", "dino": "music_dino",
	"alp": "music_alp", "china": "music_china", "rock": "music_rock", "ocean": "music_ocean", "ireland": "music_ireland",
	"oktoberfest": "music_oktoberfest", "pirates": "music_pirates", "castle": "music_castle", "dream": "music_dream",
	"beach": "music_beach", "glacier": "music_glacier", "gym": "music_gym", "retro": "music_retro", "carnival": "music_carnival"}
const POOL_SIZE := 16
const PURR_SLEEP_DB := -16.0
const MUSIC_DB := -17.0
const REGGAE_DB := -9.0
const DJ_DB := -3.0   ## der DJ übertönt alles (die Datei ist ohnehin lauter abgemischt)
const DJ_BPM := 120.0

var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _last_played := {}
var _purr: AudioStreamPlayer
var _loops := {}          ## name -> AudioStreamPlayer
var _loop_count := {}     ## name -> Anzahl aktiver Quellen
var _music: AudioStreamPlayer
var _music_track := ""
var _music_on := false
var _reggae: AudioStreamPlayer
var _reggae_count := 0
var _dj: AudioStreamPlayer
var _dj_on := false
var _flame: AudioStreamPlayer
var _flame_ping := -10.0
var _flame_on := false
var _dryer: AudioStreamPlayer
var _dryer_ping := -10.0
var _dryer_on := false
var space := false
var water := false
var dream := false
var muted := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_purr = _make_loop("purr")
	_flame = _make_loop("flame")
	_dryer = _make_loop("dryer")
	for key in LOOPS:
		_loops[key] = _make_loop(key)
		_loop_count[key] = 0
	_music = _make_loop("lullaby")
	_music_track = "lullaby"
	_reggae = _make_loop("reggae")
	_dj = _make_loop("dj")
	_load_effects()


func _process(_delta: float) -> void:
	# Flammen-Schleife: an, solange in den letzten 0,15 s irgendein Chili-Turm gefeuert hat
	var active := Time.get_ticks_msec() / 1000.0 - _flame_ping < 0.15
	if active != _flame_on:
		_flame_on = active
		_fade(_flame, -9.0 if active else -80.0, 0.12 if active else 0.35)
	# Föhn genauso: läuft, solange irgendein Föhn bläst
	var blowing := Time.get_ticks_msec() / 1000.0 - _dryer_ping < 0.15
	if blowing != _dryer_on:
		_dryer_on = blowing
		_fade(_dryer, -12.0 if blowing else -80.0, 0.15 if blowing else 0.4)


## Von feuernden Chili-Türmen jedes Bild aufgerufen.
func flame_ping() -> void:
	_flame_ping = Time.get_ticks_msec() / 1000.0


## Von blasenden Föhns jedes Bild aufgerufen.
func dryer_ping() -> void:
	_dryer_ping = Time.get_ticks_msec() / 1000.0


# ---------------------------------------------------------------- Weltraum

func _path(file: String) -> String:
	var dir := "space" if space else ("water" if water else ("dream" if dream else ""))
	if dir != "" and ResourceLoader.exists("res://assets/sounds/%s/%s.ogg" % [dir, file]):
		return "res://assets/sounds/%s/%s.ogg" % [dir, file]
	return "res://assets/sounds/%s.ogg" % file


func _load_effects() -> void:
	for key in SOUNDS:
		var list: Array = []
		for file in SOUNDS[key]:
			list.append(load(_path(file)))
		_streams[key] = list


## Mond-Karte: alle Effekte und Dauerschleifen mit Weltraum-Hall.
func set_space(on: bool) -> void:
	set_variant(on, water, dream)


## Klangfarbe aller Effekte: Weltraum (Mond), Unterwasser (Meeresgrund), Traum oder normal.
func set_variant(space_on: bool, water_on: bool, dream_on: bool = false) -> void:
	if space_on == space and water_on == water and dream_on == dream:
		return
	space = space_on
	water = water_on and not space_on
	dream = dream_on and not space_on and not water_on
	_load_effects()
	_set_loop_stream(_purr, "purr")
	_set_loop_stream(_flame, "flame")
	_set_loop_stream(_dryer, "dryer")
	for key in _loops:
		_set_loop_stream(_loops[key], key)


func _loop_stream(file: String) -> AudioStreamOggVorbis:
	var stream: AudioStreamOggVorbis = load(_path(file)).duplicate()
	stream.loop = true
	return stream


func _set_loop_stream(p: AudioStreamPlayer, file: String) -> void:
	var was_playing := p.playing
	p.stream = _loop_stream(file)
	if was_playing:
		p.play()


func _make_loop(file: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = _loop_stream(file)
	p.volume_db = -80.0
	add_child(p)
	return p


# ---------------------------------------------------------------- Musik

## Wählt die Hintergrundmusik der Karte ("lullaby", "city", "moon").
func set_music(track: String) -> void:
	if track == _music_track or not MUSIC_TRACKS.has(track):
		return
	_music_track = track
	_music.stop()
	var stream: AudioStreamOggVorbis = load("res://assets/sounds/%s.ogg" % MUSIC_TRACKS[track]).duplicate()
	stream.loop = true
	_music.stream = stream
	_music.volume_db = -80.0


func music_start() -> void:
	_music_on = true
	if _reggae_count == 0 and not _dj_on:
		_fade(_music, MUSIC_DB, 2.0)


func music_stop() -> void:
	_music_on = false
	_fade(_music, -80.0, 1.0)


## Der Trailrunner bringt seine eigene Musik mit: Reggae statt Hintergrundmusik.
func reggae_start() -> void:
	_reggae_count += 1
	if _reggae_count == 1 and not _dj_on:
		_fade(_music, -80.0, 0.6)
		_fade(_reggae, REGGAE_DB, 0.8)


func reggae_stop() -> void:
	_reggae_count = maxi(0, _reggae_count - 1)
	if _reggae_count == 0 and not _dj_on:
		_fade(_reggae, -80.0, 1.2)
		if _music_on:
			_fade(_music, MUSIC_DB, 2.0)


## Der DJ legt auf: seine Musik übertönt alles andere (auch den Reggae).
func dj_start() -> void:
	_dj_on = true
	_fade(_music, -80.0, 0.4)
	_fade(_reggae, -80.0, 0.4)
	_dj.stop()
	_dj.volume_db = DJ_DB
	_dj.play()


func dj_stop() -> void:
	if not _dj_on:
		return
	_dj_on = false
	_fade(_dj, -80.0, 0.8)
	if _reggae_count > 0:
		_fade(_reggae, REGGAE_DB, 1.0)
	elif _music_on:
		_fade(_music, MUSIC_DB, 2.0)


## Taktschläge seit Beginn des DJ-Stücks (zum Tanzen im Takt).
func dj_beat() -> float:
	if _dj.playing:
		return _dj.get_playback_position() * DJ_BPM / 60.0
	return Time.get_ticks_msec() / 1000.0 * DJ_BPM / 60.0


## Spielt einen Effekt. min_gap = Mindestabstand in Sekunden zum letzten gleichen Sound.
func play(key: String, volume_db: float = 0.0, pitch: float = 1.0, pitch_var: float = 0.08, min_gap: float = 0.05) -> void:
	if not _streams.has(key):
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last_played.get(key, -100.0)) < min_gap:
		return
	_last_played[key] = now
	var p := _free_player()
	p.stream = _streams[key].pick_random()
	p.volume_db = volume_db
	p.pitch_scale = maxf(0.1, pitch * randf_range(1.0 - pitch_var, 1.0 + pitch_var))
	p.play()


func _free_player() -> AudioStreamPlayer:
	for p in _pool:
		if not p.playing:
			return p
	# Alle belegt: den ältesten (ersten) wiederverwenden
	var p: AudioStreamPlayer = _pool.pop_front()
	_pool.append(p)
	return p


func _fade(p: AudioStreamPlayer, target_db: float, duration: float) -> void:
	if not p.playing and target_db > -60.0:
		p.play()
	if p.has_meta("fade_tween"):
		var old: Tween = p.get_meta("fade_tween")
		if old != null and old.is_valid():
			old.kill()
	var tw := p.create_tween()
	p.set_meta("fade_tween", tw)
	tw.tween_property(p, "volume_db", target_db, duration)
	if target_db <= -60.0:
		tw.tween_callback(p.stop)


# ---------------------------------------------------------------- Schnurren

func purr_sleep() -> void:
	_fade(_purr, PURR_SLEEP_DB, 1.5)


func purr_stop() -> void:
	_fade(_purr, -80.0, 0.6)


# ---------------------------------------------------------------- Dauerschleifen

func loop_start(key: String) -> void:
	_loop_count[key] = int(_loop_count[key]) + 1
	if _loop_count[key] == 1:
		_loops[key].pitch_scale = 1.0
		_fade(_loops[key], LOOPS[key], 0.8)


func loop_stop(key: String) -> void:
	_loop_count[key] = maxi(0, int(_loop_count[key]) - 1)
	if _loop_count[key] == 0:
		_fade(_loops[key], -80.0, 0.8)


func vacuum_start() -> void: loop_start("vacuum")
func vacuum_stop() -> void: loop_stop("vacuum")
func bees_start() -> void: loop_start("bees")
func bees_stop() -> void: loop_stop("bees")
func bike_start() -> void: loop_start("bike")
func bike_stop() -> void: loop_stop("bike")


## Beim Sprint dreht die Kette schneller.
func bike_speed(factor: float) -> void:
	_loops["bike"].pitch_scale = move_toward(_loops["bike"].pitch_scale, factor, 0.05)


## Beim Neustart / Game Over: alle Dauerschleifen zurücksetzen.
func reset_loops() -> void:
	for key in _loops:
		_loop_count[key] = 0
		_fade(_loops[key], -80.0, 0.5)
	if _reggae_count > 0:
		_reggae_count = 0
		_fade(_reggae, -80.0, 0.8)
	if _dj_on:
		_dj_on = false
		_fade(_dj, -80.0, 0.5)


## Zählerstand einer Schleife (für Tests).
func loop_count(key: String) -> int:
	return int(_loop_count.get(key, 0))


func set_muted(value: bool) -> void:
	muted = value
	AudioServer.set_bus_mute(0, muted)
