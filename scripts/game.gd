extends Node
## Globaler Spielzustand (Autoload "Game"): Leckerlis, Schlaf, Wellen, Schwierigkeit,
## Karte, Punkte und gespeicherte Einstellungen.

signal treats_changed(value: int)
signal sleep_changed(value: float)
signal wave_changed(wave: int, total: int)
signal game_over
signal shake_requested(amount: float)
signal tuning_changed   ## eine Test-Konfiguration wurde geladen (oder ist fehlgeschlagen)

const MAX_SLEEP := 100.0
const WAVE_COUNTS := [6, 12, 18]   ## wählbare Spiellängen
const ENDLESS_AFTER := 12            ## Endlosmodus beginnt nach so vielen Wellen
# Die folgenden Werte sind Variablen, damit Test-Einstellungen (Tuning) sie ändern können.
var SHEEP_SLEEP := 20.0
var DJ_TIME := 15.0     ## so lange legt der DJ auf (echte Sekunden, auch bei doppeltem Tempo)
var DJ_SLOW := 0.4      ## Gegner kommen beim Tanzen kaum voran (40 % Tempo)
var SHEEP_COST := 50
var SHEEP_COST_STEP := 25
var DJ_COST := 100
var DJ_COST_STEP := 50
var SKIPPED_BONUS := 0.6   ## kurzes Spiel: Anteil am Wert der übersprungenen Wellen als Bonus
var SELL_REFUND := 0.7     ## so viel vom Bezahlten gibt es beim Verkaufen zurück
const SETTINGS_PATH := "user://settings.cfg"

## Schwierigkeitsstufen. "auto" = Sekunden bis zur nächsten Welle (0 = manuell).
## "boss_ramp": jeder weitere Endgegner im Spiel hat so viel mehr Leben (bis BOSS_RAMP_MAX Stufen).
var DIFFICULTIES := [
	{"key": "EASY", "hp": 0.8, "speed": 0.95, "treats": 200, "auto": 0.0, "mult": 1.0, "boss_ramp": 0.0},
	{"key": "MEDIUM", "hp": 1.22, "speed": 1.0, "treats": 200, "auto": 10.0, "mult": 1.5, "boss_ramp": 0.1},
	{"key": "HARD", "hp": 1.65, "speed": 1.08, "treats": 200, "auto": 5.0, "mult": 2.0, "boss_ramp": 0.15},
	{"key": "EXTREME", "hp": 2.1, "speed": 1.14, "treats": 200, "auto": 4.0, "mult": 3.0, "boss_ramp": 0.2},
]
const EXTREME := 3   ## erst sichtbar, wenn auf Schwer UNLOCK_LEVELS Level geschafft sind
## So viele Kampagnen-Level auf einer Stufe schalten die nächste Stufe frei (fest, damit es
## auch passt, wenn weitere Level dazukommen).
const UNLOCK_LEVELS := 10
var BOSS_RAMP_MAX := 5
## Kampagne auf Mittel und Schwer: so viel zäher und schneller als auf Leicht
var CAMPAIGN_HP := [1.0, 1.4, 1.85, 2.35]
var CAMPAIGN_SPEED := [1.0, 1.02, 1.06, 1.1]
## Wird erhöht, wenn sich die Punkteberechnung ändert: dann starten alle Rekorde neu.
const SCORE_VERSION := 2
const RECORD_SLOTS := 4   ## 12 Wellen, Endlos, 6 Wellen, 18 Wellen
## Alle Türme; pro Spiel dürfen nur MAX_TOWER_TYPES davon mitgenommen werden.
const ALL_TOWERS := ["yarn", "snowball", "sprinkler", "cucumber", "chili", "laser", "waffle", "bricks", "dryer", "catnip", "bubbles", "portal", "gong", "flak", "marbles"]
const MAX_TOWER_TYPES := 5
const DEFAULT_LOADOUT := ["yarn", "sprinkler", "cucumber", "laser", "bricks"]

