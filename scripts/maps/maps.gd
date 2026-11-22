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
	},
	# Sonderkarte, die es nur im Dezember gibt: das Wohnzimmer in Weihnachtsstimmung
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
		"keep_free": [Vector2(1165, 520), Vector2(1165, 620)],   # Christbaum (DJ-Pult nicht davor)
	},
}

const ORDER := ["garden", "living", "office", "bedroom", "city", "moon"]


static func get_map(id: String) -> Dictionary:
	return MAPS.get(id, MAPS["garden"])


## Im Dezember gibt es zusätzlich die Weihnachtsstube (SN_MONTH=12 zum Testen).
static func is_december() -> bool:
	var month := int(OS.get_environment("SN_MONTH")) if OS.get_environment("SN_MONTH") != "" \
		else int(Time.get_date_dict_from_system()["month"])
	return month == 12


static func available() -> Array:
	return ORDER + ["xmas"] if is_december() else ORDER


static func random_id() -> String:
	return available().pick_random()


static func next_id(id: String, step: int) -> String:
	var list := available()
	var i := list.find(id)
	if i < 0:
		i = 0
	return list[posmod(i + step, list.size())]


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
