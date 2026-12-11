class_name Enemy
extends Node2D
## Ein Störenfried auf dem Weg zu Speedy.
## Bodengegner folgen dem Gartenweg, Vögel fliegen in einem Bogen direkt zu Speedy.

## Grundwerte (zur Laufzeit veränderbar: Test-Einstellungen, siehe Tuning)
static var TYPES: Dictionary = {
	"mouse": {"name": "E_MOUSE", "hp": 22.0, "speed": 115.0, "reward": 3, "disturb": 4.0, "flying": false, "radius": 13.0},
	"crow": {"name": "E_CROW", "hp": 20.0, "speed": 74.0, "reward": 5, "disturb": 4.0, "flying": true, "radius": 16.0},
	"kitten": {"name": "E_KITTEN", "hp": 18.0, "speed": 100.0, "reward": 2, "disturb": 3.0, "flying": false, "radius": 11.0, "family": "cat"},
	"raccoon": {"name": "E_RACCOON", "hp": 75.0, "speed": 68.0, "reward": 8, "disturb": 8.0, "flying": false, "radius": 18.0},
	"marmot": {"name": "E_MARMOT", "hp": 55.0, "speed": 62.0, "reward": 6, "disturb": 6.0, "flying": false, "radius": 15.0},
	"bees": {"name": "E_BEES", "hp": 38.0, "speed": 84.0, "reward": 6, "disturb": 7.0, "flying": true, "radius": 20.0},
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
	# Berg
	"skier": {"name": "E_SKIER", "hp": 1150.0, "speed": 62.0, "reward": 170, "disturb": 80.0, "flying": false, "radius": 26.0, "boss": true},
	"snowcat": {"name": "E_SNOWCAT", "hp": 2450.0, "speed": 20.0, "reward": 200, "disturb": 90.0, "flying": false, "radius": 44.0, "boss": true},
	# Urzeit
	"ptero": {"name": "E_PTERO", "hp": 20.0, "speed": 74.0, "reward": 5, "disturb": 4.0, "flying": true, "radius": 16.0},
	"trex": {"name": "E_TREX", "hp": 2500.0, "speed": 24.0, "reward": 200, "disturb": 95.0, "flying": false, "radius": 40.0, "boss": true},
	# Klassenzimmer
	"teacher": {"name": "E_TEACHER", "hp": 1400.0, "speed": 30.0, "reward": 180, "disturb": 85.0, "flying": false, "radius": 30.0, "boss": true},
	# Mond: fliegt über dem Weg (nur Lufttürme treffen)
	"ufo": {"name": "E_UFO", "hp": 2300.0, "speed": 28.0, "reward": 200, "disturb": 95.0, "flying": true, "radius": 40.0, "boss": true},
	# Fledermaus: sehr schnell, aber schwach
	"bat": {"name": "E_BAT", "hp": 12.0, "speed": 150.0, "reward": 3, "disturb": 3.0, "flying": true, "radius": 12.0},
	# Eule: setzt sich 5 s auf einen Turm und blockiert ihn
	"owl": {"name": "E_OWL", "hp": 80.0, "speed": 62.0, "reward": 9, "disturb": 6.0, "flying": true, "radius": 16.0},
	# Alp
	"alphorn": {"name": "E_ALPHORN", "hp": 2300.0, "speed": 24.0, "reward": 200, "disturb": 90.0, "flying": false, "radius": 30.0, "boss": true},
	# China: der Festdrache besteht aus Kopf und vier Körperteilen, jedes muss einzeln verjagt werden
	"dragon": {"name": "E_DRAGON", "hp": 900.0, "total_hp": 2700.0, "speed": 30.0, "reward": 120, "disturb": 40.0, "flying": false, "radius": 30.0, "boss": true},
	"dragon_seg": {"name": "E_DRAGON", "hp": 450.0, "speed": 30.0, "reward": 25, "disturb": 15.0, "flying": false, "radius": 26.0, "boss": true},
	# Bär: klettert kurz auf einen Turm und legt ihn so lahm
	"bear": {"name": "E_BEAR", "hp": 210.0, "speed": 46.0, "reward": 12, "disturb": 12.0, "flying": false, "radius": 22.0},
	# China: Panda statt Bär - klettert genauso hinauf, fällt aber herunter
	"panda": {"name": "E_PANDA", "hp": 210.0, "speed": 46.0, "reward": 12, "disturb": 12.0, "flying": false, "radius": 22.0},
	# Irland
	"gnome": {"name": "E_GNOME", "hp": 1300.0, "speed": 42.0, "reward": 170, "disturb": 80.0, "flying": false, "radius": 18.0, "boss": true},
	"horseman": {"name": "E_HORSEMAN", "hp": 2400.0, "speed": 30.0, "reward": 200, "disturb": 95.0, "flying": false, "radius": 38.0, "boss": true},
	# Meeresgrund: Fische statt Vögel (schwimmen frei, zählen als Luftziele)
	"clownfish": {"name": "E_CLOWNFISH", "hp": 20.0, "speed": 80.0, "reward": 5, "disturb": 4.0, "flying": true, "radius": 14.0},
	"parrotfish": {"name": "E_PARROTFISH", "hp": 50.0, "speed": 74.0, "reward": 6, "disturb": 5.0, "flying": true, "radius": 16.0},
	"angler": {"name": "E_ANGLER", "hp": 95.0, "speed": 54.0, "reward": 9, "disturb": 7.0, "flying": true, "radius": 17.0},
	"shark": {"name": "E_SHARK", "hp": 1600.0, "speed": 34.0, "reward": 200, "disturb": 90.0, "flying": true, "radius": 36.0, "boss": true},
	"whale": {"name": "E_WHALE", "hp": 3100.0, "speed": 17.0, "reward": 250, "disturb": 100.0, "flying": true, "radius": 46.0, "boss": true},
	# Oktoberfest, Piratenschiff, Burg
	"waitress": {"name": "E_WAITRESS", "hp": 2300.0, "speed": 26.0, "reward": 200, "disturb": 90.0, "flying": false, "radius": 28.0, "boss": true},
	"pirate": {"name": "E_PIRATE", "hp": 2400.0, "speed": 27.0, "reward": 200, "disturb": 95.0, "flying": false, "radius": 28.0, "boss": true},
	"knight": {"name": "E_KNIGHT", "hp": 2500.0, "speed": 28.0, "reward": 220, "disturb": 100.0, "flying": false, "radius": 38.0, "boss": true},
	# Traumland: fliegende Schweine statt Vögel; der Sandmann streut Schlafsand auf die Türme
	"pig": {"name": "E_PIG", "hp": 32.0, "speed": 60.0, "reward": 5, "disturb": 5.0, "flying": true, "radius": 17.0},
	# Strand und Gletscher
	"crab": {"name": "E_CRAB", "hp": 2400.0, "speed": 27.0, "reward": 220, "disturb": 95.0, "flying": false, "radius": 34.0, "boss": true},
	"polarbear": {"name": "E_POLARBEAR", "hp": 2700.0, "speed": 24.0, "reward": 230, "disturb": 100.0, "flying": false, "radius": 38.0, "boss": true},
	"penguin": {"name": "E_PENGUIN", "hp": 60.0, "speed": 44.0, "reward": 6, "disturb": 5.0, "flying": false, "radius": 15.0},
	# Gym, 80er-Sci-Fi, Karneval
	"gymbro": {"name": "E_GYMBRO", "hp": 2450.0, "speed": 25.0, "reward": 230, "disturb": 100.0, "flying": false, "radius": 32.0, "boss": true},
	"retrobot": {"name": "E_RETROBOT", "hp": 2450.0, "speed": 25.0, "reward": 230, "disturb": 100.0, "flying": false, "radius": 30.0, "boss": true},
	"capoeira": {"name": "E_CAPOEIRA", "hp": 2600.0, "speed": 30.0, "reward": 230, "disturb": 100.0, "flying": false, "radius": 28.0, "boss": true},
	"sandman": {"name": "E_SANDMAN", "hp": 2400.0, "speed": 26.0, "reward": 220, "disturb": 95.0, "flying": false, "radius": 28.0, "boss": true},
	# Rockkonzert
	"guitarist": {"name": "E_GUITARIST", "hp": 1500.0, "speed": 36.0, "reward": 180, "disturb": 85.0, "flying": false, "radius": 28.0, "boss": true},
	"drummer": {"name": "E_DRUMMER", "hp": 2400.0, "speed": 24.0, "reward": 200, "disturb": 95.0, "flying": false, "radius": 30.0, "boss": true},
}
## Diese Endgegner schwimmen bzw. fliegen dem Weg entlang (nicht im Bogen direkt zu Speedy)
const PATH_FLYERS := ["ufo", "shark", "whale"]
## Bär: so lange sitzt er auf einem Turm
const BEAR_SIT := 2.5
## Festdrache: so viele Körperteile hinter dem Kopf, so weit auseinander (auf dem Weg)
const DRAGON_PARTS := 4
const DRAGON_GAP := 62.0
## Eule: so lange sitzt sie auf einem Turm
const OWL_PERCH := 5.0

## Zeichen-Massstab und Höhe des Lebensbalkens für grosse Figuren
const DRAW_SCALE := {"robot": 1.4, "master": 1.4, "mistress": 1.4, "bees": 1.35, "neighbor": 1.35, "rasta": 1.35, "witnesses": 1.3, "kids": 1.35, "postman": 1.35, "santa": 1.35, "krampus": 1.4,
	"skier": 1.3, "snowcat": 1.4, "trex": 1.45, "teacher": 1.35, "ufo": 1.55, "alphorn": 1.35, "dragon": 1.3, "dragon_seg": 1.3,
	"shark": 1.35, "whale": 1.5, "guitarist": 1.35, "drummer": 1.35, "gnome": 1.35, "horseman": 1.3,
	"waitress": 1.35, "pirate": 1.35, "knight": 1.3, "sandman": 1.35, "crab": 1.35, "polarbear": 1.4,
	"gymbro": 1.35, "retrobot": 1.35, "capoeira": 1.35}
const BAR_TOP := {"ufo": 108.0, "skier": 104.0, "snowcat": 112.0, "trex": 150.0, "teacher": 124.0, "master": 128.0, "mistress": 112.0, "neighbor": 136.0, "rasta": 128.0, "witnesses": 124.0, "kids": 102.0, "postman": 108.0, "santa": 132.0, "krampus": 158.0,
	"alphorn": 132.0, "dragon": 126.0, "dragon_seg": 104.0, "shark": 84.0, "whale": 112.0, "guitarist": 128.0, "drummer": 128.0, "gnome": 96.0, "horseman": 140.0,
	"waitress": 126.0, "pirate": 136.0, "knight": 150.0, "sandman": 140.0, "crab": 112.0, "polarbear": 130.0,
	"gymbro": 140.0, "retrobot": 150.0, "capoeira": 132.0}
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
	"skier": [[Vector2(13, -52), Vector2(12, 12)]],
	"snowcat": [[Vector2(6, -38), Vector2(9, 9)]],
	"ptero": [[Vector2(17, -7), Vector2(10, 9)]],
	"trex": [[Vector2(34, -56), Vector2(18, 14)]],
	"teacher": [[Vector2(6, -72), Vector2(13, 13)]],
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
	"bat": [[Vector2(0, -9), Vector2(8, 7)]],
	"owl": [[Vector2(2, -15), Vector2(14, 12)]],
	"alphorn": [[Vector2(8, -74), Vector2(15, 15)]],
	"bear": [[Vector2(22, -13), Vector2(13, 12)]],
	"panda": [[Vector2(22, -13), Vector2(13, 12)]],
	"guitarist": [[Vector2(8, -74), Vector2(14, 14)]],
	"drummer": [[Vector2(6, -74), Vector2(14, 14)]],
	"waitress": [[Vector2(6, -76), Vector2(13, 13)]],
	"pig": [[Vector2(14, -5), Vector2(10, 9)]],
	"penguin": [[Vector2(10, -27), Vector2(9.5, 9)]],
}
## Höhe, auf der klebende Waffeln am Körper sitzen
const WAFFLE_Y := {"master": -50.0, "mistress": -45.0, "neighbor": -48.0, "rasta": -45.0, "witnesses": -45.0, "kids": -28.0,
	"doppelganger": -8.0, "robot": -2.0, "cow": -10.0, "postman": -28.0, "santa": -32.0, "krampus": -42.0, "reindeer": -10.0,
	"skier": -30.0, "snowcat": -20.0, "trex": -40.0, "teacher": -45.0, "ufo": -6.0,
	"alphorn": -45.0, "dragon": -46.0, "dragon_seg": -44.0, "shark": -4.0, "whale": -4.0, "guitarist": -45.0, "drummer": -42.0, "bear": -6.0, "panda": -6.0, "gnome": -26.0, "horseman": -40.0,
	"waitress": -45.0, "pirate": -45.0, "knight": -40.0, "sandman": -45.0, "crab": -20.0, "polarbear": -22.0,
	"gymbro": -48.0, "retrobot": -45.0, "capoeira": -45.0}

## Biber-Schwanzschlag: Dauer, Moment des Treffers, Beginn des Rücksprungs
const SLAP_TIME := 1.1
const SLAP_HIT := 0.55
const SLAP_BACK := 0.8
## Portal: so lange dauert das Verschwinden und das Auftauchen
const WARP_TIME := 0.28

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
# --- Animation (siehe EnemyMotion)
var gait_t := 0.0      ## Schrittphase: steht bei Pause, langsamer beim Bremsen
var act_t := 0.0       ## schwingt nach einer Aktion aus
var hit_cd := 0.0      ## bei Dauerfeuer nicht dauernd zucken
var slap_target: Node2D   ## Biber: diesen Turm haut er gerade k.o.
var slap_facing := 1.0
var slap_return := 1.0    ## dahin schaute er vor dem Schlag
var slap_ready := false   ## Biber: ein Turm ist in Reichweite, Schwanz hebt sich
var gone_style := ""   ## Abgang: welcher
var gone_k := 0.0      ## Abgang: Fortschritt 0..1
var base_xf := Transform2D.IDENTITY   ## Grundhaltung beim Zeichnen
var head_xf: Array[Transform2D] = [Transform2D.IDENTITY, Transform2D.IDENTITY]   ## Köpfe, damit Mützen/Hauben mitgehen
var hit_t := 0.0       ## Treffer: kurz zusammenzucken
var blink_t := 0.0
var blink_cd := 2.0
var ear_t := 0.0       ## Kätzchen: Ohr zuckt
var ear_cd := 3.0
var spawn_mult := [1.0, 1.0]   ## Leben/Tempo-Faktor, für Begleiter (Rentiere des Weihnachtsmanns)
var play_text_t := 0.0 ## Kinder: Zeit bis zum nächsten Spruch über die Bausteine
var rally_t := 0.0     ## vom Gebrüll des T-Rex aufgescheucht: schneller
var snow_t := 0.0      ## Schneeball im Gesicht
var snow_side := 0.0   ## wo genau er klebt
var bubble_t := 0.0    ## in einer Seifenblase: schwebt zurück
var bubble_back := 0.0 ## so schnell (Pixel/s) geht es zurück
var daze_t := 0.0      ## Katze im Katzenminze-Rausch
var bubble_cd := 0.0   ## nach einer Blase kurz nicht gleich wieder einfangen
var blow_push := 0.0   ## stärkster Föhn in diesem Bild (mehrere addieren sich nicht)
var blown_t := 0.0     ## eben noch angeföhnt (Gewitterwolke kann so nicht über Speedy bleiben)
var beam_t := 0.0      ## Ufo: Traktorstrahl an
var beam_target: Node2D   ## Ufo: diesen Turm hebt es gerade hoch
var warp_in_t := 0.0   ## Portal: verschwindet gerade im orangen Portal
var warp_out_t := 0.0  ## Portal: taucht gerade aus dem blauen Portal auf
var warp_dist := 0.0   ## Portal: so weit geht es zurück
var warp_cd := 0.0     ## Portal: kurz nicht gleich wieder teleportierbar
var warp_pending := 0  ## Portal-Kugeln unterwegs zu diesem Gegner (andere Kanonen suchen sich ein anderes Ziel)
var perch_state := 0   ## Eule/Bär: 0 = sucht, 1 = hin zum Turm, 2 = sitzt oben, 3 = fertig, 4 = klettert herunter (Bär)
var perch_tower: Node2D
var perch_t := 0.0
var perch_cd := 1.0
var swoop_t := 0.0
var swoop_from := Vector2.ZERO
var seg_index := 0     ## Festdrache: 0 = Kopf, 1..4 = Körperteile (4 = mit Schwanz)
var lead: Enemy        ## Festdrache: der Teil davor (dem folgt dieser)
var follower: Enemy    ## Festdrache: der Teil dahinter
var vanish_t := 0.0    ## Gnom: gerade verschwunden (unangreifbar), taucht weiter vorne wieder auf
var trample: Array = []   ## kopfloser Reiter: diese Türme hat er im aktuellen Galopp schon umgerannt
var shield_t := 0.0    ## Ritter: Schild oben, Treffer machen kaum etwas
var trap: Node2D       ## Portalfalle: steckt darin fest (unsichtbar), bis sie sich schliesst
var knight_turn := 0   ## Ritter: abwechselnd Lanzenangriff und Schild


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
	gait_t = anim_t
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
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
		"skier":
			ability_t = 3.0
			Sfx.loop_start("ski")
		"snowcat":
			ability_t = 4.0
			Sfx.loop_start("snowcat")
		"trex":
			ability_t = 4.5
			Sfx.play("trex", 0.0, 1.0, 0.0, 0.0)
		"ptero": Sfx.play("ptero", -9.0, 1.0, 0.1, 0.7)
		"teacher": ability_t = 3.0
		"ufo":
			ability_t = 4.0
			Sfx.loop_start("ufo")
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
		"bat": Sfx.play("bat", -10.0, 1.0, 0.12, 0.5)
		"owl":
			perch_cd = randf_range(0.6, 1.6)
			Sfx.play("owl", -9.0, 1.0, 0.06, 1.2)
		"alphorn":
			ability_t = 4.5
			Sfx.play("alphorn", -4.0, 1.0, 0.0, 0.0)
		"dragon":
			ability_t = 5.0
			Sfx.loop_start("dragon")
		"dragon_seg":
			Sfx.loop_start("dragon")
		"bear":
			perch_cd = randf_range(0.5, 1.5)
			Sfx.play("bear", -8.0, 1.0, 0.08, 1.0)
		"panda":
			perch_cd = randf_range(0.5, 1.5)
			Sfx.play("panda", -8.0, 1.0, 0.08, 1.0)
		"gnome":
			ability_t = 4.0
			Sfx.play("gnome", -2.0, 1.0, 0.04, 0.0)
		"horseman":
			ability_t = 4.0
			Sfx.loop_start("gallop")
			Sfx.play("neigh", -2.0, 1.0, 0.0, 0.0)
		"waitress":
			ability_t = 3.5
			Sfx.play("jo_freili", 0.0, 1.0, 0.03, 0.0)
		"pirate":
			ability_t = 4.0
			Sfx.play("arrr", -1.0, 1.0, 0.0, 0.0)
		"knight":
			ability_t = 4.0
			Sfx.loop_start("gallop")
			Sfx.play("king", -2.0, 1.0, 0.0, 0.0)
		"sandman":
			ability_t = 3.5
			Sfx.play("sandman", -3.0, 1.0, 0.0, 0.0)
		"pig": Sfx.play("pig", -9.0, 1.0, 0.12, 0.8)
		"penguin":
			ability_t = randf_range(2.0, 5.0)
			Sfx.play("penguin", -11.0, 1.0, 0.12, 1.0)
		"crab":
			ability_t = 3.5
			Sfx.play("crab", -2.0, 1.0, 0.0, 0.0)
		"polarbear":
			ability_t = 4.0
			Sfx.play("polarbear", -1.0, 1.0, 0.0, 0.0)
		"gymbro":
			ability_t = 4.0
			Sfx.play("gymbro", -1.0, 1.0, 0.0, 0.0)
		"retrobot":
			ability_t = 4.0
			Sfx.play("retrobot", -2.0, 1.0, 0.0, 0.0)
		"capoeira":
			ability_t = 3.0
			Sfx.play("capoeira", -2.0, 1.0, 0.05, 0.0)
		"clownfish": Sfx.play("clownfish", -10.0, 1.0, 0.12, 0.6)
		"parrotfish": Sfx.play("parrotfish", -10.0, 1.0, 0.12, 0.6)
		"angler":
			ability_t = randf_range(3.0, 5.0)
			Sfx.loop_start("angler")
		"shark":
			ability_t = 4.0
			Sfx.loop_start("shark")
		"whale":
			ability_t = 4.5
			Sfx.play("whale", 0.0, 1.0, 0.0, 0.0)
		"guitarist":
			ability_t = 4.0
			Sfx.play("guitar_yeah", -2.0, 1.0, 0.0, 0.0)
		"drummer":
			ability_t = 4.5
			Sfx.loop_start("drums")


func _ready() -> void:
	if type_id == "dragon" and seg_index == 0:
		z_index = 1   # der Kopf liegt vor seinen Körperteilen
		_spawn_dragon_body.call_deferred()
	elif type_id == "alphorn":
		_spawn_herd.call_deferred()


## Der Alphornbläser ist nie allein: ein paar Kühe trotten mit ihm (etwa in seinem Tempo).
func _spawn_herd() -> void:
	if dead or not is_inside_tree():
		return
	for off: float in [80.0, -70.0, -140.0]:
		var cow := Enemy.new()
		cow.setup("cow", curve, float(spawn_mult[0]) * 0.5, spawn_mult[1])
		cow.speed = speed * randf_range(1.0, 1.12)
		cow.progress = progress + off
		cow.position = cow._sample(cow.progress)
		get_parent().add_child(cow)


## Der Festdrache bringt seine vier Körperteile mit; jeder wird von einer Tänzerin getragen.
func _spawn_dragon_body() -> void:
	if dead or not is_inside_tree():
		return
	var front: Enemy = self
	var mult := max_hp / float(TYPES["dragon"]["hp"])
	for i in DRAGON_PARTS:
		var s := Enemy.new()
		s.setup("dragon_seg", curve, mult, spawn_mult[1])
		s.seg_index = i + 1
		s.lead = front
		front.follower = s
		s.progress = progress - DRAGON_GAP * (i + 1)
		s.position = s._sample(s.progress)
		s.anim_t = anim_t
		s.gait_t = gait_t

		get_parent().add_child(s)
		front = s


## Eule oder Bär sind gerade auf dem Weg zu einem Turm, sitzen darauf oder klettern herunter.
func perching() -> bool:
	return perch_state == 1 or perch_state == 2 or perch_state == 4


## Klettert auf Türme (Bär, Panda) statt hinzufliegen (Eule).
func climber() -> bool:
	return type_id == "bear" or type_id == "panda"


func remaining() -> float:
	return path_length - progress


func is_targetable(air: bool, ground: bool) -> bool:
	if dead or disguised or burrowed or vanish_t > 0.0 or trap != null:
		return false
	if perch_state == 2:
		return air or ground   # die Eule sitzt auf dem Turm: alle können sie treffen
	return air if flying else ground


func _sample(p: float) -> Vector2:
	var pos := curve.sample_baked(maxf(p, 0.0))
	var ahead := curve.sample_baked(minf(maxf(p, 0.0) + 4.0, path_length))
	var dir := (ahead - pos).normalized()
	if p < 0.0:
		pos += dir * p   # noch vor dem Wegbeginn (Drachenteile warten ausserhalb des Bildes)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	var normal := Vector2(-dir.y, dir.x)
	var off := lateral
	if flying and type_id != "reindeer" and type_id != "skier":
		off = sin(anim_t * (9.0 if headless else 3.0)) * (28.0 if headless else 18.0)
	elif type_id == "kitten":
		off = sin(anim_t * 4.0) * 15.0  # verspieltes Zickzack
	elif type_id == "kids":
		off = sin(anim_t * 2.2) * 14.0  # Kinder rennen kreuz und quer
	elif type_id == "skier":
		off = sin(anim_t * 2.4) * 16.0  # Slalom
	if type_id == "bat":
		off = sin(anim_t * 7.0) * 20.0 + sin(anim_t * 11.3) * 9.0   # flattert wild hin und her
	elif type_id in PATH_FLYERS:
		off = sin(anim_t * 0.9) * 10.0   # schwimmt in sanften Bögen dem Weg entlang
	return pos + normal * off