var treats := 0
var sleep := MAX_SLEEP
var wave := 0
var over := false
var sheep_bought := 0
var dj_bought := 0
var disco_level := 0.0   ## 0..1: wie stark gerade Disco ist (DJ legt auf)
var kills := 0
var kill_points := 0

var difficulty := 0
var map_id := ""
var pending_map := ""      ## beim nächsten Laden diese Karte (Tests)
var free_map := "garden"   ## zuletzt gewählte Karte im Wellenmodus
var show_setup := true     ## Startmenü anzeigen (neues Spiel)
var menu_page := "home"    ## welche Menüseite: home, campaign, waves, loadout
var highscores: Array = []   ## je Spiellänge und Schwierigkeit, siehe record_index()
var endless := false       ## Endlosmodus gewählt
var wave_count := 12       ## Anzahl Wellen (6, 12, 18), im Endlosmodus immer 12
var loadout: Array = DEFAULT_LOADOUT.duplicate()   ## die gewählten Türme
var bricks = null          ## liegende Steine der Klötzlikanone (BrickField)
var slime = null           ## Schleimspur der Schnecken (SlimeTrail)
var space := false         ## Mond-Karte: Weltraumhauben für alle
var xmas := false          ## Weihnachtsstube: Nikolausmützen für alle
var scarf := false         ## Berg: Schals für alle
var swiss := false         ## Alp: alle tragen ein Schweizerfähnchen
var lantern := false       ## China: alle tragen eine rote Laterne
var facepaint := false     ## Rockkonzert: alle sind wie Rockstars geschminkt
var diving := false        ## Meeresgrund: alle tragen eine Taucherhaube, alles klingt nach Wasser
var rock := false          ## Rockkonzert: das Schaf ist schwarz
var irish := false         ## Irland: grüne Hüte mit Kleeblatt
var tyrolean := false      ## Oktoberfest: Tirolerhut mit Gamsbart
var pirate_hat := false    ## Piratenschiff: schwarzer Dreispitz
var musketeer := false     ## Burg: Musketierhut mit Federbusch
var dream := false         ## Traumland: Schlafmützen für alle, alles verzerrt und verträumt
var beach := false         ## Strand: Bucket Cap und Sonnenbrille
var glacier := false       ## Gletscher: dicke Wollmütze mit Bommel
var gym := false           ## Gym: Frottee-Stirnband
var retro := false         ## 80er-Sci-Fi: bunte Visor-Brille
var carnival := false      ## Karneval: Federschmuck mit Pailletten
var endless_time := 0.0    ## überlebte Sekunden in der Endlos-Phase
var campaign := false      ## Kampagne statt freiem Spiel
var campaign_level := 0    ## gewähltes Level (0 = erstes)
var campaign_done := 0     ## so viele Level sind auf irgendeiner Stufe geschafft (schaltet Türme frei)
var campaign_diff := 0     ## Schwierigkeit in der Kampagne
var campaign_progress: Array = [0, 0, 0, 0]   ## je Schwierigkeit: so viele Level sind geschafft (der Reihe nach)
var campaign_scores: Array = [[], [], [], []]  ## je Schwierigkeit und Level: beste Punktzahl eines Siegs
var diff_open := 0         ## höchste Stufe, die einmal freigeschaltet wurde (bleibt offen, auch wenn neue Kampagnen-Level dazukommen)
var player_id := ""        ## zufällige Kennung für die Weltrangliste (nur wenn man mitmacht)
var board_optin := false   ## bei der Weltrangliste mitmachen
var board_name := ""       ## Name in der Weltrangliste
var free_loadout: Array = DEFAULT_LOADOUT.duplicate()   ## Turmauswahl im freien Spiel
var campaign_loadout: Array = []                        ## Turmauswahl in der Kampagne
var persist := true        ## false in automatischen Tests: nichts speichern
var cheat := false         ## Test-Cheat (?unlock im Browser, lokal im Editor): Tempo bis x5
var tuning_note := ""      ## Hinweis auf die aktive Test-Konfiguration (wird immer angezeigt)
const TUNING_STORAGE := "speedynap_tuning"   ## localStorage-Eintrag des Tuners ("cfg=local")
const TUNING_LOCAL := "user://tuning.json"  ## lokale Test-Konfiguration (nur im Editor)

