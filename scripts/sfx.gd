extends Node
## Soundsystem (Autoload "Sfx").
## Spielt kurze Effekte über einen Pool von Playern, mit zufälliger Tonhöhe und
## Mindestabstand pro Sound, damit bei vielen Gegnern keine Geräuschlawine entsteht.
## Dazu Dauerschleifen: Speedys Schnurren, der Staubsaugerroboter und die Hintergrundmusik.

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
	"upgrade": ["upgrade"],
	"laugh": ["laugh"],
	"raccoon": ["raccoon_1", "raccoon_2"],
	"squeak": ["squeak"],
	"laser": ["laser"],
	"bark": ["bark"],
	"sprinkler": ["sprinkler"],
	"shot": ["shot"],
	"explosion": ["explosion"],
}
const POOL_SIZE := 16
const PURR_SLEEP_DB := -16.0
const PURR_EAT_DB := -4.0
const MUSIC_DB := -17.0

var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _last_played := {}
var _purr: AudioStreamPlayer
var _vacuum: AudioStreamPlayer
var _vacuum_count := 0
var _music: AudioStreamPlayer
var _flame: AudioStreamPlayer
var _bees: AudioStreamPlayer
var _bees_count := 0
var _bike: AudioStreamPlayer
var _bike_count := 0
var _flame_ping := -10.0
var _flame_on := false
var muted := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for key in SOUNDS:
		var list: Array = []
		for file in SOUNDS[key]:
			list.append(load("res://assets/sounds/%s.ogg" % file))
		_streams[key] = list
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_purr = _make_loop("purr")
	_vacuum = _make_loop("vacuum")
	_music = _make_loop("lullaby")
	_flame = _make_loop("flame")
	_bees = _make_loop("bees")
	_bike = _make_loop("bike")


func _process(_delta: float) -> void:
	# Flammen-Schleife: an, solange in den letzten 0,15 s irgendein Chili-Turm gefeuert hat
	var active := Time.get_ticks_msec() / 1000.0 - _flame_ping < 0.15
	if active != _flame_on:
		_flame_on = active
		_fade(_flame, -9.0 if active else -80.0, 0.12 if active else 0.35)


## Von feuernden Chili-Türmen jedes Bild aufgerufen.
func flame_ping() -> void:
	_flame_ping = Time.get_ticks_msec() / 1000.0


# ---------------------------------------------------------------- Musik

func music_start() -> void:
	_fade(_music, MUSIC_DB, 2.0)


func music_stop() -> void:
	_fade(_music, -80.0, 1.0)


func _make_loop(file: String) -> AudioStreamPlayer:
	var stream: AudioStreamOggVorbis = load("res://assets/sounds/%s.ogg" % file).duplicate()
	stream.loop = true
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = -80.0
	add_child(p)
	return p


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


func purr_eat() -> void:
	_fade(_purr, PURR_EAT_DB, 0.6)


func purr_stop() -> void:
	_fade(_purr, -80.0, 0.6)


# ---------------------------------------------------------------- Staubsauger

func vacuum_start() -> void:
	_vacuum_count += 1
	if _vacuum_count == 1:
		_fade(_vacuum, -8.0, 1.2)


func vacuum_stop() -> void:
	_vacuum_count = maxi(0, _vacuum_count - 1)
	if _vacuum_count == 0:
		_fade(_vacuum, -80.0, 0.8)


# ---------------------------------------------------------------- Bienen

func bees_start() -> void:
	_bees_count += 1
	if _bees_count == 1:
		_fade(_bees, -10.0, 0.8)


func bees_stop() -> void:
	_bees_count = maxi(0, _bees_count - 1)
	if _bees_count == 0:
		_fade(_bees, -80.0, 0.8)


# ---------------------------------------------------------------- Indoor-Bike (Frauchen)

func bike_start() -> void:
	_bike_count += 1
	if _bike_count == 1:
		_bike.pitch_scale = 1.0
		_fade(_bike, -3.0, 0.8)


func bike_stop() -> void:
	_bike_count = maxi(0, _bike_count - 1)
	if _bike_count == 0:
		_fade(_bike, -80.0, 0.8)


## Beim Sprint dreht die Kette schneller.
func bike_speed(factor: float) -> void:
	_bike.pitch_scale = move_toward(_bike.pitch_scale, factor, 0.05)


## Beim Neustart / Game Over: alle Dauerschleifen zurücksetzen.
func reset_loops() -> void:
	_vacuum_count = 0
	_fade(_vacuum, -80.0, 0.5)
	_bees_count = 0
	_fade(_bees, -80.0, 0.5)
	_bike_count = 0
	_fade(_bike, -80.0, 0.5)


func set_muted(value: bool) -> void:
	muted = value
	AudioServer.set_bus_mute(0, muted)