func _process(delta: float) -> void:
	if dead:
		return
	anim_t += delta
	hit_t = maxf(0.0, hit_t - delta)
	hit_cd = maxf(0.0, hit_cd - delta)
	act_t = maxf(0.0, act_t - delta)
	land_t = maxf(0.0, land_t - delta)
	blink_t = maxf(0.0, blink_t - delta)
	snow_t = maxf(0.0, snow_t - delta)
	daze_t = maxf(0.0, daze_t - delta)
	bubble_cd = maxf(0.0, bubble_cd - delta)
	blown_t = maxf(0.0, blown_t - delta)
	warp_cd = maxf(0.0, warp_cd - delta)
	if warp_in_t > 0.0 or warp_out_t > 0.0:
		_process_warp(delta)
	if trap != null:
		if not is_instance_valid(trap):
			trap_release(0.0, 0.0)
		elif warp_in_t <= 0.0:
			return   # wartet im Portal
	if blow_push > 0.0:
		progress = maxf(0.0, progress - blow_push * delta)
		blow_push = 0.0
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
		if knock_t <= 0.0:
			land_t = EnemyMotion.LAND_TIME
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
		if rally_t > 0.0:
			rally_t -= delta
			mult *= 1.5
		if leap_t > 0.0:
			mult *= 1.5
		elif prep_t > 0.0:
			mult *= 0.35
		if shell_t > 0.0:
			mult = 0.0
		if warp_in_t > 0.0:
			mult = 0.0
		if perching():
			mult = 0.0
		if lead != null:
			if is_instance_valid(lead) and not lead.dead:
				var gap := lead.progress - progress
				if gap > DRAGON_GAP * 1.15:
					mult *= 1.4
				elif gap < DRAGON_GAP * 0.8:
					mult *= 0.55
			else:
				lead = null
		if bubble_t > 0.0:
			mult = 0.0
			bubble_t -= delta
			progress = maxf(0.0, progress - bubble_back * delta)
			if bubble_t <= 0.0:
				land_t = EnemyMotion.LAND_TIME
				bubble_cd = 1.5
				Fx.burst(position + Vector2(0, -16), Color(1.2, 1.5, 2.2, 0.8), 10, 110.0, 0.3, 0.4)
		# Auf der Schleimspur rutschen alle anderen Bodengegner schneller
		if not flying and type_id != "snail" and Game.slime != null and Game.slime.is_slimy(progress):
			mult *= SlimeTrail.BOOST
		gait_t += delta * minf(2.6, slow_factor * mult * Game.disco_speed())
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
	if perching():
		_process_perch(delta)
	if fall_t > 0.0:
		fall_t -= delta
		if fall_t <= 0.0:
			land_t = EnemyMotion.LAND_TIME
		var k := clampf(1.0 - fall_t / 0.45, 0.0, 1.0)
		position = crash_from.lerp(position, k * k)
	var dx := position.x - old.x
	if absf(dx) > 0.05 and knock_t <= 0.0:
		facing = signf(dx)
	flash = maxf(0.0, flash - delta)
	bark_t = maxf(0.0, bark_t - delta)
	var ability_before := ability_t
	var zap_before := zap_t
	_ability(delta)
	# Ein neu gestarteter Countdown heisst: die Aktion ist eben passiert
	if ability_t > ability_before or (hovering and zap_t > zap_before):
		act_t = EnemyMotion.ACT_TIME
	if progress >= path_length:
		if type_id == "cloud":
			progress = path_length
			if not hovering and blown_t <= 0.0:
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
			_process_slap(delta)
			ability_t -= delta
			if ability_t <= 0.0 and pause_t <= 0.0:
				ability_t = randf_range(4.0, 6.0)
				pause_t = 1.4
				Sfx.play("gnaw", -4.0, 1.0, 0.1, 0.6)
				Fx.burst(position + Vector2(facing * 22.0, -4), Color(0.75, 0.55, 0.3), 12, 90.0, 0.3, 0.6, 160.0)
				if randf() < 0.5:
					Fx.float_text(position + Vector2(0, -40), L.t("GNAW"), Color(1.6, 1.3, 0.9), 15, 25, 0.9)
			slap_t -= delta
			slap_ready = slap_t < 0.5 and slap_anim <= 0.0 and _nearest_tower(120.0) != null
			if slap_t <= 0.0:
				slap_t = 0.5
				var target := _nearest_tower(120.0)
				if target != null:
					slap_t = randf_range(5.5, 7.0)
					_start_slap(target)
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
			pedal += (14.0 if sprint_t > 0.0 else 6.0) * delta * minf(1.0, slow_factor) * Game.disco_speed()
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
		"reindeer", "skier":
			# Grosser Sprung: kurz in der Luft (nur Lufttürme treffen) und schneller
			if type_id == "skier" and leap_t <= 0.0 and prep_t <= 0.0 and randf() < 0.25:
				Fx.burst(position + Vector2(-facing * 30.0, 14), Color(1.7, 1.8, 2.0, 0.7), 1, 70.0, 0.35, 0.4, -40.0)   # Schneestaub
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
					if type_id == "skier":
						Sfx.play("skier_yeah", -2.0, 1.0, 0.04, 0.0)
						Fx.float_text(position + Vector2(0, -120), L.t("YEAH") if randf() < 0.6 else L.arr("SKIER_LINES").pick_random(),
							Color(1.0, 1.9, 2.4), 24, 40, 1.2)
						Fx.burst(position + Vector2(0, 10), Color(1.8, 1.9, 2.1), 16, 160.0, 0.5, 0.6, 120.0)
						if _speedy_near(420.0):
							Game.disturb(1.5)
							Game.speedy.flinch()
			else:
				ability_t -= delta
				if ability_t <= 0.0:
					ability_t = randf_range(5.0, 6.5) if type_id == "skier" else randf_range(3.0, 5.0)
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
		"bear", "panda":
			if perch_state == 0 and progress > 100.0:
				perch_cd -= delta
				if perch_cd <= 0.0:
					perch_cd = 0.4
					var target := _nearest_tower(130.0)
					if target != null and target.owl_t <= 0.0:
						perch_tower = target
						perch_state = 1
						swoop_t = 0.0
						swoop_from = position
		"gnome":
			if vanish_t > 0.0:
				vanish_t -= delta
				if vanish_t <= 0.0:
					# taucht ein Stück weiter vorne wieder auf
					progress = minf(progress + 130.0, path_length - 80.0)
					position = _sample(progress)
					modulate.a = 1.0
					act_t = EnemyMotion.ACT_TIME
					Fx.burst(position + Vector2(0, -20), Color(0.8, 2.2, 0.8), 20, 160.0, 0.45, 0.6)
					Fx.burst(position + Vector2(0, -20), Color(2.2, 1.8, 0.5), 10, 120.0, 0.35, 0.5)
			ability_t -= delta
			if ability_t <= 0.0 and vanish_t <= 0.0:
				ability_t = randf_range(6.5, 8.0)
				vanish_t = 0.9
				modulate.a = 0.15
				Sfx.play("gnome", 0.0, 1.0, 0.05, 1.0)
				Fx.burst(position + Vector2(0, -20), Color(0.8, 2.2, 0.8), 24, 160.0, 0.45, 0.6)
				Fx.float_text(position + Vector2(0, -90), L.arr("GNOME_LINES").pick_random(), Color(1.0, 2.2, 0.8), 20, 35, 1.3)
				# nimmt sich ein paar Leckerlis als "Gnomensteuer"
				var stolen := mini(Game.treats, 10)
				if stolen > 0:
					Game.add_treats(-stolen)
					Fx.float_text(position + Vector2(0, -60), L.t("GNOME_GOLD") % stolen, Color(2.2, 1.8, 0.5), 16, 30, 1.4)
				if _speedy_near(450.0):
					Game.disturb(1.5)
					Game.speedy.flinch()
		"horseman":
			if sprint_t > 0.0:
				# im Galopp: Türme direkt am Weg werden umgerannt
				for t in get_tree().get_nodes_in_group("towers"):
					if not trample.has(t) and t.global_position.distance_to(global_position) < 95.0:
						trample.append(t)
						t.knock_out(1.4, signf(t.global_position.x - global_position.x))
						Fx.float_text(t.global_position + Vector2(0, -50), L.t("TRAMPLED"), Color(2.4, 1.2, 0.4), 16, 30, 1.0)
			elif randf() < delta * 0.15:
				Sfx.play("snort", -6.0, 1.0, 0.06, 2.0)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				sprint_t = 1.6
				trample.clear()
				Sfx.play("neigh", 0.0, 1.0, 0.05, 1.0)
				Fx.float_text(position + Vector2(0, -160), L.arr("HORSEMAN_LINES").pick_random(), Color(2.4, 1.2, 0.4), 24, 35, 1.4)
				Game.shake(0.3)
				if _speedy_near(600.0):
					Game.disturb(2.5)
					Game.speedy.flinch()
		"waitress":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(6.5, 8.0)
				pause_t = 0.9
				shout_anim = 1.2
				# Masskrüge auf die nächsten Türme: wer getroffen wird, ist kurz ausser Gefecht
				var targets: Array = []
				for t in get_tree().get_nodes_in_group("towers"):
					var d: float = t.global_position.distance_to(global_position)
					if d < 330.0:
						targets.append([d, t])
				targets.sort_custom(func(a, b): return a[0] < b[0])
				for i in mini(3, targets.size()):
					var mug := BeerMug.new()
					mug.from = position + Vector2(facing * 22.0, -80.0)
					mug.target = targets[i][1]
					mug.flight = 0.65 + i * 0.14
					get_parent().add_child(mug)
				Sfx.play("jo_freili", 0.0, 1.0, 0.03, 2.5)
				Fx.float_text(position + Vector2(0, -150), L.arr("WAITRESS_LINES").pick_random(), Color(2.4, 2.0, 0.8), 22, 35, 1.4)
				if _speedy_near(450.0):
					Game.disturb(2.0)
					Game.speedy.flinch()
		"pirate":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				pause_t = 1.2
				shout_anim = 1.2
				Sfx.play("sword", -2.0, 1.0, 0.05, 0.5)
				if randf() < 0.5:
					Sfx.play("arrr", -2.0, 1.0, 0.04, 2.0)
				Fx.float_text(position + Vector2(0, -160), L.arr("PIRATE_LINES").pick_random(), Color(2.2, 2.2, 2.2), 24, 35, 1.4)
				Fx.ring(position + Vector2(facing * 20.0, -40.0), Color(2.2, 2.1, 1.8, 0.8), 150.0, 0.45, 5.0)
				Game.shake(0.3)
				if _speedy_near(550.0):
					Game.disturb(2.5)
					Game.speedy.flinch()
				# Säbelhieb: Türme in der Nähe werden geentert und umgeworfen
				for t in get_tree().get_nodes_in_group("towers"):
					if t.global_position.distance_to(global_position) < 150.0:
						t.knock_out(2.0, signf(t.global_position.x - global_position.x))
						Fx.float_text(t.global_position + Vector2(0, -50), L.t("BOARDED"), Color(2.2, 2.1, 1.8), 16, 30, 1.2)
		"penguin":
			ability_t -= delta
			if ability_t <= 0.0:
				# rutscht ein Stück auf dem Bauch
				ability_t = randf_range(4.0, 6.5)
				sprint_t = 0.9
				Sfx.play("penguin", -11.0, 1.1, 0.12, 1.2)
		"crab":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(6.5, 8.0)
				pause_t = 0.8
				shout_anim = 1.0
				Sfx.play("crab", -2.0, 1.0, 0.05, 1.0)
				Fx.float_text(position + Vector2(0, -130), L.arr("CRAB_LINES").pick_random(), Color(2.4, 1.0, 0.7), 22, 35, 1.4)
				Fx.ring(position + Vector2(0, -30), Color(2.4, 1.2, 0.8, 0.8), 175.0, 0.4, 5.0)
				Game.shake(0.3)
				# Scherenzwicker: Türme in der Nähe werden umgeworfen, danach flitzt sie seitwärts davon
				for t in get_tree().get_nodes_in_group("towers"):
					if t.global_position.distance_to(global_position) < 175.0:
						t.knock_out(2.0, signf(t.global_position.x - global_position.x))
						Fx.float_text(t.global_position + Vector2(0, -50), L.t("PINCHED"), Color(2.4, 1.0, 0.7), 16, 30, 1.2)
				sprint_t = 1.6
				if _speedy_near(500.0):
					Game.disturb(2.0)
					Game.speedy.flinch()
		"polarbear":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				pause_t = 1.2
				shout_anim = 1.2
				Sfx.play("polarbear", 0.0, 1.0, 0.03, 1.0)
				Fx.float_text(position + Vector2(0, -150), L.arr("POLARBEAR_LINES").pick_random(), Color(1.4, 2.0, 2.6), 24, 35, 1.4)
				Fx.ring(position, Color(1.2, 1.9, 2.6, 0.9), 190.0, 0.5, 6.0)
				Fx.burst(position, Color(1.6, 2.0, 2.4), 22, 180.0, 0.35, 0.6)
				Game.shake(0.5)
				# Tatzenhieb aufs Eis: Türme in der Nähe frieren kurz ein
				for t in get_tree().get_nodes_in_group("towers"):
					if t.global_position.distance_to(global_position) < 180.0:
						t.stun(2.4)
						Fx.burst(t.global_position + Vector2(0, -24), Color(1.4, 1.9, 2.6), 10, 60.0, 0.3, 0.7)
						Fx.float_text(t.global_position + Vector2(0, -50), L.t("FROZEN"), Color(1.4, 2.0, 2.6), 16, 30, 1.4)
				if _speedy_near(550.0):
					Game.disturb(2.5)
					Game.speedy.flinch()
		"gymbro":
			shout_anim = maxf(0.0, shout_anim - delta)
			shield_t = maxf(0.0, shield_t - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				pause_t = 1.4
				shout_anim = 1.4
				shield_t = 1.4
				if randf() < 0.45:
					Sfx.play("gymbro", -2.0, 1.0, 0.0, 3.0)
				Fx.float_text(position + Vector2(0, -160), L.arr("GYMBRO_LINES").pick_random(), Color(2.4, 0.9, 0.7), 24, 35, 1.5)
				Fx.ring(position + Vector2(0, -60), Color(2.4, 1.0, 0.7, 0.8), 170.0, 0.5, 6.0)
				Game.shake(0.3)
				# Posing: Türme in der Nähe staunen und vergessen das Schiessen, Treffer prallen an den Muskeln ab
				for t in get_tree().get_nodes_in_group("towers"):
					if t.global_position.distance_to(global_position) < 170.0:
						t.stun(1.6)
						Fx.float_text(t.global_position + Vector2(0, -50), L.t("IMPRESSED"), Color(2.4, 0.9, 0.7), 16, 30, 1.4)
				if _speedy_near(500.0):
					Game.disturb(2.5)
					Game.speedy.flinch()
		"retrobot":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				pause_t = 1.0
				shout_anim = 1.0
				Sfx.play("retrobot", -3.0, 1.0, 0.05, 1.5)
				Fx.float_text(position + Vector2(0, -170), L.arr("RETROBOT_LINES").pick_random(), Color(0.8, 2.2, 2.6), 22, 35, 1.4)
				# Augenlaser: die zwei nächsten Türme bekommen einen Kurzschluss
				var eye := global_position + Vector2(facing * 12.0, -112.0)
				var targets: Array = []
				for t in get_tree().get_nodes_in_group("towers"):
					var d: float = t.global_position.distance_to(global_position)
					if d < 340.0:
						targets.append([d, t])
				targets.sort_custom(func(a, b): return a[0] < b[0])
				for i in mini(2, targets.size()):
					var tw = targets[i][1]
					tw.stun(1.8)
					Fx.beam(eye, tw.global_position + Vector2(0, -24), Color(2.4, 0.4, 1.4), 0.55, 5.0)
					Fx.burst(tw.global_position + Vector2(0, -24), Color(0.8, 2.2, 2.6), 14, 110.0, 0.3, 0.6)
					Fx.float_text(tw.global_position + Vector2(0, -55), L.t("ZAPPED"), Color(0.8, 2.2, 2.6), 16, 30, 1.4)
				Game.shake(0.25)
				if _speedy_near(500.0):
					Game.disturb(2.0)
					Game.speedy.flinch()
		"capoeira":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(5.0, 6.5)
				pause_t = 0.9
				shout_anim = 0.9
				Sfx.play("capoeira", -1.0, 1.0, 0.06, 0.5)
				if randf() < 0.4:
					Fx.float_text(position + Vector2(0, -150), L.arr("CAPOEIRA_LINES").pick_random(), Color(2.4, 2.0, 0.6), 22, 35, 1.3)
				Fx.ring(position + Vector2(0, -30), Color(2.4, 2.0, 0.6, 0.8), 165.0, 0.4, 5.0)
				Game.shake(0.25)
				# Drehtritt: Türme in der Nähe werden umgekickt
				for t in get_tree().get_nodes_in_group("towers"):
					if t.global_position.distance_to(global_position) < 165.0:
						t.knock_out(1.8, signf(t.global_position.x - global_position.x))
						Fx.float_text(t.global_position + Vector2(0, -50), L.t("KICKED"), Color(2.4, 2.0, 0.6), 16, 30, 1.2)
				if _speedy_near(450.0):
					Game.disturb(2.0)
					Game.speedy.flinch()
		"sandman":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				pause_t = 1.0
				shout_anim = 1.0
				Sfx.play("sandman", -3.0, 1.0, 0.03, 1.0)
				Fx.float_text(position + Vector2(0, -150), L.arr("SANDMAN_LINES").pick_random(), Color(1.6, 1.6, 2.4), 22, 35, 1.4)
				Fx.burst(position + Vector2(facing * 24.0, -60.0), Color(2.2, 1.8, 0.8), 24, 150.0, 0.35, 0.8)
				# Schlafsand: die nächsten Türme schlafen kurz ein
				var targets: Array = []
				for t in get_tree().get_nodes_in_group("towers"):
					var d: float = t.global_position.distance_to(global_position)
					if d < 300.0:
						targets.append([d, t])
				targets.sort_custom(func(a, b): return a[0] < b[0])
				for i in mini(4, targets.size()):
					var tw = targets[i][1]
					tw.stun(2.5)
					Fx.burst(tw.global_position + Vector2(0, -30), Color(2.2, 1.8, 0.8), 14, 70.0, 0.3, 0.9, 40.0)
					Fx.float_text(tw.global_position + Vector2(0, -55), L.t("ASLEEP"), Color(1.6, 1.6, 2.4), 18, 30, 1.8)
		"knight":
			shield_t = maxf(0.0, shield_t - delta)
			if sprint_t > 0.0:
				# Lanzenangriff: Türme direkt am Weg werden umgeritten
				for t in get_tree().get_nodes_in_group("towers"):
					if not trample.has(t) and t.global_position.distance_to(global_position) < 100.0:
						trample.append(t)
						t.knock_out(1.6, signf(t.global_position.x - global_position.x))
						Fx.float_text(t.global_position + Vector2(0, -50), L.t("JOUSTED"), Color(1.6, 1.8, 2.6), 16, 30, 1.0)
			elif randf() < delta * 0.12:
				Sfx.play("snort", -6.0, 1.0, 0.06, 2.0)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(6.5, 8.0)
				knight_turn += 1
				if knight_turn % 2 == 1:
					sprint_t = 1.6
					trample.clear()
					Sfx.play("neigh", 0.0, 1.0, 0.05, 1.0)
					Fx.float_text(position + Vector2(0, -170), L.arr("KNIGHT_LINES").pick_random(), Color(1.6, 1.8, 2.6), 24, 35, 1.4)
					Game.shake(0.3)
					if _speedy_near(600.0):
						Game.disturb(2.5)
						Game.speedy.flinch()
				else:
					# Schild hoch: eine Weile prallt fast alles ab
					shield_t = 3.0
					Sfx.play("sword", -4.0, 0.8, 0.05, 0.5)
					Fx.float_text(position + Vector2(0, -170), L.t("SHIELD_UP"), Color(1.6, 1.8, 2.6), 22, 35, 1.4)
					Fx.ring(position + Vector2(0, -40), Color(1.4, 1.6, 2.6, 0.8), 90.0, 0.5, 4.0)
		"angler":
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(6.0, 8.0)
				var target := _nearest_tower(170.0)
				if target != null:
					target.stun(2.0)
					Fx.ring(position + Vector2(facing * 20.0, -20.0), Color(1.6, 2.4, 1.4, 0.8), 70.0, 0.5, 3.0)
					Fx.float_text(target.global_position + Vector2(0, -50), L.t("HYPNOTIZED"), Color(1.6, 2.4, 1.4), 16, 30, 1.4)
		"shark":
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(6.5, 8.0)
				sprint_t = 1.6
				Fx.float_text(position + Vector2(0, -110), L.arr("SHARK_LINES").pick_random(), Color(1.4, 1.8, 2.4), 22, 35, 1.3)
				var target := _nearest_tower(150.0)
				if target != null:
					target.knock_out(2.5, signf(target.global_position.x - global_position.x))
					Sfx.play("bonk", -2.0, 0.8, 0.05, 0.0)
					Fx.float_text(target.global_position + Vector2(0, -60), L.t("CHOMP"), Color(2.2, 1.6, 1.6), 22, 30, 1.2)
					Game.shake(0.2)
				if _speedy_near(450.0):
					Game.disturb(2.0)
					Game.speedy.flinch()
		"whale":
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(8.0, 9.5)
				pause_t = 1.6
				Sfx.play("whale", 0.0, 1.0, 0.04, 1.0)
				Fx.float_text(position + Vector2(0, -150), L.arr("WHALE_LINES").pick_random(), Color(1.4, 1.8, 2.4), 22, 35, 1.6)
				# Fontäne aus dem Blasloch: nasse Türme in der Nähe machen kurz Pause
				Fx.burst(position + Vector2(facing * 30.0, -70.0), Color(1.2, 1.7, 2.4, 0.9), 40, 260.0, 0.8, 0.8, 300.0)
				Game.shake(0.3)
				for t in get_tree().get_nodes_in_group("towers"):
					if t.global_position.distance_to(global_position) < 170.0:
						t.stun(1.5)
						Fx.float_text(t.global_position + Vector2(0, -50), L.t("SOAKED"), Color(1.2, 1.8, 2.4), 16, 30, 1.2)
				if _speedy_near(700.0):
					Game.disturb(3.0)
					Game.speedy.flinch()
		"guitarist":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(6.5, 8.0)
				pause_t = 1.2
				shout_anim = 3.0
				Sfx.play("riff", 0.0, 1.0, 0.0, 1.0)
				Fx.float_text(position + Vector2(0, -150), L.arr("GUITAR_LINES").pick_random(), Color(2.4, 1.2, 2.0), 24, 35, 1.4)
				Fx.ring(position + Vector2(0, -40), Color(2.2, 0.9, 2.0, 0.8), 260.0, 0.6, 5.0)
				Game.shake(0.25)
				if _speedy_near(650.0):
					Game.disturb(2.5)
					Game.speedy.flinch()
				# das Publikum tobt: alle in der Nähe rennen schneller
				for n in Game.enemies():
					var e := n as Enemy
					if e != null and e != self and not e.dead and e.position.distance_to(position) < 260.0:
						e.rally_t = 2.5
		"drummer":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				pause_t = 2.0
				shout_anim = 2.0
				Fx.float_text(position + Vector2(0, -150), L.arr("DRUM_LINES").pick_random(), Color(2.4, 1.6, 0.6), 24, 35, 1.4)
				Game.shake(0.35)
				if _speedy_near(600.0):
					Game.disturb(3.0)
					Game.speedy.flinch()
				# Schlagzeugsolo: der Bass dröhnt, Türme in der Nähe sind kurz benommen
				for t in get_tree().get_nodes_in_group("towers"):
					if t.global_position.distance_to(global_position) < 170.0:
						t.stun(1.6)
						Fx.float_text(t.global_position + Vector2(0, -50), L.t("BOOM"), Color(2.4, 1.6, 0.6), 16, 30, 1.0)
			elif shout_anim > 0.0 and randf() < delta * 5.0:
				Fx.ring(position + Vector2(facing * 14.0, -30.0), Color(2.4, 1.6, 0.6, 0.6), 170.0, 0.45, 4.0)
		"owl":
			if perch_state == 0 and progress > 60.0:
				perch_cd -= delta
				if perch_cd <= 0.0:
					perch_cd = 0.3
					var target := _nearest_tower(190.0)
					if target != null and target.owl_t <= 0.0:
						perch_tower = target
						perch_state = 1
						swoop_t = 0.0
						swoop_from = position
		"alphorn":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(8.5, 10.0)
				pause_t = 3.4
				shout_anim = 3.4
				Sfx.play("alphorn", 0.0, 1.0, 0.0, 1.0)
				Fx.float_text(position + Vector2(0, -160), L.arr("ALPHORN_LINES").pick_random(), Color(2.2, 1.6, 1.0), 22, 35, 1.6)
				Game.shake(0.2)
				if _speedy_near(650.0):
					Game.disturb(3.0)
					Game.speedy.flinch()
				# Die Kühe kommen heim: eine Kuh trottet herbei
				var cow := Enemy.new()
				cow.setup("cow", curve, float(spawn_mult[0]) * 0.6, spawn_mult[1])
				cow.progress = clampf(progress + 90.0, 0.0, path_length - 60.0)
				cow.position = cow._sample(cow.progress)
				get_parent().add_child(cow)
				Fx.float_text(cow.position + Vector2(0, -60), L.t("COWS_HOME"), Color(1.8, 1.8, 1.4), 18, 30, 1.4)
				Fx.burst(cow.position, Color(1.2, 1.6, 0.8), 8, 100.0, 0.4, 0.5)
			elif shout_anim > 0.0 and randf() < delta * 3.0:
				# Schallwellen aus dem Trichter
				var bell := position + Vector2(facing * 150.0, 10.0)
				Fx.ring(bell, Color(2.0, 1.6, 1.0, 0.5), 90.0, 0.6, 3.0)
		"dragon":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				shout_anim = 1.3
				Fx.float_text(position + Vector2(0, -150), L.arr("DRAGON_LINES").pick_random(), Color(2.4, 1.6, 0.4), 24, 35, 1.4)
				# Feuerwerk: Knallfrösche rund um den Drachen
				for i in 5:
					var p := position + Vector2(randf_range(-120, 120), randf_range(-60, 40))
					Fx.burst(p, [Color(2.6, 0.6, 0.4), Color(2.6, 2.0, 0.5), Color(1.6, 2.4, 0.8)][i % 3], 12, 160.0, 0.35, 0.45)
				Fx.float_text(position + Vector2(40, -90), L.t("FIRECRACKER"), Color(2.6, 1.8, 0.5), 20, 30, 1.0)
				Sfx.play("bricks", -8.0, 1.6, 0.05, 0.5)
				Game.shake(0.25)
				if _speedy_near(600.0):
					Game.disturb(2.5)
					Game.speedy.flinch()
				# der ganze Drache tanzt schneller
				var part: Enemy = follower
				while part != null and is_instance_valid(part):
					part.rally_t = 2.5
					part = part.follower if is_instance_valid(part.follower) else null
				rally_t = 2.5
		"snowcat":
			if pause_t <= 0.0 and randf() < 0.2:
				Fx.burst(position + Vector2(-facing * 50.0, -10), Color(1.7, 1.8, 2.0, 0.6), 1, 60.0, 0.4, 0.5, -30.0)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(8.0, 9.5)
				pause_t = 1.0
				Fx.float_text(position + Vector2(0, -150), L.t("SNOWED_IN"), Color(1.6, 1.9, 2.4), 22, 35, 1.4)
				Fx.burst(position + Vector2(facing * 60.0, -10), Color(1.8, 1.9, 2.1), 30, 260.0, 0.6, 0.7, 200.0)
				Game.shake(0.25)
				# Die Schaufel wirft Schnee auf die zwei nächsten Türme
				for i in 2:
					var target := _nearest_tower(160.0)
					if target == null:
						break
					target.bury(2.6)
					Fx.burst(target.global_position + Vector2(0, -20), Color(1.8, 1.9, 2.1), 14, 120.0, 0.4, 0.5)
		"trex":
			shout_anim = maxf(0.0, shout_anim - delta)
			if pause_t <= 0.0 and fmod(gait_t * 3.0, TAU) < fmod((gait_t - delta) * 3.0, TAU):
				Game.shake(0.08)   # schwere Schritte
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				pause_t = 1.1
				shout_anim = 1.3
				Sfx.play("trex", 0.0, 1.0, 0.05, 1.0)
				Fx.float_text(position + Vector2(0, -160), L.t("ROAR"), Color(1.4, 2.2, 0.6), 30, 40, 1.4)
				Fx.ring(position + Vector2(facing * 40.0, -60), Color(1.2, 2.0, 0.6, 0.8), 280.0, 0.7, 6.0)
				Game.shake(0.5)
				if _speedy_near(600.0):
					Game.disturb(3.0)
					Game.speedy.flinch()
				# Alle in der Nähe rennen aufgescheucht schneller
				for n in get_tree().get_nodes_in_group("enemies"):
					var e := n as Enemy
					if e != null and e != self and not e.dead and e.position.distance_to(position) < 280.0:
						e.rally_t = 2.5
		"ufo":
			beam_t = maxf(0.0, beam_t - delta)
			if beam_t <= 0.0 or not is_instance_valid(beam_target):
				beam_target = null
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.5, 9.0)
				pause_t = 1.8   # bleibt zum Entführen in der Luft stehen
				Sfx.play("portal", -10.0, 0.6, 0.05, 1.0)
				Fx.float_text(position + Vector2(0, -130), L.arr("UFO_LINES").pick_random(), Color(0.8, 2.4, 0.9), 22, 35, 1.4)
				Fx.ring(position + Vector2(0, 20), Color(0.6, 2.2, 0.9, 0.8), 220.0, 0.7, 5.0)
				if _speedy_near(520.0):
					Game.disturb(2.0)
					Game.speedy.flinch()
				# Traktorstrahl: der nächste Turm schwebt eine Weile in der Luft
				var target := _nearest_tower(230.0)
				if target != null:
					beam_target = target
					beam_t = 2.8
					target.abduct(3.0)
					Sfx.play("tractor", -6.0, 1.0, 0.03, 1.0)
					Fx.float_text(target.global_position + Vector2(0, -70), L.t("ABDUCTED"), Color(0.8, 2.4, 0.9), 18, 30, 1.6)
				# und setzt zwei Mäuse im Raumanzug ab
				for i in 2:
					var m := Enemy.new()
					m.setup("mouse", curve, float(spawn_mult[0]) * 1.5, spawn_mult[1])
					m.progress = clampf(progress + 30.0 + i * 30.0, 0.0, path_length - 40.0)
					m.position = _sample(m.progress)
					get_parent().add_child(m)
					Fx.burst(m.position, Color(0.8, 2.2, 1.0), 6, 90.0, 0.35, 0.4)
			elif randf() < delta * 0.25:
				Fx.float_text(position + Vector2(0, -120), L.arr("UFO_LINES").pick_random(), Color(0.8, 2.2, 1.0), 18, 30, 1.2)
		"teacher":
			shout_anim = maxf(0.0, shout_anim - delta)
			ability_t -= delta
			if ability_t <= 0.0:
				ability_t = randf_range(7.0, 8.5)
				pause_t = 1.4
				shout_anim = 1.4
				Sfx.play("telefono", 0.0, 1.0, 0.0, 1.0)
				Fx.float_text(position + Vector2(0, -150), L.t("TELEFONO"), Color(2.4, 1.2, 0.8), 30, 40, 1.6)
				Fx.ring(position + Vector2(0, -60), Color(2.2, 1.4, 0.8, 0.8), 200.0, 0.6, 5.0)
				Game.shake(0.25)
				if _speedy_near(520.0):
					Game.disturb(2.5)
					Game.speedy.flinch()
				# Der nächste Turm wird eingezogen und liegt eine Weile auf dem Pult
				var target := _nearest_tower(190.0)
				if target != null:
					target.stun(3.5)
					Fx.float_text(target.global_position + Vector2(0, -50), L.t("CONFISCATED"), Color(2.4, 1.0, 0.8), 18, 30, 1.6)
			elif randf() < delta * 0.3:
				Fx.float_text(position + Vector2(0, -130), L.arr("TEACHER_LINES").pick_random(), Color(2.2, 1.6, 1.0), 18, 30, 1.2)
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


# ---------------------------------------------------------------- Eule: setzt sich auf einen Turm

func _process_perch(delta: float) -> void:
	if perch_state == 4:
		# Bär klettert herunter, der Panda plumpst - zurück auf den Weg
		swoop_t += delta
		var fall := type_id == "panda"
		var back := clampf(swoop_t / (0.4 if fall else 0.5), 0.0, 1.0)
		position = swoop_from.lerp(_sample(progress), back * back if fall else smoothstep(0.0, 1.0, back))
		if back >= 1.0:
			perch_state = 3
			land_t = EnemyMotion.LAND_TIME
			if fall:
				pause_t = 0.9   # sitzt kurz benommen da
				hit_t = EnemyMotion.HIT_TIME
				Sfx.play("bonk", -4.0, 0.9, 0.08, 0.0)
				Fx.float_text(position + Vector2(0, -50), L.t("PANDA_FALL"), Color(1.8, 1.8, 1.8), 18, 30, 1.0)
				Fx.burst(position + Vector2(0, 10), Color(1.0, 0.9, 0.7, 0.7), 10, 100.0, 0.35, 0.4)
		return
	if not is_instance_valid(perch_tower):
		_owl_leave()
		return
	var spot := perch_tower.global_position + Vector2(0, 3)
	if perch_state == 1:
		swoop_t += delta
		gait_t += delta * 1.2
		var k := clampf(swoop_t / 0.6, 0.0, 1.0)
		position = swoop_from.lerp(spot, smoothstep(0.0, 1.0, k))
		if absf(spot.x - swoop_from.x) > 2.0:
			facing = signf(spot.x - swoop_from.x)
		if k >= 1.0:
			perch_state = 2
			var bear := climber()
			perch_t = BEAR_SIT if bear else OWL_PERCH
			flying = false
			land_t = EnemyMotion.LAND_TIME
			perch_tower.owl_perch(perch_t)
			Sfx.play(("panda" if type_id == "panda" else "bear") if bear else "owl", -5.0, 1.0, 0.06, 0.4)
			Fx.float_text(spot + Vector2(0, -90), L.t("BEAR_CLIMB" if bear else "OWL_PERCH"), Color(1.8, 1.5, 1.0), 18, 30, 1.2)
	else:
		position = spot
		perch_t -= delta
		if perch_t <= 0.0:
			_owl_leave()


## Eule fliegt weiter: der Turm ist wieder frei, sie nimmt Kurs auf Speedy.
func _owl_leave() -> void:
	if perch_state == 2 and is_instance_valid(perch_tower):
		perch_tower.owl_leave()
	perch_tower = null
	if climber():
		# der Bär klettert wieder herunter (der Panda fällt) und läuft auf dem Weg weiter
		perch_state = 3 if dead else 4
		swoop_t = 0.0
		swoop_from = position
		return
	perch_state = 3
	flying = true
	if dead:
		return
	var c := Curve2D.new()
	var end := position + Vector2(400, 0)
	if Game.speedy != null:
		end = Game.speedy.global_position + Vector2(-30, -20)
	c.add_point(position, Vector2.ZERO, Vector2(randf_range(40.0, 120.0), randf_range(-160.0, -60.0)))
	c.add_point(end)
	curve = c
	path_length = c.get_baked_length()
	progress = 0.0
	act_t = EnemyMotion.ACT_TIME


## Festdrache: fällt ein Teil weg, folgt der dahinter dem davor.
func _unlink() -> void:
	if follower != null and is_instance_valid(follower):
		follower.lead = lead if (lead != null and is_instance_valid(lead)) else null
	if lead != null and is_instance_valid(lead):
		lead.follower = follower if (follower != null and is_instance_valid(follower)) else null
	lead = null
	follower = null


# ---------------------------------------------------------------- Biber: Schwanzschlag

## Springt mit dem Hintern voran zum Turm und haut ihn mit dem Schwanz k.o.
## (nur gezeichnet versetzt - für Türme und Weg bleibt er, wo er ist).
func _start_slap(target: Node2D) -> void:
	slap_target = target
	slap_anim = SLAP_TIME
	slap_return = facing
	slap_ready = false
	# mit dem Rücken zum Turm
	slap_facing = -1.0 if target.position.x >= position.x else 1.0
	z_index = 2   # vor dem Turm


func slap_elapsed() -> float:
	return SLAP_TIME - slap_anim


func _process_slap(delta: float) -> void:
	if slap_anim <= 0.0:
		return
	var before := slap_elapsed()
	slap_anim = maxf(0.0, slap_anim - delta)
	if before < SLAP_HIT and slap_elapsed() >= SLAP_HIT:
		_slap_hit()
	if slap_anim <= 0.0:
		slap_target = null
		facing = slap_return
		z_index = 0


func _slap_hit() -> void:
	if not is_instance_valid(slap_target):
		return   # inzwischen verkauft
	slap_target.knock_out(3.0, -slap_facing)
	var top := slap_target.global_position + Vector2(0, -14)
	Sfx.play("bonk", -1.0, 0.9, 0.05, 0.0)
	Fx.float_text(top + Vector2(0, -80), L.t("THWACK"), Color(1.3, 0.95, 0.35), 24, 25, 1.0)
	Fx.ring(top + Vector2(0, 14), Color(0.95, 0.75, 0.4, 0.8), 56.0, 0.3, 3.0)
	Fx.burst(top + Vector2(0, 30), Color(0.7, 0.6, 0.48, 0.55), 8, 110.0, 0.45, 0.5)
	Game.shake(0.18)


## Versatz beim Schlag: x/y = am Boden, z = Sprunghöhe.
func _slap_offset() -> Vector3:
	if slap_anim <= 0.0 or not is_instance_valid(slap_target):
		return Vector3.ZERO
	var el := slap_elapsed()
	# so steht er, dass der Schwanz mitten auf dem Turm landet
	var spot := slap_target.position + Vector2(slap_facing * 76.0, -34.0) - position
	var k := 1.0
	var high := 0.0
	if el < 0.22:
		k = 0.0
	elif el < SLAP_HIT:
		var u := (el - 0.22) / (SLAP_HIT - 0.22)
		k = minf(1.0, u * 1.2)
		high = -sin(u * PI) * 42.0
	elif el >= SLAP_BACK:
		var u := (el - SLAP_BACK) / (SLAP_TIME - SLAP_BACK)
		k = 1.0 - u
		high = -sin(u * PI) * 26.0
	var ground := spot * smoothstep(0.0, 1.0, k)
	return Vector3(ground.x, ground.y, high)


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
	act_t = EnemyMotion.ACT_TIME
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
	if type_id == "knight" and shield_t > 0.0:
		amount *= 0.3
	elif type_id == "gymbro" and shield_t > 0.0:
		amount *= 0.5
	if type_id == "snail":
		if shell_t > 0.0:
			amount *= 0.15
		elif shell_cd <= 0.0 and hp - amount < max_hp * 0.85 and hp - amount > 0.0:
			_hide_in_shell()
	hp -= amount
	if do_flash:
		flash = 0.08
		if hit_cd <= 0.0:
			hit_t = EnemyMotion.HIT_TIME
			hit_cd = 0.45 if boss else 0.26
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
	act_t = EnemyMotion.ACT_TIME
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
	act_t = EnemyMotion.ACT_TIME
	Sfx.play("moo_angry", -2.0, 1.0, 0.06, 0.3)
	Fx.float_text(position + Vector2(0, -60), L.t("MOO_ANGRY"), Color(2.4, 0.6, 0.4), 22, 40, 1.3)
	Fx.ring(position, Color(2.4, 0.5, 0.3, 0.8), 90.0, 0.4, 4.0)
	Fx.burst(position + Vector2(facing * 40.0, -20), Color(1.8, 1.8, 1.9, 0.8), 14, 120.0, 0.5)


## Schnecke: zieht sich kurz ins Häuschen zurück.
func _hide_in_shell() -> void:
	act_t = EnemyMotion.ACT_TIME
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
	elif type_id == "snowcat":
		factor = lerpf(factor, 1.0, 0.7)  # die Raupen fahren einfach weiter
	slow_factor = minf(slow_factor, factor)
	slow_time = maxf(slow_time, duration)


## Schneeball mitten ins Gesicht: klebt kurz und bremst ein bisschen.
func snow_hit(factor: float, duration: float) -> void:
	snow_t = 0.9
	snow_side = randf_range(-0.4, 0.4)
	apply_slow(factor, duration)


## Seifenblase: kleine Gegner schweben ein Stück zurück, grosse kleben kurz im Schaum.
func trap_bubble(distance: float, duration: float) -> void:
	if bubble_t > 0.0 or bubble_cd > 0.0 or perching():
		return
	if boss or radius > 16.0 or burrowed:
		apply_slow(0.7, 1.0)
		Fx.burst(position + Vector2(0, -radius), Color(1.2, 1.5, 2.2, 0.8), 8, 90.0, 0.3, 0.4)
		return
	bubble_t = duration
	bubble_back = distance / duration


## Portal-Kanone: verschwindet im orangen Portal und taucht weiter hinten aus dem
## blauen wieder auf. Je grösser, desto kürzer der Sprung; Endgegner nur ein Stück.
func warp(distance: float) -> void:
	if dead or warp_cd > 0.0 or warp_in_t > 0.0 or warp_out_t > 0.0 or burrowed:
		return
	var k := clampf(20.0 / radius, 0.6, 1.0) * (0.75 if boss else 1.0)
	warp_dist = distance * k
	warp_in_t = WARP_TIME
	warp_cd = 5.0 if boss else 1.2
	PortalFx.spawn(get_parent(), _portal_spot(), position, true, radius)


## Portalfalle: hineinfallen und darin warten.
func trap_capture(t: Node2D) -> void:
	trap = t
	warp_dist = 0.0
	warp_in_t = WARP_TIME
	PortalFx.spawn(get_parent(), _portal_spot(), position, true, radius)


## Portalfalle schliesst sich: ein Stück weiter hinten wieder herauskommen.
func trap_release(distance: float, dmg: float) -> void:
	trap = null
	visible = true
	warp_in_t = 0.0
	var k := clampf(20.0 / radius, 0.6, 1.0) * (0.75 if boss else 1.0)
	progress = maxf(0.0, progress - distance * k)
	position = _sample(progress)
	warp_out_t = WARP_TIME
	warp_cd = 1.5
	PortalFx.spawn(get_parent(), _portal_spot(), position, false, radius)
	Fx.burst(position, Color(0.6, 1.4, 2.6), 10, 120.0, 0.35, 0.4)
	if dmg > 0.0:
		take_damage(dmg)


func can_warp() -> bool:
	return not dead and warp_pending == 0 and warp_cd <= 0.0 and warp_in_t <= 0.0 and warp_out_t <= 0.0 \
		and not perching()


## Portale liegen am Boden unter den Füssen, für Fliegendes stehen sie in der Luft.
func _portal_spot() -> Vector2:
	return position + (Vector2(0, -radius * 0.3) if flying else Vector2(0, radius * 0.6))


func _process_warp(delta: float) -> void:
	if warp_in_t > 0.0:
		warp_in_t -= delta
		var k := clampf(warp_in_t / WARP_TIME, 0.0, 1.0)
		scale = Vector2(lerpf(0.35, 1.0, k), k)
		if warp_in_t <= 0.0:
			if trap != null:
				visible = false   # wartet im Portal
				return
			progress = maxf(0.0, progress - warp_dist)
			position = _sample(progress)
			if hovering:
				hovering = false
				if rain_on:
					rain_on = false
					Sfx.loop_stop("rain")
			warp_out_t = WARP_TIME
			PortalFx.spawn(get_parent(), _portal_spot(), position, false, radius)
			Fx.burst(position, Color(0.6, 1.4, 2.6), 10, 120.0, 0.35, 0.4)
	else:
		warp_out_t -= delta
		var k := 1.0 - clampf(warp_out_t / WARP_TIME, 0.0, 1.0)
		scale = Vector2(lerpf(0.35, 1.0, k), k) * (1.0 + sin(k * PI) * 0.12)
		if warp_out_t <= 0.0:
			scale = Vector2.ONE
			land_t = EnemyMotion.LAND_TIME


## Föhn: Fliegendes wird zurückgeblasen, eine Gewitterwolke über Speedy weggepustet.
func blow(push: float) -> void:
	if boss:
		push *= 0.3
	blow_push = maxf(blow_push, push)
	blown_t = 0.2
	if hovering:
		hovering = false
		if rain_on:
			rain_on = false
			Sfx.loop_stop("rain")


## Katzenminze: Katzen bleiben verzückt stehen (Endgegner nur halb so lange).
func catnip(duration: float) -> void:
	if family != "cat" or dead:
		return
	if boss:
		duration *= 0.5
	pause_t = maxf(pause_t, duration)
	daze_t = duration
	Fx.float_text(position + Vector2(0, -40 - radius), L.arr("CATNIP_LINES").pick_random(), Color(0.8, 2.0, 0.9), 16, 30, 1.2)


## Schreckhafter Sprung nach hinten (z.B. Katzen vor Gurken).
func knockback(distance: float) -> void:
	if boss or flying or perching():
		return
	knock_t = 0.35
	knock_v = distance / knock_t


func _die() -> void:
	dead = true
	remove_from_group("enemies")
	if perching():
		_owl_leave()
	_unlink()
	Game.add_treats(reward)
	Game.register_kill(int(TYPES[type_id]["reward"]) * 10)
	var big := boss or type_id == "terrier"
	match type_id:
		"mouse": Sfx.play("squeak", -12.0, 1.4, 0.15, 0.15)
		"crow": Sfx.play("crow", -10.0, 1.3, 0.1, 0.3)
		"raccoon": Sfx.play("raccoon", -8.0, 1.1, 0.1, 0.3)
		"kitten": Sfx.play("meow", -10.0, 1.4, 0.1, 0.3)
		"cow": Sfx.play("moo", -8.0, 1.3, 0.08, 0.3)
		"snail": Sfx.play("slime", -8.0, 0.8, 0.1, 0.3)
		"ptero": Sfx.play("ptero", -10.0, 1.3, 0.1, 0.3)
		"bat": Sfx.play("bat", -12.0, 1.3, 0.1, 0.3)
		"owl": Sfx.play("owl", -10.0, 1.3, 0.08, 0.5)
		"bear": Sfx.play("bear", -8.0, 1.25, 0.08, 0.3)
		"panda": Sfx.play("panda", -8.0, 1.25, 0.08, 0.3)
		"clownfish", "parrotfish", "angler": Sfx.play("splash", -10.0, 1.1, 0.1, 0.2)
		"pig": Sfx.play("pig", -6.0, 1.3, 0.1, 0.2)
		"penguin": Sfx.play("penguin", -8.0, 1.3, 0.1, 0.2)
	_stop_loops()
	if type_id == "whale":
		# Timmy bläht sich auf und platzt (siehe EnemyMotion "inflate")
		Fx.float_text(position + Vector2(0, -12), "+%d" % reward, Color(2.0, 1.6, 0.4), 22, 45, 0.9)
		_vanish()
		return
	if type_id == "dragon_seg":
		# ein Körperteil: kleiner Abgang (das grosse Feuerwerk gibt es für den Kopf)
		Sfx.play("explosion", -8.0, 1.2, 0.05, 0.2)
		Fx.burst(position + Vector2(0, -50), Color(2.4, 1.4, 0.4), 30, 260.0, 0.6, 0.7)
		Fx.float_text(position + Vector2(0, -12), "+%d" % reward, Color(2.0, 1.6, 0.4), 20, 45, 0.9)
		Game.shake(0.25)
		_vanish()
		return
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
			"rasta": L.t("RASTA_LEAVES"), "witnesses": L.t("WITNESSES_LEAVES"), "kids": L.t("KIDS_LEAVES"),
			"skier": L.t("SKIER_LEAVES"), "snowcat": L.t("SNOWCAT_LEAVES"), "trex": L.t("TREX_LEAVES"), "teacher": L.t("TEACHER_LEAVES"),
			"ufo": L.t("UFO_LEAVES"), "alphorn": L.t("ALPHORN_LEAVES"), "dragon": L.t("DRAGON_LEAVES"),
			"shark": L.t("SHARK_LEAVES"), "guitarist": L.t("GUITARIST_LEAVES"), "drummer": L.t("DRUMMER_LEAVES"),
			"gnome": L.t("GNOME_LEAVES"), "horseman": L.t("HORSEMAN_LEAVES"),
			"waitress": L.t("WAITRESS_LEAVES"), "pirate": L.t("PIRATE_LEAVES"), "knight": L.t("KNIGHT_LEAVES"),
			"sandman": L.t("SANDMAN_LEAVES"), "crab": L.t("CRAB_LEAVES"), "polarbear": L.t("POLARBEAR_LEAVES"),
			"gymbro": L.t("GYMBRO_LEAVES"), "retrobot": L.t("RETROBOT_LEAVES"), "capoeira": L.t("CAPOEIRA_LEAVES")}.get(type_id, "")
		Fx.float_text(position + Vector2(0, -70), line, Color(1.4, 1.4, 1.6), 22, 40, 2.2)
		Game.shake(0.7)
	_vanish()


## Abgang: purzeln, abstürzen, flüchten ... je nach Figur (EnemyMotion.EXITS).
func _vanish() -> void:
	# der Abgang beginnt dort, wo die Figur gezeichnet ist (Biber mitten im Sprung)
	var off := _slap_offset()
	position += Vector2(off.x, off.y + off.z)
	slap_anim = 0.0
	slap_target = null
	slap_ready = false
	z_index = 0
	flash = 0.0
	hit_t = 0.0
	act_t = 0.0
	land_t = 0.0
	burn_t = 0.0
	zap_show = 0.0
	snow_t = 0.0
	bubble_t = 0.0
	daze_t = 0.0
	rally_t = 0.0
	beam_t = 0.0
	beam_target = null
	warp_in_t = 0.0
	warp_out_t = 0.0
	scale = Vector2.ONE
	waffles.clear()
	vanish_t = 0.0
	burrowed = false
	hovering = false
	disguised = false
	modulate = Color.WHITE
	queue_redraw()   # ohne Lebensbalken
	EnemyMotion.exit(self)


## Punkt auf dem eigenen Weg (für die Flucht beim Abgang).
func path_position(at_progress: float) -> Vector2:
	return _sample(at_progress)


## 0..1: holt gerade zur nächsten Aktion aus.
func wind_amount() -> float:
	if dead or act_t > 0.0:
		return 0.0
	var left := ability_t
	match type_id:
		"cloud":
			left = zap_t if hovering else 999.0
		"marmot":
			if burrowed:
				return 0.0
		"robot", "terrier", "master", "mistress", "neighbor", "rasta", "kids", "witnesses", "postman", "doppelganger", "santa", "krampus", "snowcat", "trex", "teacher", "ufo", "alphorn", "dragon", "angler", "shark", "whale", "guitarist", "drummer", "gnome", "horseman", "waitress", "pirate", "knight", "sandman", "crab", "polarbear", "gymbro", "retrobot", "capoeira":
			pass
		_:
			return 0.0
	return smoothstep(0.0, 1.0, 1.0 - clampf(left / EnemyMotion.WIND_TIME, 0.0, 1.0))


## 1..0: schwingt nach der Aktion aus.
func act_amount() -> float:
	return act_t / EnemyMotion.ACT_TIME


## Dauerschleifen und Musik, die dieser Gegner mitgebracht hat, wieder abstellen.
func _stop_loops() -> void:
	match type_id:
		"robot": Sfx.vacuum_stop()
		"postman": Sfx.loop_stop("scooter")
		"reindeer": Sfx.loop_stop("reindeer")
		"santa": Sfx.loop_stop("sleigh")
		"skier": Sfx.loop_stop("ski")
		"snowcat": Sfx.loop_stop("snowcat")
		"ufo": Sfx.loop_stop("ufo")
		"bees": Sfx.bees_stop()
		"mistress": Sfx.bike_stop()
		"neighbor": Sfx.loop_stop("lawnmower")
		"rasta": Sfx.reggae_stop()
		"kids": Sfx.loop_stop("giggle")
		"dragon", "dragon_seg": Sfx.loop_stop("dragon")
		"angler": Sfx.loop_stop("angler")
		"shark": Sfx.loop_stop("shark")
		"drummer": Sfx.loop_stop("drums")
		"horseman", "knight": Sfx.loop_stop("gallop")
		"cloud":
			if rain_on:
				rain_on = false
				Sfx.loop_stop("rain")


func _reach_speedy() -> void:
	dead = true
	remove_from_group("enemies")
	_unlink()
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
	DrawUtil.disc(self, center, r, _c(col), rot)


func _poly(pts: Array, col: Color) -> void:
	DrawUtil.fill(self, PackedVector2Array(pts), _c(col))


## Teil der Figur um einen Gelenkpunkt drehen/verschieben/skalieren (bis _body()).
func _part(pivot: Vector2, rot: float, off: Vector2 = Vector2.ZERO, scl: Vector2 = Vector2.ONE, parent: Transform2D = Transform2D.IDENTITY) -> Transform2D:
	var xf := parent * Transform2D(rot, scl, 0.0, pivot + off) * Transform2D(0.0, -pivot)
	draw_set_transform_matrix(base_xf * xf)
	return xf


## Wie _part, aber für einen Kopf: Mütze und Haube gehen mit.
func _head(pivot: Vector2, rot: float, off: Vector2 = Vector2.ZERO, index: int = 0, parent: Transform2D = Transform2D.IDENTITY) -> Transform2D:
	head_xf[index] = _part(pivot, rot, off, Vector2.ONE, parent)
	return head_xf[index]


func _body() -> void:
	draw_set_transform_matrix(base_xf)


## Auge: blinzelt, kneift bei Treffern zu, besiegt ein X.
func _eye(p: Vector2, r: float = 1.6, col: Color = BLACK) -> void:
	var w := maxf(2.0, r * 1.3)
	if dead and gone_style != "flee" and gone_style != "fly":
		DrawUtil.line(self, p + Vector2(-w, -w), p + Vector2(w, w), _c(col), 1.4)
		DrawUtil.line(self, p + Vector2(-w, w), p + Vector2(w, -w), _c(col), 1.4)
	elif blink_t > 0.0 or hit_t > EnemyMotion.HIT_TIME * 0.6:
		DrawUtil.line(self, p + Vector2(-w, 0), p + Vector2(w, 0), _c(col), 1.4)
	else:
		DrawUtil.dot(self, p, r, _c(col))