var fx_layer: Node2D
var speedy = null
var path_curve: Curve2D


func _ready() -> void:
	load_settings()
	set_idle(false)
	_web_cheat()
	_local_tuning()


## Test-Cheat nur in der Webversion: Seite mit "?unlock" aufrufen, dann sind alle Level auf
## allen Stufen (inkl. Extrem) und alle Türme freigeschaltet. Bestwerte bleiben erhalten.
func _web_cheat() -> void:
	if not OS.has_feature("web"):
		return
	# ohne eval(): die Sicherheitsrichtlinie (CSP) des Servers verbietet eval
	var loc = JavaScriptBridge.get_interface("location")
	if loc == null:
		return
	var query := str(loc.search)
	if not query.contains("unlock"):
		return
	cheat = true
	unlock_all()
	var cfg := _query_param(query, "cfg")
	if cfg == "":
		return
	if cfg == "local":
		# vom Tuner auf derselben Seite im Browser abgelegt
		var store = JavaScriptBridge.get_interface("localStorage")
		var text = store.getItem(TUNING_STORAGE) if store != null else null
		if text == null:
			_tuning_failed("local", "nichts im Browser gespeichert")
		else:
			_use_tuning(str(text), "")
		return
	# vom Server: /tuning/<name>.json
	var safe := ""
	for ch in cfg:
		if ch.is_valid_identifier() or ch.is_valid_int() or ch == "-":
			safe += ch
	var url := str(loc.origin) + "/tuning/" + safe + ".json?t=" + str(Time.get_ticks_usec())
	var req := HTTPRequest.new()
	add_child(req)
	req.request_completed.connect(func(result: int, code: int, _h, body: PackedByteArray):
		req.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code != 200:
			_tuning_failed(safe, "nicht gefunden (%d)" % code)
		else:
			_use_tuning(body.get_string_from_utf8(), safe))
	req.request(url)


## Lokal (Editor oder Tests): Konfiguration aus SN_TUNING oder user://tuning.json.
func _local_tuning() -> void:
	if OS.has_feature("web"):
		return
	var path := OS.get_environment("SN_TUNING")
	if path == "" and OS.has_feature("editor"):
		cheat = true
		if FileAccess.file_exists(TUNING_LOCAL):
			path = TUNING_LOCAL
	if path == "":
		return
	var text := FileAccess.get_file_as_string(path)
	if text == "":
		_tuning_failed(path.get_file(), "Datei nicht lesbar")
		return
	_use_tuning(text, "")


func _use_tuning(text: String, fallback_name: String) -> void:
	var cfg = JSON.parse_string(text)
	if not cfg is Dictionary:
		_tuning_failed(fallback_name, "keine gültige Konfiguration")
		return
	var config_name := str(cfg.get("name", fallback_name))
	Tuning.apply(cfg, config_name if config_name != "" else "Test")
	# mit geänderten Werten nichts speichern und nichts an die Rangliste schicken
	persist = false
	tuning_note = "TEST-KONFIG: " + Tuning.active_name + "  ·  nichts wird gespeichert"
	print("Test-Konfiguration aktiv: ", Tuning.active_name)
	tuning_changed.emit()


func _tuning_failed(config_name: String, why: String) -> void:
	tuning_note = "Test-Konfig \"%s\": %s" % [config_name, why]
	push_warning(tuning_note)
	tuning_changed.emit()


static func _query_param(query: String, key: String) -> String:
	for part in query.trim_prefix("?").split("&"):
		var kv := part.split("=", true, 1)
		if kv[0] == key and kv.size() > 1:
			return kv[1].uri_decode()
	return ""


