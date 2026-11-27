class_name Maps
## Alle Karten: Weg (Eckpunkte), Bauplätze, Speedys Schlafplatz und Hintergrund.

const MAPS := {
	"garden": {
		"name": "MAP_GARDEN",
		"path": [Vector2(-220, 140), Vector2(250, 140), Vector2(250, 560), Vector2(560, 560),
			Vector2(560, 200), Vector2(880, 200), Vector2(880, 480), Vector2(1095, 480)],
		"spots": [Vector2(150, 230), Vector2(340, 300), Vector2(160, 420), Vector2(405, 470),
			Vector2(470, 330), Vector2(650, 110), Vector2(720, 300), Vector2(650, 430),
			Vector2(790, 380), Vector2(980, 300), Vector2(960, 590), Vector2(1000, 120)],
		"speedy": Vector2(1165, 462),
		"bed": "cushion",
		"script": "res://scripts/garden.gd",
		"particles": "fireflies",
		"clear": Color(0.14, 0.23, 0.16),
	},
	"living": {
		"name": "MAP_LIVING",
		"path": [Vector2(-220, 600), Vector2(300, 600), Vector2(300, 180), Vector2(700, 180),
			Vector2(700, 520), Vector2(1000, 520), Vector2(1000, 300), Vector2(1095, 300)],
		"spots": [Vector2(200, 500), Vector2(200, 300), Vector2(400, 300), Vector2(400, 480),
			Vector2(500, 90), Vector2(600, 330), Vector2(800, 330), Vector2(900, 410),
			Vector2(850, 620), Vector2(1100, 420), Vector2(1100, 170), Vector2(800, 90)],
		"speedy": Vector2(1165, 292),
		"bed": "basket",
		"script": "res://scripts/maps/living_room.gd",
		"particles": "dust",
		"clear": Color(0.24, 0.16, 0.1),
	},
	"office": {
		"name": "MAP_OFFICE",
		"path": [Vector2(-220, 180), Vector2(450, 180), Vector2(450, 600), Vector2(820, 600),
			Vector2(820, 180), Vector2(1080, 180), Vector2(1080, 420)],
		"spots": [Vector2(250, 90), Vector2(250, 280), Vector2(350, 420), Vector2(550, 300),
			Vector2(550, 500), Vector2(720, 300), Vector2(720, 500), Vector2(640, 690),
			Vector2(950, 90), Vector2(950, 280), Vector2(950, 520), Vector2(1180, 280)],
		"speedy": Vector2(1150, 480),
		"bed": "box",
		"script": "res://scripts/maps/office.gd",
		"particles": "dust",
		"clear": Color(0.17, 0.19, 0.24),
	},
	"bedroom": {
		"name": "MAP_BEDROOM",
		"path": [Vector2(-220, 400), Vector2(220, 400), Vector2(220, 620), Vector2(560, 620),
			Vector2(560, 140), Vector2(860, 140), Vector2(860, 470), Vector2(1080, 470)],
		"spots": [Vector2(120, 300), Vector2(120, 520), Vector2(330, 260), Vector2(330, 510),
			Vector2(450, 330), Vector2(650, 300), Vector2(760, 300), Vector2(680, 560),
			Vector2(960, 300), Vector2(960, 600), Vector2(1000, 140)],
		"speedy": Vector2(1165, 452),
		"bed": "pillow",
		"script": "res://scripts/maps/bedroom.gd",
		"particles": "moon",
		"clear": Color(0.16, 0.13, 0.2),
	},
	"city": {
		"name": "MAP_CITY",
		"path": [Vector2(-220, 300), Vector2(330, 300), Vector2(330, 600), Vector2(700, 600),
			Vector2(700, 120), Vector2(1000, 120), Vector2(1000, 420), Vector2(1095, 420)],
		"spots": [Vector2(150, 200), Vector2(150, 400), Vector2(240, 470), Vector2(430, 200),
			Vector2(450, 450), Vector2(565, 485), Vector2(600, 250), Vector2(820, 250),
			Vector2(860, 400), Vector2(580, 690), Vector2(1100, 250), Vector2(900, 560)],
		"speedy": Vector2(1165, 412),
		"bed": "box",
		"script": "res://scripts/maps/city.gd",
		"particles": "dust",
		"clear": Color(0.18, 0.18, 0.21),
		"music": "city",
	},
	"moon": {
		"name": "MAP_MOON",
		"path": [Vector2(-220, 520), Vector2(260, 520), Vector2(260, 150), Vector2(620, 150),
			Vector2(620, 560), Vector2(960, 560), Vector2(960, 260), Vector2(1095, 260)],
		"spots": [Vector2(130, 420), Vector2(130, 620), Vector2(370, 260), Vector2(370, 430),
			Vector2(500, 300), Vector2(500, 470), Vector2(750, 320), Vector2(800, 450),
			Vector2(760, 670), Vector2(1080, 420), Vector2(830, 140), Vector2(1080, 120)],
		"speedy": Vector2(1165, 245),
		"bed": "crater",
		"script": "res://scripts/maps/moon.gd",
		"particles": "stars",
		"clear": Color(0.3, 0.3, 0.34),
		"music": "moon",
		"space": true,
		"bosses": {"hard": ["ufo"]},
	},
	# Das Wohnzimmer in Weihnachtsstimmung
	"xmas": {
		"name": "MAP_XMAS",
		"path": [Vector2(-220, 600), Vector2(300, 600), Vector2(300, 180), Vector2(700, 180),
			Vector2(700, 520), Vector2(1000, 520), Vector2(1000, 300), Vector2(1095, 300)],
		"spots": [Vector2(200, 500), Vector2(200, 300), Vector2(400, 300), Vector2(400, 480),
			Vector2(500, 90), Vector2(600, 330), Vector2(800, 330), Vector2(900, 410),
			Vector2(850, 620), Vector2(1100, 420), Vector2(1100, 170), Vector2(800, 90)],
		"speedy": Vector2(1165, 292),
		"bed": "basket",
		"script": "res://scripts/maps/xmas_room.gd",
		"particles": "snow",
		"clear": Color(0.24, 0.16, 0.1),
		"music": "xmas",
		"xmas": true,
		"bosses": {"medium": ["santa"], "hard": ["krampus"]},
		"swap": {"duck": "reindeer", "terrier": "reindeer"},
		"keep_free": [Vector2(1165, 520), Vector2(1165, 620)],   # Christbaum (DJ-Pult nicht davor)
	},
	# Verschneiter Berg: alle tragen Schal
	"mountain": {
		"name": "MAP_MOUNTAIN",
		"path": [Vector2(-220, 560), Vector2(240, 560), Vector2(240, 140), Vector2(560, 140),
			Vector2(560, 600), Vector2(860, 600), Vector2(860, 330), Vector2(1095, 330)],
		"spots": [Vector2(130, 450), Vector2(130, 660), Vector2(350, 250), Vector2(350, 450),
			Vector2(460, 320), Vector2(460, 520), Vector2(700, 340), Vector2(700, 480),
			Vector2(700, 50), Vector2(980, 460), Vector2(980, 640), Vector2(1060, 190)],
		"speedy": Vector2(1165, 318),
		"bed": "sled",
		"script": "res://scripts/maps/mountain.gd",
		"particles": "snow",
		"clear": Color(0.6, 0.66, 0.8),
		"music": "mountain",
		"scarf": true,
		"bosses": {"medium": ["skier"], "hard": ["snowcat"]},
	},
	# Urzeit: Flugsaurier statt Krähen, der T-Rex als Endgegner
	"dino": {
		"name": "MAP_DINO",
		"path": [Vector2(-220, 200), Vector2(320, 200), Vector2(320, 560), Vector2(620, 560),
			Vector2(620, 140), Vector2(900, 140), Vector2(900, 560), Vector2(1095, 560)],
		"spots": [Vector2(180, 100), Vector2(180, 320), Vector2(430, 330), Vector2(430, 470),
			Vector2(520, 250), Vector2(760, 280), Vector2(760, 440), Vector2(760, 660),
			Vector2(1020, 300), Vector2(1020, 440), Vector2(470, 670), Vector2(760, 40)],
		"speedy": Vector2(1165, 545),
		"bed": "nest",
		"script": "res://scripts/maps/dino.gd",
		"particles": "embers",
		"clear": Color(0.27, 0.33, 0.17),
		"music": "dino",
		"bosses": {"hard": ["trex"]},
		"swap": {"crow": "ptero"},
	},
	# Klassenzimmer: hier unterrichtet die Italienischlehrerin
	"school": {
		"name": "MAP_SCHOOL",
		"path": [Vector2(-220, 380), Vector2(200, 380), Vector2(200, 130), Vector2(520, 130),
			Vector2(520, 600), Vector2(840, 600), Vector2(840, 250), Vector2(1095, 250)],
		"spots": [Vector2(100, 280), Vector2(100, 480), Vector2(310, 260), Vector2(400, 420),
			Vector2(640, 320), Vector2(640, 480), Vector2(740, 420), Vector2(960, 380),
			Vector2(960, 560), Vector2(1000, 130), Vector2(380, 690), Vector2(1000, 690)],
		"speedy": Vector2(1165, 240),
		"bed": "box",
		"script": "res://scripts/maps/classroom.gd",
		"particles": "dust",
		"clear": Color(0.3, 0.34, 0.3),
		"bosses": {"medium": ["teacher"]},
	},
	# Schweizer Alp im Sommer: Weiden, Chalet, Alphornbläser. Alle tragen ein Fähnchen.
	"alp": {
		"name": "MAP_ALP",
		"path": [Vector2(-220, 330), Vector2(210, 330), Vector2(210, 610), Vector2(520, 610),
			Vector2(520, 190), Vector2(830, 190), Vector2(830, 520), Vector2(1095, 520)],
		"spots": [Vector2(100, 230), Vector2(100, 440), Vector2(330, 280), Vector2(330, 480),
			Vector2(410, 690), Vector2(640, 300), Vector2(640, 470), Vector2(680, 90),
			Vector2(940, 300), Vector2(940, 620), Vector2(720, 610), Vector2(1020, 410)],
		"speedy": Vector2(1165, 505),
		"bed": "hay",
		"script": "res://scripts/maps/alp.gd",
		"particles": "pollen",
		"clear": Color(0.55, 0.78, 0.42),
		"music": "alp",
		"swiss": true,
		"bosses": {"hard": ["alphorn"]},
	},
	# Chinesischer Hof beim Frühlingsfest: rote Laternen, Kirschblüten, der Festdrache.
	"china": {
		"name": "MAP_CHINA",
		"path": [Vector2(-220, 560), Vector2(230, 560), Vector2(230, 170), Vector2(560, 170),
			Vector2(560, 590), Vector2(880, 590), Vector2(880, 270), Vector2(1095, 270)],
		"spots": [Vector2(120, 460), Vector2(120, 660), Vector2(340, 280), Vector2(340, 470),
			Vector2(400, 70), Vector2(450, 380), Vector2(670, 320), Vector2(670, 490),
			Vector2(720, 690), Vector2(990, 380), Vector2(760, 160), Vector2(1000, 160)],
		"speedy": Vector2(1165, 255),
		"bed": "silk",
		"script": "res://scripts/maps/china.gd",
		"particles": "petals",
		"clear": Color(0.36, 0.2, 0.16),
		"music": "china",
		"lantern": true,
		"bosses": {"hard": ["dragon"]},
		"swap": {"bear": "panda"},
	},
	# Rockkonzert: Bühne, Lautsprechertürme, Scheinwerfer. Alle sind wie Rockstars geschminkt.
	"rock": {
		"name": "MAP_ROCK",
		"path": [Vector2(-220, 200), Vector2(300, 200), Vector2(300, 580), Vector2(620, 580),
			Vector2(620, 180), Vector2(900, 180), Vector2(900, 470), Vector2(1095, 470)],
		"spots": [Vector2(160, 100), Vector2(170, 320), Vector2(190, 470), Vector2(410, 300),
			Vector2(420, 470), Vector2(510, 80), Vector2(500, 690), Vector2(730, 330),
			Vector2(730, 480), Vector2(760, 70), Vector2(1010, 330), Vector2(1000, 580)],
		"speedy": Vector2(1165, 455),
		"bed": "amp",
		"script": "res://scripts/maps/rock.gd",
		"particles": "confetti",
		"clear": Color(0.1, 0.08, 0.14),
		"music": "rock",
		"facepaint": true,
		"rock": true,
		"bosses": {"medium": ["guitarist"], "hard": ["drummer"]},
	},
	# Meeresgrund mit versunkenem Ozeandampfer. Fische statt Vögel, alle mit Taucherhaube,
	# alles klingt wie unter Wasser.
	"ocean": {
		"name": "MAP_OCEAN",
		"path": [Vector2(-220, 420), Vector2(240, 420), Vector2(240, 150), Vector2(560, 150),
			Vector2(560, 600), Vector2(880, 600), Vector2(880, 300), Vector2(1095, 300)],
		"spots": [Vector2(120, 310), Vector2(350, 260), Vector2(350, 440), Vector2(410, 50),
			Vector2(460, 560), Vector2(670, 280), Vector2(670, 470), Vector2(720, 700),
			Vector2(770, 190), Vector2(990, 410), Vector2(1000, 180), Vector2(990, 600)],
		"speedy": Vector2(1165, 285),
		"bed": "shell",
		"script": "res://scripts/maps/ocean.gd",
		"particles": "bubbles",
		"clear": Color(0.05, 0.22, 0.32),
		"music": "ocean",
		"diving": true,
		"bosses": {"medium": ["shark"], "hard": ["whale"]},
		"swap": {"crow": "clownfish", "bat": "clownfish", "ptero": "clownfish", "duck": "parrotfish",
			"bees": "parrotfish", "owl": "angler", "cloud": "angler"},
	},
	# Irland: grüne Hügel, Steinmauern, Burgruine, Regenbogen mit Goldtopf. Grüne Hüte für alle.
	"ireland": {
		"name": "MAP_IRELAND",
		"path": [Vector2(-220, 300), Vector2(260, 300), Vector2(260, 620), Vector2(600, 620),
			Vector2(600, 170), Vector2(900, 170), Vector2(900, 500), Vector2(1095, 500)],
		"spots": [Vector2(130, 200), Vector2(140, 400), Vector2(160, 520), Vector2(370, 380),
			Vector2(370, 530), Vector2(480, 720), Vector2(480, 260), Vector2(720, 280),
			Vector2(720, 460), Vector2(750, 70), Vector2(1000, 300), Vector2(1000, 620)],
		"speedy": Vector2(1165, 485),
		"bed": "gold",
		"script": "res://scripts/maps/ireland.gd",
		"particles": "mist",
		"clear": Color(0.45, 0.68, 0.38),
		"music": "ireland",
		"irish": true,
		"bosses": {"medium": ["gnome"], "hard": ["horseman"]},
	},
}

const ORDER := ["garden", "living", "office", "bedroom", "city", "moon", "xmas", "mountain", "dino", "school", "alp", "china", "rock", "ocean", "ireland"]


static func get_map(id: String) -> Dictionary:
	return MAPS.get(id, MAPS["garden"])


static func random_id() -> String:
	return ORDER.pick_random()


static func next_id(id: String, step: int) -> String:
	var i := maxi(0, ORDER.find(id))
	return ORDER[posmod(i + step, ORDER.size())]


## Weg als Kurve mit abgerundeten Ecken.
static func build_curve(points: Array) -> Curve2D:
	var c := Curve2D.new()
	var r := 60.0
	c.add_point(points[0])
	for i in range(1, points.size() - 1):
		var p: Vector2 = points[i]
		var prev: Vector2 = points[i - 1]
		var next: Vector2 = points[i + 1]
		var din := (p - prev).normalized()
		var dout := (next - p).normalized()
		c.add_point(p - din * r, Vector2.ZERO, din * r * 0.55)
		c.add_point(p + dout * r, -dout * r * 0.55, Vector2.ZERO)
	c.add_point(points[points.size() - 1])
	return c