## Bein mit Knie: schwingt im Schritt und hebt den Fuss beim Vorholen.
func _leg(hip: Vector2, foot: Vector2, phase: float, stride: float, col: Color, width: float, bend: float = 2.0) -> Vector2:
	var f := foot + Vector2(sin(phase) * stride, -maxf(0.0, cos(phase)) * stride * 0.8)
	var knee := (hip + f) * 0.5 + Vector2(bend + maxf(0.0, cos(phase)) * 2.0, 0.0)
	DrawUtil.line(self, hip, knee, _c(col), width)
	DrawUtil.line(self, knee, f, _c(col), width)
	DrawUtil.dot(self, knee, width * 0.5, _c(col))
	return f


func _draw() -> void:
	if burrowed:
		_draw_mound()
		return
	var slap := _slap_offset()
	var shift := Vector2(slap.x, slap.y)
	var hop := EnemyMotion.lift(self) + slap.z
	if slap_anim > 0.0:
		facing = slap_facing
	# Schatten: wird kleiner, je höher die Figur ist
	var near := clampf(1.0 + hop / 120.0, 0.6, 1.1)
	if not dead:
		if perching():
			pass   # die Eule sitzt auf dem Turm, der hat schon einen Schatten
		elif flying:
			DrawUtil.disc(self, Vector2(0, 36), Vector2(radius * 0.8, radius * 0.25) * near, Color(0, 0, 0, 0.22))
		else:
			DrawUtil.disc(self, shift + Vector2(0, radius * 0.7), Vector2(radius * 1.1, radius * 0.35) * near, Color(0, 0, 0, 0.3))
	var s: float = DRAW_SCALE.get(type_id, 1.0)
	var tilt := 0.0
	if Game.disco_level > 0.0:
		# Disco: alle hüpfen im Takt und wiegen sich hin und her
		var beat := Sfx.dj_beat() + float(get_instance_id() % 4) * 0.5
		hop -= absf(sin(beat * PI)) * (12.0 if boss else 8.0) * Game.disco_level
		tilt = sin(beat * PI * 0.5) * 0.28 * Game.disco_level
	base_xf = EnemyMotion.base(self, hop, shift, tilt, s)
	head_xf[0] = Transform2D.IDENTITY
	head_xf[1] = Transform2D.IDENTITY
	_body()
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
		"skier": _draw_skier()
		"snowcat": _draw_snowcat()
		"ptero": _draw_ptero()
		"trex": _draw_trex()
		"teacher": _draw_teacher()
		"ufo": _draw_ufo()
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
		"bat": _draw_bat()
		"owl": _draw_owl()
		"alphorn": _draw_alphorn()
		"dragon": _draw_dragon_head()
		"dragon_seg": _draw_dragon_seg()
		"bear": _draw_bear()
		"panda": _draw_bear(true)
		"gnome": _draw_gnome()
		"horseman": _draw_horseman()
		"waitress": _draw_waitress()
		"pirate": _draw_pirate()
		"knight": _draw_knight()
		"sandman": _draw_sandman()
		"pig": _draw_pig()
		"penguin": _draw_penguin()
		"crab": _draw_crab()
		"polarbear": _draw_polarbear()
		"gymbro": _draw_gymbro()
		"retrobot": _draw_retrobot()
		"capoeira": _draw_capoeira()
		"clownfish": _draw_clownfish()
		"parrotfish": _draw_parrotfish()
		"angler": _draw_angler()
		"shark": _draw_shark()
		"whale": _draw_whale()
		"guitarist": _draw_guitarist()
		"drummer": _draw_drummer()
	if Game.space or Game.xmas or Game.scarf or Game.swiss or Game.lantern or Game.facepaint or Game.diving or Game.irish \
			or Game.tyrolean or Game.pirate_hat or Game.musketeer or Game.dream or Game.beach or Game.glacier or Game.gym or Game.retro or Game.carnival:
		_draw_helmets()
	if snow_t > 0.0:
		_draw_snow_face()
	if daze_t > 0.0:
		_body()
		for k in 3:
			var a := anim_t * 4.0 + k * TAU / 3.0
			DrawUtil.dot(self, Vector2(cos(a) * radius * 0.8, -radius * 1.9 + sin(a) * 4.0), 3.0, Color(0.7, 2.0, 0.8, 0.8))
	if bubble_t > 0.0:
		_body()
		var br := radius * 1.35
		var c := Vector2(0, -radius * 0.6)
		DrawUtil.disc(self, c, Vector2(br, br), Color(0.7, 0.85, 1.2, 0.16))
		DrawUtil.arc(self, c, br, 0.0, TAU, 20, Color(1.1, 1.0, 1.6, 0.6), 1.8)
		DrawUtil.arc(self, c, br * 0.7, -2.4, -1.4, 6, Color(2.0, 2.0, 2.2, 0.7), 2.0)
	draw_set_transform(shift + Vector2(0, hop), 0.0, Vector2.ONE)
	if zap_show > 0.0:
		_draw_bolt()
	if burn_t > 0.0:
		_draw_flames()
	if not waffles.is_empty():
		_draw_waffles(s)
	draw_set_transform(shift, 0.0, Vector2.ONE)
	if (hp < max_hp or boss) and not dead:
		var w := radius * (3.4 if boss else 2.4)
		var y: float = -BAR_TOP.get(type_id, radius * 2.0 + 14.0)
		if Game.space or Game.xmas:
			y -= 10.0
		elif Game.swiss or Game.lantern or Game.diving or Game.irish or Game.tyrolean or Game.pirate_hat or Game.musketeer or Game.dream or Game.beach or Game.glacier or Game.gym or Game.retro:
			y -= 16.0
		elif Game.carnival:
			y -= 26.0   # über den Federn   # über dem Fähnchen, der Laterne bzw. der Taucherhaube
		y += EnemyMotion.lift(self) if (perching()) else 0.0
		var ratio := clampf(hp / max_hp, 0.0, 1.0)
		DrawUtil.box(self, Rect2(-w / 2.0 - 1, y - 1, w + 2, 7), Color(0, 0, 0, 0.6))
		DrawUtil.box(self, Rect2(-w / 2.0, y, w * ratio, 5), Color(1.6, 0.3, 0.3).lerp(Color(0.4, 1.6, 0.5), ratio))
		if boss and type_id != "dragon_seg":
			draw_string(ThemeDB.fallback_font, Vector2(-100, y - 6), display_name, HORIZONTAL_ALIGNMENT_CENTER, 200, 15, Color(1.0, 0.85, 0.5))
	if disguised:
		draw_string(ThemeDB.fallback_font, Vector2(-6, -radius * 2.0 - 26.0), "?", HORIZONTAL_ALIGNMENT_CENTER, -1, 26, Color(2, 2, 0.8))


func _draw_mouse() -> void:
	var cyc := gait_t * 22.0
	var sniff := sin(anim_t * 31.0) * 0.8
	var hd := Vector2(0, -absf(sin(cyc)) * 1.2)
	head_xf[0] = Transform2D(0.0, hd)
	# Schwanz: Welle läuft nach hinten, die Spitze schwingt stärker
	var tail := PackedVector2Array()
	for i in 9:
		tail.append(Vector2(-12.0 - i * 3.6, 2.0 + sin(anim_t * 9.0 - i * 0.7) * (1.0 + i * 0.45)))
	DrawUtil.stroke(self, tail, _c(Color(0.85, 0.55, 0.6)), 2.0)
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
	_eye(Vector2(15, -5) + hd, 1.7, Color(0.02, 0.02, 0.02))
	# Schnüffelnase und zuckende Schnurrhaare
	_e(Vector2(20 + sniff * 0.4, -2) + hd, Vector2(2.2, 2.0), Color(1.0, 0.55, 0.65))
	for k in 2:
		DrawUtil.line(self, Vector2(18, -1 + k * 2) + hd, Vector2(27, -3 + k * 5 + sniff) + hd, Color(0.9, 0.9, 0.9, 0.5), 1.0)


func _draw_crow() -> void:
	var w := gait_t * 14.0
	var flap := sin(w)
	var tip := sin(w - 0.9)   # die Flügelspitze hinkt hinterher
	var black := Color(0.09, 0.09, 0.12)
	var caw := maxf(0.0, sin(anim_t * 3.0) - 0.75) * 4.0   # krächzt zwischendurch
	# hinterer Flügel
	_poly([Vector2(0, -4), Vector2(10, -4), Vector2(6, -8 - 12.0 * flap), Vector2(0, -8 - 18.0 * tip)], black)
	# Schwanz steuert mit
	_part(Vector2(-14, 0), sin(w - 1.6) * 0.3)
	_poly([Vector2(-14, -2), Vector2(-30, -7), Vector2(-30, 7), Vector2(-14, 3)], Color(0.1, 0.1, 0.13))
	_body()
	# angezogene Füsschen baumeln
	for x: float in [-5.0, 1.0]:
		DrawUtil.line(self, Vector2(x, 6), Vector2(x - 5.0, 12.0 + sin(w - 2.0) * 2.0), _c(Color(0.3, 0.3, 0.33)), 1.6)
	_e(Vector2.ZERO, Vector2(17.5, 10.5), RIM)
	_e(Vector2.ZERO, Vector2(16, 9), black)
	# Kopf gleicht den Flügelschlag aus
	_head(Vector2(9, -2), -sin(w) * 0.12 - caw * 0.12, Vector2(0, -cos(w) * 2.0))
	_e(Vector2(14, -5), Vector2(9.5, 9.5), RIM)
	_e(Vector2(14, -5), Vector2(8, 8), black)
	_poly([Vector2(20, -8), Vector2(31, -4 - caw * 2.0), Vector2(20, -4)], Color(1.0, 0.65, 0.15))
	_poly([Vector2(20, -3.5), Vector2(29, -2 + caw * 3.0), Vector2(20, -1)], Color(0.85, 0.5, 0.1))
	_eye(Vector2(16, -7), 2.2, Color(1.8, 1.5, 0.3))
	_body()
	# vorderer Flügel: Arm und nachziehende Schwungfedern
	var joint_a := Vector2(4, -5 - 14.0 * flap)
	var joint_b := Vector2(-9, -5 - 12.0 * flap)
	var wing := Color(0.18, 0.18, 0.24)
	_poly([Vector2(-6, -3), Vector2(8, -3), joint_a, joint_b], wing)
	_poly([joint_a, joint_b, Vector2(-18, -7 - 24.0 * tip), Vector2(-8, -8 - 27.0 * tip)], wing)


func _draw_kitten() -> void:
	var light := coat.lightened(0.25)
	var h := absf(sin(gait_t * 10.0))   # Höhe im Hüpfer (0 = am Boden)
	var hd := Vector2(0, cos(gait_t * 10.0) * 1.3)   # Kopf federt etwas hinterher
	head_xf[0] = Transform2D(0.0, hd)
	# Schwanz: schwingt verzögert, die Spitze ringelt sich
	var tail := PackedVector2Array()
	for i in 7:
		var t := i / 6.0
		tail.append(Vector2(-10.0 - t * 7.0 + sin(anim_t * 5.0 - t * 2.2) * t * 4.0,
			-2.0 - t * 15.0 + sin(anim_t * 6.0 - t * 1.8) * (1.0 + t * 3.0)))
	DrawUtil.stroke(self, tail, _c(coat.darkened(0.2)), 4.0)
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
		if blink_t > 0.0 or hit_t > 0.1 or dead:
			_eye(Vector2(ex, -9) + hd, 2.2, Color(0.05, 0.05, 0.08))
		else:
			_e(Vector2(ex, -9) + hd, Vector2(2.8, 3.2), Color(0.05, 0.05, 0.08))
			_e(Vector2(ex + 0.8, -10.2) + hd, Vector2(1.0, 1.0), Color(2.0, 2.0, 2.0))
	_e(Vector2(11, -4.5) + hd, Vector2(1.3, 1.0), Color(1.0, 0.5, 0.6))


func _draw_raccoon() -> void:
	var g := gait_t * 11.0
	var grey := Color(0.48, 0.47, 0.5)
	var mask := Color(0.1, 0.1, 0.12)
	var paw := Color(0.18, 0.18, 0.2)
	# Ringelschwanz: die Welle läuft bis zur Spitze
	for i in 5:
		var wave := sin(g * 0.5 - i * 0.8) * (1.0 + i * 1.3)
		_e(Vector2(-18.0 - i * 5.0, -6.0 - i * 3.0 + wave), Vector2(5, 5), grey if i % 2 == 0 else Color(0.15, 0.15, 0.17))
	for i in 4:
		var x: float = [-12.0, -5.0, 6.0, 13.0][i]
		_e(_leg(Vector2(x, 4), Vector2(x, 14), g + i * PI * 0.5, 4.5, paw, 4.5, 2.0 if i < 2 else -1.5), Vector2(3, 1.8), paw)
	_e(Vector2.ZERO, Vector2(20.5, 13), RIM)
	_e(Vector2.ZERO, Vector2(19, 11.5), grey)
	# schaut sich verstohlen um
	var peek := sin(anim_t * 1.6)
	_head(Vector2(12, -5), sin(g - 1.0) * 0.1 + peek * 0.14, Vector2(0, sin(g * 2.0 - 1.0) * 1.2))
	_e(Vector2(17, -11), Vector2(11, 9.5), RIM)
	_e(Vector2(17, -11), Vector2(10, 8.5), Color(0.78, 0.77, 0.78))
	var flick := sin(ear_t / 0.25 * PI) * 3.0
	_poly([Vector2(10, -17), Vector2(11 - flick, -26 + flick), Vector2(17, -19)], grey)
	_poly([Vector2(19, -19), Vector2(24 + sin(g - 2.0), -26), Vector2(25, -16)], grey)
	# Die typische Räubermaske, die Augen huschen hin und her
	_e(Vector2(18, -12), Vector2(9, 3.6), mask)
	_eye(Vector2(15 + peek, -12.5), 1.6, Color(1.8, 1.6, 0.8))
	_eye(Vector2(22 + peek, -12.5), 1.6, Color(1.8, 1.6, 0.8))
	_e(Vector2(28, -8 + sin(anim_t * 24.0) * 0.6), Vector2(2.4, 2.0), Color(0.05, 0.05, 0.05))
	_body()


## Wandernder Erdhügel, solange das Murmeltier unter der Erde gräbt.
func _draw_mound() -> void:
	var wob := sin(anim_t * 18.0) * 1.5
	DrawUtil.disc(self, Vector2(0, 4), Vector2(22, 9), Color(0, 0, 0, 0.3))
	DrawUtil.disc(self, Vector2(0, wob * 0.3), Vector2(20, 10 + wob), Color(0.36, 0.26, 0.17))
	DrawUtil.disc(self, Vector2(-3, -3), Vector2(12, 5), Color(0.48, 0.36, 0.24))
	for k in 4:
		var a := anim_t * 6.0 + k * 1.7
		DrawUtil.dot(self, Vector2(cos(a) * 16.0, -4.0 + sin(a * 1.3) * 5.0), 2.2, Color(0.42, 0.31, 0.2))


func _draw_flames() -> void:
	for k in 3:
		var x := (k - 1) * radius * 0.6
		var h := radius * (1.0 + 0.4 * sin(anim_t * 20.0 + k * 2.0))
		var base := Vector2(x, -radius * 0.4)
		draw_colored_polygon(PackedVector2Array([base + Vector2(-5, 0), base + Vector2(0, -h), base + Vector2(5, 0)]), Color(2.6, 1.0, 0.2, 0.85))
		draw_colored_polygon(PackedVector2Array([base + Vector2(-2.5, 0), base + Vector2(0, -h * 0.55), base + Vector2(2.5, 0)]), Color(3.0, 2.4, 0.8, 0.9))


func _draw_marmot() -> void:
	var g := gait_t * 10.0
	var wind := wind_amount()   # gleich gräbt es sich ein
	var fur := Color(0.56, 0.43, 0.3)
	var dark := Color(0.36, 0.26, 0.17)
	var light := Color(0.72, 0.6, 0.45)
	for i in 4:
		var x: float = [-10.0, -4.0, 6.0, 12.0][i]
		var ph := g + i * PI * 0.5 + (anim_t * 26.0 if i >= 2 else 0.0) * ceilf(wind)   # Vorderpfoten scharren
		_leg(Vector2(x, 4), Vector2(x, 12.5), ph, 4.0, dark, 4.5, 1.5 if i < 2 else -1.0)
	_e(Vector2(-17, -1), Vector2(6, 4), dark, 0.4 + sin(g - 1.0) * 0.5)  # wippender Stummelschwanz
	_e(Vector2.ZERO, Vector2(18.5, 12.5), RIM)
	_e(Vector2.ZERO, Vector2(17, 11), fur)
	_e(Vector2(3, 3 + sin(g * 2.0 - 1.0)), Vector2(10, 6), light)  # heller Bauch wackelt nach
	_head(Vector2(10, -4), sin(g - 1.0) * 0.1 + wind * 0.3 - act_amount() * 0.4, Vector2(0, sin(g * 2.0 - 1.2)))
	_e(Vector2(15, -8), Vector2(10.5, 9.5), RIM)
	_e(Vector2(15, -8), Vector2(9.5, 8.5), fur)
	_e(Vector2(10, -16), Vector2(3.2, 3), dark, sin(ear_t / 0.25 * PI) * 0.8)  # Ohr
	_e(Vector2(21, -6), Vector2(5.5, 4.5), light)  # Schnauze
	_e(Vector2(25, -7), Vector2(2.2, 1.8), Color(0.08, 0.06, 0.05))  # Nase
	_eye(Vector2(16, -11), 1.8, Color(0.05, 0.04, 0.04))
	var chatter := maxf(0.0, sin(anim_t * 2.2)) * absf(sin(anim_t * 28.0)) * 1.5
	DrawUtil.box(self, Rect2(21, -3, 3, 3 + chatter), _c(Color(1.0, 0.98, 0.9)))  # Nagezähne mümmeln
	_body()


func _draw_bees() -> void:
	draw_texture_rect(Fx.dot_texture(), Rect2(-30, -26, 60, 48), false, Color(1.6, 1.3, 0.3, 0.18))
	_body()
	# der Schwarm stiebt bei Treffern auseinander, am Ende ganz
	var scatter := 1.0 + hit_t / EnemyMotion.HIT_TIME * 0.5 + gone_k * 2.5
	for i in 8:
		var a := anim_t * 2.6 + i * TAU / 8.0 + sin(anim_t * 4.0 + i) * 0.6
		var r := (11.0 + 7.0 * sin(anim_t * 1.7 + i * 1.3)) * scatter
		var trail := sin(gait_t * 3.0 - i * 0.7) * 5.0   # Nachzügler
		var p := Vector2(cos(a) * r + trail, sin(a) * r * 0.7 - 4.0 + sin(anim_t * 19.0 + i) * 1.2)
		var bank := cos(a) * 0.4   # legt sich in die Kurve
		var flap := absf(sin(anim_t * 40.0 + i))
		DrawUtil.disc(self, p + Vector2(-1, -3), Vector2(3, 2 + flap * 2), Color(1.6, 1.7, 2.0, 0.55), -0.5 + bank)
		DrawUtil.disc(self, p, Vector2(4.5, 3), _c(Color(1.0, 0.78, 0.1)), bank)
		var along := Vector2.from_angle(bank)
		var across := along.orthogonal() * 2.5
		var dark := _c(Color(0.08, 0.06, 0.04))
		DrawUtil.line(self, p - along + across, p - along - across, dark, 1.4)
		DrawUtil.line(self, p + along * 1.6 + across, p + along * 1.6 - across, dark, 1.4)
		DrawUtil.dot(self, p + along * 4.0, 1.6, _c(Color(0.1, 0.08, 0.05)))


func _draw_beaver() -> void:
	var slapping := slap_anim > 0.0
	var el := slap_elapsed()
	var gnawing := pause_t > 0.0 and not slapping
	var g := gait_t * 9.0
	var fur := Color(0.58, 0.38, 0.22)
	var dark := Color(0.28, 0.19, 0.12)
	# Paddelschwanz: hebt sich, sobald ein Turm in Reichweite ist, und saust dann von oben herunter
	var root_p := Vector2(-17, 0)
	var big := 1.0
	var rot := 0.12 + sin(g - 1.2) * 0.22
	var swoosh := 0.0
	if slap_ready:
		rot = 0.9 + sin(anim_t * 28.0) * 0.15
		big = 1.2
	if slapping:
		var swing_from := SLAP_HIT - 0.12
		if el < 0.22:
			rot = lerpf(0.5, 2.2, el / 0.22) + sin(anim_t * 40.0) * 0.08
			big = lerpf(1.2, 1.8, el / 0.22)
		elif el < swing_from:
			rot = 2.2
			big = 1.8
		elif el < SLAP_HIT:
			var k := (el - swing_from) / 0.12
			rot = lerpf(2.2, -0.2, k * k)
			big = 1.9
			swoosh = 1.0
		elif el < SLAP_BACK:
			var k := (el - SLAP_HIT) / (SLAP_BACK - SLAP_HIT)
			rot = -0.2 + sin(k * PI * 3.0) * 0.25 * (1.0 - k)
			big = 1.9
			swoosh = maxf(0.0, 1.0 - k * 3.0)
		else:
			var k := (el - SLAP_BACK) / (SLAP_TIME - SLAP_BACK)
			rot = lerpf(0.6, 0.12, k)
			big = lerpf(1.9, 1.0, k)
	for i in 4:
		var x: float = [-10.0, -4.0, 7.0, 13.0][i]
		if slapping:
			DrawUtil.line(self, Vector2(x, 4), Vector2(x + (6.0 if i >= 2 else -4.0), 13), _c(dark), 4.5)
		else:
			_leg(Vector2(x, 4), Vector2(x, 13.5), 0.0 if gnawing else g + i * PI * 0.5, 0.0 if gnawing else 4.0, dark, 4.5)
	_e(Vector2.ZERO, Vector2(21.5, 14), RIM)
	_e(Vector2.ZERO, Vector2(20, 12.5), fur)
	var nod := sin(anim_t * 26.0) * 0.14 + 0.15 if gnawing else sin(g - 1.0) * 0.09
	if slapping:
		nod = 0.25 if el < SLAP_HIT else -0.3
	_head(Vector2(12, -4), nod)
	_e(Vector2(18, -8), Vector2(10.5, 9.5), RIM)
	_e(Vector2(18, -8), Vector2(9.5, 8.5), fur)
	_e(Vector2(12, -16), Vector2(3, 2.6), dark, sin(ear_t / 0.25 * PI) * 0.8)
	_e(Vector2(24, -6), Vector2(5.5, 4.5), Color(0.55, 0.38, 0.24))
	_e(Vector2(28, -8), Vector2(2.4, 2.0), Color(0.06, 0.05, 0.04))
	if slapping or slap_ready:
		# kneift die Augen zusammen: jetzt gilt's
		DrawUtil.line(self, Vector2(15, -14), Vector2(22, -11.5), _c(BLACK), 2.2)
	_eye(Vector2(19, -10.5), 1.8, Color(0.05, 0.04, 0.04))
	var chomp := absf(sin(anim_t * 26.0)) * 2.0 if gnawing else 0.0
	DrawUtil.box(self, Rect2(24, -3, 4, 4 + chomp), _c(Color(1.0, 0.62, 0.15)))
	_body()
	if gnawing:
		var wob := sin(anim_t * 30.0)
		DrawUtil.disc(self, Vector2(32, 2 + wob), Vector2(9, 5), _c(Color(0.55, 0.38, 0.2)), 0.3)
		DrawUtil.disc(self, Vector2(39, 4 + wob), Vector2(2.5, 4), _c(Color(0.85, 0.7, 0.45)), 0.3)
	# Schwanz zuoberst, damit man den Schlag sieht
	_part(root_p, rot, Vector2.ZERO, Vector2(big, big))
	var paddle := Color(0.6, 0.44, 0.32)
	_poly([Vector2(-14, -3), Vector2(-25, -5), Vector2(-25, 5), Vector2(-14, 3)], dark)
	_e(Vector2(-32, 0), Vector2(14.5, 7.5), Color(0.13, 0.1, 0.08))
	_e(Vector2(-32, 0), Vector2(13, 6.2), paddle)
	for k in 4:
		DrawUtil.line(self, Vector2(-42 + k * 6, -4), Vector2(-38 + k * 6, 4), _c(paddle.lightened(0.2)), 1.1)
		DrawUtil.line(self, Vector2(-38 + k * 6, -4), Vector2(-42 + k * 6, 4), _c(paddle.lightened(0.2)), 1.1)
	_body()
	if swoosh > 0.0:
		# Wischspur von oben auf den Turm
		for k in 3:
			var r := (24.0 + k * 10.0) * big * 0.8
			DrawUtil.arc(self, root_p, r, PI + 1.7, PI + 0.1, 8, Color(0.95, 0.95, 1.0, swoosh * (0.6 - k * 0.15)), 3.5 - k * 0.7)
		if el >= SLAP_HIT:
			var hit_p := root_p + Vector2(-60, 12)
			for k in 8:
				var out := Vector2.from_angle(k * TAU / 8.0)
				DrawUtil.line(self, hit_p + out * 10.0, hit_p + out * (18.0 + (k % 2) * 9.0), Color(1.3, 1.1, 0.4, swoosh), 3.5)


## Herrchen: glatzkoepfig, an Kruecken, linkes Bein im roten Gips.
func _draw_master() -> void:
	var step := sin(gait_t * 3.0)
	var wind := wind_amount()
	var act := act_amount()
	var bob := absf(step) * 3.0
	var skin := Color(0.95, 0.78, 0.65)
	var metal := Color(0.72, 0.74, 0.8)
	var jeans := Color(0.22, 0.3, 0.5)
	DrawUtil.line(self, Vector2(-2, -50 - bob), Vector2(-8 - step * 8.0, 22), _c(metal.darkened(0.3)), 3.5)
	DrawUtil.line(self, Vector2(-2, -14 - bob), Vector2(-4 + step * 4.0, 18), _c(jeans.darkened(0.15)), 10.0)
	_e(Vector2(-2 + step * 4.0, 20), Vector2(8, 4), Color(0.12, 0.1, 0.1))
	_e(Vector2(2, -36 - bob), Vector2(19.5, 25), RIM)
	_e(Vector2(2, -36 - bob), Vector2(18, 23.5), Color(0.3, 0.52, 0.36))
	# der Bauch wippt nach und hebt sich beim Luftholen
	_e(Vector2(6, -28 - bob + sin(gait_t * 6.0 - 1.2) * 1.5 - wind * 5.0), Vector2(12 + wind * 2.0, 12 + wind * 3.0), Color(0.34, 0.58, 0.4))
	var lift := 5.0 + absf(step) * 3.0
	DrawUtil.line(self, Vector2(6, -14 - bob), Vector2(10, 0 - lift * 0.5), _c(jeans), 11.0)
	DrawUtil.line(self, Vector2(10, -2 - lift * 0.5), Vector2(13, 16 - lift), _c(Color(0.86, 0.12, 0.12)), 13.0)
	DrawUtil.line(self, Vector2(7, 2 - lift * 0.5), Vector2(15, 4 - lift * 0.5), _c(Color(1.0, 0.35, 0.35)), 1.5)
	DrawUtil.line(self, Vector2(8, 8 - lift * 0.6), Vector2(16, 10 - lift * 0.6), _c(Color(1.0, 0.35, 0.35)), 1.5)
	for k in 3:
		DrawUtil.dot(self, Vector2(16 + k * 2.5, 17 - lift + sin(anim_t * 7.0 + k * 1.4) * 1.2), 1.8, _c(skin))   # die Zehen wackeln
	var crutch_top := Vector2(10, -50 - bob)
	var crutch_foot := Vector2(24 + step * 8.0, 22)
	# beim Schimpfen fuchtelt er mit der Krücke
	var brandish := minf(1.0, act * 2.0)
	crutch_foot = crutch_foot.lerp(Vector2(70, -42 + sin(anim_t * 18.0) * 9.0), brandish)
	DrawUtil.line(self, crutch_top, crutch_foot, _c(metal), 4.0)
	DrawUtil.line(self, crutch_top + Vector2(-6, 0), crutch_top + Vector2(6, 0), _c(Color(0.25, 0.25, 0.3)), 5.0)
	var grip := crutch_top.lerp(crutch_foot, 0.38)
	DrawUtil.line(self, Vector2(8, -52 - bob), grip, _c(skin.darkened(0.1)), 7.0)
	DrawUtil.line(self, grip + Vector2(-4, 0), grip + Vector2(5, 0), _c(Color(0.2, 0.2, 0.25)), 4.0)
	var head := Vector2(6, -72 - bob)
	_head(head + Vector2(-3, 12), sin(gait_t * 6.0 - 1.2) * 0.06 - wind * 0.22 + sin(anim_t * 28.0) * act * 0.1,
		Vector2(act * 3.0, -bob * 0.2 + wind * 1.5))
	if wind > 0.0:
		# die Backen blasen sich auf und laufen rot an
		_e(head + Vector2(9, 5), Vector2(5, 4.5) * wind, Color(1.0, 0.5, 0.45))
	DrawUtil.dot(self, head, 15.0, _c(RIM))
	DrawUtil.dot(self, head, 13.5, _c(skin))
	_e(head + Vector2(-4, -8), Vector2(5, 3), Color(1.6, 1.5, 1.45), -0.4)
	_e(head + Vector2(-11, 2), Vector2(3, 4.5), skin.darkened(0.1))
	DrawUtil.arc(self, head + Vector2(-9, 4), 8.0, 1.6, 3.2, 8, _c(Color(0.45, 0.35, 0.3)), 3.0)
	DrawUtil.line(self, head + Vector2(4, -4), head + Vector2(11, -2), _c(Color(0.3, 0.2, 0.15)), 2.5)
	_eye(head + Vector2(8, 0), 1.8, Color(0.1, 0.08, 0.08))
	_e(head + Vector2(13, 3), Vector2(2.5, 3.5), skin.darkened(0.12))
	if shout_anim > 0.0:
		_e(head + Vector2(9, 9), Vector2(3.5, 3 + 2.0 * absf(sin(anim_t * 14.0))), Color(0.4, 0.08, 0.1))
	else:
		DrawUtil.line(self, head + Vector2(6, 9), head + Vector2(11, 8 + wind * 2.0), _c(Color(0.4, 0.15, 0.12)), 2.0)
	_body()


## Frauchen: braune, mittellange Haare, strampelt auf dem Indoor-Bike.
func _draw_mistress() -> void:
	var frame := Color(0.18, 0.18, 0.22)
	var skin := Color(0.96, 0.8, 0.68)
	var hair := Color(0.45, 0.27, 0.14)
	var legs_col := Color(0.25, 0.18, 0.35)
	var sprinting := sprint_t > 0.0
	var wind := wind_amount()
	var act := act_amount()
	var lean := (6.0 if sprinting else 0.0) - wind * 5.0
	# im Wiegetritt geht sie aus dem Sattel
	var rise := Vector2(0, -absf(sin(pedal)) * 2.0) + (Vector2(2, -5) if sprinting else Vector2.ZERO)
	DrawUtil.line(self, Vector2(-30, 22), Vector2(32, 22), _c(frame), 6.0)
	DrawUtil.line(self, Vector2(-22, 22), Vector2(-8, -20), _c(frame), 5.0)
	DrawUtil.line(self, Vector2(-4, 4), Vector2(24, -28), _c(frame), 5.0)
	DrawUtil.line(self, Vector2(24, 22), Vector2(24, 4), _c(frame), 5.0)
	DrawUtil.dot(self, Vector2(24, 4), 13.0, _c(Color(0.3, 0.3, 0.36)))
	DrawUtil.dot(self, Vector2(24, 4), 9.0, _c(Color(0.62, 0.64, 0.7)))
	for k in 3:
		var a := pedal * 2.0 + k * TAU / 3.0
		DrawUtil.line(self, Vector2(24, 4), Vector2(24, 4) + Vector2.from_angle(a) * 9.0, _c(Color(0.25, 0.25, 0.3)), 2.0)
	DrawUtil.box(self, Rect2(-16, -24, 18, 5), _c(Color(0.12, 0.12, 0.14)))
	DrawUtil.line(self, Vector2(22, -30), Vector2(32, -32), _c(Color(0.12, 0.12, 0.14)), 4.0)
	var crank := Vector2(-2, 6)
	var hip := Vector2(-6, -26) + rise
	for side in [0.0, PI]:
		var pedal_pos: Vector2 = crank + Vector2.from_angle(pedal + side) * 9.0
		var mid: Vector2 = (hip + pedal_pos) / 2.0
		var knee: Vector2 = mid + (pedal_pos - hip).normalized().orthogonal() * -12.0
		var shade: float = 1.0 if side == 0.0 else 0.75
		var lc := Color(legs_col.r * shade, legs_col.g * shade, legs_col.b * shade)
		DrawUtil.line(self, hip, knee, _c(lc), 8.0)
		DrawUtil.line(self, knee, pedal_pos, _c(lc), 7.0)
		_e(pedal_pos + Vector2(3, 1), Vector2(6, 3), Color(0.95 * shade, 0.95 * shade, 1.0 * shade))
	var shoulder := Vector2(10 + lean, -52 + (3.0 if sprinting else 0.0)) + rise + Vector2(sin(pedal) * 1.5, 0)
	DrawUtil.line(self, hip, shoulder, _c(Color(0.92, 0.35, 0.55)), 16.0)
	DrawUtil.line(self, shoulder, Vector2(24, -32), _c(skin), 5.5)
	var head := Vector2(16 + lean, -66 + (4.0 if sprinting else 0.0)) + rise
	_head(head + Vector2(-3, 10), sin(pedal * 2.0 - 1.0) * 0.09 - wind * 0.15 + act * 0.1)
	# die Haare wehen im Sprint waagrecht
	var sway := sin(pedal * 2.0 - 1.6) * 3.0 - (9.0 if sprinting else 0.0)
	var fly := -7.0 + sin(anim_t * 20.0) * 2.0 if sprinting else 0.0
	if sprinting:
		for k in 3:
			var d := fmod(anim_t * 2.2 + k / 3.0, 1.0)
			_e(head + Vector2(-12 - d * 20.0, -10 - sin(d * PI) * 9.0 + d * 8.0), Vector2(1.6, 2.4), Color(0.6, 1.0, 1.6, 1.0 - d), 0.6)
	DrawUtil.fill(self, PackedVector2Array([head + Vector2(-13, -6), head + Vector2(2, -13), head + Vector2(6, -6),
		head + Vector2(-2, 2), head + Vector2(-6 + sway, 15 + fly), head + Vector2(-15 + sway, 14 + fly)]), _c(hair))
	DrawUtil.dot(self, head, 10.5, _c(skin))
	DrawUtil.fill(self, PackedVector2Array([head + Vector2(-11, -2), head + Vector2(-6, -11), head + Vector2(6, -11),
		head + Vector2(10, -5), head + Vector2(0, -6)]), _c(hair))
	DrawUtil.line(self, head + Vector2(-9, -6), head + Vector2(9, -7), _c(Color(0.95, 0.3, 0.5)), 2.5)
	_eye(head + Vector2(5, 0), 1.6, Color(0.1, 0.08, 0.08))
	if sprinting:
		_e(head + Vector2(6, 5.5), Vector2(2.2, 1.5 + absf(sin(pedal)) * 1.2), Color(0.6, 0.2, 0.25))   # schnauft
	else:
		DrawUtil.line(self, head + Vector2(4, 5), head + Vector2(8, 5), _c(Color(0.6, 0.2, 0.25)), 1.8)
	_body()


func _draw_terrier() -> void:
	var g := gait_t * 12.0
	var wind := wind_amount()
	var act := act_amount()
	var white := Color(0.95, 0.93, 0.88)
	var patch := Color(0.6, 0.38, 0.2)
	for i in 4:
		var x: float = [-15.0, -8.0, 8.0, 15.0][i]
		var foot := Vector2(x + (wind * 7.0 if i >= 2 else 0.0), 17.5)
		_leg(Vector2(x, 4), foot, g + i * PI * 0.5, 5.0 * (1.0 - wind), Color(0.9, 0.88, 0.82), 4.5, 2.5 if i < 2 else -2.0)
	# wedelt, vor dem Bellen steht der Schwanz steif
	var wag := sin(anim_t * (20.0 + act * 14.0)) * (1.0 - wind)
	var tail := PackedVector2Array([Vector2(-20, -8), Vector2(-24 + wag * 2.0, -17), Vector2(-28 + wag * 6.5, -25)])
	DrawUtil.stroke(self, tail, _c(white), 4.0)
	_e(Vector2.ZERO, Vector2(23.5, 14.5), RIM)
	_e(Vector2.ZERO, Vector2(22, 13), white)
	_e(Vector2(-7, -6), Vector2(9, 7), patch)
	var barking := bark_t > 0.0
	_head(Vector2(14, -8), sin(g - 1.0) * 0.09 + wind * 0.3 - (0.4 if barking else 0.0), Vector2(-wind * 4.0 + (5.0 if barking else 0.0), 0))
	_e(Vector2(20, -14), Vector2(12.5, 12.5), RIM)
	_e(Vector2(20, -14), Vector2(11, 11), white)
	# Schlappohr fliegt nach
	var flop := sin(g * 2.0 - 1.6) * 3.5 + act * 5.0
	_poly([Vector2(13, -22), Vector2(17 - flop, -34 + absf(flop) * 0.6), Vector2(24, -23)], patch)
	if barking:
		_poly([Vector2(26, -8), Vector2(37, -7), Vector2(30, 0)], Color(0.7, 0.1, 0.15))
	else:
		# hechelt
		var pant := absf(sin(anim_t * 9.0)) * 3.0
		_e(Vector2(29, -5 + pant * 0.5), Vector2(2.6, 2.0 + pant), Color(0.95, 0.4, 0.5))
	_e(Vector2(30, -11 - (2.0 if barking else 0.0)), Vector2(8, 5.5), Color(0.98, 0.96, 0.92))
	_e(Vector2(37, -12 - (2.0 if barking else 0.0)), Vector2(3, 3), Color(0.05, 0.05, 0.05))
	if wind > 0.2:
		DrawUtil.line(self, Vector2(19, -22), Vector2(27, -19), _c(BLACK), 1.8)
	_eye(Vector2(23, -17), 2.2, Color(0.05, 0.05, 0.05))
	_body()