func unlock_all() -> void:
	var n := Campaign.count()
	campaign_done = n
	campaign_progress = [n, n, n, n]
	diff_open = EXTREME
	sync_loadout()
	save_settings()


## Handys und Tablets mit 90/120-Hz-Bildschirm würden doppelt so oft zeichnen wie nötig:
## im Spiel höchstens 60 Bilder pro Sekunde, in Menüs und Pause 30 (schont Akku, wird nicht heiss).
func set_idle(idle: bool) -> void:
	if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"):
		Engine.max_fps = 30 if idle else 60


## Alle Gegner, einmal pro Bild abgefragt (statt in jedem Turm neu). Wer inzwischen besiegt
## ist, steht noch drin - deshalb prüfen die Türme ohnehin "dead" bzw. is_targetable().
var _enemy_cache: Array = []
var _enemy_frame := -1

func enemies() -> Array:
	var f := Engine.get_process_frames()
	if f != _enemy_frame:
		_enemy_frame = f
		_enemy_cache = get_tree().get_nodes_in_group("enemies")
	return _enemy_cache


func diff() -> Dictionary:
	if campaign:
		# Die Kampagne wird von Level zu Level schwieriger; Mittel und Schwer legen noch etwas drauf
		var lv := Campaign.level(campaign_level)
		var base: Dictionary = DIFFICULTIES[campaign_diff]
		return {"key": base["key"], "hp": float(lv["hp"]) * CAMPAIGN_HP[campaign_diff],
			"speed": float(lv["speed"]) * CAMPAIGN_SPEED[campaign_diff], "treats": base["treats"],
			"auto": base["auto"], "mult": base["mult"], "boss_ramp": 0.0}
	return DIFFICULTIES[difficulty]


## Gewählte Schwierigkeit im aktuellen Modus.
func current_difficulty() -> int:
	return campaign_diff if campaign else difficulty


## Ist diese Schwierigkeit schon freigeschaltet? In der Kampagne müssen auf der vorherigen
## Stufe UNLOCK_LEVELS Level geschafft sein; Extrem gibt es (auch im freien Spiel) erst,
## wenn das auf Schwer gelungen ist.
func diff_unlocked(d: int, in_campaign: bool = campaign) -> bool:
	if d <= 0 or d <= diff_open:
		return true
	if d == EXTREME or in_campaign:
		return unlocks_next(d - 1) or (in_campaign and progress_of(d) > 0)
	return true


## Schaltet der Fortschritt auf dieser Stufe die nächste frei?
func unlocks_next(d: int) -> bool:
	return progress_of(d) >= mini(UNLOCK_LEVELS, Campaign.count())


## So viele Schwierigkeits-Knöpfe werden gezeigt (Extrem bleibt versteckt bis freigeschaltet).
func visible_difficulties() -> int:
	return DIFFICULTIES.size() if diff_unlocked(EXTREME, false) else EXTREME


func progress_of(d: int) -> int:
	return int(campaign_progress[d]) if d < campaign_progress.size() else 0


## Ganze Kampagne auf dieser Stufe geschafft?
func campaign_cleared(d: int) -> bool:
	return progress_of(d) >= Campaign.count()


## Beste Punktzahl eines Levels auf einer Stufe (0 = noch nicht geschafft).
func level_score(level_index: int, d: int = campaign_diff) -> int:
	var list: Array = campaign_scores[d]
	return int(list[level_index]) if level_index < list.size() else 0


## Kampagnen-Total einer Stufe: Summe der besten Punkte aller Level.
func campaign_total(d: int = campaign_diff) -> int:
	var sum := 0
	for v in campaign_scores[d]:
		sum += int(v)
	return sum


