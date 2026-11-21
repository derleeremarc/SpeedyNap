extends Node
## Globaler Spielzustand (Autoload "Game"): Leckerlis, Schlaf, Wellen, Schwierigkeit,
## Karte, Punkte und gespeicherte Einstellungen.

signal treats_changed(value: int)
signal sleep_changed(value: float)
signal wave_changed(wave: int, total: int)
signal game_over
signal shake_requested(amount: float)

const MAX_SLEEP := 100.0
const TOTAL_WAVES := 12
const SHEEP_SLEEP := 20.0
const SETTINGS_PATH := "user://settings.cfg"

## Schwierigkeitsstufen. "auto" = Sekunden bis zur nächsten Welle (0 = manuell).
const DIFFICULTIES := [
	{"key": "EASY", "hp": 0.75, "speed": 0.95, "treats": 200, "auto": 0.0, "mult": 1.0},
	{"key": "MEDIUM", "hp": 1.0, "speed": 1.0, "treats": 200, "auto": 10.0, "mult": 1.5},
	{"key": "HARD", "hp": 1.4, "speed": 1.08, "treats": 200, "auto": 5.0, "mult": 2.0},
]

var treats := 0
var sleep := MAX_SLEEP
var wave := 0
var over := false
var sheep_bought := 0
var kills := 0
var kill_points := 0

var difficulty := 0
var map_id := ""
var pending_map := ""      ## beim nächsten Laden diese Karte statt einer zufälligen
var show_setup := true     ## Startmenü anzeigen (neues Spiel)
var highscores := [0, 0, 0, 0, 0, 0]   ## 0-2: 12 Wellen, 3-5: Endlos (je Schwierigkeit)
var endless := false       ## Endlosmodus gewählt
var endless_time := 0.0    ## überlebte Sekunden in der Endlos-Phase
var persist := true        ## false in automatischen Tests: nichts speichern

var fx_layer: Node2D
var speedy = null
var path_curve: Curve2D


func _ready() -> void:
	load_settings()


func diff() -> Dictionary:
	return DIFFICULTIES[difficulty]


func reset() -> void:
	treats = int(diff()["treats"])
	sleep = MAX_SLEEP
	wave = 0
	over = false
	sheep_bought = 0
	kills = 0
	kill_points = 0
	endless_time = 0.0
	Engine.time_scale = 1.0
	treats_changed.emit(treats)
	sleep_changed.emit(sleep)
	wave_changed.emit(wave, TOTAL_WAVES)


func set_difficulty(index: int) -> void:
	difficulty = clampi(index, 0, DIFFICULTIES.size() - 1)
	treats = int(diff()["treats"])
	treats_changed.emit(treats)
	save_settings()


func add_treats(amount: int) -> void:
	treats += amount
	treats_changed.emit(treats)


func spend(amount: int) -> bool:
	if treats < amount:
		return false
	treats -= amount
	treats_changed.emit(treats)
	return true


func register_kill(points: int) -> void:
	kills += 1
	kill_points += points


## Stört Speedys Schlaf. Bei 0 wacht er auf -> Game Over.
func disturb(amount: float) -> void:
	if over:
		return
	sleep = maxf(0.0, sleep - amount)
	sleep_changed.emit(sleep)
	if sleep <= 0.0:
		over = true
		game_over.emit()


## Schafe gibt es auch während der Wellen, auch sie werden teurer.
func sheep_cost() -> int:
	return 50 + sheep_bought * 25


## Speedy schläft wieder tiefer (z.B. nach Nassfutter).
func restore(amount: float) -> void:
	if over:
		return
	sleep = minf(MAX_SLEEP, sleep + amount)
	sleep_changed.emit(sleep)


func shake(amount: float) -> void:
	shake_requested.emit(amount)


# ---------------------------------------------------------------- Punkte

## Punkteabrechnung am Spielende. Gibt die Einzelposten und das Total zurück
## und speichert einen neuen Rekord.
func final_score() -> Dictionary:
	var treat_pts := treats * 2
	var sleep_pts := int(round(sleep)) * 20
	var endless_pts := int(endless_time) * 10
	var base := kill_points + treat_pts + sleep_pts + endless_pts
	var total := int(round(base * float(diff()["mult"])))
	var record := total > int(highscores[record_index()])
	if record:
		highscores[record_index()] = total
		save_settings()
	return {
		"kills": kills, "kill_pts": kill_points,
		"treats": treats, "treat_pts": treat_pts,
		"sleep": int(round(sleep)), "sleep_pts": sleep_pts,
		"mult": float(diff()["mult"]), "total": total, "record": record,
		"endless": endless, "endless_time": int(endless_time), "endless_pts": endless_pts,
	}


## Rekord-Platz: je Schwierigkeit, getrennt für 12 Wellen und Endlos.
func record_index() -> int:
	return difficulty + (3 if endless else 0)


static func format_time(seconds: int) -> String:
	return "%d:%02d" % [seconds / 60, seconds % 60]


# ---------------------------------------------------------------- Einstellungen

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var ok := cfg.load(SETTINGS_PATH) == OK
	L.lang = cfg.get_value("game", "lang", L.system_lang()) if ok else L.system_lang()
	difficulty = int(cfg.get_value("game", "difficulty", 0)) if ok else 0
	highscores = cfg.get_value("game", "highscores", [0, 0, 0]) if ok else [0, 0, 0]
	while highscores.size() < 6:
		highscores.append(0)
	endless = bool(cfg.get_value("game", "endless", false)) if ok else false
	Sfx.set_muted(bool(cfg.get_value("game", "muted", false)) if ok else false)


func save_settings() -> void:
	if not persist:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("game", "lang", L.lang)
	cfg.set_value("game", "difficulty", difficulty)
	cfg.set_value("game", "highscores", highscores)
	cfg.set_value("game", "endless", endless)
	cfg.set_value("game", "muted", Sfx.muted)
	cfg.save(SETTINGS_PATH)