## Postbote auf dem dreirädrigen Elektro-Töffli: hinten die Paketkiste, vorne der Briefkorb.
func _draw_postman() -> void:
	var stopped := pause_t > 0.0
	var act := act_amount()
	var g := gait_t * 9.0
	var bump := 0.0 if stopped else absf(sin(g)) * 1.6
	var yellow := Color(1.0, 0.8, 0.12)
	var dark := Color(0.16, 0.16, 0.2)
	# Räder: hinten zwei (leicht versetzt), vorne eines
	for w: Vector2 in [Vector2(-27, 9), Vector2(-21, 10), Vector2(25, 10)]:
		_e(w, Vector2(9, 9), dark)
		_e(w, Vector2(4, 4), Color(0.6, 0.6, 0.66))
		if not stopped:
			var a := gait_t * 14.0
			DrawUtil.line(self, w + Vector2.from_angle(a) * 7.0, w - Vector2.from_angle(a) * 7.0, _c(Color(0.45, 0.45, 0.5)), 1.5)
	var b := Vector2(0, -bump)
	# Trittbrett / Rahmen
	_poly([b + Vector2(-34, -2), b + Vector2(22, -2), b + Vector2(26, 4), b + Vector2(-34, 4)], Color(0.85, 0.66, 0.08))
	# Paketkiste hinten
	_poly([b + Vector2(-40, -34), b + Vector2(-12, -34), b + Vector2(-12, -2), b + Vector2(-40, -2)], yellow)
	_poly([b + Vector2(-40, -34), b + Vector2(-12, -34), b + Vector2(-12, -30), b + Vector2(-40, -30)], Color(0.82, 0.62, 0.06))
	# Briefsymbol auf der Kiste
	_poly([b + Vector2(-34, -24), b + Vector2(-18, -24), b + Vector2(-18, -13), b + Vector2(-34, -13)], Color(0.97, 0.97, 1.0))
	DrawUtil.stroke(self, PackedVector2Array([b + Vector2(-34, -24), b + Vector2(-26, -17), b + Vector2(-18, -24)]), _c(Color(0.3, 0.3, 0.4)), 1.5)
	# Lenksäule und Lenker
	DrawUtil.line(self, b + Vector2(22, -2), b + Vector2(16, -40), _c(dark), 3.5)
	DrawUtil.line(self, b + Vector2(12, -41), b + Vector2(21, -43), _c(dark), 3.0)
	# Briefkorb vorne mit Briefen
	_poly([b + Vector2(20, -24), b + Vector2(36, -24), b + Vector2(34, -10), b + Vector2(22, -10)], Color(0.3, 0.3, 0.36))
	for i in 3:
		var flutter := sin(g * 2.0 - 1.0 - i * 1.3) * 2.0 - act * sin(act * PI) * 6.0
		_poly([b + Vector2(22 + i * 4, -30 + i + flutter), b + Vector2(30 + i * 4, -31 + i + flutter * 1.6), b + Vector2(31 + i * 4, -22), b + Vector2(23 + i * 4, -22)],
			[Color(0.97, 0.97, 1.0), Color(0.95, 0.9, 0.75), Color(0.8, 0.9, 1.0)][i])
	# Scheinwerfer
	_e(b + Vector2(24, -34), Vector2(3.5, 3), Color(2.4, 2.2, 1.4))
	# Sitz
	_poly([b + Vector2(-12, -18), b + Vector2(2, -18), b + Vector2(2, -14), b + Vector2(-12, -14)], dark)
	# --- Postbote
	# der Fahrer federt verzögert nach und hebt beim Klingeln vom Sitz ab
	var p := b + Vector2(-4 - wind_amount() * 3.0, -absf(sin(g - 0.9)) * (0.0 if stopped else 1.8) - sin(act * PI) * 4.0)
	var skin := Color(0.96, 0.78, 0.62)
	# Beine (dunkelblaue Hose) aufs Trittbrett
	DrawUtil.line(self, p + Vector2(-2, -16), p + Vector2(10, -16), _c(Color(0.15, 0.2, 0.38)), 7.0)
	DrawUtil.line(self, p + Vector2(10, -16), p + Vector2(10, -3), _c(Color(0.15, 0.2, 0.38)), 6.0)
	_e(p + Vector2(13, -2), Vector2(5, 2.5), BLACK)
	# Oberkörper: gelbe Jacke mit Leuchtstreifen
	_poly([p + Vector2(-8, -18), p + Vector2(6, -18), p + Vector2(8, -42), p + Vector2(-6, -44)], yellow)
	DrawUtil.line(self, p + Vector2(-7, -28), p + Vector2(7, -28), _c(Color(1.9, 1.9, 1.9)), 2.5)
	# Umhängetasche
	DrawUtil.line(self, p + Vector2(-5, -43), p + Vector2(6, -22), _c(Color(0.4, 0.26, 0.14)), 2.5)
	var bag := Vector2(sin(g - 1.6) * 1.8, 0)
	_poly([p + Vector2(-12, -26), p + Vector2(-2, -26), p + Vector2(-2, -16) + bag, p + Vector2(-12, -16) + bag], Color(0.45, 0.3, 0.16))
	# Arm: beim Fahren am Lenker, beim Klingeln mit Paket in die Höhe
	if stopped:
		# schnellt hoch und winkt mit dem Paket
		var up := ease(clampf((1.0 - act) * 4.0, 0.0, 1.0), 0.4)
		var hand := p + Vector2(18, -38).lerp(Vector2(24 + sin(anim_t * 14.0) * 3.0, -64), up)
		DrawUtil.line(self, p + Vector2(4, -40), hand, _c(yellow.darkened(0.1)), 5.5)
		_poly([hand + Vector2(-10, -20), hand + Vector2(12, -20), hand + Vector2(12, 0), hand + Vector2(-10, 0)], Color(0.72, 0.5, 0.28))
		_poly([hand + Vector2(-10, -20), hand + Vector2(12, -20), hand + Vector2(12, -16), hand + Vector2(-10, -16)], Color(0.6, 0.4, 0.2))
		DrawUtil.line(self, hand + Vector2(1, -20), hand + Vector2(1, 0), _c(Color(0.95, 0.85, 0.55)), 2.0)
		_e(hand + Vector2(-2, 1), Vector2(3, 3), skin)
	else:
		DrawUtil.line(self, p + Vector2(4, -40), b + Vector2(17, -41), _c(yellow.darkened(0.1)), 5.5)
		_e(b + Vector2(17, -41), Vector2(3, 3), skin)
	# Kopf mit Helm und Schnauz
	var h := p + Vector2(4, -52)
	var nod := -0.14 + sin(anim_t * 14.0) * 0.07 if stopped else sin(g - 1.3) * 0.08 + wind_amount() * 0.15
	_head(h + Vector2(-2, 9), nod)
	_e(h, Vector2(9, 10), skin)
	_e(h + Vector2(7, 1), Vector2(2.5, 2.2), Color(0.9, 0.62, 0.5))
	_eye(h + Vector2(4, -2))
	_poly([h + Vector2(1, 4), h + Vector2(10, 3), h + Vector2(8, 6), h + Vector2(2, 6)], Color(0.35, 0.22, 0.14))
	if stopped:
		_e(h + Vector2(6, 7.5), Vector2(2.5, 1.2 + absf(sin(anim_t * 14.0)) * 1.6), Color(0.4, 0.1, 0.12))
	# Helm
	var dome := PackedVector2Array()
	for i in 13:
		var a := lerpf(PI, TAU, i / 12.0)
		dome.append(h + Vector2(cos(a) * 11.0, sin(a) * 10.0 - 3.0))
	DrawUtil.fill(self, dome, _c(Color(0.95, 0.95, 0.98)))
	DrawUtil.line(self, h + Vector2(-11, -3), h + Vector2(14, -3), _c(Color(0.25, 0.25, 0.3)), 2.5)
	DrawUtil.line(self, h + Vector2(-3, -12), h + Vector2(3, -12.5), _c(yellow), 3.0)
	_body()


# ---------------------------------------------------------------- Weihnachtsgegner

## Rentier mit Glöckchen-Halsband: galoppiert, geht vor dem Sprung in die Knie,
## streckt sich im Flug und federt bei der Landung.
func _draw_reindeer() -> void:
	var fur := Color(0.55, 0.36, 0.2)
	var dark := Color(0.36, 0.22, 0.12)
	var leaping := leap_t > 0.0
	var g := gait_t * 11.0
	var hd := Vector2(0, sin(g + PI) * 1.6) if not leaping else Vector2.ZERO
	head_xf[0] = Transform2D(0.0, hd)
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
		DrawUtil.stroke(self, PackedVector2Array([Vector2(x, -4), knee, foot]), _c(dark), 3.5)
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
	_eye(Vector2(21, -28) + hd)
	_e(Vector2(15, -31) + hd, Vector2(4, 2), dark, -0.6 + sin(g - 1.0) * 0.3)
	# Geweih
	var ac := _c(Color(0.78, 0.66, 0.46))
	DrawUtil.stroke(self, PackedVector2Array([Vector2(18, -31) + hd, Vector2(15, -40) + hd, Vector2(10, -48) + hd]), ac, 2.5)
	DrawUtil.line(self, Vector2(15, -40) + hd, Vector2(20, -46) + hd, ac, 2.0)
	DrawUtil.line(self, Vector2(12, -45) + hd, Vector2(7, -44) + hd, ac, 2.0)
	DrawUtil.stroke(self, PackedVector2Array([Vector2(22, -31) + hd, Vector2(23, -41) + hd, Vector2(20, -50) + hd]), ac, 2.5)
	DrawUtil.line(self, Vector2(23, -41) + hd, Vector2(28, -46) + hd, ac, 2.0)
	# rotes Halsband mit bimmelndem Glöckchen
	DrawUtil.line(self, Vector2(12, -19) + hd * 0.5, Vector2(19, -14) + hd * 0.5, _c(Color(0.85, 0.1, 0.12)), 3.0)
	var bell := Vector2(16, -13) + hd * 0.5 + Vector2(sin(g - 1.4) * 1.8, absf(sin(g - 1.4)) * 1.2)
	_e(bell, Vector2(3, 3), Color(2.0, 1.6, 0.4))


## Weihnachtsmann mit Geschenkesack: watschelt, Bauch und Bart wippen nach,
## beim "Ho ho ho" lehnt er sich zurück und der Bauch bebt.
func _draw_santa() -> void:
	var red := Color(0.82, 0.08, 0.1)
	var fur := Color(0.96, 0.96, 1.0)
	var skin := Color(0.98, 0.78, 0.66)
	var w := gait_t * 5.0
	var walk := sin(w)
	var waving := shout_anim > 0.0
	var laugh := clampf(shout_anim / 1.4, 0.0, 1.0)
	var inhale := wind_amount()
	var shake := sin(anim_t * 38.0) * 2.5 * laugh
	# Stiefel: abwechselnd anheben
	for side: float in [-1.0, 1.0]:
		var lift := maxf(0.0, sin(w * side)) * 4.0
		var f := Vector2(side * 9.0 + walk * side * 4.0, 12.0 - lift)
		DrawUtil.line(self, Vector2(side * 8, -10), f, _c(red.darkened(0.2)), 9.0)
		_e(f + Vector2(3, 2), Vector2(8, 4), BLACK)
	# Sack hinten: hüpft verzögert mit
	var sack_y := -absf(sin(w - 0.7)) * 3.0
	var sack_rot := -0.3 + sin(w - 0.9) * 0.08
	_e(Vector2(-22, -50 + sack_y), Vector2(17, 20), Color(0.55, 0.4, 0.25), sack_rot)
	_e(Vector2(-14, -68 + sack_y), Vector2(6, 4), Color(0.45, 0.32, 0.18))
	_poly([Vector2(-26, -60 + sack_y), Vector2(-18, -66 + sack_y), Vector2(-14, -60 + sack_y), Vector2(-22, -56 + sack_y)], Color(0.2, 0.55, 0.3))
	# Mantel mit wippendem Bauch
	var belly := Vector2(22 + shake * 0.4 + inhale * 4.0, 26 + sin(w * 2.0 - 0.8) * 1.2 + shake)
	_e(Vector2(0, -32), belly, red)
	_e(Vector2(0, -8), Vector2(22, 5), fur)
	DrawUtil.line(self, Vector2(4, -56), Vector2(4, -8), _c(fur), 5.0)
	DrawUtil.box(self, Rect2(-21, -33 + shake * 0.5, 42, 7), _c(BLACK))
	DrawUtil.box(self, Rect2(-2, -34 + shake * 0.5, 10, 9), _c(Color(2.0, 1.6, 0.4)))
	DrawUtil.box(self, Rect2(1, -31 + shake * 0.5, 4, 3), _c(BLACK))
	# Arme: einer hält den Sack, einer winkt beim "Ho ho ho" (sonst schwingt er mit)
	DrawUtil.line(self, Vector2(-12, -50), Vector2(-16, -64 + sack_y), _c(red), 7.0)
	var hand := Vector2(26, -78 + sin(anim_t * 14.0) * 4.0) if waving else Vector2(22 + walk * -3.0, -30)
	DrawUtil.line(self, Vector2(14, -50), hand, _c(red), 7.0)
	_e(hand, Vector2(4.5, 4.5), Color(0.15, 0.15, 0.15))
	# Kopf mit Bart, der verzögert schwingt
	var h := Vector2(4, -66 + absf(sin(w)) * -1.5 + shake * 0.3)
	var sway := sin(w - 1.0) * 2.2
	_e(h, Vector2(10, 10), skin)
	_poly([h + Vector2(-10, 0), h + Vector2(12, 0), h + Vector2(8 + sway, 16), h + Vector2(1 + sway * 1.4, 22 + laugh * 2.0), h + Vector2(-7 + sway, 16)], fur)
	_e(h + Vector2(5, 3), Vector2(6, 2.5), fur)
	_e(h + Vector2(8, 0), Vector2(2.6, 2.2), Color(0.95, 0.5, 0.5))
	if blink_t > 0.0 or laugh > 0.0:
		DrawUtil.arc(self, h + Vector2(5, -2), 2.0, PI + 0.3, TAU - 0.3, 6, _c(BLACK), 1.4)   # Lachfältchen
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
	var g := gait_t * 4.0
	var walk := sin(g)
	var wind := wind_amount()
	var act := act_amount()
	var roaring := shout_anim > 0.0
	# Bocksbeine mit Hufen
	for side: float in [-1.0, 1.0]:
		var raised := 0.0 if pause_t > 0.0 else maxf(0.0, cos(g) * side) * 6.0
		var knee := Vector2(side * 9.0 + 6.0 + raised * 0.6, -2 - raised * 0.5)
		var hoof := Vector2(side * 9.0 + walk * side * 5.0, 13 - raised)
		DrawUtil.stroke(self, PackedVector2Array([Vector2(side * 8, -18), knee, hoof]), _c(fur), 8.0)
		_e(hoof + Vector2(1, 1), Vector2(5, 3), BLACK)
	# Kraxe (Korb) auf dem Rücken
	_part(Vector2(-14, -70), sin(g - 1.2) * 0.1 + wind * 0.12 - act * 0.15, Vector2(0, -absf(sin(g - 0.8)) * 2.0))
	_poly([Vector2(-34, -78), Vector2(-14, -78), Vector2(-14, -32), Vector2(-34, -32)], Color(0.5, 0.36, 0.2))
	for y in range(-74, -32, 8):
		DrawUtil.line(self, Vector2(-34, y), Vector2(-14, y), _c(Color(0.38, 0.26, 0.14)), 1.5)
	_body()
	# zotteliger Körper, das Fell bebt beim Brüllen
	var quake := sin(anim_t * 45.0) * act * 1.5
	for p: Vector2 in [Vector2(-8, -24), Vector2(8, -24), Vector2(-10, -42), Vector2(10, -42), Vector2(0, -56), Vector2(-8, -62), Vector2(10, -60)]:
		_e(p, Vector2(15.5, 14.5), Color(0.2, 0.12, 0.08))
	for p: Vector2 in [Vector2(-8, -24), Vector2(8, -24), Vector2(-10, -42), Vector2(10, -42), Vector2(0, -56), Vector2(-8, -62), Vector2(10, -60)]:
		_e(p, Vector2(14 + quake, 13 - quake), fur)
	for p: Vector2 in [Vector2(-4, -30), Vector2(6, -48), Vector2(-6, -52)]:
		_e(p + Vector2(sin(g - 1.0 + p.y * 0.1) * 1.5, 0), Vector2(6, 9), fur2)
	# Kette quer über die Brust
	for i in 7:
		var sag := sin(i / 6.0 * PI)   # die Kette schlenkert in der Mitte am meisten
		var c := Vector2(-14 + i * 5, -60 + i * 6) + Vector2(sin(g * 2.0 - 1.3 - i * 0.3) * (3.0 + act * 4.0), absf(cos(g - 1.0)) * 2.0) * sag
		DrawUtil.arc(self, c, 2.6, 0.0, TAU, 8, _c(Color(0.65, 0.65, 0.7)), 1.6)
	_e(Vector2(2 + sin(g * 2.0 - 1.7) * 4.0, -16), Vector2(4, 4), Color(1.6, 1.3, 0.4))   # Glocke am Gürtel
	# Arm mit Rute (beim Brüllen erhoben)
	# holt weit über den Kopf aus und drischt im Moment der Wirkung nach unten
	var hand := Vector2(26 + walk * 2.0, -44).lerp(Vector2(10, -104), wind)
	var rod := lerpf(-0.3, -2.2, wind)
	var struck := minf(1.0, act * 2.5)
	hand = hand.lerp(Vector2(38, -20), struck)
	rod = lerpf(rod, 0.65 + sin(act * 30.0) * 0.12, struck)
	DrawUtil.line(self, Vector2(10, -56), hand, _c(fur), 8.0)
	_e(hand, Vector2(5, 5), Color(0.18, 0.1, 0.08))
	for k in 5:
		var a := rod + (k - 2) * 0.12 + sin(anim_t * 9.0 + k) * 0.03
		DrawUtil.line(self, hand, hand + Vector2.from_angle(a) * 34.0, _c(Color(0.5, 0.36, 0.22)), 1.6)
	if act > 0.65:
		DrawUtil.arc(self, Vector2(10, -56), 64.0, -1.9, 0.7, 9, Color(1.0, 0.85, 0.65, (act - 0.65) * 1.5), 4.0)   # Wischspur
	# Kopf
	var h := Vector2(6, -76)
	_head(h + Vector2(-2, 10), sin(g * 2.0 - 1.1) * 0.06 - wind * 0.3 + (sin(anim_t * 26.0) * 0.12 if roaring else 0.0))
	_e(h, Vector2(13, 13), fur)
	_e(h + Vector2(4, 3), Vector2(9, 8), Color(0.55, 0.2, 0.15))
	# Hörner
	var horn := _c(Color(0.85, 0.8, 0.7))
	DrawUtil.stroke(self, PackedVector2Array([h + Vector2(-6, -9), h + Vector2(-14, -20), h + Vector2(-12, -30), h + Vector2(-4, -34)]), horn, 4.5)
	DrawUtil.stroke(self, PackedVector2Array([h + Vector2(6, -10), h + Vector2(12, -22), h + Vector2(20, -28), h + Vector2(26, -26)]), horn, 4.5)
	# glühende Augen
	for ex: float in [1.0, 9.0]:
		if blink_t > 0.0:
			_eye(h + Vector2(ex, -2), 2.2, Color(2.6, 2.0, 0.3))
		else:
			_e(h + Vector2(ex, -2), Vector2(2.6, 2 + wind), Color(2.6, 2.0, 0.3))
	# Maul mit langer Zunge
	_poly([h + Vector2(0, 6), h + Vector2(12, 6), h + Vector2(10, 10), h + Vector2(2, 10)], Color(0.15, 0.03, 0.03))
	var tongue := 15.0 if roaring else 8.0 - wind * 5.0
	var lick := sin(anim_t * (22.0 if roaring else 7.0) - 1.0) * (4.0 if roaring else 2.0)
	_poly([h + Vector2(5, 8), h + Vector2(9, 8), h + Vector2(10 + lick, 8 + tongue), h + Vector2(6 + lick, 10 + tongue)], Color(0.9, 0.25, 0.35))
	for x: float in [2.0, 10.0]:
		_poly([h + Vector2(x, 6), h + Vector2(x + 2, 6), h + Vector2(x + 1, 9)], Color(0.95, 0.95, 0.9))
	_body()


func _draw_robot() -> void:
	var wind := wind_amount()
	var act := act_amount()
	var vib := sin(anim_t * 50.0) * (0.8 + wind * 1.8)
	# Seitenbürste vorne
	var brush_c := Vector2(30, 8)
	for k in 3:
		var a := gait_t * 18.0 + anim_t * 4.0 + k * TAU / 3.0 + act * 8.0
		DrawUtil.line(self, brush_c, brush_c + Vector2.from_angle(a) * 13.0, _c(Color(0.75, 0.72, 0.6)), 2.0)
	_e(Vector2(0, 4 + vib), Vector2(34, 19), RIM)
	_e(Vector2(0, 4 + vib), Vector2(32, 17), Color(0.22, 0.22, 0.27))
	_e(Vector2(0, -2 + vib), Vector2(30, 14), Color(0.42, 0.43, 0.5))
	_e(Vector2(0, -3 + vib), Vector2(24, 10), Color(0.32, 0.33, 0.4))
	# Leuchtender LED-Ring
	var pulse := 0.6 + 0.4 * sin(anim_t * (5.0 + 20.0 * ceilf(wind))) + act * 0.5
	DrawUtil.arc(self, Vector2(0, -4 + vib), 9.0, 0.0, TAU, 24, _c(Color(0.4 * pulse * 3.0, 1.2 * pulse * 2.0, 2.4 * pulse)), 2.5)
	_e(Vector2(0, -4 + vib), Vector2(5, 3.5), Color(0.5, 0.5, 0.58))
	# Böse rote Sensor-Augen
	var scan := sin(anim_t * 2.4) * 3.0 * (1.0 - wind)   # die Sensoren suchen Speedy
	for i in 2:
		var at := Vector2(20 + i * 6 + scan, -3 + i + vib - absf(scan) * 0.2)
		if blink_t > 0.0:
			_eye(at, 2.0, Color(2.6, 0.35, 0.3))
		else:
			_e(at, Vector2(3 - i * 0.6, 1.6 + wind * 1.2), Color(2.6, 0.35, 0.3))
	if gone_style == "break":
		# Teile fliegen weg
		for k in 5:
			var out := Vector2.from_angle(k * TAU / 5.0 - 0.4) * (30.0 + gone_k * 70.0)
			_e(out, Vector2(5, 3), Color(0.55, 0.57, 0.65), gone_k * 12.0 + k)
	DrawUtil.arc(self, Vector2(0, 4 + vib), 33.0, -0.5, 0.9, 12, _c(Color(0.45, 0.45, 0.5)), 3.0)


func _draw_cat() -> void:
	var leg_t := gait_t * 7.0
	var sly := wind_amount()
	for i in 4:
		var x: float = [-20.0, -10.0, 12.0, 22.0][i]
		_leg(Vector2(x, 4), Vector2(x, 21.5), leg_t + i * PI * 0.5, 5.5, BLACK, 6.5, 3.0 if i < 2 else -2.5)
	var tail := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		tail.append(Vector2(-26.0 - t * 14.0 + sin(anim_t * 3.0 - t * 3.5) * 9.0 * t, -4.0 - t * 36.0 + sin(anim_t * 3.0 - t * 2.0) * 3.0 * t))
	DrawUtil.stroke(self, tail, _c(RIM), 11.0)
	DrawUtil.stroke(self, tail, _c(BLACK), 8.0)
	_e(Vector2.ZERO, Vector2(30, 16), RIM)
	_e(Vector2.ZERO, Vector2(28, 14), BLACK)
	# die Schultern rollen beim Schleichen
	_e(Vector2(15, -8 + sin(leg_t) * 2.0), Vector2(11, 9), BLACK)
	_head(Vector2(20, -6), sin(leg_t - 1.0) * 0.07 + sly * 0.2 - act_amount() * 0.15, Vector2(0, sly * 3.0))
	_e(Vector2(26, -14), Vector2(14.5, 14.5), RIM)
	_e(Vector2(26, -14), Vector2(13, 13), BLACK)
	var flick := sin(ear_t / 0.25 * PI) * 5.0
	_poly([Vector2(16, -22), Vector2(18 - flick, -39 + flick * 0.5), Vector2(28, -26)], BLACK)
	_poly([Vector2(27, -26), Vector2(36, -39), Vector2(38, -21)], BLACK)
	_poly([Vector2(19, -25), Vector2(20, -34), Vector2(25, -27)], Color(0.55, 0.3, 0.35))
	_poly([Vector2(31, -26), Vector2(35, -34), Vector2(36, -24)], Color(0.55, 0.3, 0.35))
	for ex: float in [22.0, 32.0]:
		if blink_t > 0.0:
			_eye(Vector2(ex, -15), 2.5, Color(1.4, 1.9, 0.35))
		else:
			var open := 1.0 - sly * 0.6   # verschlagene Schlitzaugen
			_e(Vector2(ex, -15), Vector2(3.4, 2.6 * open), Color(1.4, 1.9, 0.35))
			_e(Vector2(ex, -15), Vector2(1.0, 2.4 * open), BLACK)
	# Das einzige Unterscheidungsmerkmal: das rote Halsband mit Glöckchen
	DrawUtil.line(self, Vector2(17, -3), Vector2(35, -3), _c(Color(0.85, 0.12, 0.15)), 4.0)
	_e(Vector2(27 + sin(leg_t * 2.0 - 1.5) * 2.0, 1), Vector2(3.5, 3.5), Color(1.8, 1.4, 0.3))
	_body()


# ---------------------------------------------------------------- Fledermaus, Eule, Alp, China

## Fledermaus (von vorne): grosse Ohren, Hautflügel schlagen sehr schnell, kleine Zähnchen.
func _draw_bat() -> void:
	var w := gait_t * 24.0
	var flap := sin(w)
	var fur := Color(0.24, 0.19, 0.27)
	var skin := Color(0.33, 0.25, 0.36)
	for side: float in [-1.0, 1.0]:
		var shoulder := Vector2(side * 4.0, -2.0)
		var elbow := Vector2(side * 13.0, -8.0 - 9.0 * flap)
		var tip := Vector2(side * 25.0, -5.0 - 15.0 * flap)
		var low := Vector2(side * 19.0, 5.0 - 8.0 * flap)
		var low2 := Vector2(side * 9.0, 6.0 - 3.0 * flap)
		_poly([shoulder, elbow, tip, low], skin)
		_poly([shoulder, low, low2], skin.darkened(0.1))
		DrawUtil.line(self, shoulder, elbow, _c(fur), 1.8)
		DrawUtil.line(self, elbow, tip, _c(fur), 1.2)
		DrawUtil.line(self, elbow, low, _c(fur), 1.0)
	_e(Vector2(0, 2), Vector2(7, 9), fur)
	_e(Vector2(0, 4), Vector2(4, 5), fur.lightened(0.15))
	_head(Vector2(0, -6), sin(anim_t * 5.0) * 0.12)
	_poly([Vector2(-7, -11), Vector2(-6, -22), Vector2(-1, -13)], fur)
	_poly([Vector2(1, -13), Vector2(6, -22), Vector2(7, -11)], fur)
	_poly([Vector2(-5.5, -12), Vector2(-5, -19), Vector2(-2.5, -13)], Color(0.9, 0.5, 0.6))
	_poly([Vector2(2.5, -13), Vector2(5, -19), Vector2(5.5, -12)], Color(0.9, 0.5, 0.6))
	_e(Vector2(0, -9), Vector2(7.5, 6.5), fur)
	_eye(Vector2(-2.6, -10), 1.5, Color(1.9, 0.7, 0.5))
	_eye(Vector2(2.6, -10), 1.5, Color(1.9, 0.7, 0.5))
	_e(Vector2(0, -7), Vector2(1.6, 1.1), Color(0.7, 0.4, 0.45))
	_poly([Vector2(-2.2, -5.5), Vector2(-1.4, -3.0), Vector2(-0.6, -5.5)], Color(1.6, 1.6, 1.6))
	_poly([Vector2(0.6, -5.5), Vector2(1.4, -3.0), Vector2(2.2, -5.5)], Color(1.6, 1.6, 1.6))
	_body()


## Eule (von vorne): runder Körper, grosse Augen im hellen Gesichtsschleier, Federohren.
## Im Flug schlagen die Flügel, auf dem Turm sind sie angelegt und der Kopf dreht sich.
func _draw_owl() -> void:
	var sitting := perch_state == 2
	var brown := Color(0.52, 0.37, 0.22)
	var light := Color(0.8, 0.68, 0.5)
	var face := Color(0.9, 0.82, 0.66)
	var flap := sin(gait_t * 10.0)
	if not sitting:
		for side: float in [-1.0, 1.0]:
			var tip := Vector2(side * 30.0, -10.0 - 16.0 * flap)
			_poly([Vector2(side * 6.0, -6.0), tip, Vector2(side * 24.0, 6.0 - 6.0 * flap), Vector2(side * 8.0, 6.0)], brown.darkened(0.15))
			for k in 3:
				var f := Vector2(side * (14.0 + k * 5.0), -2.0 - (5.0 + k * 4.0) * flap)
				DrawUtil.line(self, f, f + Vector2(side * 4.0, 6.0), _c(brown.darkened(0.35)), 1.4)
	else:
		# Krallen halten sich am Turm fest
		for x: float in [-5.0, 5.0]:
			for k in 3:
				DrawUtil.line(self, Vector2(x, 13), Vector2(x + (k - 1) * 2.5, 17), _c(Color(0.9, 0.75, 0.3)), 1.4)
	_e(Vector2(0, 0), Vector2(14, 16), brown)
	_e(Vector2(0, 4), Vector2(9, 11), light)
	for i in 6:
		var p := Vector2(-4.0 + (i % 3) * 4.0, -1.0 + int(i / 3.0) * 6.0)
		_poly([p + Vector2(-1.5, 0), p + Vector2(0, 2), p + Vector2(1.5, 0)], brown.darkened(0.2))
	if sitting:
		_e(Vector2(-11, 3), Vector2(5, 12), brown.darkened(0.15), 0.15)
		_e(Vector2(11, 3), Vector2(5, 12), brown.darkened(0.15), -0.15)
	var turn := sin(anim_t * 0.9) * 0.35 if sitting else 0.0
	_head(Vector2(0, -10), turn * 0.3, Vector2(turn * 6.0, 0))
	_e(Vector2(2, -15), Vector2(14, 12), brown)
	_poly([Vector2(-10, -22), Vector2(-12, -32), Vector2(-4, -25)], brown.darkened(0.1))
	_poly([Vector2(8, -25), Vector2(16, -32), Vector2(14, -22)], brown.darkened(0.1))
	for ex: float in [-3.5, 7.5]:
		_e(Vector2(ex, -15), Vector2(6, 6.5), face)
		if blink_t > 0.0 or hit_t > 0.1 or dead:
			_eye(Vector2(ex, -15), 2.6, Color(0.1, 0.08, 0.06))
		else:
			_e(Vector2(ex, -15), Vector2(4.2, 4.4), Color(1.25, 0.95, 0.2))
			_e(Vector2(ex + 0.4, -15), Vector2(2.3, 2.5), BLACK)
			_e(Vector2(ex + 1.4, -16.4), Vector2(0.8, 0.8), Color(2.0, 2.0, 2.0))
	_poly([Vector2(0.5, -12), Vector2(3.5, -12), Vector2(2, -7.5)], Color(0.85, 0.7, 0.3))
	_body()


## Alphornbläser im Sennenhemd mit Kniebundhose. Unterwegs trägt er das lange Horn über
## der Schulter; zum Blasen bleibt er stehen und legt den Trichter vor sich auf den Boden.
func _draw_alphorn() -> void:
	var stopped := pause_t > 0.0
	var g := gait_t * 6.0
	var walk := sin(g)
	var wind := wind_amount()
	var playing := shout_anim > 0.0
	var k := 1.0 if playing else wind * 0.7
	var skin := Color(0.95, 0.76, 0.62)
	var shirt := Color(0.55, 0.72, 0.92)
	var pants := Color(0.16, 0.16, 0.2)
	var wood := Color(0.85, 0.6, 0.32)
	# Beine mit weissen Kniesocken
	for side: float in [-1.0, 1.0]:
		var lift := 0.0 if stopped else maxf(0.0, sin(g * side)) * 4.0
		var knee := Vector2(side * 5.0 + walk * side * 3.0, -14.0)
		var foot := Vector2(side * 6.0 + walk * side * 6.0, 14.0 - lift)
		DrawUtil.line(self, Vector2(side * 6, -30), knee, _c(pants), 9.0)
		DrawUtil.line(self, knee, foot, _c(Color(0.95, 0.95, 0.95)), 6.0)
		_e(foot + Vector2(4, 1), Vector2(7, 3), Color(0.12, 0.1, 0.1))
	# Hemd mit Edelweiss-Muster, rotes Halstuch
	_poly([Vector2(-14, -32), Vector2(14, -32), Vector2(12, -64), Vector2(-12, -64)], shirt)
	for p: Vector2 in [Vector2(-6, -40), Vector2(6, -46), Vector2(-4, -54), Vector2(7, -58), Vector2(-8, -60)]:
		DrawUtil.dot(self, p, 2.0, _c(Color(1.05, 1.05, 1.05)))
	DrawUtil.line(self, Vector2(-12, -33), Vector2(12, -33), _c(Color(0.3, 0.22, 0.14)), 3.0)   # Gurt
	_poly([Vector2(-6, -64), Vector2(8, -64), Vector2(1, -55)], Color(0.85, 0.1, 0.12))
	# Alphorn: vier Punkte zwischen Tragen (über die Schulter nach hinten) und Blasen
	var carry := [Vector2(14, -66), Vector2(-10, -72), Vector2(-44, -86), Vector2(-74, -98), Vector2(-90, -104)]
	var play := [Vector2(16, -70), Vector2(44, -50), Vector2(76, -26), Vector2(102, -4), Vector2(116, 8)]
	var horn: Array = []
	for i in 5:
		horn.append((carry[i] as Vector2).lerp(play[i], k))
	for i in 4:
		DrawUtil.line(self, horn[i], horn[i + 1], _c(wood.darkened(0.45)), 6.0 + i * 1.8)
	for i in 4:
		DrawUtil.line(self, horn[i], horn[i + 1], _c(wood), 4.0 + i * 1.8)
		DrawUtil.dot(self, horn[i + 1], 2.2 + i * 0.9, _c(wood.darkened(0.3)))   # Ringe zwischen den Stücken
	var bell: Vector2 = horn[4]
	var bell_dir := ((horn[4] as Vector2) - (horn[3] as Vector2)).normalized()
	var bell_up := bell_dir.lerp(Vector2(0.3, -1.0).normalized(), k * 0.8).normalized()
	_e(bell + bell_up * 4.0, Vector2(13, 7), wood.darkened(0.45), bell_up.angle() + PI / 2.0)
	_e(bell + bell_up * 4.0, Vector2(11.5, 6), wood, bell_up.angle() + PI / 2.0)
	_e(bell + bell_up * 6.0, Vector2(8, 3.5), Color(0.25, 0.14, 0.08), bell_up.angle() + PI / 2.0)
	for i in 3:
		DrawUtil.dot(self, (horn[3] as Vector2).lerp(bell, 0.3 + i * 0.25), 1.6, _c([Color(1.4, 0.3, 0.3), Color(1.3, 1.2, 0.3), Color(0.4, 1.2, 0.5)][i]))
	# Arme: halten das Horn (beim Blasen beide vorne am Mundstück)
	var hand_a := (horn[0] as Vector2).lerp(horn[1], 0.5 if k > 0.5 else 0.2)
	var hand_b: Vector2 = (horn[1] as Vector2).lerp(horn[2], 0.4) if k > 0.5 else Vector2(-14 + walk * 4.0, -36)
	DrawUtil.line(self, Vector2(8, -60), hand_a, _c(shirt.darkened(0.1)), 6.0)
	DrawUtil.line(self, Vector2(-8, -60), hand_b, _c(shirt.darkened(0.2)), 6.0)
	_e(hand_a, Vector2(3.2, 3.2), skin)
	_e(hand_b, Vector2(3.2, 3.2), skin)
	# Kopf mit Bart und Sennenkäppi; beim Blasen dicke Backen
	var h := Vector2(8, -74)
	_head(h + Vector2(0, 10), (sin(anim_t * 3.0) * 0.04 if playing else sin(g) * 0.03) - wind * 0.1)
	_e(h, Vector2(10, 11), skin)
	_e(h + Vector2(-1, 5), Vector2(10, 7), Color(0.5, 0.35, 0.22))   # Bart
	if playing:
		_e(h + Vector2(6, 1), Vector2(5.5, 5.0 + sin(anim_t * 4.0) * 0.6), Color(1.0, 0.68, 0.6))
		DrawUtil.line(self, h + Vector2(1, -4), h + Vector2(5, -4), _c(Color(0.2, 0.15, 0.12)), 1.4)   # Augen genüsslich zu
	else:
		_eye(h + Vector2(4, -3), 1.5)
		_e(h + Vector2(10, 0), Vector2(2.2, 2.5), skin.darkened(0.08))
	_e(h + Vector2(-1, -9), Vector2(11, 4), Color(0.12, 0.12, 0.14))   # Käppi
	_e(h + Vector2(-1, -12), Vector2(7, 4), Color(0.12, 0.12, 0.14))
	DrawUtil.dot(self, h + Vector2(5, -11), 2.0, _c(Color(1.05, 1.05, 1.05)))   # Edelweiss am Käppi
	_body()
	if playing:
		# Klang: Bögen aus dem Trichter
		for i in 3:
			var u := fposmod(anim_t * 1.2 + i / 3.0, 1.0)
			DrawUtil.arc(self, bell + bell_up * (10.0 + u * 34.0), 8.0 + u * 22.0, bell_up.angle() - 0.9, bell_up.angle() + 0.9, 8,
				Color(2.0, 1.7, 1.0, 0.6 * (1.0 - u)), 2.0)


## Tänzer unter dem Drachen: rote Hosen, gelbes Hemd, Arme hoch an der Stange.
func _dragon_dancer(top: Vector2) -> void:
	var g := gait_t * 7.0 + seg_index * 1.1
	for side: float in [-1.0, 1.0]:
		var lift := maxf(0.0, sin(g * side)) * 5.0
		var knee := Vector2(side * 4.0 + sin(g) * side * 3.0, -8.0 - lift * 0.4)
		var foot := Vector2(side * 5.0 + sin(g) * side * 7.0, 14.0 - lift)
		DrawUtil.line(self, Vector2(side * 4, -22), knee, _c(Color(0.14, 0.12, 0.16)), 6.0)
		DrawUtil.line(self, knee, foot, _c(Color(0.14, 0.12, 0.16)), 5.0)
		_e(foot + Vector2(3, 1), Vector2(5, 2.4), Color(1.1, 0.85, 0.2))
	_e(Vector2(0, -28), Vector2(8, 9), Color(1.2, 0.95, 0.3))
	DrawUtil.line(self, Vector2(0, -24), top, _c(Color(0.45, 0.3, 0.18)), 2.4)
	DrawUtil.line(self, Vector2(-5, -32), top + Vector2(0, 10), _c(Color(0.95, 0.75, 0.6)), 3.0)
	DrawUtil.line(self, Vector2(5, -32), top + Vector2(0, 6), _c(Color(0.95, 0.75, 0.6)), 3.0)


## Hoch- und Runterschwingen: die Welle läuft vom Kopf bis zum Schwanz.
func _dragon_bob() -> float:
	return sin(anim_t * 3.2 - seg_index * 0.9) * 8.0 * (1.5 if rally_t > 0.0 else 1.0)