## Türme, die man gerade wählen kann (Kampagne: nur die freigeschalteten).
func available_towers() -> Array:
	if campaign:
		var open := Campaign.unlocked_towers(campaign_done)
		return ALL_TOWERS.filter(func(t): return open.has(t))
	return ALL_TOWERS


## Höchstens so viele Türme pro Spiel.
func max_towers() -> int:
	return mini(MAX_TOWER_TYPES, available_towers().size())


## Kampagne an/aus: die passende Turmauswahl laden.
func set_campaign(on: bool) -> void:
	campaign = on
	if on:
		endless = false
		campaign_level = clampi(campaign_level, 0, playable_level())
	sync_loadout()
	save_settings()


## Bis zu diesem Level darf man spielen (das nächste auf dieser Stufe ungeschaffte).
func playable_level(d: int = campaign_diff) -> int:
	return mini(progress_of(d), Campaign.count() - 1)


## Neue Turmauswahl übernehmen (und für den richtigen Modus merken).
func set_loadout(types: Array) -> void:
	loadout = ALL_TOWERS.filter(func(t): return types.has(t))
	if campaign:
		campaign_loadout = loadout.duplicate()
	else:
		free_loadout = loadout.duplicate()
	save_settings()


func sync_loadout() -> void:
	if campaign:
		loadout = complete_loadout(campaign_loadout.filter(func(t): return available_towers().has(t)))
		campaign_loadout = loadout.duplicate()
	else:
		loadout = free_loadout.duplicate()


## Level geschafft: Punkte merken und das nächste freischalten. Gibt zurück:
## unlocked (neue Türme), level_record (neuer Level-Bestwert), campaign_total,
## new_diff (eben freigeschaltete Schwierigkeit, -1 = keine).
func campaign_win(total: int) -> Dictionary:
	var d := campaign_diff
	var list: Array = campaign_scores[d]
	while list.size() < Campaign.count():
		list.append(0)
	var level_record := total > int(list[campaign_level])
	if level_record:
		list[campaign_level] = total
	var new_diff := -1
	if campaign_level >= progress_of(d):
		campaign_progress[d] = campaign_level + 1
		if unlocks_next(d) and d + 1 < DIFFICULTIES.size() and d + 1 > diff_open:
			new_diff = d + 1
			diff_open = d + 1
	var reward: Array = Campaign.level(campaign_level)["reward"]
	var first_time := campaign_level >= campaign_done
	if first_time:
		campaign_done = campaign_level + 1
		sync_loadout()   # solange noch Platz ist, kommen die neuen Türme gleich dazu
	save_settings()
	return {"unlocked": reward.duplicate() if first_time else [], "level_record": level_record,
		"campaign_total": campaign_total(d), "new_diff": new_diff}


func reset() -> void:
	treats = int(diff()["treats"])
	sleep = MAX_SLEEP
	wave = 0
	over = false
	sheep_bought = 0
	dj_bought = 0
	disco_level = 0.0
	kills = 0
	kill_points = 0
	endless_time = 0.0
	Engine.time_scale = 1.0
	treats_changed.emit(treats)
	sleep_changed.emit(sleep)
	wave_changed.emit(wave, total_waves())


func set_difficulty(index: int) -> void:
	index = clampi(index, 0, DIFFICULTIES.size() - 1)
	if not diff_unlocked(index):
		return
	if campaign:
		campaign_diff = index
		campaign_level = mini(campaign_level, playable_level())
	else:
		difficulty = index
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
	return SHEEP_COST + sheep_bought * SHEEP_COST_STEP


## Der DJ kostet 100 Leckerlis und wird jedes Mal teurer.
func dj_cost() -> int:
	return DJ_COST + dj_bought * DJ_COST_STEP