## Ein Körperteil des Festdrachen: Buckel mit Schuppen, Rückenzacken, Fransen.
func _draw_dragon_seg() -> void:
	var bob := _dragon_bob()
	var c := Vector2(0, -58 + bob)
	_dragon_dancer(c + Vector2(0, 14))
	var cols := [Color(0.9, 0.12, 0.1), Color(1.15, 0.85, 0.2), Color(0.2, 0.62, 0.32)]
	var body: Color = cols[seg_index % 3]
	# Fransen hängen unten am Stoff und schwingen mit
	for i in 11:
		var x := -36.0 + i * 7.2
		var sway := sin(anim_t * 5.0 + i * 0.7) * 3.0
		DrawUtil.line(self, c + Vector2(x, 10), c + Vector2(x + sway, 26), _c(Color(1.3, 1.0, 0.3)), 2.0)
	_e(c, Vector2(40, 16), body.darkened(0.3))
	_e(c + Vector2(0, -2), Vector2(38, 14), body)
	# Schuppen
	for row in 2:
		for i in 6:
			var p := c + Vector2(-28.0 + i * 11.0 + row * 5.5, -6.0 + row * 7.0)
			DrawUtil.arc(self, p, 4.5, 0.2, PI - 0.2, 4, _c(body.lightened(0.35)), 1.4)
	_e(c + Vector2(0, 7), Vector2(32, 5), Color(1.3, 1.1, 0.5))   # heller Bauch
	# Rückenzacken
	for i in 5:
		var x := -24.0 + i * 12.0
		_poly([c + Vector2(x - 5, -12), c + Vector2(x, -24 + sin(anim_t * 4.0 + i) * 2.0), c + Vector2(x + 5, -12)], Color(0.25, 0.75, 0.4))
	if seg_index >= DRAGON_PARTS:
		# Schwanzflosse mit Fransen
		var sway := sin(anim_t * 4.0) * 0.3
		var base := c + Vector2(-36, -2)
		var tail := [base, base + Vector2(-28, -18).rotated(sway), base + Vector2(-40, 0).rotated(sway), base + Vector2(-28, 16).rotated(sway)]
		_poly(tail, Color(1.2, 0.9, 0.25))
		for i in 4:
			DrawUtil.line(self, base, base + Vector2(-46, -14 + i * 9).rotated(sway), _c(Color(0.95, 0.15, 0.12)), 2.0)
	_body()


## Kopf des Festdrachen: grosse Augen, Hörner, Barthaare, Mähne; das Maul klappt beim Brüllen auf.
func _draw_dragon_head() -> void:
	var bob := _dragon_bob()
	var h := Vector2(10, -64 + bob)
	_dragon_dancer(h + Vector2(-6, 18))
	var red := Color(0.92, 0.12, 0.1)
	var gold := Color(1.4, 1.05, 0.3)
	var roaring := shout_anim > 0.0
	var jaw := 0.15 + (0.45 + sin(anim_t * 20.0) * 0.08 if roaring else sin(anim_t * 2.0) * 0.08) + wind_amount() * 0.2
	# Mähne hinten
	for i in 7:
		var a := PI * 0.55 + i * 0.22
		var p := h + Vector2(-12, -2) + Vector2.from_angle(a) * 22.0
		_poly([h + Vector2(-14, -2), p + Vector2.from_angle(a + 1.5) * 5.0, p + Vector2.from_angle(a) * 12.0 + Vector2(sin(anim_t * 6.0 + i) * 3.0, 0),
			p - Vector2.from_angle(a + 1.5) * 5.0], [Color(0.2, 0.7, 0.35), gold][i % 2])
	# Hörner
	for k in 2:
		var root := h + Vector2(-4 - k * 8, -16)
		DrawUtil.stroke(self, PackedVector2Array([root, root + Vector2(-8, -12), root + Vector2(-6, -22)]), _c(gold), 4.0)
		DrawUtil.line(self, root + Vector2(-8, -12), root + Vector2(-16, -16), _c(gold), 3.0)
	# Unterkiefer (klappt auf) mit Zunge
	var hinge := h + Vector2(-6, 6)
	_part(hinge, jaw)
	_poly([hinge, h + Vector2(34, 6), h + Vector2(32, 14), h + Vector2(-4, 14)], red.darkened(0.15))
	_poly([h + Vector2(8, 8), h + Vector2(28, 8), h + Vector2(24, 12)], Color(1.2, 0.35, 0.45))
	for i in 4:
		_poly([h + Vector2(10 + i * 6.0, 6), h + Vector2(13 + i * 6.0, 6), h + Vector2(11.5 + i * 6.0, 2)], Color(1.6, 1.6, 1.5))
	_body()
	# Oberkopf mit Schnauze
	_e(h, Vector2(24, 17), red)
	_poly([h + Vector2(4, -10), h + Vector2(36, -4), h + Vector2(38, 6), h + Vector2(4, 8)], red)
	_e(h + Vector2(36, -2), Vector2(6, 5), gold)   # Nase
	for i in 4:
		_poly([h + Vector2(12 + i * 6.0, 6), h + Vector2(15 + i * 6.0, 6), h + Vector2(13.5 + i * 6.0, 10)], Color(1.6, 1.6, 1.5))
	DrawUtil.line(self, h + Vector2(-18, 4), h + Vector2(30, 6), _c(gold), 2.0)
	# grosses Auge mit goldener Braue
	_e(h + Vector2(6, -8), Vector2(8, 7), Color(1.6, 1.6, 1.5))
	if blink_t > 0.0:
		_eye(h + Vector2(7, -8), 3.0)
	else:
		_e(h + Vector2(8, -8), Vector2(4, 4.5), BLACK)
		_e(h + Vector2(9.5, -9.5), Vector2(1.3, 1.3), Color(2.0, 2.0, 2.0))
	_poly([h + Vector2(-4, -16), h + Vector2(16, -18), h + Vector2(14, -13), h + Vector2(-2, -12)], gold)
	# lange Barthaare wehen
	for k in 2:
		var root := h + Vector2(34, 2 + k * 3)
		var pts := PackedVector2Array()
		for i in 6:
			pts.append(root + Vector2(-i * 7.0, 8.0 + i * 4.0 + sin(anim_t * 4.0 - i * 0.8 + k) * (1.0 + i * 1.2)))
		DrawUtil.stroke(self, pts, _c(Color(1.4, 1.2, 0.6)), 2.0)
	if roaring:
		for i in 3:
			DrawUtil.dot(self, h + Vector2(46 + i * 10.0, 4 + sin(anim_t * 30.0 + i) * 3.0), 3.0 - i * 0.6, _c(Color(2.6, 1.6, 0.4, 0.8)))
	_body()


# ---------------------------------------------------------------- Bär, Fische, Rockkonzert

## Braunbär (oder Panda): trottet auf allen vieren; auf einem Turm sitzt er aufrecht und klammert sich fest.
func _draw_bear(panda: bool = false) -> void:
	var brown := Color(0.84, 0.84, 0.82) if panda else Color(0.46, 0.3, 0.18)
	var dark := Color(0.08, 0.08, 0.1) if panda else Color(0.32, 0.2, 0.11)
	var muzzle := Color(0.88, 0.88, 0.86) if panda else Color(0.72, 0.56, 0.38)
	var g := gait_t * 8.0
	if perch_state == 2:
		# sitzend, Tatzen oben am Turm
		_e(Vector2(-9, 4), Vector2(7, 5), dark)
		_e(Vector2(9, 4), Vector2(7, 5), dark)
		_e(Vector2(0, -14), Vector2(15, 18), brown)
		_e(Vector2(2, -10), Vector2(9, 12), muzzle.darkened(0.15))
		var claw := sin(anim_t * 6.0) * 2.0
		for side: float in [-1.0, 1.0]:
			DrawUtil.line(self, Vector2(side * 10, -24), Vector2(side * 17, -38 + claw * side), _c(brown), 7.0)
			_e(Vector2(side * 17, -39 + claw * side), Vector2(4.5, 4), dark)
		_head(Vector2(22, -13), sin(anim_t * 2.0) * 0.1, Vector2(-22, -26))
	else:
		for i in 4:
			var x: float = [-15.0, -7.0, 8.0, 16.0][i]
			var paw := _leg(Vector2(x, 2), Vector2(x, 16), g + i * PI * 0.5, 5.0, dark, 7.0, 2.0 if i < 2 else -1.5)
			_e(paw, Vector2(4, 2.5), dark)
		_e(Vector2(-25, -4), Vector2(4, 4), dark)
		_e(Vector2(0, -2), Vector2(24, 15), brown)
		_e(Vector2(-4, -12), Vector2(12, 7), brown.lightened(0.05))
		if panda:
			_e(Vector2(6, -4), Vector2(9, 12), dark, 0.2)   # schwarzes Schulterband
		_head(Vector2(14, -8), sin(g - 1.0) * 0.06 - wind_amount() * 0.1)
	_e(Vector2(22, -13), Vector2(12, 11), brown)
	for x: float in [16.0, 27.0]:
		_e(Vector2(x, -23), Vector2(4.5, 4.5), dark if panda else brown)
		if not panda:
			_e(Vector2(x, -23), Vector2(2.2, 2.2), muzzle)
	_e(Vector2(31, -9), Vector2(6.5, 5), muzzle)
	_e(Vector2(36, -11), Vector2(2.6, 2.0), BLACK)
	if panda:
		_e(Vector2(25, -15), Vector2(4.2, 3.2), dark, -0.4)   # Augenflecken
		_eye(Vector2(25.5, -15.5), 1.4, Color(1.6, 1.6, 1.6))
	else:
		_eye(Vector2(25, -15), 1.7)
	if act_amount() > 0.0 or perch_state == 2:
		_e(Vector2(32, -5), Vector2(3, 1.6 + absf(sin(anim_t * 8.0))), Color(0.4, 0.1, 0.1))   # brummt
	_body()


## Irischer Gnom: klein, grüner Rock, Gürtel mit Goldschnalle, Zylinder, roter Bart,
## Schnallenschuhe. Verschwindet in einer Glitzerwolke und taucht weiter vorne wieder auf.
func _draw_gnome() -> void:
	var g := gait_t * 10.0
	var walk := sin(g)
	var green := Color(0.15, 0.55, 0.25)
	var skin := Color(0.98, 0.78, 0.66)
	for side: float in [-1.0, 1.0]:
		var foot := Vector2(side * 4.0 + walk * side * 5.0, 14.0 - (0.0 if pause_t > 0.0 else maxf(0.0, sin(g * side)) * 4.0))
		DrawUtil.line(self, Vector2(side * 4, -4), foot, _c(Color(0.95, 0.95, 0.95)), 4.0)
		_e(foot + Vector2(3, 1), Vector2(5, 2.5), Color(0.1, 0.1, 0.1))
		DrawUtil.dot(self, foot + Vector2(3, -1), 1.3, _c(Color(1.5, 1.2, 0.3)))
	_poly([Vector2(-10, -2), Vector2(10, -2), Vector2(8, -26), Vector2(-8, -26)], green)
	DrawUtil.line(self, Vector2(-9, -10), Vector2(9, -10), _c(Color(0.2, 0.12, 0.06)), 3.0)
	_e(Vector2(0, -10), Vector2(3, 2.5), Color(1.5, 1.15, 0.3))
	# winkt mit einer Goldmünze
	var hand := Vector2(12 + walk * 2.0, -18 - absf(sin(anim_t * 4.0)) * 3.0)
	DrawUtil.line(self, Vector2(6, -22), hand, _c(green.darkened(0.15)), 4.0)
	_e(hand + Vector2(3, -2), Vector2(3.5, 3.5), Color(1.7, 1.3, 0.35))
	DrawUtil.line(self, Vector2(-6, -22), Vector2(-12, -12 + walk * 2.0), _c(green.darkened(0.15)), 4.0)
	var h := Vector2(2, -34)
	_head(h + Vector2(0, 8), sin(anim_t * 3.0) * 0.08 + (0.15 if act_amount() > 0.0 else 0.0))
	_e(h, Vector2(8, 8.5), skin)
	_poly([h + Vector2(-8, 1), h + Vector2(9, 1), h + Vector2(4, 14), h + Vector2(0, 16), h + Vector2(-5, 12)], Color(0.85, 0.35, 0.1))   # Bart
	_e(h + Vector2(6, 0), Vector2(2.5, 2.2), Color(1.1, 0.55, 0.5))
	_eye(h + Vector2(3, -3), 1.3)
	_e(h + Vector2(0, -7), Vector2(11, 2.5), green.darkened(0.2))
	_poly([h + Vector2(-7, -7), h + Vector2(7, -7), h + Vector2(6, -20), h + Vector2(-6, -20)], green)
	DrawUtil.line(self, h + Vector2(-7, -10), h + Vector2(7, -10), _c(Color(0.08, 0.08, 0.08)), 2.5)
	_e(h + Vector2(0, -10), Vector2(2.2, 1.8), Color(1.5, 1.15, 0.3))
	_body()


## Kopfloser Reiter auf schwarzem Pferd: wehender Umhang, statt des Kopfes nur ein
## Kragen; in der Hand eine leuchtende Kürbislaterne. Im Galopp fliegen die Hufe.
func _draw_horseman() -> void:
	var gallop := sprint_t > 0.0
	var g := gait_t * (14.0 if gallop else 9.0)
	var horse := Color(0.1, 0.1, 0.12)
	var mane := Color(0.2, 0.2, 0.24)
	var bob := absf(sin(g)) * 3.0
	# Beine: vorne und hinten gegengleich
	for i in 4:
		var x: float = [-26.0, -18.0, 16.0, 24.0][i]
		var ph: float = g + [0.0, PI, PI * 0.5, PI * 1.5][i]
		var knee := Vector2(x + sin(ph) * 6.0, 2 - maxf(0.0, cos(ph)) * 4.0)
		var hoof := Vector2(x + sin(ph) * 12.0, 16 - maxf(0.0, cos(ph)) * 8.0)
		DrawUtil.stroke(self, PackedVector2Array([Vector2(x, -10 - bob), knee, hoof]), _c(horse if i % 2 == 0 else horse.lightened(0.08)), 5.0)
		_e(hoof, Vector2(3.5, 2.2), Color(0.25, 0.22, 0.2))
	# Schweif und Rumpf
	var tail := PackedVector2Array()
	for k in 6:
		tail.append(Vector2(-32 - k * 5.0, -18 - bob + k * 3.0 + sin(anim_t * 8.0 - k) * k * 1.2))
	DrawUtil.stroke(self, tail, _c(mane), 5.0)
	_e(Vector2(0, -16 - bob), Vector2(34, 13), horse)
	# Hals und Kopf mit Mähne, Augen glühen rot
	_poly([Vector2(20, -24 - bob), Vector2(34, -48 - bob), Vector2(42, -42 - bob), Vector2(30, -14 - bob)], horse)
	_e(Vector2(44, -44 - bob), Vector2(11, 6), horse, 0.5)
	for k in 5:
		DrawUtil.line(self, Vector2(22 + k * 3.0, -26 - k * 4.0 - bob), Vector2(16 + k * 3.0 + sin(anim_t * 9.0 + k) * 3.0, -22 - k * 4.0 - bob), _c(mane), 3.0)
	_e(Vector2(44, -48 - bob), Vector2(2, 1.6), Color(2.4, 0.4, 0.3))
	# Reiter: Umhang weht, kein Kopf
	var rider := Vector2(-2, -34 - bob)
	var cape := PackedVector2Array([rider + Vector2(-6, -26), rider + Vector2(6, -26), rider + Vector2(4, 0),
		rider + Vector2(-30 - absf(sin(anim_t * 6.0)) * 8.0, 6 + sin(anim_t * 7.0) * 4.0)])
	_poly(cape, Color(0.16, 0.05, 0.12))
	_poly([rider + Vector2(-7, -24), rider + Vector2(7, -24), rider + Vector2(8, 2), rider + Vector2(-7, 2)], Color(0.12, 0.12, 0.15))
	DrawUtil.line(self, rider + Vector2(-2, 0), rider + Vector2(6, 16), _c(Color(0.12, 0.12, 0.15)), 5.0)
	_e(rider + Vector2(0, -26), Vector2(7, 2.5), Color(0.85, 0.82, 0.75))   # Kragen, darüber nichts
	# Arm mit Kürbislaterne, hoch erhoben beim Galopp
	var hand := rider + (Vector2(16, -34) if gallop else Vector2(14, -16))
	DrawUtil.line(self, rider + Vector2(4, -20), hand, _c(Color(0.12, 0.12, 0.15)), 4.0)
	var glow := 1.6 + absf(sin(anim_t * 5.0)) * 0.6
	_e(hand + Vector2(0, -6), Vector2(14, 14), Color(1.2 * glow, 0.6 * glow, 0.1, 0.25))
	_e(hand + Vector2(0, -6), Vector2(8, 7), Color(0.95, 0.45, 0.08))
	_poly([hand + Vector2(-4, -8), hand + Vector2(-1, -8), hand + Vector2(-2.5, -11)], Color(2.4 * glow * 0.5, 1.6 * glow * 0.5, 0.3))
	_poly([hand + Vector2(2, -8), hand + Vector2(5, -8), hand + Vector2(3.5, -11)], Color(2.4 * glow * 0.5, 1.6 * glow * 0.5, 0.3))
	DrawUtil.line(self, hand + Vector2(-4, -4), hand + Vector2(5, -4), _c(Color(2.4 * glow * 0.5, 1.6 * glow * 0.5, 0.3)), 1.6)
	DrawUtil.line(self, hand + Vector2(0, -13), hand + Vector2(1, -16), _c(Color(0.2, 0.4, 0.1)), 2.0)
	_body()


## Masskrug: Glas mit Bier, Schaumkrone und Henkel.
func _mug(p: Vector2, s: float = 1.0) -> void:
	_poly([p + Vector2(-5, -6) * s, p + Vector2(5, -6) * s, p + Vector2(5, 7) * s, p + Vector2(-5, 7) * s], Color(1.0, 0.72, 0.22))
	DrawUtil.arc(self, p + Vector2(5.5, 0.5) * s, 3.6 * s, -PI / 2.0, PI / 2.0, 6, _c(Color(0.9, 0.92, 0.95)), 1.8 * s)
	_e(p + Vector2(0, -7) * s, Vector2(6.5, 3.2) * s, Color(1.05, 1.05, 1.0))


## Festzelt-Kellnerin im Dirndl mit blonden Zöpfen: trägt Masskrüge und wirft sie
## mit Schwung auf die Türme.
func _draw_waitress() -> void:
	var stopped := pause_t > 0.0
	var g := gait_t * 7.0
	var walk := sin(g)
	var skin := Color(0.97, 0.8, 0.68)
	var green := Color(0.13, 0.36, 0.24)
	var blouse := Color(0.98, 0.97, 0.95)
	var hair := Color(1.2, 0.95, 0.45)
	for side: float in [-1.0, 1.0]:
		var lift := 0.0 if stopped else maxf(0.0, sin(g * side)) * 4.0
		var foot := Vector2(side * 6.0 + walk * side * 5.0, 14.0 - lift)
		DrawUtil.line(self, Vector2(side * 5, -18), foot, _c(skin), 5.0)
		_e(foot + Vector2(3, 1), Vector2(6, 3), Color(0.15, 0.1, 0.06))
	# Rock mit Schürze
	_poly([Vector2(-17, -2), Vector2(17, -2), Vector2(11, -40), Vector2(-11, -40)], Color(0.55, 0.12, 0.18))
	_poly([Vector2(-5, -4), Vector2(15, -4), Vector2(10, -38), Vector2(-1, -38)], Color(0.4, 0.6, 0.9))
	# Mieder mit Schnürung über der weissen Bluse
	_poly([Vector2(-11, -38), Vector2(11, -38), Vector2(10, -62), Vector2(-10, -62)], blouse)
	_poly([Vector2(-11, -38), Vector2(11, -38), Vector2(9, -55), Vector2(-9, -55)], green)
	DrawUtil.line(self, Vector2(-11, -39), Vector2(11, -39), _c(Color(0.4, 0.6, 0.9)), 3.0)
	for k in 3:
		DrawUtil.line(self, Vector2(-3, -52 + k * 5), Vector2(3, -49 + k * 5), _c(Color(1.4, 1.2, 0.5)), 1.0)
		DrawUtil.line(self, Vector2(3, -52 + k * 5), Vector2(-3, -49 + k * 5), _c(Color(1.4, 1.2, 0.5)), 1.0)
	_e(Vector2(-9, -59), Vector2(5, 4), blouse)
	_e(Vector2(9, -59), Vector2(5, 4), blouse)
	# hinterer Arm trägt zwei Krüge
	var back_hand := Vector2(-16, -44 + walk * 1.5)
	DrawUtil.line(self, Vector2(-9, -58), back_hand, _c(skin), 4.5)
	_mug(back_hand + Vector2(-9, -3))
	_mug(back_hand + Vector2(-1, -4))
	# Wurfarm: holt aus und schleudert
	var wind := wind_amount()
	var act := act_amount()
	var ang := lerpf(0.9, -2.4, wind) if act <= 0.0 else lerpf(0.9, -0.5, act)
	var shoulder := Vector2(9, -58)
	var hand := shoulder + Vector2.from_angle(ang) * 18.0
	DrawUtil.line(self, shoulder, hand, _c(skin), 4.5)
	if act <= 0.3:
		_mug(hand + Vector2(1, -3))
	# Kopf mit blonden Zöpfen
	var h := Vector2(6, -76)
	_head(h + Vector2(0, 10), sin(g) * 0.04 + (0.12 if shout_anim > 0.0 else 0.0))
	for k in 2:
		var o := Vector2(-k * 4.0, k * 2.0)
		DrawUtil.stroke(self, PackedVector2Array([h + Vector2(-7, 2) + o, h + Vector2(-12, 12) + o, h + Vector2(-10, 24) + o]), _c(hair.darkened(0.08 * k)), 5.0)
		_e(h + Vector2(-10, 25) + o, Vector2(2.5, 2.5), Color(0.85, 0.15, 0.2))
	_e(h + Vector2(-2, -3), Vector2(12, 10), hair)
	_e(h, Vector2(10, 11), skin)
	_e(h + Vector2(-2, -8), Vector2(9, 4.5), hair)
	_eye(h + Vector2(5, -2), 1.5)
	_e(h + Vector2(8, 3), Vector2(2.4, 1.8), Color(1.2, 0.55, 0.5))
	if shout_anim > 0.0:
		_e(h + Vector2(7, 6), Vector2(2.5, 2.5), Color(0.4, 0.05, 0.1))
	else:
		DrawUtil.line(self, h + Vector2(4, 6), h + Vector2(9, 5), _c(Color(0.7, 0.2, 0.3)), 1.6)
	_body()


## Pinguin: watschelt mit Flügelchen, rutscht ab und zu auf dem Bauch.
func _draw_penguin() -> void:
	var black := Color(0.1, 0.11, 0.16)
	var white := Color(0.97, 0.97, 1.0)
	var orange := Color(1.0, 0.6, 0.15)
	if sprint_t > 0.0:
		# Bauchrutscher: flach auf dem Eis, Füsse hinten, Flügel angelegt
		_e(Vector2(-2, 4), Vector2(22, 9), RIM)
		_e(Vector2(-2, 4), Vector2(21, 8), black)
		_e(Vector2(0, 8), Vector2(17, 4.5), white)
		_e(Vector2(-23, 6), Vector2(4, 2.5), orange)
		_e(Vector2(-22, 10), Vector2(4, 2.5), orange)
		_head(Vector2(14, 0), -0.2, Vector2(4, 22))
		_e(Vector2(10, -26), Vector2(9.5, 9), black)
		_e(Vector2(13, -24), Vector2(5, 5), white)
		_poly([Vector2(18, -27), Vector2(25, -25), Vector2(18, -23)], orange)
		_eye(Vector2(14, -28), 1.4)
		_body()
		for k in 3:
			_e(Vector2(-28 - k * 7, 10 + (k % 2) * 3), Vector2(2.5, 1.5), Color(1.6, 1.8, 2.0, 0.6))
		return
	var g := gait_t * 10.0
	var sway := sin(g) * 0.12
	for k in 2:
		var lift := maxf(0.0, sin(g + k * PI)) * 3.0
		_e(Vector2(-3 + k * 8, 13 - lift), Vector2(5, 2.5), orange)
	_e(Vector2(0, -6), Vector2(13, 19), RIM, sway)
	_e(Vector2(0, -6), Vector2(12, 18), black, sway)
	_e(Vector2(3, -3), Vector2(8, 14), white, sway)
	# Flügelchen rudern beim Watscheln
	var flap := sin(g * 2.0) * 0.3
	_poly([Vector2(-8, -16), Vector2(-14, -2 + flap * 10.0), Vector2(-9, 0)], black.lightened(0.1))
	_head(Vector2(6, -18), sway * 0.5 + sin(anim_t * 2.0) * 0.05)
	_e(Vector2(10, -27), Vector2(9.5, 9), black)
	_e(Vector2(13, -25), Vector2(5, 5), white)
	_poly([Vector2(18, -28), Vector2(25, -26), Vector2(18, -24)], orange)
	_eye(Vector2(14, -29), 1.4)
	_body()


## Riesenkrabbe: rot, breit, mit Stielaugen, Sonnenbrille und zwei grossen Scheren.
## Läuft (wie es sich gehört) seitwärts; beim Zwicken schnappen die Scheren zu.
func _draw_crab() -> void:
	var red := Color(0.9, 0.25, 0.15)
	var dark := red.darkened(0.3)
	var g := gait_t * (16.0 if sprint_t > 0.0 else 9.0)
	# drei Beine je Seite, abwechselnd
	for side: float in [-1.0, 1.0]:
		for k in 3:
			var ph := g + k * 1.3 + (0.0 if side > 0.0 else PI)
			var hip := Vector2(side * (14.0 + k * 5.0), -14.0 + k * 4.0)
			var knee := hip + Vector2(side * 14.0, -8.0 - sin(ph) * 3.0)
			var foot := knee + Vector2(side * 6.0, 22.0 - maxf(0.0, sin(ph)) * 5.0)
			DrawUtil.stroke(self, PackedVector2Array([hip, knee, foot]), _c(dark), 4.0)
	# Scheren: heben sich beim Ausholen, schnappen bei der Aktion
	var wind := wind_amount()
	var act := act_amount()
	var raise := maxf(wind, act)
	var open := 0.15 + 0.5 * absf(sin(anim_t * 3.0)) * 0.4 + wind * 0.6 - act * 0.6
	for side: float in [-1.0, 1.0]:
		var shoulder := Vector2(side * 22.0, -26.0)
		var elbow := shoulder + Vector2(side * 14.0, -10.0 - raise * 14.0)
		var claw := elbow + Vector2(side * 4.0, -14.0 - raise * 10.0)
		DrawUtil.stroke(self, PackedVector2Array([shoulder, elbow, claw]), _c(red), 5.0)
		_e(claw, Vector2(11, 8), red, side * 0.4)
		var tip := claw + Vector2(side * 3.0, -8.0)
		_poly([claw + Vector2(-4, -3), tip + Vector2(-4, -8), tip + Vector2(3, -6)], red.lightened(0.1))
		_poly([claw + Vector2(2, -2), tip + Vector2(side * (6.0 + open * 10.0), -4.0 + open * 6.0), tip + Vector2(side * 9.0, 2.0)], red.lightened(0.05))
	# Panzer
	_e(Vector2(0, -20), Vector2(31, 21), RIM)
	_e(Vector2(0, -20), Vector2(30, 20), red)
	_e(Vector2(-4, -26), Vector2(18, 8), red.lightened(0.18))
	for k in 4:
		_e(Vector2(-15 + k * 10, -12 + (k % 2) * 3), Vector2(2.5, 2), dark)
	# Stielaugen mit Sonnenbrille, Mund
	_head(Vector2(0, -36), sin(anim_t * 2.0) * 0.05)
	for side: float in [-1.0, 1.0]:
		DrawUtil.line(self, Vector2(side * 7, -36), Vector2(side * 9, -50), _c(dark), 3.0)
		_e(Vector2(side * 9, -52), Vector2(5, 5), Color(0.97, 0.97, 1.0))
	DrawUtil.line(self, Vector2(-14, -53), Vector2(14, -53), _c(Color(0.08, 0.08, 0.1)), 2.0)
	_e(Vector2(-9, -53), Vector2(6, 4), Color(0.08, 0.08, 0.1))
	_e(Vector2(9, -53), Vector2(6, 4), Color(0.08, 0.08, 0.1))
	_e(Vector2(7, -55), Vector2(2, 1.2), Color(0.9, 0.9, 1.1, 0.8))
	if shout_anim > 0.0:
		_e(Vector2(0, -24), Vector2(6, 4), Color(0.35, 0.05, 0.05))
	else:
		DrawUtil.arc(self, Vector2(0, -28), 6.0, 0.4, PI - 0.4, 6, _c(Color(0.35, 0.05, 0.05)), 1.8)
	_body()


## Gym Bro: übermässig muskulös, rotes Trägershirt, Stirnband, aber Waden wie Zahnstocher.
## Läuft breitbeinig mit abgespreizten Armen; beim Posen zeigt er den Doppelbizeps.
func _draw_gymbro() -> void:
	var stopped := pause_t > 0.0
	var g := gait_t * 6.5
	var skin := Color(0.92, 0.66, 0.48)
	var shade := skin.darkened(0.18)
	var tank := Color(0.85, 0.1, 0.12)
	var wind := wind_amount()
	var flex := maxf(wind, 1.0 if shout_anim > 0.0 else 0.0)
	# dünne Waden und Turnschuhe
	for side: float in [-1.0, 1.0]:
		var step := 0.0 if stopped else sin(g + (0.0 if side > 0.0 else PI)) * 5.0
		var lift := 0.0 if stopped else maxf(0.0, sin(g + (0.0 if side > 0.0 else PI))) * 3.0
		var knee := Vector2(side * 10.0 + step * 0.5, -6.0)
		var ankle := Vector2(side * 9.0 + step, 11.0 - lift)
		DrawUtil.line(self, knee, ankle, _c(shade), 2.6)
		_e(ankle + Vector2(3, 3), Vector2(7, 3.5), Color(0.97, 0.97, 0.97))
		DrawUtil.line(self, ankle + Vector2(-2, 3.5), ankle + Vector2(9, 3.5), _c(Color(0.85, 0.1, 0.12)), 1.2)
	# riesige Oberschenkel, kurze Hose
	for side: float in [-1.0, 1.0]:
		_e(Vector2(side * 10.0, -14), Vector2(10, 11), skin)
	_poly([Vector2(-19, -34), Vector2(19, -34), Vector2(21, -14), Vector2(3, -13), Vector2(0, -19), Vector2(-3, -13), Vector2(-21, -14)], Color(0.2, 0.2, 0.24))
	# Oberkörper: breites V, darüber das Trägershirt
	_poly([Vector2(-31, -72), Vector2(31, -72), Vector2(16, -32), Vector2(-16, -32)], skin)
	_poly([Vector2(-17, -32), Vector2(17, -32), Vector2(25, -64), Vector2(13, -67), Vector2(10, -77), Vector2(6, -77),
		Vector2(4, -66), Vector2(-4, -66), Vector2(-6, -77), Vector2(-10, -77), Vector2(-13, -67), Vector2(-25, -64)], tank)
	DrawUtil.arc(self, Vector2(-8, -58), 8.0, 0.3, 2.6, 6, _c(tank.darkened(0.3)), 1.6)
	DrawUtil.arc(self, Vector2(8, -58), 8.0, 0.5, 2.8, 6, _c(tank.darkened(0.3)), 1.6)
	DrawUtil.line(self, Vector2(-10, -44), Vector2(10, -44), _c(tank.darkened(0.25)), 1.2)
	# Nacken und Trapez
	_poly([Vector2(-16, -72), Vector2(16, -72), Vector2(7, -84), Vector2(-7, -84)], skin)
	# Arme: im Gehen abgespreizt und schwingend, beim Posen Doppelbizeps
	for side: float in [-1.0, 1.0]:
		var sh := Vector2(side * 30.0, -68.0)
		var swing := 0.0 if stopped else sin(g + (PI if side > 0.0 else 0.0)) * 4.0
		var elbow := sh.lerp(sh + Vector2(side * 14.0, 4.0), flex) + Vector2(side * 9.0 + swing, 20.0).lerp(Vector2(0, -6), flex)
		var hand := elbow + Vector2(side * 2.0 + swing * 0.5, 18.0).lerp(Vector2(-side * 4.0, -20.0), flex)
		_e(sh, Vector2(12, 11), skin)
		DrawUtil.line(self, sh, elbow, _c(skin), 15.0)
		_e(sh.lerp(elbow, 0.5) + Vector2(0, -3.0 - flex * 4.0), Vector2(9 + flex * 3.0, 7 + flex * 3.0), skin)
		DrawUtil.line(self, elbow, hand, _c(shade), 11.0)
		_e(hand, Vector2(6, 6), skin)
		DrawUtil.arc(self, sh + Vector2(0, 2), 7.0, 0.2, 1.6, 5, _c(shade), 1.2)
	# kleiner Kopf auf dem dicken Nacken, mit Stirnband
	var h := Vector2(3, -92)
	_head(h + Vector2(0, 8), sin(g) * 0.03 - flex * 0.08)
	_e(h, Vector2(10, 11), skin)
	_e(h + Vector2(-1, -9), Vector2(9, 3.5), Color(0.3, 0.2, 0.12))
	_e(h + Vector2(4, 7), Vector2(7, 3.5), Color(0.55, 0.4, 0.3, 0.35))
	DrawUtil.line(self, h + Vector2(2, -4), h + Vector2(9, -3), _c(Color(0.25, 0.15, 0.1)), 1.8)
	_eye(h + Vector2(6, -1), 1.6)
	_e(h + Vector2(11, 2), Vector2(2.2, 2.4), shade)
	if shout_anim > 0.0:
		_e(h + Vector2(6, 6), Vector2(3.5, 2.5), Color(0.35, 0.08, 0.1))
	else:
		DrawUtil.line(self, h + Vector2(3, 6), h + Vector2(9, 5), _c(Color(0.35, 0.12, 0.1)), 1.4)
	DrawUtil.headband(self, h, Vector2(10, 11))
	_body()


## Trashiger 80er-Roboter: kastiger Chromkörper, Antenne mit Blinklicht, Sehschlitz mit
## wanderndem Lichtpunkt, Brustpanel mit Lämpchen, Schlaucharme mit Greifzangen.
## Stakst steifbeinig; beim Ausholen lädt das Auge auf und feuert den Laser.
func _draw_retrobot() -> void:
	var stopped := pause_t > 0.0
	var g := gait_t * 6.0
	var chrome := Color(0.72, 0.75, 0.82)
	var dark := Color(0.38, 0.4, 0.48)
	var gold := Color(1.3, 1.0, 0.35)
	var wind := wind_amount()
	var act := act_amount()
	var charge := maxf(wind, act)
	var bob := 0.0 if stopped else absf(sin(g)) * -2.0
	# steife Beine, Klotzfüsse
	for side: float in [-1.0, 1.0]:
		var swing := 0.0 if stopped else sin(g + (0.0 if side > 0.0 else PI)) * 6.0
		var hip := Vector2(side * 9.0, -24.0 + bob)
		var foot := Vector2(side * 9.0 + swing, 10.0)
		DrawUtil.line(self, hip, foot, _c(dark), 9.0)
		for k in 3:
			DrawUtil.line(self, hip.lerp(foot, 0.2 + k * 0.25) + Vector2(-5, 0), hip.lerp(foot, 0.2 + k * 0.25) + Vector2(5, 0), _c(chrome.darkened(0.2)), 1.5)
		DrawUtil.box(self, Rect2(foot + Vector2(-8, 0), Vector2(18, 7)), _c(chrome.darkened(0.1)))
	# Rumpf
	var body := Rect2(-22, -72 + bob, 44, 50)
	DrawUtil.box(self, body.grow(1.5), _c(RIM))
	DrawUtil.box(self, body, _c(chrome))
	DrawUtil.box(self, Rect2(-22, -72 + bob, 44, 6), _c(chrome.lightened(0.2)))
	for p: Vector2 in [Vector2(-18, -68), Vector2(18, -68), Vector2(-18, -26), Vector2(18, -26)]:
		_e(p + Vector2(0, bob), Vector2(1.5, 1.5), dark)
	# Brustpanel mit Lämpchen und Zeiger
	DrawUtil.box(self, Rect2(-14, -62 + bob, 28, 22), _c(Color(0.12, 0.12, 0.16)))
	var lamp_cols := [Color(2.4, 0.4, 0.4), Color(0.4, 2.4, 0.6), Color(2.4, 2.0, 0.4), Color(0.5, 1.4, 2.6)]
	for k in 4:
		var on := int(anim_t * 5.0 + k * 1.7) % 3 != 0
		_e(Vector2(-9 + k * 6, -56 + bob), Vector2(2, 2), lamp_cols[k] if on else Color(0.25, 0.25, 0.3))
	DrawUtil.arc(self, Vector2(0, -42 + bob), 7.0, PI, TAU, 8, _c(gold), 1.4)
	DrawUtil.line(self, Vector2(0, -42 + bob), Vector2(0, -42 + bob) + Vector2.from_angle(PI + 0.5 + sin(anim_t * 3.0) * 1.0 + charge * 1.2) * 6.5, _c(Color(2.4, 0.4, 0.4)), 1.2)
	# Schlaucharme mit Greifzangen
	for side: float in [-1.0, 1.0]:
		var sh := Vector2(side * 24.0, -64.0 + bob)
		var swing := 0.0 if stopped else sin(g + (PI if side > 0.0 else 0.0)) * 5.0
		var hand := sh + Vector2(side * 8.0 + swing, 34.0)
		if charge > 0.0 and side > 0.0:
			hand = hand.lerp(sh + Vector2(26, -6), charge)
		var pts := PackedVector2Array()
		for i in 7:
			var u := i / 6.0
			pts.append(sh.lerp(hand, u) + Vector2(side * sin(u * PI) * 6.0, 0))
		DrawUtil.stroke(self, pts, _c(dark), 6.0)
		for i in range(1, 6):
			DrawUtil.line(self, pts[i] + Vector2(-3.5, -1), pts[i] + Vector2(3.5, 1), _c(chrome.darkened(0.15)), 1.6)
		DrawUtil.line(self, hand, hand + Vector2(side * 4.0, 7), _c(chrome), 2.5)
		DrawUtil.line(self, hand, hand + Vector2(-side * 3.0, 7), _c(chrome), 2.5)
	# Kopf: Kasten mit Ohrschrauben, Antenne und Sehschlitz
	var h := Vector2(2, -88 + bob)
	_head(h + Vector2(0, 12), sin(g) * 0.03)
	DrawUtil.box(self, Rect2(h + Vector2(-15, -13), Vector2(30, 26)).grow(1.5), _c(RIM))
	DrawUtil.box(self, Rect2(h + Vector2(-15, -13), Vector2(30, 26)), _c(chrome))
	DrawUtil.box(self, Rect2(h + Vector2(-18, -4), Vector2(3, 9)), _c(dark))
	DrawUtil.box(self, Rect2(h + Vector2(15, -4), Vector2(3, 9)), _c(dark))
	DrawUtil.line(self, h + Vector2(0, -13), h + Vector2(-3, -27), _c(dark), 1.6)
	var blink := 2.4 if int(anim_t * 3.0) % 2 == 0 else 0.6
	_e(h + Vector2(-3, -29), Vector2(3, 3), Color(blink, 0.3, 0.4))
	DrawUtil.box(self, Rect2(h + Vector2(-12, -6), Vector2(26, 7)), _c(Color(0.06, 0.06, 0.08)))
	var scan := h + Vector2(1 + sin(anim_t * 4.0) * 9.0 * (1.0 - charge) + charge * 9.0, -2.5)
	_e(scan, Vector2(3 + charge * 3.0, 2.2 + charge * 2.0), Color(0.6 + charge * 1.8, 2.2 - charge * 1.8, 2.6 - charge * 1.2))
	if charge > 0.0:
		_e(scan, Vector2(7, 5) * charge, Color(2.4, 0.4, 1.4, 0.35 * charge))
	# Mund-Gitter
	for k in 4:
		DrawUtil.line(self, h + Vector2(-6 + k * 4, 5), h + Vector2(-6 + k * 4, 10 if shout_anim > 0.0 else 8), _c(dark), 1.4)
	_body()


## Capoeirista vom Karneval: weisse Hose mit farbiger Kordel, barfuss, nackter Oberkörper.
## Schwingt in der Ginga hin und her; beim Ausholen geht er tief, dann der Drehtritt.
func _draw_capoeira() -> void:
	var stopped := pause_t > 0.0
	var skin := Color(0.55, 0.36, 0.24)
	var shade := skin.darkened(0.2)
	var pants := Color(0.96, 0.96, 0.94)
	var cord := Color(0.95, 0.8, 0.15)
	var wind := wind_amount()
	var act := act_amount()
	var ginga := sin(gait_t * 4.0) if not stopped else 0.0
	var low := wind * 10.0 + absf(ginga) * 3.0
	var sway := ginga * 6.0
	var hip := Vector2(sway * 0.5, -32.0 + low)
	# Beine: in der Ginga ein Bein hinten; beim Tritt kreist ein Bein im grossen Bogen
	var stand := hip + Vector2(6, 0)
	DrawUtil.stroke(self, PackedVector2Array([stand, stand + Vector2(4, 22 - low * 0.5), Vector2(8 + sway * 0.3, 12)]), _c(pants), 9.0)
	_e(Vector2(12 + sway * 0.3, 13), Vector2(6, 2.6), skin)
	if act > 0.0:
		var ang := PI * 0.5 + (1.0 - act) * TAU * 0.95
		var foot := hip + Vector2(cos(ang) * 46.0, sin(ang) * 36.0)
		var knee := hip.lerp(foot, 0.5)
		DrawUtil.stroke(self, PackedVector2Array([hip + Vector2(-4, 0), knee, foot]), _c(pants), 9.0)
		_e(foot, Vector2(5, 4), skin)
		for k in 3:
			DrawUtil.arc(self, hip, 46.0 - k * 6.0, ang - 1.2, ang - 0.15, 8, Color(2.2, 2.0, 1.4, act * (0.5 - k * 0.12)), 2.0)
	else:
		var back := hip + Vector2(-6, 0)
		var foot := Vector2(-14 - ginga * 10.0, 12)
		DrawUtil.stroke(self, PackedVector2Array([back, back.lerp(foot, 0.5) + Vector2(-2, -2), foot]), _c(pants.darkened(0.06)), 9.0)
		_e(foot + Vector2(-2, 1), Vector2(6, 2.6), shade)
	# Hosenbund mit Kordel
	_e(hip + Vector2(0, -2), Vector2(12, 6), pants)
	DrawUtil.line(self, hip + Vector2(-11, -4), hip + Vector2(11, -4), _c(cord), 2.4)
	DrawUtil.stroke(self, PackedVector2Array([hip + Vector2(7, -4), hip + Vector2(10, 4), hip + Vector2(8 - ginga * 2.0, 12)]), _c(cord), 1.8)
	# Oberkörper, leicht vorgebeugt
	var chest := hip + Vector2(3 - wind * 4.0, -28)
	_poly([hip + Vector2(-10, -4), hip + Vector2(10, -4), chest + Vector2(14, -6), chest + Vector2(-13, -6)], skin)
	DrawUtil.line(self, chest + Vector2(1, -4), hip + Vector2(1, -8), _c(shade), 1.2)
	DrawUtil.arc(self, chest + Vector2(-5, -1), 5.0, 0.3, 2.6, 5, _c(shade), 1.2)
	DrawUtil.arc(self, chest + Vector2(6, -1), 5.0, 0.5, 2.8, 5, _c(shade), 1.2)
	# Arme: einer schützt das Gesicht, der andere pendelt; beim Ausholen weit offen
	for side: float in [-1.0, 1.0]:
		var sh := chest + Vector2(side * 12.0, -6)
		var guard := side * ginga > 0.0
		var hand: Vector2
		if act > 0.0 or wind > 0.0:
			hand = sh + Vector2(side * 22.0, -6.0 - wind * 6.0)
		elif guard:
			hand = sh + Vector2(10, -16)
		else:
			hand = sh + Vector2(side * 6.0 - 6.0, 18)
		var elbow := sh.lerp(hand, 0.5) + Vector2(side * 5.0, 4.0)
		DrawUtil.stroke(self, PackedVector2Array([sh, elbow, hand]), _c(skin if side > 0.0 else shade), 6.0)
		_e(hand, Vector2(3.5, 3.5), skin)
	# Kopf mit kurzen Locken
	var h := chest + Vector2(4, -20)
	_head(chest + Vector2(2, -10), ginga * 0.06)
	_e(h, Vector2(9, 10), skin)
	for k in 6:
		_e(h + Vector2(-7 + k * 2.6, -8 + absf(k - 2.5) * 0.8), Vector2(3, 2.6), Color(0.1, 0.07, 0.05))
	_eye(h + Vector2(5, -1), 1.5)
	_e(h + Vector2(9, 2), Vector2(2, 2.2), shade)
	if shout_anim > 0.0:
		_e(h + Vector2(5, 6), Vector2(3, 2.2), Color(0.3, 0.06, 0.08))
	else:
		DrawUtil.arc(self, h + Vector2(5, 4), 3.0, 0.3, 2.4, 5, _c(Color(0.3, 0.1, 0.08)), 1.3)
	DrawUtil.feather_crown(self, h, Vector2(10, 11), ginga * 0.4)
	_body()


## Eisbär: läuft auf allen vieren; beim Ausholen richtet er sich auf und haut aufs Eis.
func _draw_polarbear() -> void:
	var fur := Color(0.9, 0.9, 0.85)
	var shade := Color(0.74, 0.76, 0.8)
	var stopped := pause_t > 0.0
	var g := gait_t * 7.0
	var wind := wind_amount()
	var act := act_amount()
	var rear := wind if act <= 0.0 else maxf(0.0, 1.0 - act * 2.5)
	var lift := rear * 34.0
	# Hinterbeine
	for k in 2:
		var ph := g + k * PI
		var step := 0.0 if stopped else sin(ph) * 7.0
		_e(Vector2(-22 + k * 7 + step, 4), Vector2(8, 12), shade if k == 0 else fur)
		_e(Vector2(-20 + k * 7 + step, 14), Vector2(8, 4), shade)
	# Körper (vorne hebt er sich)
	var front := Vector2(18, -18 - lift)
	_poly([Vector2(-32, -4), Vector2(-30, -30), Vector2(-6, -40 - lift * 0.5), front + Vector2(10, -10), front + Vector2(12, 12), Vector2(0, 6)], RIM)
	_e(Vector2(-12, -18 - lift * 0.3), Vector2(26, 20), fur)
	_e(front, Vector2(18, 18), fur)
	# Vorderbeine
	for k in 2:
		var ph := g + k * PI + 0.6
		var step := 0.0 if stopped else sin(ph) * 7.0
		var paw := Vector2(16 + k * 8 + step, 14)
		if rear > 0.0:
			paw = front + Vector2(10 + k * 6, -6 - rear * 10.0)
		DrawUtil.line(self, front + Vector2(k * 6 - 2, 4), paw, _c(shade if k == 0 else fur), 11.0)
		_e(paw + Vector2(2, 2), Vector2(7, 4), shade)
	# Kopf
	var h := front + Vector2(20, -10)
	_head(front + Vector2(8, -4), (-0.3 * rear) + sin(g) * 0.03)
	_e(h, Vector2(15, 12), fur)
	_e(h + Vector2(12, 3), Vector2(8, 6), fur)
	_e(h + Vector2(-6, -11), Vector2(4.5, 4.5), shade)
	_e(h + Vector2(19, 1), Vector2(3, 2.5), Color(0.08, 0.08, 0.1))
	_eye(h + Vector2(5, -3), 1.7)
	if shout_anim > 0.0:
		_e(h + Vector2(12, 8), Vector2(5, 3.5), Color(0.35, 0.08, 0.1))
	_body()


## Sandmann: alter Mann mit langem weissem Bart, blauem Sternenmantel, Pantoffeln und
## Schlafmütze. Auf dem Rücken ein Sack voll Schlafsand, mit der anderen Hand streut er.
func _draw_sandman() -> void:
	var stopped := pause_t > 0.0
	var g := gait_t * 6.0
	var walk := sin(g)
	var skin := Color(0.95, 0.78, 0.66)
	var robe := Color(0.22, 0.25, 0.62)
	var gold := Color(1.6, 1.3, 0.5)
	var beard := Color(0.97, 0.97, 1.0)
	for side: float in [-1.0, 1.0]:
		var lift := 0.0 if stopped else maxf(0.0, sin(g * side)) * 3.0
		_e(Vector2(side * 6.0 + walk * side * 5.0 + 3.0, 14.0 - lift), Vector2(7, 3.5), Color(0.6, 0.25, 0.35))   # Pantoffeln
	# Sack auf dem Rücken, oben rieselt Sand heraus
	_e(Vector2(-16, -50), Vector2(14, 19), Color(0.62, 0.47, 0.3))
	_e(Vector2(-13, -67), Vector2(6, 4), Color(0.5, 0.36, 0.2))
	for k in 3:
		var f := fmod(anim_t * 1.5 + k / 3.0, 1.0)
		_e(Vector2(-18 - f * 4.0, -66 + f * 40.0), Vector2(1.3, 1.3), gold)
	# Mantel mit Sternen
	_poly([Vector2(-18, 13), Vector2(18, 13), Vector2(11, -62), Vector2(-11, -62)], robe)
	_poly([Vector2(-18, 13), Vector2(18, 13), Vector2(17, 8), Vector2(-17, 8)], robe.lightened(0.25))
	for p: Vector2 in [Vector2(-8, -8), Vector2(6, -26), Vector2(-4, -44), Vector2(9, 2)]:
		_poly([p + Vector2(0, -4), p + Vector2(1.2, -1.2), p + Vector2(4, 0), p + Vector2(1.2, 1.2),
			p + Vector2(0, 4), p + Vector2(-1.2, 1.2), p + Vector2(-4, 0), p + Vector2(-1.2, -1.2)], gold)
	# hinterer Arm hält den Sack
	DrawUtil.line(self, Vector2(-8, -58), Vector2(-14, -66), _c(robe.darkened(0.15)), 5.0)
	# Streuarm: holt aus und wirft eine Handvoll Sand
	var wind := wind_amount()
	var act := act_amount()
	var ang := lerpf(1.0, -2.2, wind) if act <= 0.0 else lerpf(1.0, -0.4, act)
	var shoulder := Vector2(8, -56)
	var hand := shoulder + Vector2.from_angle(ang) * 18.0
	DrawUtil.line(self, shoulder, hand, _c(robe.darkened(0.1)), 5.0)
	_e(hand, Vector2(3.5, 3.5), skin)
	if act > 0.0:
		for k in 7:
			var o := Vector2(6.0 + k * 6.0, -k * 2.5 + sin(k * 2.3) * 4.0) * (1.0 - act * 0.5)
			_e(hand + o, Vector2(1.4, 1.4), Color(gold.r, gold.g, gold.b, act))
	# Kopf mit langem Bart, schläfrigen Augen und Schlafmütze
	var h := Vector2(6, -74)
	_head(h + Vector2(0, 10), sin(g) * 0.04 + (0.1 if shout_anim > 0.0 else 0.0))
	_e(h, Vector2(10, 11), skin)
	_poly([h + Vector2(-8, 2), h + Vector2(11, 2), h + Vector2(7, 22), h + Vector2(1, 32), h + Vector2(-5, 20)], beard)
	_e(h + Vector2(5, 3), Vector2(6, 2.6), beard)
	DrawUtil.arc(self, h + Vector2(4, -3), 2.6, 0.2, 2.9, 6, _c(Color(0.2, 0.15, 0.2)), 1.4)
	_e(h + Vector2(11, -1), Vector2(2.4, 2.2), Color(1.0, 0.6, 0.55))
	DrawUtil.nightcap(self, h + Vector2(0, -1), Vector2(14, 13), sin(g - 1.0) * 0.25, Color(0.3, 0.36, 0.9))
	_body()


## Fliegendes Schwein: rosa, mit kleinen weissen Flügeln, Ringelschwanz und baumelnden Beinchen.
func _draw_pig() -> void:
	var pink := Color(1.0, 0.68, 0.76)
	var dark := pink.darkened(0.28)
	var wing := Color(0.97, 0.97, 1.0)
	var w := gait_t * 12.0
	var flap := sin(w)
	_poly([Vector2(-4, -8), Vector2(6, -8), Vector2(-1, -10 - 15.0 * flap)], wing.darkened(0.18))   # hinterer Flügel
	for x: float in [-9.0, -3.0, 5.0, 10.0]:
		DrawUtil.line(self, Vector2(x, 7), Vector2(x - 1.5 + sin(anim_t * 6.0 + x) * 1.5, 15), _c(dark), 3.0)
	var tail := PackedVector2Array()
	for i in 9:
		tail.append(Vector2(-17.0 - i * 0.8, -2.0) + Vector2.from_angle(i * 0.9 + anim_t * 3.0) * 2.6)
	DrawUtil.stroke(self, tail, _c(dark), 1.6)
	_e(Vector2.ZERO, Vector2(18.5, 12.5), RIM)
	_e(Vector2.ZERO, Vector2(17, 11), pink)
	_e(Vector2(-2, 5), Vector2(11, 4), pink.lightened(0.15))
	_head(Vector2(10, -2), sin(anim_t * 3.0) * 0.08)
	_e(Vector2(14, -4), Vector2(9.5, 9), pink)
	_poly([Vector2(9, -11), Vector2(12, -18), Vector2(16, -11)], dark)
	_e(Vector2(23, -2), Vector2(3.5, 4.2), dark)
	_e(Vector2(23.5, -3.5), Vector2(0.9, 1.1), Color(0.35, 0.15, 0.2))
	_e(Vector2(23.5, -0.5), Vector2(0.9, 1.1), Color(0.35, 0.15, 0.2))
	_eye(Vector2(16, -7), 1.4)
	_body()
	_poly([Vector2(-6, -6), Vector2(8, -6), Vector2(1, -8 - 20.0 * flap), Vector2(-9, -8 - 14.0 * sin(w - 0.8))], wing)


## Piratenkapitän: roter Rock, Holzbein, Augenklappe, schwarzer Bart, grosser Dreispitz,
## Säbel in der Hand und ein Papagei auf der Schulter.
func _draw_pirate() -> void:
	var stopped := pause_t > 0.0
	var g := gait_t * 6.5
	var walk := sin(g)
	var skin := Color(0.88, 0.68, 0.52)
	var coat := Color(0.62, 0.1, 0.12)
	var gold := Color(1.4, 1.05, 0.35)
	for side: float in [-1.0, 1.0]:
		var lift := 0.0 if stopped else maxf(0.0, sin(g * side)) * 4.0
		var foot := Vector2(side * 6.0 + walk * side * 6.0, 14.0 - lift)
		var knee := Vector2(side * 5.0 + walk * side * 3.0, -10.0)
		DrawUtil.line(self, Vector2(side * 5, -30), knee, _c(Color(0.85, 0.8, 0.65)), 7.0)
		if side < 0.0:
			DrawUtil.line(self, knee, foot, _c(Color(0.55, 0.36, 0.18)), 4.0)   # Holzbein
			_e(foot, Vector2(2.5, 1.5), Color(0.4, 0.25, 0.12))
		else:
			DrawUtil.line(self, knee, foot, _c(Color(0.1, 0.08, 0.08)), 7.0)   # Stiefel
			_e(foot + Vector2(3, 1), Vector2(6, 3), Color(0.1, 0.08, 0.08))
	# Rock mit Schössen, goldenen Knöpfen und Gürtel
	_poly([Vector2(-13, -20), Vector2(-4, -26), Vector2(-16, -6)], coat.darkened(0.15))
	_poly([Vector2(-13, -26), Vector2(13, -26), Vector2(12, -64), Vector2(-12, -64)], coat)
	_poly([Vector2(2, -26), Vector2(10, -26), Vector2(9, -62), Vector2(4, -62)], Color(0.95, 0.92, 0.85))   # Hemd
	for k in 3:
		_e(Vector2(1, -58 + k * 9), Vector2(1.6, 1.6), gold)
	DrawUtil.line(self, Vector2(-13, -36), Vector2(13, -36), _c(Color(0.1, 0.08, 0.08)), 4.0)
	_e(Vector2(5, -36), Vector2(3, 2.5), gold)
	# hinterer Arm
	DrawUtil.line(self, Vector2(-9, -58), Vector2(-14, -38 + walk * 2.0), _c(coat.darkened(0.1)), 5.0)
	# Säbelarm: holt aus und haut zu
	var wind := wind_amount()
	var act := act_amount()
	var ang := lerpf(0.6, -2.3, wind) if act <= 0.0 else lerpf(0.6, 1.4, act * act)
	var shoulder := Vector2(9, -58)
	var hand := shoulder + Vector2.from_angle(ang) * 18.0
	DrawUtil.line(self, shoulder, hand, _c(coat.darkened(0.1)), 5.0)
	var dir := Vector2.from_angle(ang - 1.3)
	var n := dir.orthogonal()
	DrawUtil.stroke(self, PackedVector2Array([hand, hand + dir * 14.0 + n * 1.5, hand + dir * 28.0 + n * 5.0]), _c(Color(1.3, 1.35, 1.45)), 3.0)
	DrawUtil.line(self, hand - n * 4.0, hand + n * 4.0, _c(gold), 2.5)
	_e(hand, Vector2(3, 3), skin)
	# Kopf mit Bart und Augenklappe
	var h := Vector2(8, -76)
	_head(h + Vector2(0, 10), sin(g) * 0.04 + (0.15 if shout_anim > 0.0 else 0.0))
	_e(h, Vector2(10, 11), skin)
	_poly([h + Vector2(-8, 1), h + Vector2(10, 1), h + Vector2(7, 13), h + Vector2(0, 16), h + Vector2(-6, 12)], Color(0.1, 0.08, 0.08))
	if shout_anim > 0.0:
		_e(h + Vector2(7, 7), Vector2(3, 2.5), Color(0.4, 0.05, 0.1))
	DrawUtil.line(self, h + Vector2(-9, -7), h + Vector2(10, 0), _c(Color(0.05, 0.05, 0.05)), 1.4)
	_e(h + Vector2(5, -2), Vector2(3.2, 3), Color(0.05, 0.05, 0.05))
	_e(h + Vector2(10, 1), Vector2(2.2, 2), Color(0.95, 0.6, 0.5))   # Nase
	DrawUtil.tricorn(self, h + Vector2(0, -1), Vector2(15, 14), sin(g - 1.0) * 0.2)
	_body()
	# Papagei auf der Schulter
	var pp := Vector2(-9, -66 + sin(anim_t * 5.0) * 1.0)
	DrawUtil.line(self, pp + Vector2(-2, 2), pp + Vector2(-5, 16), _c(Color(0.2, 0.4, 0.95)), 3.0)
	_e(pp + Vector2(0, -5), Vector2(5, 7), Color(0.95, 0.15, 0.1))
	_e(pp + Vector2(-2, -4), Vector2(3, 5), Color(0.15, 0.7, 0.25))
	_e(pp + Vector2(2, -13), Vector2(4, 4), Color(0.95, 0.15, 0.1))
	_poly([pp + Vector2(5, -14), pp + Vector2(9, -12), pp + Vector2(5, -10)], Color(1.4, 1.1, 0.3))
	_eye(pp + Vector2(3, -14), 0.9)


## Ritter in Rüstung auf einem Schimmel mit Schabracke: eingelegte Lanze, Helm mit
## Federbusch und ein Schild mit Pfotenwappen, der aufleuchtet, wenn er ihn hochhält.
func _draw_knight() -> void:
	var gallop := sprint_t > 0.0
	var g := gait_t * (14.0 if gallop else 9.0)
	var horse := Color(0.9, 0.88, 0.84)
	var cloth := Color(0.18, 0.3, 0.75)
	var gold := Color(1.4, 1.05, 0.35)
	var steel := Color(0.75, 0.78, 0.86)
	var bob := absf(sin(g)) * 3.0
	for i in 4:
		var x: float = [-26.0, -18.0, 16.0, 24.0][i]
		var ph: float = g + [0.0, PI, PI * 0.5, PI * 1.5][i]
		var knee := Vector2(x + sin(ph) * 6.0, 2 - maxf(0.0, cos(ph)) * 4.0)
		var hoof := Vector2(x + sin(ph) * 12.0, 16 - maxf(0.0, cos(ph)) * 8.0)
		DrawUtil.stroke(self, PackedVector2Array([Vector2(x, -10 - bob), knee, hoof]), _c(horse if i % 2 == 0 else horse.darkened(0.1)), 5.0)
		_e(hoof, Vector2(3.5, 2.2), Color(0.3, 0.26, 0.22))
	var tail := PackedVector2Array()
	for k in 6:
		tail.append(Vector2(-32 - k * 5.0, -18 - bob + k * 3.0 + sin(anim_t * 8.0 - k) * k * 1.2))
	DrawUtil.stroke(self, tail, _c(Color(0.75, 0.72, 0.68)), 5.0)
	_e(Vector2(0, -16 - bob), Vector2(34, 13), horse)
	# Schabracke mit goldenen Zacken
	_poly([Vector2(-34, -26 - bob), Vector2(28, -26 - bob), Vector2(30, -6 - bob), Vector2(-36, -6 - bob)], cloth)
	for k in 8:
		_poly([Vector2(-34 + k * 8, -6 - bob), Vector2(-30 + k * 8, 0 - bob), Vector2(-26 + k * 8, -6 - bob)], gold)
	# Hals und Kopf mit Rossstirn aus Stahl
	_poly([Vector2(20, -24 - bob), Vector2(34, -48 - bob), Vector2(42, -42 - bob), Vector2(30, -14 - bob)], horse)
	_e(Vector2(44, -44 - bob), Vector2(11, 6), horse, 0.5)
	_e(Vector2(46, -47 - bob), Vector2(7, 3.5), steel, 0.5)
	for k in 5:
		DrawUtil.line(self, Vector2(22 + k * 3.0, -26 - k * 4.0 - bob), Vector2(16 + k * 3.0 + sin(anim_t * 9.0 + k) * 3.0, -22 - k * 4.0 - bob), _c(Color(0.75, 0.72, 0.68)), 3.0)
	_e(Vector2(42, -46 - bob), Vector2(1.6, 1.4), BLACK)
	# Ritter
	var rider := Vector2(-2, -34 - bob)
	DrawUtil.line(self, rider + Vector2(-2, 0), rider + Vector2(6, 16), _c(steel.darkened(0.1)), 5.0)
	_poly([rider + Vector2(-8, -26), rider + Vector2(8, -26), rider + Vector2(9, 2), rider + Vector2(-8, 2)], steel)
	_poly([rider + Vector2(-6, -22), rider + Vector2(7, -22), rider + Vector2(8, 2), rider + Vector2(-6, 2)], cloth)
	_e(rider + Vector2(1, -11), Vector2(3, 2.6), gold)
	var h := rider + Vector2(1, -34)
	_head(h + Vector2(0, 8), sin(g) * 0.04)
	for k in 5:
		_e(h + Vector2(-3 - k * 3.5, -10 - sin(k * 0.7) * 4.0 + sin(anim_t * 8.0 + k) * 1.0), Vector2(4.5, 3), Color(0.9, 0.15, 0.15))
	_e(h, Vector2(9, 10), steel)
	_poly([h + Vector2(-9, -2), h + Vector2(9, -4), h + Vector2(9, 4), h + Vector2(-9, 6)], steel.darkened(0.12))
	DrawUtil.line(self, h + Vector2(2, -2), h + Vector2(9, -2), _c(Color(0.08, 0.08, 0.1)), 2.0)
	_body()
	# Lanze: schräg gehalten, beim Angriff waagrecht eingelegt
	var lance_a := -0.05 if gallop else -0.5
	var grip := rider + Vector2(6, -14)
	var dir := Vector2.from_angle(lance_a)
	var n := dir.orthogonal()
	var tip := grip + dir * 72.0
	DrawUtil.line(self, grip - dir * 18.0, tip, _c(Color(0.8, 0.6, 0.35)), 4.0)
	for k in 4:
		DrawUtil.line(self, grip.lerp(tip, 0.2 + k * 0.18), grip.lerp(tip, 0.28 + k * 0.18), _c(cloth), 4.0)
	_poly([grip + dir * 10.0 + n * 7.0, grip + dir * 10.0 - n * 7.0, grip - dir * 2.0], steel)
	# Schild: am Arm; hochgehoben gross und leuchtend
	var up := shield_t > 0.0
	var sp := rider + (Vector2(16, -18) if up else Vector2(-7, -12))
	var ss := 1.4 if up else 1.0
	if up:
		_e(sp, Vector2(20, 22) * ss, Color(1.5, 1.7, 2.6, 0.22 + 0.08 * sin(anim_t * 10.0)))
	var shield := [sp + Vector2(-9, -11) * ss, sp + Vector2(9, -11) * ss, sp + Vector2(9, 2) * ss, sp + Vector2(0, 13) * ss, sp + Vector2(-9, 2) * ss]
	_poly(shield, cloth.darkened(0.15))
	DrawUtil.stroke(self, PackedVector2Array(shield + [shield[0]]), _c(gold), 1.6)
	_e(sp + Vector2(0, 2) * ss, Vector2(3.2, 2.8) * ss, gold)
	for p: Vector2 in [Vector2(-3.5, -3), Vector2(0, -4.6), Vector2(3.5, -3)]:
		_e(sp + p * ss, Vector2(1.4, 1.4) * ss, gold)
	_body()


## Fischschwanz, der hin und her schlägt.
func _fish_tail(root: Vector2, size: Vector2, col: Color, speed: float = 10.0) -> void:
	_part(root, sin(anim_t * speed) * 0.35)
	_poly([root, root + Vector2(-size.x, -size.y), root + Vector2(-size.x * 0.75, 0), root + Vector2(-size.x, size.y)], col)
	_body()


## Clownfisch: orange mit weissen, schwarz gesäumten Streifen.
func _draw_clownfish() -> void:
	var orange := Color(1.0, 0.45, 0.1)
	var white := Color(1.05, 1.05, 1.05)
	_fish_tail(Vector2(-11, 0), Vector2(12, 8), orange, 12.0)
	_poly([Vector2(-6, -7), Vector2(2, -14), Vector2(6, -7)], orange)
	_e(Vector2(0, 0), Vector2(14, 9), orange)
	for x: float in [-6.0, 4.0]:
		_e(Vector2(x, 0), Vector2(3.4, 8.6), BLACK)
		_e(Vector2(x, 0), Vector2(2.3, 8.0), white)
	_poly([Vector2(-2, 6), Vector2(4, 12 + sin(anim_t * 9.0) * 2.0), Vector2(6, 6)], orange.darkened(0.1))
	_head(Vector2(6, 0), sin(anim_t * 3.0) * 0.05)
	_eye(Vector2(9, -2), 1.8)
	DrawUtil.line(self, Vector2(12, 2), Vector2(14, 2.5), _c(Color(0.4, 0.15, 0.05)), 1.0)
	_body()


## Papageienfisch: türkis mit bunten Schuppen und einem schnabelartigen Maul.
func _draw_parrotfish() -> void:
	var body := Color(0.2, 0.72, 0.72)
	_fish_tail(Vector2(-14, 0), Vector2(13, 10), Color(0.95, 0.45, 0.7), 9.0)
	_poly([Vector2(-10, -8), Vector2(0, -15), Vector2(8, -9)], Color(0.95, 0.45, 0.7))
	_e(Vector2(0, 0), Vector2(16, 10), body)
	for i in 5:
		DrawUtil.arc(self, Vector2(-8.0 + i * 4.5, -1.0 + (i % 2) * 3.0), 3.0, 0.3, PI - 0.3, 4, _c(Color(1.2, 0.9, 0.3)), 1.2)
	_e(Vector2(2, 5), Vector2(10, 3.5), Color(0.5, 0.9, 0.8))
	_head(Vector2(10, -2), sin(anim_t * 2.5) * 0.06)
	_e(Vector2(16, 1), Vector2(4, 3.5), Color(0.92, 0.9, 0.82))   # Schnabel
	DrawUtil.line(self, Vector2(13, 1.5), Vector2(19, 1.5), _c(Color(0.5, 0.5, 0.45)), 0.9)
	_eye(Vector2(10, -3), 1.8, Color(0.05, 0.05, 0.1))
	_body()


## Anglerfisch: dunkel, grosses Maul mit spitzen Zähnen und leuchtender Köder an der Angel.
func _draw_angler() -> void:
	var skin := Color(0.28, 0.24, 0.32)
	_fish_tail(Vector2(-14, 2), Vector2(10, 9), skin.darkened(0.2), 7.0)
	_e(Vector2(0, 0), Vector2(17, 14), skin)
	_e(Vector2(4, 6), Vector2(12, 6), skin.lightened(0.15))
	_head(Vector2(6, -2), sin(anim_t * 2.0) * 0.05)
	var gape := 0.3 + sin(anim_t * 2.4) * 0.15 + act_amount() * 0.4
	_poly([Vector2(6, 4), Vector2(20, 2 - gape * 4.0), Vector2(20, 6 + gape * 8.0), Vector2(6, 9)], Color(0.15, 0.04, 0.08))
	for i in 4:
		_poly([Vector2(9 + i * 3.0, 3), Vector2(10.5 + i * 3.0, 7), Vector2(12 + i * 3.0, 3)], Color(1.5, 1.5, 1.4))
	_eye(Vector2(9, -5), 2.2, Color(1.4, 1.6, 0.6))
	# Angel mit Leuchtköder; blinkt hell beim Hypnotisieren
	var tip := Vector2(24, -24) + Vector2(sin(anim_t * 2.0) * 3.0, cos(anim_t * 2.6) * 2.0)
	DrawUtil.stroke(self, PackedVector2Array([Vector2(4, -12), Vector2(10, -24), tip]), _c(skin.lightened(0.2)), 1.6)
	var glow := 1.5 + act_amount() * 2.0 + absf(sin(anim_t * 3.0)) * 0.6
	_e(tip, Vector2(6, 6), Color(0.6 * glow, 1.2 * glow, 0.8 * glow, 0.35))
	_e(tip, Vector2(3, 3), Color(1.2 * glow, 1.6 * glow, 1.0 * glow))
	_body()


## Hai: grau mit weissem Bauch, Rückenflosse; beim Zuschnappen klappt das Maul auf.
func _draw_shark() -> void:
	var grey := Color(0.45, 0.52, 0.62)
	var belly := Color(0.88, 0.9, 0.92)
	var biting := sprint_t > 0.0
	_fish_tail(Vector2(-40, 0), Vector2(22, 18), grey.darkened(0.1), 6.0 if not biting else 12.0)
	_poly([Vector2(-6, -12), Vector2(4, -32), Vector2(14, -12)], grey.darkened(0.1))   # Rückenflosse
	_e(Vector2(0, 0), Vector2(44, 15), grey)
	_e(Vector2(4, 6), Vector2(34, 7), belly)
	_poly([Vector2(0, 8), Vector2(-10, 24), Vector2(10, 10)], grey.darkened(0.15))   # Brustflosse
	for i in 3:
		DrawUtil.line(self, Vector2(16 + i * 4.0, -4), Vector2(14 + i * 4.0, 5), _c(grey.darkened(0.3)), 1.4)
	_head(Vector2(28, 0), sin(anim_t * 1.5) * 0.04)
	var jaw := 0.4 if biting else 0.08 + wind_amount() * 0.3
	_part(Vector2(26, 6), jaw)
	_poly([Vector2(26, 6), Vector2(46, 4), Vector2(42, 10), Vector2(26, 11)], belly.darkened(0.1))
	for i in 4:
		_poly([Vector2(30 + i * 4.0, 5), Vector2(31.5 + i * 4.0, 2), Vector2(33 + i * 4.0, 5)], Color(1.6, 1.6, 1.6))
	_body()
	for i in 4:
		_poly([Vector2(30 + i * 4.0, 4), Vector2(31.5 + i * 4.0, 7.5), Vector2(33 + i * 4.0, 4)], Color(1.6, 1.6, 1.6))
	_eye(Vector2(34, -4), 2.0)
	_body()


## Buckelwal Timmy: gross, blaugrau, mit Kehlfurchen, langen Flossen und freundlichem Lächeln.
func _draw_whale() -> void:
	var blue := Color(0.26, 0.32, 0.46)
	var light := Color(0.72, 0.76, 0.84)
	_part(Vector2(-50, -2), sin(anim_t * 1.4) * 0.25)
	_poly([Vector2(-50, -4), Vector2(-78, -22), Vector2(-70, -2), Vector2(-78, 18)], blue.darkened(0.1))
	_body()
	_e(Vector2(0, 0), Vector2(56, 24), blue)
	_e(Vector2(8, 10), Vector2(42, 11), light)
	for i in 6:
		DrawUtil.line(self, Vector2(-14 + i * 8.0, 6), Vector2(-10 + i * 8.0, 18), _c(light.darkened(0.2)), 1.2)
	# lange Brustflosse rudert langsam
	_part(Vector2(4, 12), sin(anim_t * 1.8) * 0.3)
	_poly([Vector2(0, 10), Vector2(-26, 40), Vector2(-18, 44), Vector2(10, 14)], blue.lightened(0.1))
	_body()
	_head(Vector2(30, -2), sin(anim_t * 1.2) * 0.03)
	for i in 4:
		DrawUtil.dot(self, Vector2(30 + i * 6.0, -14 + absf(i - 1.5) * 1.5), 2.2, _c(blue.darkened(0.25)))   # Höcker
	_eye(Vector2(36, -2), 2.2)
	DrawUtil.arc(self, Vector2(44, 2), 6.0, 0.3, 1.6, 5, _c(Color(0.15, 0.15, 0.25)), 1.6)   # Lächeln
	_body()
	if act_amount() > 0.0:
		# Fontäne aus dem Blasloch
		for i in 5:
			var u := float(i) / 4.0
			DrawUtil.dot(self, Vector2(20 + sin(anim_t * 8.0 + i) * 3.0, -26 - u * 40.0 * act_amount()), 5.0 - u * 2.0, Color(1.3, 1.7, 2.3, 0.7))


## Gitarristin: wilde Mähne, Lederjacke, rote E-Gitarre; beim Solo spielt sie wie entfesselt.
func _draw_guitarist() -> void:
	var stopped := pause_t > 0.0
	var g := gait_t * 7.0
	var walk := sin(g)
	var solo := shout_anim > 0.0
	var skin := Color(0.95, 0.78, 0.66)
	var leather := Color(0.12, 0.12, 0.15)
	var hair := Color(0.6, 0.2, 0.7)
	for side: float in [-1.0, 1.0]:
		var lift := 0.0 if stopped else maxf(0.0, sin(g * side)) * 4.0
		var foot := Vector2(side * 6.0 + walk * side * 6.0, 14.0 - lift)
		DrawUtil.line(self, Vector2(side * 5, -32), foot, _c(Color(0.15, 0.2, 0.4)), 7.0)
		_e(foot + Vector2(3, 1), Vector2(6, 3), Color(0.1, 0.1, 0.1))
	DrawUtil.stroke(self, PackedVector2Array([Vector2(-12, -66), Vector2(-20, -50), Vector2(-14, -36)]), _c(hair.darkened(0.1)), 9.0)   # Haare hinten
	_poly([Vector2(-12, -32), Vector2(12, -32), Vector2(11, -64), Vector2(-11, -64)], leather)
	DrawUtil.line(self, Vector2(-2, -62), Vector2(-2, -34), _c(Color(0.7, 0.7, 0.75)), 1.2)   # Reissverschluss
	# Gitarre quer vor dem Bauch, Hals nach vorne oben
	var tilt := -0.5 + (sin(anim_t * 12.0) * 0.12 if solo else walk * 0.04)
	_part(Vector2(0, -42), tilt)
	_e(Vector2(-4, -40), Vector2(11, 8), Color(0.85, 0.1, 0.12))
	_e(Vector2(4, -42), Vector2(7, 6), Color(0.85, 0.1, 0.12))
	DrawUtil.line(self, Vector2(6, -42), Vector2(40, -42), _c(Color(0.35, 0.22, 0.12)), 3.5)
	_poly([Vector2(40, -45), Vector2(48, -47), Vector2(48, -38), Vector2(40, -39)], Color(0.1, 0.1, 0.12))
	_e(Vector2(-3, -41), Vector2(3, 2), Color(0.1, 0.1, 0.12))
	_body()
	var strum := Vector2(-2 + (sin(anim_t * 30.0) * 3.0 if solo else 0.0), -42)
	DrawUtil.line(self, Vector2(-8, -60), strum, _c(leather.lightened(0.1)), 6.0)
	_e(strum, Vector2(3, 3), skin)
	var fret := Vector2(30, -48).rotated(0.0)
	DrawUtil.line(self, Vector2(8, -60), fret, _c(leather.lightened(0.1)), 6.0)
	_e(fret, Vector2(3, 3), skin)
	var h := Vector2(8, -74)
	_head(h + Vector2(0, 10), (sin(anim_t * 14.0) * 0.18 if solo else sin(g) * 0.04))
	for p: Vector2 in [Vector2(-10, -8), Vector2(-4, -14), Vector2(4, -14), Vector2(-12, 2), Vector2(10, -10)]:
		_e(h + p, Vector2(9, 9), hair)
	_e(h, Vector2(10, 11), skin)
	_eye(h + Vector2(5, -2), 1.5)
	if solo:
		_e(h + Vector2(7, 5), Vector2(3, 3), Color(0.4, 0.05, 0.1))
	else:
		DrawUtil.line(self, h + Vector2(4, 5), h + Vector2(9, 5), _c(Color(0.7, 0.2, 0.3)), 1.6)
	_body()


## Drummer: lange Haare, ärmelloses Shirt, umgehängte Marschtrommel und zwei Sticks.
func _draw_drummer() -> void:
	var stopped := pause_t > 0.0
	var g := gait_t * 6.0
	var walk := sin(g)
	var solo := shout_anim > 0.0
	var skin := Color(0.92, 0.74, 0.6)
	var shirt := Color(0.1, 0.1, 0.12)
	for side: float in [-1.0, 1.0]:
		var lift := 0.0 if stopped else maxf(0.0, sin(g * side)) * 4.0
		var foot := Vector2(side * 6.0 + walk * side * 6.0, 14.0 - lift)
		DrawUtil.line(self, Vector2(side * 6, -30), foot, _c(Color(0.3, 0.35, 0.5)), 8.0)
		_e(foot + Vector2(3, 1), Vector2(6, 3), Color(0.1, 0.1, 0.1))
	_poly([Vector2(-13, -30), Vector2(13, -30), Vector2(12, -64), Vector2(-12, -64)], shirt)
	DrawUtil.line(self, Vector2(-10, -64), Vector2(10, -34), _c(Color(0.75, 0.75, 0.8)), 2.0)   # Gurt
	# Trommel vor dem Bauch
	_e(Vector2(10, -36), Vector2(13, 10), Color(0.85, 0.85, 0.9))
	_e(Vector2(10, -42), Vector2(13, 5), Color(0.98, 0.98, 0.95))
	for i in 4:
		DrawUtil.line(self, Vector2(0 + i * 6.0, -40), Vector2(3 + i * 6.0, -28), _c(Color(1.3, 1.0, 0.3)), 1.2)
	# Arme mit Sticks: beim Solo wirbeln sie
	for k in 2:
		var ph := anim_t * (26.0 if solo else 5.0) + k * PI
		var hand := Vector2(4 + k * 10.0, -48 - absf(sin(ph)) * (10.0 if solo else 3.0))
		DrawUtil.line(self, Vector2(-6 + k * 12.0, -60), hand, _c(skin), 5.0)
		DrawUtil.line(self, hand, hand + Vector2.from_angle(-0.4 + sin(ph) * 0.6) * 16.0, _c(Color(0.9, 0.75, 0.5)), 2.2)
	var h := Vector2(6, -74)
	_head(h + Vector2(0, 10), (sin(anim_t * 16.0) * 0.22 if solo else sin(g) * 0.04) - wind_amount() * 0.15)
	DrawUtil.stroke(self, PackedVector2Array([h + Vector2(-8, -8), h + Vector2(-14, 6), h + Vector2(-12, 18)]), _c(Color(0.12, 0.1, 0.1)), 8.0)
	_e(h, Vector2(10, 11), skin)
	_e(h + Vector2(-2, -8), Vector2(11, 5), Color(0.12, 0.1, 0.1))
	_eye(h + Vector2(5, -2), 1.5)
	_e(h + Vector2(7, 5), Vector2(2.5, 1.5 + (absf(sin(anim_t * 10.0)) * 1.5 if solo else 0.0)), Color(0.4, 0.1, 0.1))
	_body()