## Tempo-Faktor für Gegner: beim Tanzen langsamer.
func disco_speed() -> float:
	return lerpf(1.0, DJ_SLOW, disco_level)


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
	# Übrige Leckerlis zählen mehr, je mehr Wellen gespielt wurden; die Schlaftiefe gibt bis zu
	# 100 % der Gegnerpunkte obendrauf (ganz ruhiger Schlaf = doppelte Gegnerpunkte).
	var treat_pts := treats * 2 * mini(wave, total_waves())
	var sleep_pts := int(round(kill_points * sleep / MAX_SLEEP))
	var endless_pts := int(endless_time) * 10
	var base := kill_points + treat_pts + sleep_pts + endless_pts
	var total := int(round(base * float(diff()["mult"])))
	var record := not campaign and total > int(highscores[record_index()])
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


## Wellen bis zum Sieg (bzw. bis zum Beginn der Endlos-Phase).
func total_waves() -> int:
	if campaign:
		return int(Campaign.level(campaign_level)["waves"])
	return ENDLESS_AFTER if endless else wave_count


## Rekord-Platz: je Schwierigkeit und Spiellänge.
func record_index() -> int:
	var slot: int = 1 if endless else {12: 0, 6: 2, 18: 3}.get(wave_count, 0)
	return difficulty + slot * DIFFICULTIES.size()


## Name der Weltranglisten-Tabelle für das aktuelle Spiel.
func board_id() -> String:
	if campaign:
		return "campaign_%d" % campaign_diff
	if endless:
		return "endless_%d" % difficulty
	return "w%d_%d" % [wave_count, difficulty]


## Alle eigenen Bestwerte je Weltranglisten-Tabelle (zum Abgleichen mit dem Server).
func board_scores() -> Dictionary:
	var out := {}
	for d in DIFFICULTIES.size():
		for slot in RECORD_SLOTS:
			var v := int(highscores[d + slot * DIFFICULTIES.size()])
			if v > 0:
				var id: String = "endless_%d" % d if slot == 1 else "w%d_%d" % [[12, 0, 6, 18][slot], d]
				out[id] = v
		if campaign_total(d) > 0:
			out["campaign_%d" % d] = campaign_total(d)
	return out


static func format_time(seconds: int) -> String:
	return "%d:%02d" % [seconds / 60, seconds % 60]


# ---------------------------------------------------------------- Einstellungen

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var ok := cfg.load(SETTINGS_PATH) == OK
	L.lang = cfg.get_value("game", "lang", L.system_lang()) if ok else L.system_lang()
	difficulty = int(cfg.get_value("game", "difficulty", 0)) if ok else 0
	var fresh_scores: bool = not ok or int(cfg.get_value("game", "score_version", 1)) < SCORE_VERSION
	highscores = [] if fresh_scores else cfg.get_value("game", "highscores", [])
	while highscores.size() < DIFFICULTIES.size() * RECORD_SLOTS:
		highscores.append(0)
	endless = bool(cfg.get_value("game", "endless", false)) if ok else false
	wave_count = int(cfg.get_value("game", "waves", 12)) if ok else 12
	free_map = str(cfg.get_value("game", "map", "garden")) if ok else "garden"
	if not Maps.MAPS.has(free_map):
		free_map = "garden"
	free_loadout = cfg.get_value("game", "loadout", DEFAULT_LOADOUT.duplicate()) if ok else DEFAULT_LOADOUT.duplicate()
	free_loadout = complete_loadout(free_loadout.filter(func(t): return ALL_TOWERS.has(t)))
	campaign = bool(cfg.get_value("game", "campaign", false)) if ok else false
	campaign_done = clampi(int(cfg.get_value("game", "campaign_done", 0)), 0, Campaign.count()) if ok else 0
	campaign_level = clampi(int(cfg.get_value("game", "campaign_level", 0)), 0, playable_level()) if ok else 0
	campaign_loadout = cfg.get_value("game", "campaign_loadout", []) if ok else []
	campaign_progress = cfg.get_value("game", "campaign_progress", []) if ok else []
	if campaign_progress.is_empty():
		campaign_progress = _migrate_progress(cfg.get_value("game", "campaign_best", []) if ok else [])
	while campaign_progress.size() < DIFFICULTIES.size():
		campaign_progress.append(0)
	campaign_scores = [] if fresh_scores else cfg.get_value("game", "campaign_scores", [])
	while campaign_scores.size() < DIFFICULTIES.size():
		campaign_scores.append([])
	# Einmal freigeschaltete Stufen bleiben offen (auch aus älteren Spielständen).
	diff_open = int(cfg.get_value("game", "diff_open", 0)) if ok else 0
	for d in range(1, DIFFICULTIES.size()):
		if unlocks_next(d - 1) or (d < EXTREME and progress_of(d) > 0):
			diff_open = maxi(diff_open, d)
	campaign_diff = clampi(int(cfg.get_value("game", "campaign_diff", 0)), 0, DIFFICULTIES.size() - 1) if ok else 0
	if not diff_unlocked(campaign_diff, true):
		campaign_diff = 0
	if not diff_unlocked(difficulty, false):
		difficulty = EXTREME - 1
	campaign_level = mini(campaign_level, playable_level())
	player_id = str(cfg.get_value("board", "player", "")) if ok else ""
	board_optin = bool(cfg.get_value("board", "optin", false)) if ok else false
	board_name = str(cfg.get_value("board", "name", "")) if ok else ""
	sync_loadout()
	if not WAVE_COUNTS.has(wave_count):
		wave_count = 12
	Sfx.set_muted(bool(cfg.get_value("game", "muted", false)) if ok else false)