# ---------------------------------------------------------------- Weltraumhauben & Waffeln

func _draw_helmets() -> void:
	if type_id == "snail" and shell_t > 0.0:
		_body()
		DrawUtil.headwear(self, Vector2(-2, -6), Vector2(18, 17))
		return
	if type_id == "chicken" and headless:
		return
	if type_id == "cloud":
		if Game.xmas:
			draw_set_transform_matrix(base_xf * head_xf[0])
			DrawUtil.santa_hat(self, Vector2(6, -14), Vector2(26, 24), sin(anim_t * 2.5) * 0.3)
		return
	var heads: Array = HEADS.get(type_id, [])
	if type_id == "duck" and not flying:
		heads = [[Vector2(11, -15), Vector2(12, 12)]]
	for i in heads.size():
		draw_set_transform_matrix(base_xf * head_xf[i])
		# der Zipfel schwingt den Schritten hinterher
		DrawUtil.headwear(self, heads[i][0], heads[i][1], sin(gait_t * 9.0 - 1.3 + i) * 0.18 + hit_t * 1.2)


## Schneeball klebt im Gesicht: weisser Klecks vorne am Kopf, rieselt ab.
func _draw_snow_face() -> void:
	var heads: Array = HEADS.get(type_id, [])
	var c := Vector2(radius * 0.3, -radius * 1.2)
	var r := Vector2(radius * 0.5, radius * 0.5)
	if not heads.is_empty():
		c = heads[0][0]
		r = heads[0][1]
		draw_set_transform_matrix(base_xf * head_xf[0])
	else:
		_body()
	var k := clampf(snow_t / 0.9, 0.0, 1.0)
	var a := minf(1.0, k * 3.0)
	var face := c + Vector2(r.x * 0.45, r.y * snow_side)
	var white := Color(0.97, 0.98, 1.05, a)
	DrawUtil.disc(self, face, r * 0.5 + Vector2(1, 1), Color(0.7, 0.76, 0.9, a))
	DrawUtil.disc(self, face, r * 0.5, white)
	for i in 5:
		var ang := i * TAU / 5.0 + snow_side * 3.0
		DrawUtil.dot(self, face + Vector2.from_angle(ang) * r.x * 0.5, r.x * 0.16, white)
	# Krümel fallen herunter
	for i in 3:
		var fall := (1.0 - k) * 18.0 + i * 5.0
		DrawUtil.dot(self, face + Vector2(-3.0 + i * 3.0, r.y * 0.5 + fall), 1.8, Color(0.97, 0.98, 1.05, a * 0.8))
	_body()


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
	var g := gait_t * 7.0
	var white := Color(0.95, 0.94, 0.9)
	if enraged:
		white = white.lerp(Color(1.0, 0.75, 0.72), 0.3)
	var black := Color(0.1, 0.1, 0.12)
	var pink := Color(0.98, 0.68, 0.72)
	for i in 4:
		var x: float = [-21.0, -13.0, 13.0, 21.0][i]
		var foot := _leg(Vector2(x, 2), Vector2(x, 21), g + i * PI * 0.5, 5.0, white.darkened(0.12), 5.5, 2.0 if i < 2 else -1.5)
		DrawUtil.line(self, foot, foot + Vector2(0, 4), _c(black), 6.5)
	# Schwanz peitscht, die Quaste hinkt hinterher
	var swish := 8.0 if enraged else 2.0 + maxf(0.0, sin(anim_t * 1.3)) * 6.0
	var tail := PackedVector2Array()
	for i in 7:
		var t := i / 6.0
		tail.append(Vector2(-31.0 - t * 7.0 + sin(anim_t * 6.0 - t * 2.5) * swish * t, -12.0 + t * 22.0))
	DrawUtil.stroke(self, tail, _c(white.darkened(0.15)), 3.0)
	_e(tail[tail.size() - 1] + Vector2(0, 3), Vector2(3.5, 5), black, sin(anim_t * 6.0 - 3.0) * 0.5)
	_e(Vector2(-2 + sin(g - 1.4) * 2.0, 7 + absf(sin(g - 1.4)) * 1.5), Vector2(8, 5), pink)   # Euter wackelt nach
	_e(Vector2(0, -8), Vector2(33.5, 19.5), RIM)
	_e(Vector2(0, -8), Vector2(32, 18), white)
	_e(Vector2(-14, -14), Vector2(10, 7), black, 0.3)
	_e(Vector2(7, -3), Vector2(8, 6.5), black, -0.2)
	_e(Vector2(-23, 0), Vector2(5, 4), black)
	_e(Vector2(17, -17), Vector2(6, 4), black)
	var h := Vector2(36, -18)
	var nod := sin(g * 2.0 - 1.0) * 0.07
	var push := Vector2.ZERO
	if enraged:
		# Kopf gesenkt, Hörner voran, schüttelt sich
		nod = 0.22 + sin(anim_t * 16.0) * 0.07 - act_amount() * 0.5
		push = Vector2(4, 4)
	_head(Vector2(26, -14), nod, push)
	var horn := Color(0.95, 0.9, 0.72)
	_poly([h + Vector2(-7, -9), h + Vector2(-13, -22), h + Vector2(-2, -11)], horn)
	_poly([h + Vector2(3, -11), h + Vector2(8, -24), h + Vector2(9, -9)], horn)
	var ear_rot := -0.5 + sin(g - 1.8) * 0.3 + sin(ear_t / 0.25 * PI) * 0.8
	_e(h + Vector2(-13, -5), Vector2(7, 3.5), white.darkened(0.08), ear_rot)
	_e(h, Vector2(13.5, 12.5), RIM)
	_e(h, Vector2(12, 11), white)
	_e(h + Vector2(-3, -5), Vector2(6, 5), black)
	var chew := Vector2.ZERO if enraged else Vector2(sin(anim_t * 5.0) * 1.8, absf(cos(anim_t * 5.0)))
	_e(h + Vector2(8, 5) + chew, Vector2(9, 7), pink)   # käut wieder
	_e(h + Vector2(5, 5) + chew, Vector2(1.5, 2), pink.darkened(0.45))
	_e(h + Vector2(11, 5) + chew, Vector2(1.5, 2), pink.darkened(0.45))
	var eye := h + Vector2(2, -3)
	if enraged:
		draw_texture_rect(Fx.dot_texture(), Rect2(eye - Vector2(9, 9), Vector2(18, 18)), false, Color(2.5, 0.3, 0.2, 0.6))
		_e(eye, Vector2(3.2, 2.6), Color(3.2, 0.3, 0.2))
		DrawUtil.line(self, eye + Vector2(-4, -6), eye + Vector2(4, -3), _c(black), 2.5)
		var puff := fmod(anim_t * 3.0, 1.0)
		for k in 2:
			DrawUtil.dot(self, h + Vector2(14 + puff * 12.0, 4 - puff * 8.0 + k * 4.0), 2.5 + puff * 4.0, Color(1.6, 1.6, 1.7, 0.5 * (1.0 - puff)))
	elif blink_t > 0.0 or hit_t > 0.1 or dead:
		_eye(eye, 2.6, black)
	else:
		_e(eye, Vector2(2.8, 3.0), Color(1, 1, 1))
		_e(eye + Vector2(0.6, 0.3), Vector2(1.6, 2.0), black)
	# die Glocke pendelt
	var bell := sin(g * 2.0 - 1.8) * (6.0 if enraged else 3.0)
	DrawUtil.line(self, h + Vector2(-8, 7), h + Vector2(-5 + bell * 0.5, 12), _c(Color(0.45, 0.28, 0.15)), 3.0)
	_e(h + Vector2(-5 + bell, 15), Vector2(3.5, 4), Color(1.8, 1.4, 0.4), -bell * 0.1)
	_body()


## Schnecke: Spiralhäuschen und Fühleraugen. Im Häuschen nur das Gehäuse.
func _draw_snail() -> void:
	var w := gait_t * 5.0
	var stretch := 1.0 + 0.13 * sin(w)
	var body := Color(0.74, 0.66, 0.5)
	var shell_c := Vector2(-2, -8)
	if shell_t > 0.0:
		shell_c = Vector2(-2, -4) + Vector2(sin(anim_t * 30.0) * (0.8 + act_amount() * 3.0), 0)
	else:
		_e(Vector2(4 * stretch, 6), Vector2(21 * stretch, 6.5), body.darkened(0.25))
		_e(Vector2(4 * stretch, 5), Vector2(20 * stretch, 5.5), body)
		var head := Vector2(22 * stretch, -10 + cos(w) * 1.5)
		head_xf[0] = Transform2D(0.0, head - Vector2(22, -10))
		shell_c += Vector2(sin(w - 1.5) * 3.5, -maxf(0.0, sin(w - 1.5)) * 2.0)   # das Haus wird nachgezogen
		DrawUtil.line(self, Vector2(15 * stretch, 4), head + Vector2(0, 3), _c(body), 9.0)
		_e(head, Vector2(6.5, 5.5), body)
		for k in 2:
			# Fühler schwingen nach und fahren beim Blinzeln ein
			var long := 5.0 if blink_t > 0.0 or hit_t > 0.0 else 15.0
			var tip := head + Vector2(-3 + k * 7 - cos(w - 1.0 - k) * 3.5, -long + sin(anim_t * 2.5 + k) * 1.5)
			DrawUtil.line(self, head + Vector2(-1 + k * 3, -3), tip, _c(body.darkened(0.1)), 2.2)
			DrawUtil.dot(self, tip, 2.6, _c(Color(0.12, 0.1, 0.1)))
			DrawUtil.dot(self, tip + Vector2(0.7, -0.8), 0.9, Color(1.8, 1.8, 1.8))
		DrawUtil.arc(self, head + Vector2(3, 1), 2.5, 0.2, 2.2, 6, _c(Color(0.35, 0.22, 0.2)), 1.3)
	_e(shell_c, Vector2(16, 15), RIM)
	_e(shell_c, Vector2(15, 14), Color(0.5, 0.27, 0.12))
	_e(shell_c + Vector2(0, -1), Vector2(13, 12), Color(0.85, 0.5, 0.22))
	var spiral := PackedVector2Array()
	for i in 30:
		var t := i / 29.0
		var a := t * TAU * 2.2
		spiral.append(shell_c + Vector2(cos(a) * 11.0 * (1.0 - t), sin(a) * 10.0 * (1.0 - t)))
	DrawUtil.stroke(self, spiral, _c(Color(0.45, 0.22, 0.1)), 2.0)
	_e(shell_c + Vector2(-5, -7), Vector2(4, 2), Color(1.2, 1.0, 0.8, 0.6))


## Nachbar: schlaksiger Rentner mit Mütze, Brille, Schnauz, Socken in Sandalen - und Rasenmäher.
func _draw_neighbor() -> void:
	var g := gait_t * 4.0
	var step := sin(g)
	var wind := wind_amount()
	var act := act_amount()
	var bob := absf(step) * 2.0
	var skin := Color(0.95, 0.78, 0.66)
	var trousers := Color(0.48, 0.4, 0.3)
	var shirt := Color(0.62, 0.72, 0.86)
	var vib := sin(anim_t * 60.0) * 0.8
	# Rasenmäher vorne
	var m := Vector2(46, 10 + vib)
	# vor dem Aufjaulen zieht er den Mäher zurück, dann stösst er ihn vor
	var shove := Vector2(sin(g - 0.8) * 1.5 - wind * 7.0 + act * 7.0, -sin(act * PI) * 6.0 * absf(sin(anim_t * 20.0)))
	m += shove
	DrawUtil.dot(self, m + Vector2(-15, 10), 6.0, _c(Color(0.12, 0.12, 0.14)))
	DrawUtil.dot(self, m + Vector2(16, 10), 6.0, _c(Color(0.12, 0.12, 0.14)))
	_poly([m + Vector2(-21, 8), m + Vector2(23, 8), m + Vector2(19, -6), m + Vector2(-17, -6)], Color(0.8, 0.16, 0.12))
	_e(m + Vector2(0, -6), Vector2(15, 5), Color(0.95, 0.28, 0.2))
	DrawUtil.box(self, Rect2(m + Vector2(-6, -17), Vector2(14, 10)), _c(Color(0.25, 0.25, 0.28)))
	var puff := 1.0 + sin(anim_t * 7.0) * 0.1 + act * 0.35   # der Grassack pumpt
	DrawUtil.box(self, Rect2(m + Vector2(-21 - 13 * puff, 6 - 18 * puff), Vector2(13, 18) * puff), _c(Color(0.2, 0.48, 0.25)))
	var hands := Vector2(18 + shove.x * 0.6, -44 - bob)
	DrawUtil.line(self, m + Vector2(-17, -4), hands, _c(Color(0.25, 0.25, 0.28)), 3.0)
	DrawUtil.line(self, hands + Vector2(-2, -4), hands + Vector2(2, 4), _c(Color(0.15, 0.15, 0.17)), 4.0)
	# Lange dünne Beine
	var hip := Vector2(0, -34 - bob)
	for side in [-1.0, 1.0]:
		var raised := maxf(0.0, cos(g) * side) * 7.0
		var foot := Vector2(side * step * 10.0, 20.0 - raised)
		var shade := 1.0 if side > 0.0 else 0.8
		var knee := (hip + foot) * 0.5 + Vector2(3.0 + raised, 0)   # staksige Knie
		var cloth := _c(Color(trousers.r * shade, trousers.g * shade, trousers.b * shade))
		DrawUtil.line(self, hip, knee, cloth, 6.0)
		DrawUtil.line(self, knee, foot + Vector2(0, -6), cloth, 6.0)
		DrawUtil.dot(self, knee, 3.0, cloth)
		DrawUtil.line(self, foot + Vector2(0, -7), foot + Vector2(0, -1), _c(Color(0.97, 0.97, 0.97)), 5.0)
		_e(foot + Vector2(3, 1), Vector2(7, 2.8), Color(0.45, 0.3, 0.18))
	# Oberkörper leicht vorgebeugt
	var shoulder := Vector2(7, -64 - bob)
	DrawUtil.line(self, hip, shoulder, _c(shirt), 14.0)
	_e(Vector2(4, -42 - bob), Vector2(8, 7), shirt.darkened(0.05))
	DrawUtil.line(self, hip + Vector2(-6, 0), hip + Vector2(7, 0), _c(Color(0.3, 0.2, 0.12)), 3.0)
	# beim Schimpfen schüttelt er die Faust
	var fist := hands.lerp(Vector2(38 + sin(anim_t * 22.0) * 5.0, -76), minf(1.0, act * 2.0))
	DrawUtil.line(self, shoulder, fist, _c(skin), 4.5)
	DrawUtil.dot(self, fist, 3.5, _c(skin))
	DrawUtil.line(self, shoulder + Vector2(-4, 2), hands + Vector2(-3, 2), _c(skin.darkened(0.1)), 4.0)
	var head := Vector2(10, -80 - bob)
	_head(shoulder + Vector2(1, -6), sin(g * 2.0 - 1.2) * 0.07 - wind * 0.2 + sin(anim_t * 24.0) * act * 0.12, Vector2(act * 3.0, 0))
	DrawUtil.line(self, shoulder, head + Vector2(-1, 6), _c(skin), 5.0)
	DrawUtil.dot(self, head, 11.5, _c(RIM))
	DrawUtil.dot(self, head, 10.0, _c(skin))
	_e(head + Vector2(-9, 1), Vector2(3, 4.5), skin.darkened(0.1))
	# Schiebermütze
	_poly([head + Vector2(-11, -2), head + Vector2(-8, -12), head + Vector2(6, -13), head + Vector2(12, -6), head + Vector2(17, -4), head + Vector2(10, -2)],
		Color(0.55, 0.48, 0.38))
	DrawUtil.line(self, head + Vector2(-9, -4), head + Vector2(12, -4), _c(Color(0.4, 0.34, 0.26)), 1.5)
	# Brille, Schnauz
	DrawUtil.arc(self, head + Vector2(5, 0), 3.2, 0.0, TAU, 12, _c(Color(0.2, 0.2, 0.22)), 1.3)
	DrawUtil.line(self, head + Vector2(8, 0), head + Vector2(11, 0), _c(Color(0.2, 0.2, 0.22)), 1.3)
	_eye(head + Vector2(5, 0), 1.3, Color(0.1, 0.08, 0.08))
	if act > 0.0:
		_e(head + Vector2(8, 8.5), Vector2(2.6, 1.0 + absf(sin(anim_t * 18.0)) * 2.0), Color(0.45, 0.12, 0.12))
	else:
		DrawUtil.line(self, head + Vector2(6, 8.5), head + Vector2(10, 8), _c(Color(0.5, 0.2, 0.2)), 1.5)
	_e(head + Vector2(8, 5.5), Vector2(4.5, 2), Color(0.82, 0.82, 0.85), sin(anim_t * 13.0) * (0.08 + wind * 0.4))   # der Schnauz zuckt
	_body()


## Trailrunner: gelbes Shirt, Rastalocken, Bart, Laufweste und Neon-Schuhe.
func _draw_rasta() -> void:
	var run := gait_t * 13.0
	var act := act_amount()
	var wind := wind_amount()
	var cheer := minf(1.0, act * 2.2)
	var bob := absf(sin(run)) * 4.0
	var skin := Color(0.8, 0.6, 0.45)
	var hair := Color(0.3, 0.2, 0.12)
	var shirt := Color(1.0, 0.85, 0.12)
	var hip := Vector2(-2, -30 - bob)
	var shoulder := Vector2(9 + sin(run) * 1.5 - wind * 4.0, -60 - bob + absf(sin(run - 0.7)) * 1.2)
	# hinterer Arm
	var arm_b := (shoulder + Vector2(-sin(run) * 13.0, 14)).lerp(shoulder + Vector2(-17, -8), cheer)
	var hand_b := (arm_b + Vector2(8, -6)).lerp(arm_b + Vector2(-4 + sin(anim_t * 18.0) * 5.0, -19), cheer)
	DrawUtil.line(self, shoulder, arm_b, _c(skin.darkened(0.2)), 5.0)
	DrawUtil.line(self, arm_b, hand_b, _c(skin.darkened(0.2)), 4.5)
	for side in [PI, 0.0]:
		var ph: float = run + side
		var shade := 1.0 if side == 0.0 else 0.75
		var foot := Vector2(sin(ph) * 18.0, 20.0 - maxf(0.0, cos(ph)) * 9.0)
		var knee := (hip + foot) / 2.0 + Vector2(7, -2)
		var lc := Color(skin.r * shade, skin.g * shade, skin.b * shade)
		DrawUtil.line(self, hip, knee, _c(lc), 6.5)
		DrawUtil.line(self, knee, foot, _c(lc), 5.5)
		_e(foot + Vector2(4, 0), Vector2(7, 3.5), Color(0.3 * shade, 1.7 * shade, 1.0 * shade))
	DrawUtil.line(self, hip + Vector2(-2, -4), hip + Vector2(3, 7), _c(Color(0.12, 0.12, 0.16)), 14.0)
	DrawUtil.line(self, hip, shoulder, _c(shirt), 16.0)
	DrawUtil.line(self, hip + Vector2(1, -8), shoulder + Vector2(-4, 3), _c(Color(0.2, 0.4, 0.9)), 3.0)
	DrawUtil.line(self, hip + Vector2(6, -8), shoulder + Vector2(2, 3), _c(Color(0.2, 0.4, 0.9)), 3.0)
	var head := Vector2(12 - wind * 5.0, -74 - bob)
	_head(shoulder + Vector2(1, -6), sin(run * 2.0 - 1.1) * 0.07 - wind * 0.15 - cheer * 0.15)
	# Rastalocken fliegen nach hinten
	for k in 7:
		var start := head + Vector2(-5, -8 + k * 2.6)
		var pts := PackedVector2Array()
		for j in 6:
			# die Locken fliegen jedem Schritt hinterher
			var wave := sin(run * 2.0 - 1.0 - j * 0.8 + k * 0.35) * (3.5 + act * 4.0) * j / 5.0
			pts.append(start + Vector2(-j * 5.5, j * (3.6 - act * 4.0) + wave))
		DrawUtil.stroke(self, pts, _c(hair), 3.6)
	DrawUtil.line(self, shoulder, head + Vector2(-1, 6), _c(skin), 6.0)
	DrawUtil.dot(self, head, 10.5, _c(skin))
	_poly([head + Vector2(-10, 2), head + Vector2(-9, -8), head + Vector2(0, -12), head + Vector2(9, -8), head + Vector2(8, -4), head + Vector2(-2, -6)], hair)
	# Stirnband rot-gelb-grün
	for k in 3:
		DrawUtil.line(self, head + Vector2(-9, -5 + k * 1.6), head + Vector2(9, -6 + k * 1.6), _c([Color(0.9, 0.15, 0.1), Color(1.0, 0.85, 0.1), Color(0.1, 0.6, 0.2)][k]), 1.6)
	_poly([head + Vector2(-5, 3), head + Vector2(10, 3), head + Vector2(9, 11), head + Vector2(2, 15), head + Vector2(-5, 9)], hair)
	_eye(head + Vector2(5, -1), 1.5, Color(0.1, 0.08, 0.08))
	if act > 0.0:
		_e(head + Vector2(6.5, 6), Vector2(3.0, 1.5 + act * 2.0), Color(0.4, 0.08, 0.1))
	DrawUtil.line(self, head + Vector2(4, 6 - act * 2.0), head + Vector2(9, 5 - act * 2.0), _c(Color(1.6, 1.6, 1.6)), 2.0)
	_body()
	# vorderer Arm
	var arm_f := (shoulder + Vector2(sin(run) * 13.0, 14)).lerp(shoulder + Vector2(19, -8), cheer)
	var hand_f := (arm_f + Vector2(8, -6)).lerp(arm_f + Vector2(4 + sin(anim_t * 18.0 + 1.0) * 5.0, -20), cheer)
	DrawUtil.line(self, shoulder, arm_f, _c(skin), 5.0)
	DrawUtil.line(self, arm_f, hand_f, _c(skin), 4.5)


## Zeugen: sie im klassischen Kleid, er im Kurzarmhemd mit Krawatte, dazu ein Trolley voller Zeitschriften.
func _draw_witnesses() -> void:
	var g := gait_t * 4.0
	var moving := 1.0 if pause_t <= 0.0 else 0.0
	var step := sin(g) * moving
	var wind := wind_amount()
	var act := act_amount()
	var proclaim := minf(1.0, act * 2.2)
	var bob := absf(step) * 2.0
	var skin := Color(0.95, 0.8, 0.68)
	# Trolley
	var tr := Vector2(40, sin(g * 4.0) * 1.0 * moving - sin(act * PI) * 4.0)   # der Trolley holpert
	var metal := Color(0.55, 0.57, 0.62)
	DrawUtil.dot(self, tr + Vector2(-5, 18), 5.0, _c(Color(0.12, 0.12, 0.14)))
	DrawUtil.dot(self, tr + Vector2(10, 18), 5.0, _c(Color(0.12, 0.12, 0.14)))
	DrawUtil.line(self, tr + Vector2(-8, 16), tr + Vector2(-13, -38), _c(metal), 3.0)
	DrawUtil.box(self, Rect2(tr + Vector2(-8, -30), Vector2(23, 44)), _c(Color(0.32, 0.32, 0.38)))
	var covers := [Color(0.95, 0.82, 0.3), Color(0.45, 0.72, 0.95), Color(0.95, 0.55, 0.45)]
	for i in 3:
		var r := Rect2(tr + Vector2(-6 + sin(g * 4.0 - 1.0 - i) * moving, -28 + i * 14), Vector2(19, 12))
		DrawUtil.box(self, r, _c(covers[i]))
		DrawUtil.box(self, Rect2(r.position + Vector2(2, 2), Vector2(15, 3)), _c(Color(1, 1, 1, 0.9)))
	# Frau (hinten)
	var w := Vector2(-22, 0)
	for side in [-1.0, 1.0]:
		var f := w + Vector2(side * 4.0 + side * step * 5.0, 19 - maxf(0.0, cos(g) * side) * 4.0 * moving)
		DrawUtil.line(self, w + Vector2(side * 4.0, 4), f, _c(skin.darkened(0.05)), 4.0)
		_e(f + Vector2(2, 1), Vector2(5, 2.5), Color(0.15, 0.1, 0.12))
	_poly([w + Vector2(-8, -60 - bob), w + Vector2(8, -60 - bob), w + Vector2(15 + sin(g - 1.2) * 3.0, 7 - absf(step) * 2.0), w + Vector2(-15 + sin(g - 1.6) * 3.0, 7)], Color(0.28, 0.34, 0.6))
	DrawUtil.line(self, w + Vector2(-9, -42 - bob), w + Vector2(9, -42 - bob), _c(Color(0.2, 0.24, 0.45)), 3.0)
	_poly([w + Vector2(-6, -61 - bob), w + Vector2(6, -61 - bob), w + Vector2(0, -54 - bob)], Color(0.97, 0.97, 0.97))
	var w_hand := (w + Vector2(12, -36 - bob)).lerp(w + Vector2(-13, -90 + sin(anim_t * 12.0) * 3.0), proclaim)
	DrawUtil.line(self, w + Vector2(lerpf(6.0, -6.0, proclaim), -57 - bob), w_hand, _c(skin), 4.0)
	var purse := w + Vector2(8 + sin(g * 2.0 - 1.4) * 2.5 * moving, -38 - bob)
	DrawUtil.box(self, Rect2(purse, Vector2(12, 10)), _c(Color(0.5, 0.3, 0.18)))
	var wh := w + Vector2(1, -72 - bob)
	_head(w + Vector2(0, -62 - bob), sin(g * 2.0 - 1.4) * 0.07 * moving - wind * 0.22 - proclaim * 0.2, Vector2.ZERO, 1)
	DrawUtil.line(self, w + Vector2(0, -60 - bob), wh + Vector2(0, 6), _c(skin), 4.5)
	DrawUtil.dot(self, wh + Vector2(-6, -6), 6.0, _c(Color(0.55, 0.45, 0.38)))
	DrawUtil.dot(self, wh, 10.0, _c(skin))
	_poly([wh + Vector2(-10, 2), wh + Vector2(-9, -7), wh + Vector2(0, -11), wh + Vector2(9, -6), wh + Vector2(2, -5)], Color(0.55, 0.45, 0.38))
	_eye(wh + Vector2(5, -1), 1.4, Color(0.1, 0.08, 0.08))
	DrawUtil.arc(self, wh + Vector2(5, 4), 3.0, 0.3, 2.6, 6, _c(Color(0.7, 0.25, 0.3)), 1.4)
	_body()
	# Mann (vorne, zieht den Trolley)
	var m := Vector2(8, 0)
	var mhip := m + Vector2(0, -28 - bob)
	for side in [-1.0, 1.0]:
		var f := m + Vector2(side * step * 9.0, 20 - maxf(0.0, cos(g) * side) * 5.0 * moving)
		var shade := 1.0 if side > 0.0 else 0.8
		DrawUtil.line(self, mhip, f, _c(Color(0.35 * shade, 0.36 * shade, 0.4 * shade)), 7.0)
		_e(f + Vector2(3, 1), Vector2(6, 2.6), Color(0.08, 0.08, 0.1))
	var msh := m + Vector2(2, -60 - bob)
	DrawUtil.line(self, mhip, msh, _c(Color(0.96, 0.96, 0.98)), 18.0)
	var tie := Vector2(sin(g * 2.0 - 1.5) * 2.5 * moving + act * 5.0, 0)
	_poly([msh + Vector2(-1, 2), msh + Vector2(3, 2), msh + Vector2(3, 20) + tie, msh + Vector2(1, 24) + tie, msh + Vector2(-1, 20) + tie], Color(0.2, 0.25, 0.6))
	_e(msh + Vector2(7, 5), Vector2(5, 4), Color(0.96, 0.96, 0.98))
	DrawUtil.line(self, msh + Vector2(8, 7), tr + Vector2(-13, -38), _c(skin), 4.5)
	# reckt die Zeitschrift in die Höhe
	var m_hand := (msh + Vector2(-9 - step * 2.0, 18 + wind * 4.0)).lerp(msh + Vector2(-18 + sin(anim_t * 12.0) * 3.0, -34), proclaim)
	DrawUtil.line(self, msh + Vector2(-5, 6), m_hand, _c(skin), 4.5)
	DrawUtil.box(self, Rect2(m_hand + Vector2(-6, -4 - proclaim * 8.0), Vector2(10, 13) * (1.0 + proclaim * 0.4)), _c(covers[0]))
	var mh := msh + Vector2(1, -14)
	_head(msh + Vector2(0, -4), sin(g * 2.0 - 1.0) * 0.07 * moving - wind * 0.22 - proclaim * 0.18)
	DrawUtil.line(self, msh, mh + Vector2(0, 6), _c(skin), 5.0)
	DrawUtil.dot(self, mh, 10.5, _c(skin))
	_poly([mh + Vector2(-10, 0), mh + Vector2(-9, -8), mh + Vector2(2, -12), mh + Vector2(10, -6), mh + Vector2(9, -4), mh + Vector2(-2, -7)], Color(0.3, 0.22, 0.15))
	_eye(mh + Vector2(5, -1), 1.5, Color(0.1, 0.08, 0.08))
	if halo_t > 0.0:
		_e(mh + Vector2(5, 6), Vector2(2.5, 2.5), Color(0.45, 0.1, 0.12))
	else:
		DrawUtil.arc(self, mh + Vector2(5, 4), 3.0, 0.3, 2.6, 6, _c(Color(0.5, 0.2, 0.2)), 1.4)
	_body()
	# Heiligenschein: schwebt leicht
	if halo_t > 0.0:
		var a := clampf(halo_t, 0.0, 1.0)
		for hc in [mh, wh]:
			var c: Vector2 = hc + Vector2(0, -17 + sin(anim_t * 5.0 + hc.x) * 1.5)
			draw_texture_rect(Fx.dot_texture(), Rect2(c - Vector2(22, 12), Vector2(44, 24)), false, Color(2.0, 1.7, 0.7, 0.3 * a))
			DrawUtil.stroke(self, DrawUtil.closed(DrawUtil.ellipse(c, Vector2(11, 3.5))), Color(3.0, 2.6, 0.9, a), 3.0)


## Nichte (5) und Neffe (7): beide blond, er mit Plüschteddy. Hüpfen herum und schreien.
func _draw_kids() -> void:
	# die Schrittphase läuft beim Rennen von selbst schneller
	var run := gait_t * 8.0
	var bounce := absf(sin(run))
	var bounce2 := absf(sin(run + 1.3))
	var hop := bounce * 6.0
	var hop2 := bounce2 * 6.0
	var wind := wind_amount()
	var yell := clampf(shout_anim * 2.0, 0.0, 1.0)
	var quiver := sin(anim_t * 30.0) * yell
	var skin := Color(0.98, 0.83, 0.71)
	var blond := Color(1.0, 0.85, 0.42)
	var blond_dark := Color(0.85, 0.66, 0.28)
	var screaming := shout_anim > 0.0
	# Nichte (5): hinten, kleiner, rosa Kleid, zwei Zöpfe
	var g := Vector2(-18, -hop2)
	# jedes Kind staucht und streckt sich für sich
	var sy2 := 0.9 + bounce2 * 0.16
	var girl := _part(g + Vector2(0, 18), 0.0, Vector2.ZERO, Vector2(2.0 - sy2, sy2))
	for side in [-1.0, 1.0]:
		var sw: float = sin(run + (0.0 if side < 0.0 else PI)) * 4.0
		DrawUtil.line(self, g + Vector2(side * 3.0, -10), g + Vector2(side * 3.0 + sw, 17), _c(skin), 3.5)
		_e(g + Vector2(side * 3.0 + sw + 1.5, 18), Vector2(4, 2.2), Color(1.0, 0.45, 0.65))
	_poly([g + Vector2(-5, -33), g + Vector2(5, -33), g + Vector2(11, -8), g + Vector2(-11, -8)], Color(1.0, 0.5, 0.72))
	for d in [Vector2(-4, -18), Vector2(3, -13), Vector2(5, -24), Vector2(-6, -11)]:
		DrawUtil.dot(self, g + d, 1.4, _c(Color(1.0, 0.95, 0.97)))
	var wave := sin(anim_t * 12.0) * 5.0
	var up := yell * 16.0 - wind * 14.0   # ausholen, dann Arme in die Luft
	DrawUtil.line(self, g + Vector2(4, -30), g + Vector2(12, -40 + wave - up), _c(skin), 3.2)
	DrawUtil.line(self, g + Vector2(-4, -30), g + Vector2(-11, -38 - wave - up), _c(skin), 3.2)
	var gh := g + Vector2(0, -44)
	_head(gh + Vector2(0, 8), sin(run + 1.0) * 0.12 - wind * 0.3 + quiver * 0.15, Vector2.ZERO, 1, girl)
	for side in [-1.0, 1.0]:
		# die Zöpfe fliegen nach
		var braid := sin(run * 2.0 - 1.4 + side) * 3.0
		DrawUtil.dot(self, gh + Vector2(side * (11.0 + yell * 2.0), 1 + braid), 4.2, _c(blond))
		DrawUtil.dot(self, gh + Vector2(side * 9.0, -3), 1.8, _c(Color(0.95, 0.2, 0.3)))
	DrawUtil.dot(self, gh, 9.5, _c(skin))
	_poly([gh + Vector2(-10, -1), gh + Vector2(-8, -8), gh + Vector2(0, -11), gh + Vector2(8, -8), gh + Vector2(10, -1), gh + Vector2(4, -6), gh + Vector2(-4, -6)], blond)
	_kid_face(gh, screaming)
	if wind > 0.0:
		_e(gh + Vector2(5, 3), Vector2(4, 4) * wind, Color(1.0, 0.6, 0.6))   # holt Luft
	# Neffe (7): vorne, grösser, blaues Shirt, Plüschteddy im Arm
	var b := Vector2(10, -hop)
	var sy := 0.9 + bounce * 0.16
	var boy := _part(b + Vector2(0, 18), 0.0, Vector2.ZERO, Vector2(2.0 - sy, sy))
	for side in [-1.0, 1.0]:
		var sw: float = sin(run + (PI if side < 0.0 else 0.0)) * 5.0
		DrawUtil.line(self, b + Vector2(side * 4.0, -14), b + Vector2(side * 4.0 + sw, 17), _c(skin), 4.2)
		_e(b + Vector2(side * 4.0 + sw + 2.0, 18), Vector2(5, 2.6), Color(0.9, 0.2, 0.15))
	DrawUtil.box(self, Rect2(b + Vector2(-7, -21), Vector2(14, 9)), _c(Color(0.2, 0.22, 0.4)))
	_poly([b + Vector2(-7, -40), b + Vector2(7, -40), b + Vector2(8, -19), b + Vector2(-8, -19)], Color(0.25, 0.6, 0.95))
	DrawUtil.line(self, b + Vector2(-8, -30), b + Vector2(8, -30), _c(Color(1.0, 0.9, 0.3)), 3.0)
	DrawUtil.line(self, b + Vector2(-6, -37), b + Vector2(-12, -27 - wave * 0.5 - up * 1.2), _c(skin), 4.0)
	# Teddy, baumelt am Arm
	var swing := sin(run - 1.3) * 0.5 + quiver * 0.5
	var hand := b + Vector2(14, -28 - yell * 12.0)
	DrawUtil.line(self, b + Vector2(6, -37), hand, _c(skin), 4.0)
	var t := hand + Vector2.from_angle(PI / 2.0 + swing) * 9.0
	var bear := Color(0.62, 0.42, 0.25)
	_e(t, Vector2(6, 7), bear)
	_e(t + Vector2(0, 2), Vector2(3.5, 4), bear.lightened(0.3))
	var th := t + Vector2(1, -9)
	DrawUtil.dot(self, th + Vector2(-4, -4), 2.3, _c(bear))
	DrawUtil.dot(self, th + Vector2(4, -4), 2.3, _c(bear))
	DrawUtil.dot(self, th, 5.0, _c(bear))
	_e(th + Vector2(1, 1.5), Vector2(2.5, 1.8), bear.lightened(0.35))
	DrawUtil.dot(self, th + Vector2(-1.5, -1), 0.9, _c(Color(0.05, 0.05, 0.05)))
	DrawUtil.dot(self, th + Vector2(2.5, -1), 0.9, _c(Color(0.05, 0.05, 0.05)))
	DrawUtil.line(self, hand + Vector2(-2, 0), hand + Vector2(2, 0), _c(skin), 4.0)
	var bh := b + Vector2(0, -51)
	_head(bh + Vector2(0, 9), sin(run) * 0.1 - wind * 0.3 - quiver * 0.15, Vector2.ZERO, 0, boy)
	DrawUtil.dot(self, bh, 10.5, _c(skin))
	var hair := PackedVector2Array([bh + Vector2(-11, 0), bh + Vector2(-11, -6), bh + Vector2(-8, -12), bh + Vector2(-4, -10),
		bh + Vector2(-1, -14), bh + Vector2(3, -10), bh + Vector2(7, -13), bh + Vector2(9, -7), bh + Vector2(11, -2),
		bh + Vector2(6, -5), bh + Vector2(-3, -6)])
	_poly(hair, blond)
	DrawUtil.line(self, bh + Vector2(-6, -8), bh + Vector2(-2, -11), _c(blond_dark), 1.2)
	_kid_face(bh, screaming)
	if wind > 0.0:
		_e(bh + Vector2(5, 3), Vector2(4.5, 4.5) * wind, Color(1.0, 0.6, 0.6))
	_body()


func _kid_face(h: Vector2, screaming: bool) -> void:
	if screaming:
		DrawUtil.line(self, h + Vector2(1, -3), h + Vector2(5, -2), _c(Color(0.1, 0.08, 0.08)), 1.6)
		_e(h + Vector2(4, 4), Vector2(3.2, 3.5 + absf(sin(anim_t * 20.0)) * 1.5), Color(0.45, 0.08, 0.12))
	else:
		_eye(h + Vector2(4, -1.5), 1.5, Color(0.1, 0.08, 0.08))
		DrawUtil.arc(self, h + Vector2(4, 2), 3.0, 0.2, 2.6, 6, _c(Color(0.65, 0.2, 0.25)), 1.5)
	_e(h + Vector2(-1, 2), Vector2(2.2, 1.5), Color(1.0, 0.55, 0.55, 0.7))


## Huhn: weiss mit rotem Kamm. Kopflos flattert es wild.
func _draw_chicken() -> void:
	var g := gait_t * (20.0 if headless else 13.0)
	var white := Color(0.97, 0.95, 0.9)
	var orange := Color(1.0, 0.6, 0.15)
	var red := Color(0.9, 0.12, 0.12)
	for i in 2:
		var x := -2.0 + i * 5.0
		var ph := g + i * PI
		var foot: Vector2
		if flying:
			# kopflos: strampelt in der Luft
			foot = Vector2(x - 3.0 + sin(ph) * 6.0, 14.0 + cos(ph) * 2.0)
			DrawUtil.line(self, Vector2(x, 5), foot, _c(orange), 2.5)
		else:
			foot = _leg(Vector2(x, 4), Vector2(x, 13.5), ph, 5.0, orange, 2.2, -2.5)
		DrawUtil.line(self, foot, foot + Vector2(4, 0.5), _c(orange), 1.8)
	var tail := sin(g - 1.2) * 4.0
	_poly([Vector2(-11, -4), Vector2(-20 + tail * 0.4, -16 + tail), Vector2(-15, -2)], white.darkened(0.12))
	_e(Vector2(0, -2), Vector2(13.5, 10.5), RIM)
	_e(Vector2(0, -2), Vector2(12, 9), white)
	var flap := (sin(anim_t * 32.0) * 0.5 + 0.5) if flying else 0.1 + maxf(0.0, sin(anim_t * 2.4) - 0.8) * 5.0 * absf(sin(anim_t * 25.0))
	var lag := (sin(anim_t * 32.0 - 0.9) * 0.5 + 0.5) if flying else flap
	_poly([Vector2(-5, -4), Vector2(7, -4), Vector2(1, -5 - 15.0 * flap), Vector2(-9, -5 - 9.0 * lag)], white.darkened(0.08))
	if headless:
		_e(Vector2(9, -9), Vector2(4, 4.5), white)
		_e(Vector2(9, -13), Vector2(3, 1.4), Color(0.95, 0.75, 0.6))
		# Federn wirbeln um den fehlenden Kopf, erst weit, dann enger
		for k in 3:
			var a := anim_t * 7.0 + k * TAU / 3.0
			var wide := 1.0 + act_amount() * 1.8
			_e(Vector2(9, -22) + Vector2(cos(a) * 8.0, sin(a) * 3.0) * wide, Vector2(3, 1.3), white, a)
		return
	# der typische Hühnergang: Kopf ruckt vor und bleibt stehen
	var jerk := clampf(sin(g * 2.0) * 2.0, -1.0, 1.0)
	_head(Vector2(8, -6), jerk * 0.12, Vector2(jerk * 2.5, 0))
	_e(Vector2(10, -12), Vector2(6.5, 7), white)
	var comb := sin(g * 2.0 - 1.4) * 1.8
	_poly([Vector2(7, -17), Vector2(9 + comb, -23), Vector2(11, -19)], red)
	_poly([Vector2(11, -19), Vector2(13 + comb, -23), Vector2(15, -17)], red)
	_poly([Vector2(7, -16.5), Vector2(11, -19), Vector2(15, -16.5)], red)
	var cluck := maxf(0.0, sin(anim_t * 3.5) - 0.7) * 6.0
	_poly([Vector2(15, -13), Vector2(21, -11 - cluck * 0.3), Vector2(15, -11)], Color(1.0, 0.8, 0.2))
	_poly([Vector2(15, -11), Vector2(20, -11 + cluck), Vector2(15, -9)], Color(0.9, 0.65, 0.15))
	_e(Vector2(15 + comb * 0.7, -7), Vector2(2, 3), red, comb * 0.2)
	_eye(Vector2(12, -13), 1.4, Color(0.05, 0.05, 0.05))
	_body()


## Ente (Stockente): fliegt mit Flügelschlag, nach dem Absturz watschelt sie benommen.
func _draw_duck() -> void:
	var brown := Color(0.55, 0.42, 0.3)
	var green := Color(0.1, 0.5, 0.3)
	var orange := Color(1.0, 0.6, 0.15)
	var white := Color(0.95, 0.95, 0.95)
	var ink := Color(0.05, 0.05, 0.05)
	var tumbling := fall_t > 0.0
	if flying:
		var w := gait_t * 16.0
		var flap := sin(w)
		var tip := sin(w - 0.9)
		_poly([Vector2(-2, -3), Vector2(7, -3), Vector2(2, -4 - 15.0 * tip)], brown.darkened(0.3))   # hinterer Flügel
		_poly([Vector2(-12, -2), Vector2(-20, -7 + sin(w - 1.6) * 2.5), Vector2(-18, 2)], brown.darkened(0.25))
		_e(Vector2.ZERO, Vector2(15.5, 8.5), RIM)
		_e(Vector2.ZERO, Vector2(14, 7), brown)
		_e(Vector2(2, 3), Vector2(9, 3), brown.lightened(0.3))
		# der Hals streckt und staucht sich gegen den Flügelschlag
		_head(Vector2(9, -3), -flap * 0.12, Vector2(maxf(0.0, flap) * 2.0, -cos(w) * 1.5))
		DrawUtil.line(self, Vector2(9, -3), Vector2(13, -5), _c(white), 2.0)
		_e(Vector2(15, -5), Vector2(6.5, 5.5), green)
		_poly([Vector2(20, -6), Vector2(28, -4), Vector2(20, -2)], orange)
		_eye(Vector2(16, -7), 1.3, ink)
		_body()
		_poly([Vector2(-6, -2), Vector2(6, -2), Vector2(0, -2 - 18.0 * flap), Vector2(-12, -3 - 16.0 * tip)], brown.lightened(0.15))
		DrawUtil.line(self, Vector2(-4, -2), Vector2(2, -2 - 8.0 * flap), _c(Color(0.3, 0.4, 0.95)), 2.0)
		return
	var g := gait_t * 9.0
	for i in 2:
		var ph := g + i * PI
		var foot := Vector2(-4 + i * 9 + sin(ph) * 3.5, 12.0 - maxf(0.0, cos(ph)) * 3.5)
		if tumbling:
			foot = Vector2(-4 + i * 9, 14.0 + sin(anim_t * 40.0 + i) * 3.0)
		_e(foot, Vector2(5, 2.5), orange)
	_poly([Vector2(-11, -4), Vector2(-19 + sin(anim_t * 22.0) * 2.0, -12), Vector2(-15, 0)], brown.darkened(0.25))   # Bürzel wackelt
	_e(Vector2.ZERO, Vector2(15, 11), RIM)
	_e(Vector2.ZERO, Vector2(13.5, 9.5), brown)
	_e(Vector2(-2, -2), Vector2(8, 5), brown.lightened(0.15), sin(anim_t * 30.0) * 0.6 if tumbling else 0.0)
	var dazed := pause_t > 0.0
	var loll := sin(anim_t * 6.0) * 0.3 if dazed else sin(g - 1.1) * 0.15
	_head(Vector2(9, -6), loll)
	DrawUtil.line(self, Vector2(8, -6), Vector2(10, -11), _c(green), 6.0)
	DrawUtil.line(self, Vector2(7, -7), Vector2(11, -8), _c(white), 2.0)
	var h := Vector2(11, -15)
	_e(h, Vector2(6.5, 6), green)
	_poly([h + Vector2(5, -1), h + Vector2(13, 1), h + Vector2(5, 3)], orange)
	if dazed:
		DrawUtil.line(self, h + Vector2(0, -3), h + Vector2(4, 1), _c(ink), 1.5)
		DrawUtil.line(self, h + Vector2(0, 1), h + Vector2(4, -3), _c(ink), 1.5)
		for k in 3:
			var a := anim_t * 6.0 + k * TAU / 3.0
			DrawUtil.dot(self, h + Vector2(cos(a) * 11.0, -12.0 + sin(a) * 3.0), 2.5, Color(2.4, 2.0, 0.5))
	else:
		_eye(h + Vector2(2, -1), 1.3, ink)
	_body()


## Gewitterwolke: dunkle Wolke mit bösen Augen und Regen.
func _draw_cloud() -> void:
	var wind := wind_amount()   # lädt sich auf
	var puffs := [[Vector2(-22, 2), 14.0], [Vector2(-9, -9), 16.0], [Vector2(9, -11), 17.0], [Vector2(24, -1), 13.0],
		[Vector2(4, 5), 16.0], [Vector2(-12, 7), 13.0], [Vector2(17, 7), 13.0]]
	if hovering:
		for k in 9:
			var x := -26.0 + k * 6.5
			var y := 14.0 + fmod(anim_t * 220.0 + k * 37.0, 70.0)
			DrawUtil.line(self, Vector2(x, y), Vector2(x - 2, y + 9), Color(0.6, 0.8, 1.6, 0.55), 1.5)
	# jeder Bausch wabert für sich
	var centers := PackedVector2Array()
	var sizes := PackedFloat32Array()
	for i in puffs.size():
		var c: Vector2 = puffs[i][0]
		c *= 1.0 + gone_k * 0.5
		c += Vector2(sin(anim_t * 2.2 + i * 1.4), cos(anim_t * 1.7 + i * 2.1)) * 2.0
		c.x += sin(anim_t * 45.0 + i) * wind * 1.8
		centers.append(c)
		sizes.append(float(puffs[i][1]) + sin(anim_t * 2.6 + i * 1.1) * 1.8)
	var dark := 1.0 - wind * 0.3
	for i in centers.size():
		DrawUtil.dot(self, centers[i], sizes[i] + 1.5, _c(Color(0.22, 0.22, 0.3) * Color(dark, dark, dark)))
	for i in centers.size():
		DrawUtil.dot(self, centers[i], sizes[i], _c(Color(0.36, 0.36, 0.46) * Color(dark, dark, dark)))
	for i in centers.size():
		DrawUtil.dot(self, centers[i] + Vector2(-2, -4), sizes[i] * 0.6, _c(Color(0.46, 0.46, 0.58) * Color(dark, dark, dark)))
	_head(Vector2(10, 0), sin(anim_t * 1.8 - 1.0) * 0.12, Vector2(sin(anim_t * 1.1) * 3.0, wind * 2.0))
	if zap_show > 0.0:
		draw_texture_rect(Fx.dot_texture(), Rect2(-40, -36, 80, 64), false, Color(2.4, 2.4, 3.0, 0.6))
	var glow_c := Color(2.4, 2.3, 0.7)
	for ex: float in [4.0, 15.0]:
		if blink_t > 0.0:
			_eye(Vector2(ex, -2), 2.4, glow_c)
		else:
			_e(Vector2(ex, -2), Vector2(3.2, 2.4 + wind), glow_c)
	DrawUtil.line(self, Vector2(0, -8), Vector2(7, -5), _c(Color(0.12, 0.12, 0.16)), 2.5)
	DrawUtil.line(self, Vector2(19, -8), Vector2(12, -5), _c(Color(0.12, 0.12, 0.16)), 2.5)
	DrawUtil.arc(self, Vector2(10, 7), 5.0, PI + 0.4, TAU - 0.4, 8, _c(Color(0.12, 0.12, 0.16)), 2.0)
	_body()


## Blitz von der Wolke zu Speedy.
func _draw_bolt() -> void:
	if Game.speedy == null:
		return
	var to := to_local(Game.speedy.global_position) + Vector2(-20, -20) - Vector2(0, EnemyMotion.lift(self))
	var pts := PackedVector2Array([Vector2(0, 12)])
	for i in range(1, 6):
		var p := Vector2(0, 12).lerp(to, i / 6.0)
		pts.append(p + Vector2(randf_range(-14.0, 14.0), randf_range(-4.0, 4.0)))
	pts.append(to)
	DrawUtil.stroke(self, pts, Color(1.4, 1.5, 3.0, 0.45), 9.0)
	DrawUtil.stroke(self, pts, Color(3.0, 3.0, 1.4), 3.0)


# ---------------------------------------------------------------- Berg, Urzeit, Klassenzimmer

## Skifahrer: in der Hocke, wedelt im Slalom, Stöcke stechen im Takt.
## Vor dem Sprung tief in den Knien, in der Luft Arme hoch ("Yeah!").
func _draw_skier() -> void:
	var g := anim_t * 2.4
	var carve := cos(g) * 0.12   # legt sich in die Kurve
	var flying_now := leap_t > 0.0
	var crouch := 6.0 if prep_t > 0.0 else 0.0
	var air := 1.0 - leap_t / 1.1 if flying_now else 0.0
	var lean := _part(Vector2(0, 12), carve + (sin(air * PI) * -0.25 if flying_now else 0.0))
	# Ski mit hochgebogener Spitze
	var ski := _c(Color(1.0, 0.85, 0.15))
	for k in 2:
		var y := 12.0 + k * 2.0
		DrawUtil.line(self, Vector2(-30, y), Vector2(30, y), ski, 3.0)
		DrawUtil.line(self, Vector2(30, y), Vector2(37, y - 5.0), ski, 3.0)
	var suit := Color(0.15, 0.55, 0.85)
	var pants := Color(0.12, 0.12, 0.2)
	# Beine gebeugt, Knie nach vorn
	var hip := Vector2(-4, -16 + crouch)
	for k in 2:
		var knee := Vector2(9 - k * 3.0, -4 + crouch * 0.6)
		var boot := Vector2(2 - k * 4.0, 9)
		DrawUtil.line(self, hip, knee, _c(pants), 7.0)
		DrawUtil.line(self, knee, boot, _c(pants), 6.0)
		_e(boot + Vector2(2, 1), Vector2(6, 3.5), Color(0.85, 0.2, 0.2))
	# Oberkörper nach vorn gelehnt
	var sh := Vector2(8, -38 + crouch * 1.3)
	_poly([hip + Vector2(-6, 2), hip + Vector2(6, 2), sh + Vector2(6, 0), sh + Vector2(-7, -2)], suit)
	DrawUtil.line(self, hip.lerp(sh, 0.5) + Vector2(-6, 0), hip.lerp(sh, 0.5) + Vector2(6, 0), _c(Color(1.0, 0.85, 0.15)), 2.5)
	# Arme mit Stöcken: stechen abwechselnd ein, in der Luft hochgerissen
	var pole_col := _c(Color(0.75, 0.75, 0.8))
	for k in 2:
		var plant := maxf(0.0, sin(g * 2.0 + k * PI))
		var hand := sh + Vector2(10 + plant * 4.0, 12 - k * 3.0)
		if flying_now:
			hand = sh + Vector2(6 - k * 10.0, -24 + sin(anim_t * 16.0 + k) * 2.0)
		DrawUtil.line(self, sh, hand, _c(suit.darkened(0.15)), 5.0)
		var tip := hand + (Vector2(-6, 30) if not flying_now else Vector2(-14 + k * 6.0, -16))
		DrawUtil.line(self, hand, tip, pole_col, 2.0)
		DrawUtil.disc(self, tip + (tip - hand).normalized() * -5.0, Vector2(3.5, 1.5), pole_col)
		_e(hand, Vector2(3.5, 3.5), Color(0.1, 0.1, 0.12))
	# Kopf mit Helm und verspiegelter Skibrille
	var h := sh + Vector2(5, -14)
	_head(h + Vector2(-3, 8), sin(g * 2.0) * 0.05 - air * 0.3, Vector2.ZERO, 0, lean)
	_e(h, Vector2(9, 9), Color(0.96, 0.78, 0.64))
	var dome := PackedVector2Array()
	for i in 13:
		var a := lerpf(PI, TAU, i / 12.0)
		dome.append(h + Vector2(cos(a) * 11.0 - 1.0, sin(a) * 11.0 - 1.0))
	DrawUtil.fill(self, dome, _c(Color(0.9, 0.2, 0.25)))
	_poly([h + Vector2(1, -4), h + Vector2(11, -4), h + Vector2(11, 2), h + Vector2(1, 2)], Color(1.8, 1.1, 0.3))
	DrawUtil.line(self, h + Vector2(2, -2.5), h + Vector2(9, -2.5), _c(Color(2.4, 2.2, 1.6)), 1.2)
	if flying_now:
		_e(h + Vector2(7, 6), Vector2(2.5, 2.2), Color(0.4, 0.1, 0.12))   # "Yeah!"
	_body()


## Pistenbully: Raupen laufen, Rundumleuchte blinkt, vorne die Schaufel,
## hinten die Fräse. Vor dem Schneewurf hebt er die Schaufel.
func _draw_snowcat() -> void:
	var stopped := pause_t > 0.0
	var wind := wind_amount()
	var act := act_amount()
	var vib := sin(anim_t * 40.0) * 0.8
	var red := Color(0.85, 0.18, 0.12)
	# Raupen
	_poly([Vector2(-46, 2), Vector2(38, 2), Vector2(44, 12), Vector2(38, 22), Vector2(-46, 22), Vector2(-52, 12)], Color(0.14, 0.14, 0.17))
	var tread := fposmod(gait_t * 40.0, 10.0)
	for i in 10:
		var x := -48.0 + i * 10.0 + tread
		if x < 40.0:
			DrawUtil.line(self, Vector2(x, 3), Vector2(x, 21), _c(Color(0.3, 0.3, 0.34)), 2.0)
	for x: float in [-38.0, -18.0, 2.0, 22.0]:
		_e(Vector2(x, 12), Vector2(6, 6), Color(0.45, 0.45, 0.5))
	# Fräse hinten
	_poly([Vector2(-62, -6), Vector2(-46, -6), Vector2(-46, 16), Vector2(-62, 16)], Color(0.35, 0.35, 0.4))
	for i in 4:
		DrawUtil.line(self, Vector2(-62, -2 + i * 5), Vector2(-46, -2 + i * 5), _c(Color(0.2, 0.2, 0.24)), 1.5)
	# Karosserie und Kabine
	var b := Vector2(0, vib)
	_poly([b + Vector2(-48, -22), b + Vector2(34, -22), b + Vector2(40, 2), b + Vector2(-48, 2)], red)
	DrawUtil.line(self, b + Vector2(-48, -8), b + Vector2(38, -8), _c(Color(1.0, 0.85, 0.2)), 3.0)
	_poly([b + Vector2(-20, -54), b + Vector2(16, -54), b + Vector2(24, -22), b + Vector2(-20, -22)], red.darkened(0.1))
	_poly([b + Vector2(-14, -49), b + Vector2(13, -49), b + Vector2(19, -27), b + Vector2(-14, -27)], Color(0.6, 0.85, 1.2))
	# Fahrer hinter der Scheibe
	_head(b + Vector2(4, -30), sin(anim_t * 3.0) * 0.05)
	_e(b + Vector2(6, -38), Vector2(7, 7), Color(0.96, 0.78, 0.64))
	_e(b + Vector2(6, -43), Vector2(8, 4), Color(0.2, 0.3, 0.6))
	_eye(b + Vector2(9, -38))
	_body()
	# Rundumleuchte auf dem Dach
	var beacon := 0.5 + 0.5 * sin(anim_t * 9.0)
	_poly([b + Vector2(-6, -60), b + Vector2(4, -60), b + Vector2(4, -54), b + Vector2(-6, -54)], Color(0.3, 0.3, 0.35))
	DrawUtil.disc(self, b + Vector2(-1, -62), Vector2(6, 5), Color(2.6, 1.5, 0.3, 0.6 + beacon * 0.4))
	DrawUtil.disc(self, b + Vector2(-1, -62), Vector2(22, 12) * beacon, Color(2.4, 1.3, 0.3, 0.18))
	# Auspuff
	DrawUtil.line(self, b + Vector2(-34, -22), b + Vector2(-34, -40), _c(Color(0.3, 0.3, 0.34)), 4.0)
	if not stopped:
		var puff := fposmod(anim_t * 20.0, 12.0)
		DrawUtil.dot(self, b + Vector2(-36 - puff, -44 - puff), 4.0, Color(0.5, 0.5, 0.55, 0.5))
	# Schaufel vorne: hebt sich beim Ausholen, schleudert beim Schneewurf
	var lift_y := -wind * 18.0 - sin(act * PI) * 10.0
	_part(Vector2(40, -6), -wind * 0.35 + sin(act * PI) * 0.4)
	_poly([Vector2(42, -26 + lift_y), Vector2(52, -30 + lift_y), Vector2(56, 18 + lift_y * 0.3), Vector2(44, 20 + lift_y * 0.3)], Color(0.8, 0.8, 0.85))
	_poly([Vector2(44, -24 + lift_y), Vector2(48, -26 + lift_y), Vector2(48, 18 + lift_y * 0.3), Vector2(44, 18 + lift_y * 0.3)], Color(0.6, 0.6, 0.66))
	# Schneehaufen vor der Schaufel
	if not stopped:
		_e(Vector2(60, 16 + lift_y * 0.3), Vector2(9, 6), Color(0.92, 0.95, 1.05))
	_body()


## Kleiner Flugsaurier: Hautflügel, langer Schnabel, Kamm am Hinterkopf.
func _draw_ptero() -> void:
	var w := gait_t * 11.0
	var flap := sin(w)
	var tip := sin(w - 0.9)
	var skin := Color(0.62, 0.42, 0.3)
	var wing := Color(0.75, 0.5, 0.38)
	var squawk := maxf(0.0, sin(anim_t * 2.6) - 0.8) * 5.0
	# hinterer Flügel
	_poly([Vector2(-4, -4), Vector2(8, -4), Vector2(4, -10 - 14.0 * flap), Vector2(-10, -10 - 22.0 * tip)], wing.darkened(0.25))
	# Schwänzchen
	_part(Vector2(-12, 0), sin(w - 1.6) * 0.25)
	DrawUtil.line(self, Vector2(-12, 0), Vector2(-26, 2), _c(skin), 2.5)
	DrawUtil.disc(self, Vector2(-27, 2), Vector2(4, 2.5), _c(Color(0.8, 0.35, 0.25)))
	_body()
	# Beinchen baumeln
	for x: float in [-6.0, 0.0]:
		DrawUtil.line(self, Vector2(x, 5), Vector2(x - 6.0, 11.0 + sin(w - 2.0) * 2.0), _c(skin.darkened(0.3)), 1.6)
	_e(Vector2.ZERO, Vector2(14, 8), skin)
	_e(Vector2(0, 3), Vector2(10, 4), Color(0.85, 0.7, 0.55))
	# Hals und Kopf mit Kamm und langem Schnabel
	_head(Vector2(10, -2), -sin(w) * 0.1 - squawk * 0.08, Vector2(0, -cos(w) * 2.0))
	DrawUtil.line(self, Vector2(8, -2), Vector2(15, -6), _c(skin), 5.0)
	_e(Vector2(17, -7), Vector2(7, 6), skin)
	_poly([Vector2(12, -10), Vector2(3, -19), Vector2(16, -12)], Color(0.85, 0.35, 0.22))
	_poly([Vector2(22, -9), Vector2(40, -6 - squawk), Vector2(22, -5)], Color(0.9, 0.78, 0.5))
	_poly([Vector2(22, -5), Vector2(36, -3 + squawk * 1.5), Vector2(22, -3)], Color(0.8, 0.68, 0.42))
	_eye(Vector2(18, -9), 1.8, Color(1.6, 1.2, 0.2))
	_body()
	# vorderer Flügel: Arm mit langem Flugfinger, Haut gespannt bis zum Körper
	var elbow := Vector2(4, -6 - 12.0 * flap)
	var finger := Vector2(-16, -8 - 30.0 * tip)
	_poly([Vector2(-8, -2), Vector2(8, -3), elbow, finger], wing)
	DrawUtil.line(self, Vector2(8, -3), elbow, _c(skin.darkened(0.2)), 2.0)
	DrawUtil.line(self, elbow, finger, _c(skin.darkened(0.2)), 1.5)


## T-Rex: schwerer Gang, Schwanz pendelt gegen, winzige Ärmchen zappeln.
## Vor dem Brüllen reisst er den Kopf hoch, dann klappt das Maul weit auf.
func _draw_trex() -> void:
	var stopped := pause_t > 0.0
	var g := gait_t * 3.0
	var walk := sin(g)
	var wind := wind_amount()
	var act := act_amount()
	var roaring := shout_anim > 0.0
	var green := Color(0.32, 0.5, 0.24)
	var dark := Color(0.22, 0.36, 0.17)
	var belly := Color(0.65, 0.68, 0.42)
	var bob := 0.0 if stopped else absf(walk) * 3.0
	for side: float in [1.0, -1.0]:
		var ph := g + (0.0 if side > 0.0 else PI)
		var raised := 0.0 if stopped else maxf(0.0, cos(ph)) * 7.0
		var hip := Vector2(-6 + side * 3.0, -22 + bob)
		var foot := Vector2(-4 + sin(ph) * 12.0, 18 - raised)
		var knee := Vector2(6 + side * 2.0, -2 - raised * 0.4)
		var col := dark if side > 0.0 else green
		DrawUtil.stroke(self, PackedVector2Array([hip, knee, foot]), _c(col), 13.0)
		_poly([foot + Vector2(-6, -3), foot + Vector2(10, -2), foot + Vector2(12, 3), foot + Vector2(-6, 3)], col.darkened(0.2))
		if side > 0.0:
			# nach dem hinteren Bein: Schwanz (pendelt gegen den Schritt) und Körper
			var sway := sin(g - 0.8) * 6.0 - wind * 6.0
			_poly([Vector2(-22, -44 + bob), Vector2(-74, -30 + sway), Vector2(-80, -28 + sway * 1.3), Vector2(-24, -20 + bob)], green)
			_e(Vector2(-6, -34 + bob), Vector2(32, 21), green)
			_e(Vector2(2, -24 + bob), Vector2(22, 10), belly)
			for i in 6:
				var x := -36.0 + i * 9.0
				var y := -50.0 + bob + absf(i - 3.0)
				_poly([Vector2(x, y), Vector2(x + 4.0, y - 8.0 + absf(i - 3.0) * 0.5), Vector2(x + 8.0, y)], dark)
	# Hals und Kopf
	var neck := Vector2(18, -46 + bob)
	var h := Vector2(36, -58 + bob + sin(g - 1.0) * 2.0)
	var head_rot := -wind * 0.45 + (sin(anim_t * 30.0) * 0.06 if roaring else 0.0) - sin(act * PI) * 0.1
	_poly([neck + Vector2(-10, -6), neck + Vector2(12, -14), neck + Vector2(16, 4), neck + Vector2(-4, 12)], green)
	# winzige Ärmchen zappeln
	for k in 2:
		var arm := Vector2(20 - k * 4.0, -34 + bob)
		var flail := sin(anim_t * (16.0 if roaring else 6.0) + k * 2.0) * (0.6 if roaring else 0.25)
		DrawUtil.line(self, arm, arm + Vector2.from_angle(0.9 + flail) * 9.0, _c(green if k == 0 else dark), 3.5)
	var head := _head(h + Vector2(-12, 6), head_rot)
	var jaw := 0.25 * wind + (0.55 if roaring else 0.0)
	# Rachen, dann Unterkiefer (klappt auf), dann Oberkopf
	if jaw > 0.05:
		_poly([h + Vector2(-10, 2), h + Vector2(18, 2), h + Vector2(16, 10), h + Vector2(-8, 10)], Color(0.45, 0.1, 0.12))
	_part(h + Vector2(-10, 4), jaw, Vector2.ZERO, Vector2.ONE, head)
	_poly([h + Vector2(-12, 2), h + Vector2(20, 4), h + Vector2(18, 10), h + Vector2(-10, 10)], green.darkened(0.08))
	for i in 4:
		_poly([h + Vector2(-2 + i * 6.0, 4), h + Vector2(2 + i * 6.0, 4), h + Vector2(i * 6.0, 0)], Color(0.98, 0.96, 0.88))
	draw_set_transform_matrix(base_xf * head)
	_poly([h + Vector2(-16, -10), h + Vector2(8, -16), h + Vector2(24, -8), h + Vector2(24, 2), h + Vector2(-12, 4)], green)
	for i in 5:
		_poly([h + Vector2(-6 + i * 6.0, 2), h + Vector2(-2 + i * 6.0, 2), h + Vector2(-4 + i * 6.0, 7)], Color(0.98, 0.96, 0.88))
	_e(h + Vector2(20, -6), Vector2(1.5, 1.2), BLACK)
	_e(h + Vector2(0, -10), Vector2(6, 3), dark)   # Brauenwulst
	if roaring:
		_e(h + Vector2(2, -7), Vector2(2.4, 2.4), Color(2.4, 1.8, 0.4))
	else:
		_eye(h + Vector2(2, -7), 2.0, Color(2.0, 1.5, 0.3))
	_body()


## Italienischlehrerin, um die 60: graue Hochsteckfrisur, Brille an der Kette,
## Strickjacke, langer Rock, Zeigestock. Geht steif und aufrecht; beim
## "TELEFONO!" bleibt sie stehen und sticht mit dem Stock nach vorn.
func _draw_teacher() -> void:
	var stopped := pause_t > 0.0
	var g := gait_t * 6.0
	var walk := sin(g)
	var wind := wind_amount()
	var yelling := shout_anim > 0.0
	var skin := Color(0.95, 0.8, 0.68)
	var cardigan := Color(0.5, 0.15, 0.22)
	var skirt := Color(0.25, 0.3, 0.26)
	var hair := Color(0.78, 0.78, 0.8)
	# kleine, energische Schritte unter dem Rock
	for side: float in [-1.0, 1.0]:
		var lift := 0.0 if stopped else maxf(0.0, sin(g * side)) * 3.0
		var f := Vector2(side * 5.0 + walk * side * 3.0, 14.0 - lift)
		DrawUtil.line(self, Vector2(side * 5, -4), f, _c(Color(0.8, 0.7, 0.62)), 4.0)
		_e(f + Vector2(3, 1), Vector2(5, 2.5), Color(0.2, 0.12, 0.08))
	# Rock schwingt leicht
	var swing := walk * 2.0
	_poly([Vector2(-11, -36), Vector2(11, -36), Vector2(15 + swing, -2), Vector2(-15 + swing, -2)], skirt)
	# Strickjacke, Bluse, Perlenkette
	_poly([Vector2(-12, -38), Vector2(12, -38), Vector2(11, -62), Vector2(-11, -62)], cardigan)
	_poly([Vector2(0, -62), Vector2(8, -62), Vector2(4, -44)], Color(0.95, 0.93, 0.88))
	for i in 5:
		DrawUtil.dot(self, Vector2(-1 + i * 2.2, -56 - absf(i - 2.0) * 1.2), 1.3, _c(Color(1.6, 1.6, 1.5)))
	# hinterer Arm: Hand in die Hüfte
	DrawUtil.stroke(self, PackedVector2Array([Vector2(-8, -58), Vector2(-18, -48), Vector2(-10, -38)]), _c(cardigan.darkened(0.15)), 5.0)
	# vorderer Arm mit Zeigestock: holt aus und sticht beim Rufen nach vorne
	var hand := Vector2(14 + walk * 1.5, -42).lerp(Vector2(10, -78), wind)
	var stick := lerpf(1.2, -1.4, wind)
	if yelling:
		var jab := sin(anim_t * 18.0) * 2.0
		hand = Vector2(24 + jab, -62)
		stick = -0.25 + sin(anim_t * 18.0) * 0.08
	DrawUtil.line(self, Vector2(8, -58), hand, _c(cardigan), 5.5)
	_e(hand, Vector2(3, 3), skin)
	var stick_tip := hand + Vector2.from_angle(stick) * 38.0
	DrawUtil.line(self, hand, stick_tip, _c(Color(0.55, 0.36, 0.18)), 2.2)
	DrawUtil.dot(self, stick_tip, 2.2, _c(Color(0.9, 0.2, 0.15)))
	# Kopf: streng, mit Brille und Dutt
	var h := Vector2(6, -72)
	_head(h + Vector2(-2, 10), (sin(anim_t * 26.0) * 0.08 if yelling else sin(g) * 0.03) - wind * 0.12)
	_e(h + Vector2(-10, -8), Vector2(7, 7), hair)   # Dutt
	_e(h + Vector2(-10, -8), Vector2(3, 3), hair.darkened(0.15))
	_e(h, Vector2(10, 11), skin)
	_poly([h + Vector2(-10, -2), h + Vector2(-8, -10), h + Vector2(2, -12), h + Vector2(10, -6), h + Vector2(4, -7), h + Vector2(-6, -4)], hair)
	# strenge Brauen, Brille an der Kette
	DrawUtil.line(self, h + Vector2(3, -5.5), h + Vector2(9, -4), _c(Color(0.45, 0.4, 0.38)), 1.6)
	DrawUtil.arc(self, h + Vector2(6, -2), 3.4, 0.0, TAU, 10, _c(Color(0.2, 0.2, 0.25)), 1.3)
	DrawUtil.line(self, h + Vector2(2.6, -2), h + Vector2(-4, -1), _c(Color(0.2, 0.2, 0.25)), 1.0)
	DrawUtil.stroke(self, PackedVector2Array([h + Vector2(-4, -1), h + Vector2(-6, 8), h + Vector2(-2, 14)]), _c(Color(1.4, 1.2, 0.6, 0.7)), 0.8)
	_eye(h + Vector2(6, -2), 1.4)
	_e(h + Vector2(10, 1), Vector2(2.2, 2.4), skin.darkened(0.08))
	if yelling:
		_e(h + Vector2(6, 6), Vector2(3.2, 2.5 + absf(sin(anim_t * 14.0)) * 1.8), Color(0.35, 0.08, 0.1))
	else:
		DrawUtil.line(self, h + Vector2(3, 6), h + Vector2(9, 5.5), _c(Color(0.6, 0.3, 0.3)), 1.4)   # schmale Lippen
	_body()


## Ufo: fliegende Untertasse mit einem kleinen grünen Alien unter der Glaskuppel.
## Lichter laufen rundum; beim Entführen zieht ein grüner Traktorstrahl einen Turm hoch.
func _draw_ufo() -> void:
	var wind := wind_amount()
	var act := act_amount()
	var metal := Color(0.62, 0.66, 0.74)
	var dark := Color(0.32, 0.34, 0.42)
	# Glühen unter der Scheibe, stärker beim Ausholen
	var glow := 0.35 + wind * 0.5 + (0.4 if beam_t > 0.0 else 0.0)
	_e(Vector2(0, 10), Vector2(20, 7), Color(0.6, 2.2, 0.9, glow))
	# Alien in der Kuppel: winkt beim Entführen mit beiden Armen
	var a := Vector2(0, -20)
	var wave := sin(anim_t * 14.0) * 0.5 if (act > 0.0 or beam_t > 0.0) else sin(anim_t * 2.0) * 0.15
	for side: float in [-1.0, 1.0]:
		var hand := a + Vector2(side * 13.0, -2.0 - absf(wave) * 10.0 + side * wave * 4.0)
		DrawUtil.line(self, a + Vector2(side * 5.0, 6), hand, _c(Color(0.35, 0.85, 0.35)), 3.0)
		_e(hand, Vector2(2.6, 2.6), Color(0.4, 0.95, 0.4))
	_e(a + Vector2(0, 8), Vector2(7, 6), Color(0.3, 0.75, 0.32))
	_head(a, sin(anim_t * 2.6) * 0.12 - wind * 0.15)
	DrawUtil.line(self, a + Vector2(-3, -9), a + Vector2(-6, -17), _c(Color(0.3, 0.75, 0.32)), 1.5)
	DrawUtil.line(self, a + Vector2(3, -9), a + Vector2(6, -17), _c(Color(0.3, 0.75, 0.32)), 1.5)
	DrawUtil.dot(self, a + Vector2(-6, -17), 2.2, _c(Color(2.2, 1.0, 1.4)))
	DrawUtil.dot(self, a + Vector2(6, -17), 2.2, _c(Color(2.2, 1.0, 1.4)))
	_e(a, Vector2(10, 11), Color(0.4, 0.95, 0.4))
	for ex: float in [-4.0, 4.5]:
		if blink_t > 0.0 or hit_t > 0.1:
			_eye(a + Vector2(ex, -1), 2.0, Color(0.02, 0.02, 0.04))
		else:
			_e(a + Vector2(ex, -1), Vector2(3.4, 4.6), Color(0.02, 0.02, 0.04), ex * 0.08)
			_e(a + Vector2(ex + 1.0, -3), Vector2(1.0, 1.2), Color(2.0, 2.0, 2.0))
	if act > 0.0 or beam_t > 0.0:
		_e(a + Vector2(0.5, 6), Vector2(2.4, 1.6 + absf(sin(anim_t * 12.0))), Color(0.1, 0.25, 0.1))
	else:
		DrawUtil.arc(self, a + Vector2(0.5, 4), 2.6, 0.4, 2.7, 6, _c(Color(0.1, 0.3, 0.1)), 1.2)
	_body()
	# Glaskuppel
	_e(Vector2(0, -16), Vector2(19, 18), Color(0.6, 0.85, 1.2, 0.28))
	DrawUtil.arc(self, Vector2(0, -16), 18.0, PI * 1.05, PI * 1.6, 8, Color(1.8, 1.9, 2.2, 0.6), 2.2)
	# Untertasse
	_e(Vector2(0, 2), Vector2(42, 12), dark)
	_e(Vector2(0, -1), Vector2(40, 10), metal)
	_e(Vector2(0, -4), Vector2(30, 5), metal.lightened(0.25))
	_e(Vector2(0, 7), Vector2(22, 5), dark.darkened(0.2))
	# laufende Lichter am Rand
	for i in 7:
		var u := (i - 3) / 3.0
		var on := fposmod(anim_t * 6.0 - i, 7.0) < 2.0
		var col: Color = [Color(2.4, 0.6, 0.6), Color(2.4, 2.0, 0.5), Color(0.6, 2.2, 0.8)][i % 3]
		DrawUtil.dot(self, Vector2(u * 34.0, 3.0 - (1.0 - u * u) * 1.5), 2.6 if on else 1.8, _c(col if on else col.darkened(0.6)))
	_draw_ufo_beam()


## Traktorstrahl bis zum hochgehobenen Turm (in Weltkoordinaten, nicht gekippt).
func _draw_ufo_beam() -> void:
	if beam_t <= 0.0 or not is_instance_valid(beam_target):
		return
	var top := base_xf * Vector2(0, 8)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var bottom := beam_target.global_position - global_position + Vector2(0, 10)
	var fade := minf(1.0, beam_t / 0.4)
	var dir := (bottom - top).normalized()
	var side := Vector2(-dir.y, dir.x)
	var pts := PackedVector2Array([top + side * 12.0, top - side * 12.0, bottom - side * 38.0, bottom + side * 38.0])
	DrawUtil.fill(self, pts, Color(0.5, 2.0, 0.8, 0.22 * fade))
	DrawUtil.fill(self, PackedVector2Array([top + side * 5.0, top - side * 5.0, bottom - side * 16.0, bottom + side * 16.0]), Color(0.8, 2.4, 1.0, 0.18 * fade))
	# Ringe wandern nach oben
	for k in 4:
		var u := fposmod(-anim_t * 1.4 + k / 4.0, 1.0)
		var c := bottom.lerp(top, u)
		var w := lerpf(36.0, 11.0, u)
		DrawUtil.disc(self, c, Vector2(w, w * 0.3), Color(0.8, 2.4, 1.0, 0.25 * fade * (1.0 - u)), dir.angle() + PI / 2.0)
	_body()