## Fortschritt aus der alten Speicherung (je Level die höchste geschaffte Stufe):
## je Stufe zählen die Level von vorne, die mindestens auf dieser Stufe geschafft sind.
func _migrate_progress(best: Array) -> Array:
	var out: Array = []
	for d in DIFFICULTIES.size():
		var n := 0
		while n < Campaign.count():
			var b: int = int(best[n]) if n < best.size() else (0 if n < campaign_done else -1)
			if b < d:
				break
			n += 1
		out.append(n)
	return out


## Bringt eine gespeicherte Auswahl auf die erlaubte Anzahl (früher waren es 4 Türme):
## die bisherigen Türme bleiben, der neueste kommt zuerst dazu.
func complete_loadout(saved: Array) -> Array:
	var avail := available_towers()
	var picked: Array = saved.filter(func(t): return avail.has(t))
	for t in ["bricks"] + DEFAULT_LOADOUT + ALL_TOWERS:
		if picked.size() >= max_towers():
			break
		if not picked.has(t) and avail.has(t):
			picked.append(t)
	picked = picked.slice(0, max_towers())
	return ALL_TOWERS.filter(func(t): return picked.has(t))


func save_settings() -> void:
	if not persist:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("game", "lang", L.lang)
	cfg.set_value("game", "difficulty", difficulty)
	cfg.set_value("game", "highscores", highscores)
	cfg.set_value("game", "endless", endless)
	cfg.set_value("game", "waves", wave_count)
	cfg.set_value("game", "map", free_map)
	cfg.set_value("game", "loadout", free_loadout)
	cfg.set_value("game", "campaign", campaign)
	cfg.set_value("game", "campaign_done", campaign_done)
	cfg.set_value("game", "campaign_level", campaign_level)
	cfg.set_value("game", "campaign_loadout", campaign_loadout)
	cfg.set_value("game", "campaign_diff", campaign_diff)
	cfg.set_value("game", "campaign_progress", campaign_progress)
	cfg.set_value("game", "campaign_scores", campaign_scores)
	cfg.set_value("game", "score_version", SCORE_VERSION)
	cfg.set_value("game", "diff_open", diff_open)
	cfg.set_value("game", "campaign_count", Campaign.count())
	cfg.set_value("board", "player", player_id)
	cfg.set_value("board", "optin", board_optin)
	cfg.set_value("board", "name", board_name)
	cfg.set_value("game", "muted", Sfx.muted)
	cfg.save(SETTINGS_PATH)
