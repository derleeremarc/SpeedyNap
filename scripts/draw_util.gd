class_name DrawUtil
## Kleine Helfer zum Zeichnen von Formen per Code.

const DISC_SIZE := 64
const DISC_MARGIN := 2.0
## Viereck, auf dem die Kreistextur liegt (etwas grösser als der Kreis, wegen des weichen Rands)
const DISC_OUT := DISC_SIZE * 0.5 / (DISC_SIZE * 0.5 - DISC_MARGIN)
const DISC_UV: PackedVector2Array = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
const DISC_QUAD: PackedVector2Array = [Vector2(-DISC_OUT, -DISC_OUT), Vector2(DISC_OUT, -DISC_OUT),
	Vector2(DISC_OUT, DISC_OUT), Vector2(-DISC_OUT, DISC_OUT)]

## UV in der Mitte der Kreistextur (volles Weiss) bzw. ein Schnitt quer durch die Mitte (Strich mit weichem Rand)
const SOLID_UV: PackedVector2Array = [Vector2(0.5, 0.5), Vector2(0.5, 0.5), Vector2(0.5, 0.5), Vector2(0.5, 0.5)]
const LINE_UV: PackedVector2Array = [Vector2(0.5, 0), Vector2(0.5, 0), Vector2(0.5, 1), Vector2(0.5, 1)]

static var _disc_tex: ImageTexture


## Gefüllte Ellipse als Viereck mit Kreistextur: rund 30-mal schneller als ein Vieleck.
## Für Figuren, die jedes Bild neu gezeichnet werden. Deren Knoten brauchen
## texture_filter = LINEAR_WITH_MIPMAPS, damit auch kleine Punkte glatt bleiben.
static func disc(ci: CanvasItem, c: Vector2, r: Vector2, col: Color, rot: float = 0.0) -> void:
	ci.draw_primitive(Transform2D(rot, r, 0.0, c) * DISC_QUAD, PackedColorArray([col]), DISC_UV, _texture())


static func _texture() -> ImageTexture:
	if _disc_tex == null:
		_disc_tex = _make_disc()
	return _disc_tex


static func dot(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	disc(ci, c, Vector2(r, r), col)


## Gefülltes Vieleck; Dreiecke und gewölbte Vierecke gehen auf dem schnellen Weg.
static func fill(ci: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	# Alles als texturiertes Viereck: so landet eine ganze Figur in einem einzigen Zeichen-Stapel
	var n := pts.size()
	if n == 4:
		# Vierecke immer ohne Triangulierung (schlagende Flügel dürfen sich überkreuzen):
		# geteilt wird an einer einspringenden Ecke, falls es eine gibt
		var area := (pts[2] - pts[0]).cross(pts[3] - pts[1])
		var start := 0
		for k in 4:
			if (pts[k] - pts[(k + 3) % 4]).cross(pts[(k + 1) % 4] - pts[k]) * area < 0.0:
				start = k
				break
		var q := PackedVector2Array([pts[start], pts[(start + 1) % 4], pts[(start + 2) % 4], pts[(start + 3) % 4]])
		ci.draw_primitive(q, PackedColorArray([col]), SOLID_UV, _texture())
		return
	var turn := 0.0
	for i in n:
		var z := (pts[(i + 1) % n] - pts[i]).cross(pts[(i + 2) % n] - pts[(i + 1) % n])
		if z * turn < 0.0:
			ci.draw_colored_polygon(pts, col)   # eingebuchtet
			return
		if z != 0.0:
			turn = z
	var cols := PackedColorArray([col])
	var i := 1
	while i < n - 1:
		var quad := PackedVector2Array([pts[0], pts[i], pts[i + 1], pts[mini(i + 2, n - 1)]])
		ci.draw_primitive(quad, cols, SOLID_UV, _texture())
		i += 2


static func line(ci: CanvasItem, a: Vector2, b: Vector2, col: Color, width: float = 1.5) -> void:
	var side := (b - a).normalized().orthogonal() * (width * 0.5 * DISC_OUT + 0.15)
	ci.draw_primitive(PackedVector2Array([a + side, b + side, b - side, a - side]), PackedColorArray([col]), LINE_UV, _texture())


static func box(ci: CanvasItem, r: Rect2, col: Color) -> void:
	var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	ci.draw_primitive(pts, PackedColorArray([col]), SOLID_UV, _texture())


## Linienzug aus einzelnen Strichen (viel schneller als draw_polyline), runde Gelenke.
static func stroke(ci: CanvasItem, pts: PackedVector2Array, col: Color, width: float) -> void:
	for i in pts.size() - 1:
		line(ci, pts[i], pts[i + 1], col, width)
	if width >= 3.0:
		for i in range(1, pts.size() - 1):
			dot(ci, pts[i], width * 0.5, col)


## Bogen oder Kreislinie aus wenigen Strichen.
static func arc(ci: CanvasItem, c: Vector2, r: float, from: float, to: float, steps: int, col: Color, width: float) -> void:
	var n := clampi(steps - 1, 3, 64)
	var last := c + Vector2.from_angle(from) * r
	for i in n:
		var p := c + Vector2.from_angle(lerpf(from, to, float(i + 1) / n)) * r
		line(ci, last, p, col, width)
		last = p


static func _make_disc() -> ImageTexture:
	var img := Image.create(DISC_SIZE, DISC_SIZE, false, Image.FORMAT_RGBA8)
	var mid := DISC_SIZE * 0.5
	var r := mid - DISC_MARGIN
	for y in DISC_SIZE:
		for x in DISC_SIZE:
			var dist := Vector2(x + 0.5 - mid, y + 0.5 - mid).length()
			img.set_pixel(x, y, Color(1, 1, 1, clampf(r - dist + 0.5, 0.0, 1.0)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func ellipse(center: Vector2, radius: Vector2, rot: float = 0.0, segments: int = 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segments:
		var a := TAU * float(i) / float(segments)
		pts.append(center + Vector2(cos(a) * radius.x, sin(a) * radius.y).rotated(rot))
	return pts


static func closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out := pts.duplicate()
	if pts.size() > 0:
		out.append(pts[0])
	return out


## Kopfbedeckung je nach Karte: Weltraumhaube auf dem Mond, Nikolausmütze an Weihnachten,
## Schal am Berg, Schweizerfähnchen auf der Alp, rote Laterne in China.
## front: Kopf von vorne gezeichnet (Speedy, DJ) - Brillen sitzen dann auf beiden Augen.
static func headwear(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0, front: bool = false) -> void:
	if Game.space:
		helmet(ci, c, r)
	elif Game.xmas:
		santa_hat(ci, c, r, swing)
	elif Game.scarf:
		scarf(ci, c, r, swing)
	elif Game.swiss:
		swiss_flag(ci, c, r, swing)
	elif Game.facepaint:
		rock_look(ci, c, r, swing)
	elif Game.diving:
		diving_helmet(ci, c, r)
	elif Game.irish:
		irish_hat(ci, c, r, swing)
	elif Game.tyrolean:
		tyrolean_hat(ci, c, r, swing)
	elif Game.pirate_hat:
		tricorn(ci, c, r, swing)
	elif Game.musketeer:
		musketeer_hat(ci, c, r, swing)
	elif Game.dream:
		nightcap(ci, c, r, swing)
	elif Game.beach:
		bucket_hat(ci, c, r, swing)
		if front:
			sunglasses_front(ci, c, r)
		else:
			sunglasses(ci, c, r)
	elif Game.glacier:
		beanie(ci, c, r, swing)
	elif Game.gym:
		headband(ci, c, r)
	elif Game.retro:
		if front:
			visor_front(ci, c, r)
		else:
			visor(ci, c, r)
	elif Game.carnival:
		feather_crown(ci, c, r, swing)
	elif Game.lantern:
		var tip := c + Vector2(r.x * 1.05, -r.y * 1.55)
		line(ci, c + Vector2(r.x * 0.35, -r.y * 0.75), tip, Color(0.45, 0.3, 0.16), maxf(1.5, r.x * 0.12))
		paper_lantern(ci, tip, clampf(r.x / 15.0, 0.5, 1.6), swing * 0.8)


## Rockkonzert: lange schwarze Perücke (die Strähnen hängen nach hinten und schwingen mit)
## und ein schwarzes Bandana mit weissen Tupfen, hinten geknotet.
static func rock_look(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var hair := Color(0.06, 0.05, 0.07)
	var shine := Color(0.22, 0.2, 0.28)
	# lange Strähnen hinten
	for k in 5:
		var x := c.x - r.x * (0.75 - k * 0.15)
		var top := Vector2(x, c.y - r.y * 0.55)
		var bottom := Vector2(x - r.x * 0.25 + swing * r.x * 0.6, c.y + r.y * (1.25 + (k % 2) * 0.2))
		line(ci, top, bottom, hair, maxf(2.5, r.x * 0.32))
	line(ci, Vector2(c.x - r.x * 0.5, c.y - r.y * 0.3), Vector2(c.x - r.x * 0.62 + swing * r.x * 0.4, c.y + r.y * 0.9), shine, maxf(1.0, r.x * 0.08))
	# Haarkappe oben (lässt das Gesicht frei)
	disc(ci, c + Vector2(-r.x * 0.08, -r.y * 0.66), Vector2(r.x * 0.95, r.y * 0.4), hair)
	# Bandana über der Stirn, hinten geknotet mit flatternden Enden
	var band := maxf(2.5, r.y * 0.26)
	var a := c + Vector2(-r.x * 0.9, -r.y * 0.52)
	var b := c + Vector2(r.x * 0.8, -r.y * 0.62)
	line(ci, a, b, Color(0.08, 0.08, 0.1), band)
	for k in 4:
		dot(ci, a.lerp(b, 0.2 + k * 0.2), maxf(0.8, band * 0.16), Color(0.95, 0.95, 0.95))
	dot(ci, a, band * 0.55, Color(0.08, 0.08, 0.1))
	for k in 2:
		var tail := a + Vector2(-r.x * 0.45, r.y * (0.15 + k * 0.25)).rotated(swing * 0.8 + k * 0.2)
		line(ci, a, tail, Color(0.08, 0.08, 0.1), band * 0.7)


## Grüner Zylinder mit schwarzem Band, goldener Schnalle und einem Kleeblatt.
static func irish_hat(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var green := Color(0.12, 0.55, 0.22)
	var base := c + Vector2(-r.x * 0.05, -r.y * 0.55)
	var tilt := Vector2(r.x * 0.1 + swing * r.x * 0.1, 0)
	disc(ci, base, Vector2(r.x * 0.95, r.y * 0.2), green.darkened(0.25))
	fill(ci, PackedVector2Array([base + Vector2(-r.x * 0.55, 0), base + Vector2(r.x * 0.55, 0),
		base + Vector2(r.x * 0.45, -r.y * 0.95) + tilt, base + Vector2(-r.x * 0.45, -r.y * 0.95) + tilt]), green)
	disc(ci, base + Vector2(0, -r.y * 0.95) + tilt, Vector2(r.x * 0.45, r.y * 0.12), green.lightened(0.15))
	line(ci, base + Vector2(-r.x * 0.54, -r.y * 0.2), base + Vector2(r.x * 0.54, -r.y * 0.2) + tilt * 0.2, Color(0.08, 0.08, 0.08), maxf(2.0, r.y * 0.22))
	var buckle := base + Vector2(r.x * 0.05, -r.y * 0.2)
	box(ci, Rect2(buckle - Vector2(r.x * 0.14, r.y * 0.13), Vector2(r.x * 0.28, r.y * 0.26)), Color(1.5, 1.15, 0.35))
	box(ci, Rect2(buckle - Vector2(r.x * 0.07, r.y * 0.06), Vector2(r.x * 0.14, r.y * 0.12)), Color(0.08, 0.08, 0.08))
	var leaf := base + Vector2(-r.x * 0.38, -r.y * 0.55) + tilt * 0.5
	for k in 3:
		dot(ci, leaf + Vector2.from_angle(-PI / 2.0 + k * TAU / 3.0) * r.x * 0.1, maxf(1.5, r.x * 0.1), Color(0.35, 1.1, 0.35))


## Oktoberfest: grüner Filzhut mit rot-weisser Kordel, hinten ein Gamsbart, der mitwippt.
static func tyrolean_hat(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var felt := Color(0.24, 0.4, 0.22)
	var base := c + Vector2(-r.x * 0.05, -r.y * 0.58)
	# Gamsbart hinter dem Hut
	var root := base + Vector2(-r.x * 0.45, -r.y * 0.25)
	for k in 9:
		var a := -PI / 2.0 - 0.75 + k * 0.17 + swing * 0.7
		var tip := root + Vector2.from_angle(a) * r.y * (0.85 + 0.18 * sin(k * 1.9))
		line(ci, root, tip, Color(0.3, 0.24, 0.18).lerp(Color(0.92, 0.88, 0.78), k / 8.0), maxf(1.0, r.x * 0.08))
	disc(ci, base, Vector2(r.x * 1.0, r.y * 0.22), felt.darkened(0.25))   # Krempe
	fill(ci, PackedVector2Array([base + Vector2(-r.x * 0.58, 0), base + Vector2(r.x * 0.58, 0),
		base + Vector2(r.x * 0.42, -r.y * 0.72), base + Vector2(0.0, -r.y * 0.62), base + Vector2(-r.x * 0.42, -r.y * 0.76)]), felt)
	disc(ci, base + Vector2(0, -r.y * 0.68), Vector2(r.x * 0.44, r.y * 0.1), felt.lightened(0.1))
	line(ci, base + Vector2(-r.x * 0.57, -r.y * 0.16), base + Vector2(r.x * 0.57, -r.y * 0.16), Color(0.8, 0.14, 0.12), maxf(1.5, r.y * 0.15))
	for k in 4:
		dot(ci, base + Vector2(-r.x * 0.45 + k * r.x * 0.3, -r.y * 0.16), maxf(0.7, r.y * 0.05), Color(1.0, 1.0, 1.0))
	# kleine Feder vorne
	var f0 := base + Vector2(r.x * 0.38, -r.y * 0.2)
	line(ci, f0, f0 + Vector2(r.x * 0.35 + swing * r.x * 0.2, -r.y * 0.6), Color(0.95, 0.93, 0.88), maxf(1.2, r.x * 0.09))


## Piratenschiff: schwarzer Dreispitz mit goldenem Rand und kleinem Totenkopf.
static func tricorn(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var black := Color(0.08, 0.07, 0.09)
	var gold := Color(1.4, 1.05, 0.35)
	var tilt := swing * 0.15
	disc(ci, c + Vector2(0, -r.y * 0.85), Vector2(r.x * 0.6, r.y * 0.42), black.lightened(0.06), tilt)   # Kopfteil
	var pts := PackedVector2Array()
	for p: Vector2 in [Vector2(-1.15, -0.98), Vector2(-0.6, -0.52), Vector2(0.0, -0.4), Vector2(0.6, -0.52),
			Vector2(1.15, -0.98), Vector2(0.55, -0.76), Vector2(0.0, -0.7), Vector2(-0.55, -0.76)]:
		pts.append(c + Vector2(p.x * r.x, p.y * r.y).rotated(tilt))
	fill(ci, pts, black)
	stroke(ci, PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[4]]), gold, maxf(1.0, r.y * 0.08))
	var skull := c + Vector2(0, -r.y * 0.62).rotated(tilt)
	dot(ci, skull, maxf(1.5, r.x * 0.15), Color(1.0, 1.0, 0.98))
	dot(ci, skull + Vector2(-r.x * 0.05, -r.y * 0.01), maxf(0.5, r.x * 0.04), black)
	dot(ci, skull + Vector2(r.x * 0.05, -r.y * 0.01), maxf(0.5, r.x * 0.04), black)


const BUCKET_COLORS := [Color(0.98, 0.9, 0.7), Color(0.4, 0.75, 0.95), Color(1.0, 0.55, 0.45), Color(0.55, 0.85, 0.55), Color(1.0, 0.85, 0.3)]

## Strand: Bucket Cap (Fischerhut) mit schräger Krempe und Hutband.
static func bucket_hat(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var col: Color = BUCKET_COLORS[ci.get_instance_id() % BUCKET_COLORS.size()]
	var band := c + Vector2(0, -r.y * 0.5)
	var tilt := swing * 0.12
	fill(ci, PackedVector2Array([band + Vector2(-r.x * 1.05, r.y * 0.22).rotated(tilt), band + Vector2(r.x * 1.05, r.y * 0.22).rotated(tilt),
		band + Vector2(r.x * 0.62, 0).rotated(tilt), band + Vector2(-r.x * 0.62, 0).rotated(tilt)]), col.darkened(0.15))
	fill(ci, PackedVector2Array([band + Vector2(-r.x * 0.64, 0).rotated(tilt), band + Vector2(r.x * 0.64, 0).rotated(tilt),
		band + Vector2(r.x * 0.5, -r.y * 0.62).rotated(tilt), band + Vector2(-r.x * 0.5, -r.y * 0.62).rotated(tilt)]), col)
	disc(ci, band + Vector2(0, -r.y * 0.62).rotated(tilt), Vector2(r.x * 0.5, r.y * 0.12), col.lightened(0.12), tilt)
	line(ci, band + Vector2(-r.x * 0.62, -r.y * 0.12).rotated(tilt), band + Vector2(r.x * 0.62, -r.y * 0.12).rotated(tilt), col.darkened(0.45), maxf(1.5, r.y * 0.14))


## Strand: Sonnenbrille (vorderes Glas gross, hinteres kleiner), mit Glanzpunkt.
static func sunglasses(ci: CanvasItem, c: Vector2, r: Vector2) -> void:
	var frame := Color(0.08, 0.08, 0.1)
	var front := c + Vector2(r.x * 0.45, -r.y * 0.12)
	var back := c + Vector2(r.x * 0.0, -r.y * 0.14)
	line(ci, back + Vector2(-r.x * 0.15, -r.y * 0.04), c + Vector2(-r.x * 0.75, -r.y * 0.3), frame, maxf(1.0, r.y * 0.07))
	line(ci, back, front, frame, maxf(1.0, r.y * 0.08))
	disc(ci, back, Vector2(r.x * 0.2, r.y * 0.16), frame)
	disc(ci, front, Vector2(r.x * 0.27, r.y * 0.19), frame)
	disc(ci, front + Vector2(-r.x * 0.08, -r.y * 0.06), Vector2(r.x * 0.08, r.y * 0.05), Color(0.9, 0.9, 1.1, 0.8))


const BEANIE_COLORS := [Color(0.85, 0.15, 0.2), Color(0.2, 0.4, 0.85), Color(0.95, 0.75, 0.2), Color(0.2, 0.6, 0.35), Color(0.9, 0.45, 0.15), Color(0.6, 0.3, 0.7)]

## Gletscher: dicke Strickmütze mit Rippen, umgeschlagenem Rand und grossem Bommel.
static func beanie(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var col: Color = BEANIE_COLORS[ci.get_instance_id() % BEANIE_COLORS.size()]
	var top := c + Vector2(0, -r.y * 0.8)
	disc(ci, top, Vector2(r.x * 0.88, r.y * 0.58), col)
	for k in 5:
		var x := (k - 2) * r.x * 0.3
		line(ci, top + Vector2(x * 0.75, -r.y * 0.45), top + Vector2(x, r.y * 0.35), col.darkened(0.2), maxf(1.0, r.x * 0.07))
	disc(ci, c + Vector2(0, -r.y * 0.45), Vector2(r.x * 0.96, r.y * 0.22), col.lightened(0.18))
	line(ci, c + Vector2(-r.x * 0.9, -r.y * 0.45), c + Vector2(r.x * 0.9, -r.y * 0.45), Color(0.97, 0.96, 0.94), maxf(1.0, r.y * 0.08))
	var bob := c + Vector2(swing * r.x * 0.7, -r.y * 1.42)
	dot(ci, bob, maxf(2.5, r.x * 0.32), Color(0.95, 0.94, 0.92))
	dot(ci, bob + Vector2(-r.x * 0.1, -r.x * 0.1), maxf(1.2, r.x * 0.14), Color(1.1, 1.1, 1.1))


const HEADBAND_COLORS := [[Color(0.95, 0.95, 0.95), Color(0.85, 0.15, 0.2)], [Color(0.2, 0.35, 0.85), Color(0.97, 0.97, 0.97)],
	[Color(0.95, 0.2, 0.25), Color(0.97, 0.97, 0.97)], [Color(0.1, 0.1, 0.12), Color(0.95, 0.75, 0.15)], [Color(0.3, 0.8, 0.5), Color(0.97, 0.97, 0.97)]]

## Gym: Frottee-Stirnband mit Streifen, quer über die Stirn, hinten etwas tiefer.
static func headband(ci: CanvasItem, c: Vector2, r: Vector2) -> void:
	var cols: Array = HEADBAND_COLORS[ci.get_instance_id() % HEADBAND_COLORS.size()]
	var w := maxf(3.0, r.y * 0.3)
	var pts := PackedVector2Array()
	for i in 9:
		var a := lerpf(PI * 0.98, PI * 2.02, i / 8.0)
		pts.append(c + Vector2(cos(a) * r.x * 0.98, -r.y * 0.42 + sin(a) * r.y * 0.16 + (1.0 - i / 8.0) * r.y * 0.12))
	stroke(ci, pts, cols[0], w)
	stroke(ci, pts, cols[1], w * 0.3)
	# Frottee-Noppen
	for i in [1, 3, 5, 7]:
		dot(ci, pts[i] + Vector2(0, -w * 0.3), maxf(0.6, w * 0.1), cols[0].darkened(0.15))


const VISOR_COLORS := [[Color(2.2, 0.4, 1.6, 0.85), Color(0.4, 1.8, 2.4, 0.85)], [Color(2.4, 1.6, 0.3, 0.85), Color(2.2, 0.4, 0.8, 0.85)],
	[Color(0.4, 2.2, 1.0, 0.85), Color(0.3, 0.9, 2.4, 0.85)], [Color(0.4, 1.8, 2.4, 0.85), Color(1.6, 0.5, 2.4, 0.85)]]

## 80er: bunte Visor-Brille, ein durchgehendes Glas über beide Augen, oben und unten
## zweifarbig, mit weissem Glanzstreifen.
static func visor(ci: CanvasItem, c: Vector2, r: Vector2) -> void:
	var cols: Array = VISOR_COLORS[ci.get_instance_id() % VISOR_COLORS.size()]
	var y := c.y - r.y * 0.14
	var back := c.x - r.x * 0.8
	var front := c.x + r.x * 0.98
	var h := maxf(3.0, r.y * 0.34)
	line(ci, Vector2(back, y - h * 0.2), Vector2(c.x - r.x * 0.1, y), Color(0.1, 0.1, 0.12), maxf(1.0, r.y * 0.08))
	fill(ci, PackedVector2Array([Vector2(c.x - r.x * 0.15, y - h * 0.5), Vector2(front, y - h * 0.62), Vector2(front + r.x * 0.06, y),
		Vector2(c.x - r.x * 0.15, y)]), cols[0])
	fill(ci, PackedVector2Array([Vector2(c.x - r.x * 0.15, y), Vector2(front + r.x * 0.06, y), Vector2(front - r.x * 0.04, y + h * 0.55),
		Vector2(c.x - r.x * 0.1, y + h * 0.45)]), cols[1])
	line(ci, Vector2(c.x - r.x * 0.15, y - h * 0.5), Vector2(front, y - h * 0.62), Color(0.1, 0.1, 0.12), maxf(1.0, r.y * 0.06))
	line(ci, Vector2(c.x + r.x * 0.25, y - h * 0.3), Vector2(c.x + r.x * 0.7, y - h * 0.38), Color(2.2, 2.2, 2.4, 0.7), maxf(1.0, r.y * 0.06))


## Sonnenbrille von vorne: zwei Gläser auf den Augen, Steg dazwischen.
static func sunglasses_front(ci: CanvasItem, c: Vector2, r: Vector2) -> void:
	# heller Rahmen, damit die Brille auch auf schwarzem Fell zu sehen ist
	var frame: Color = BUCKET_COLORS[(ci.get_instance_id() + 2) % BUCKET_COLORS.size()].lightened(0.2)
	var lens := Color(0.12, 0.16, 0.3)
	var y := c.y + r.y * 0.1
	var w := maxf(1.2, r.y * 0.07)
	line(ci, Vector2(c.x - r.x * 0.5, y - r.y * 0.04), Vector2(c.x - r.x * 0.75, y - r.y * 0.14), frame, w)
	line(ci, Vector2(c.x + r.x * 0.5, y - r.y * 0.04), Vector2(c.x + r.x * 0.75, y - r.y * 0.14), frame, w)
	line(ci, Vector2(c.x - r.x * 0.1, y - r.y * 0.04), Vector2(c.x + r.x * 0.1, y - r.y * 0.04), frame, w * 1.3)
	for side: float in [-1.0, 1.0]:
		var e := Vector2(c.x + side * r.x * 0.28, y)
		disc(ci, e, Vector2(r.x * 0.23, r.y * 0.18), frame)
		disc(ci, e, Vector2(r.x * 0.18, r.y * 0.13), lens)
		disc(ci, e + Vector2(0, r.y * 0.05), Vector2(r.x * 0.15, r.y * 0.06), lens.lightened(0.15))
		disc(ci, e + Vector2(-r.x * 0.07, -r.y * 0.05), Vector2(r.x * 0.05, r.y * 0.03), Color(1.4, 1.4, 1.6, 0.85))


## Visor von vorne: ein breites zweifarbiges Glas über beiden Augen.
static func visor_front(ci: CanvasItem, c: Vector2, r: Vector2) -> void:
	var cols: Array = VISOR_COLORS[ci.get_instance_id() % VISOR_COLORS.size()]
	var y := c.y + r.y * 0.1
	var hw := r.x * 0.62
	var h := maxf(3.0, r.y * 0.3)
	var frame := Color(0.1, 0.1, 0.12)
	line(ci, Vector2(c.x - hw, y - h * 0.3), Vector2(c.x - r.x * 0.8, y - h * 0.6), frame, maxf(1.0, r.y * 0.06))
	line(ci, Vector2(c.x + hw, y - h * 0.3), Vector2(c.x + r.x * 0.8, y - h * 0.6), frame, maxf(1.0, r.y * 0.06))
	fill(ci, PackedVector2Array([Vector2(c.x - hw, y - h * 0.55), Vector2(c.x + hw, y - h * 0.55), Vector2(c.x + hw, y), Vector2(c.x - hw, y)]), cols[0])
	fill(ci, PackedVector2Array([Vector2(c.x - hw, y), Vector2(c.x + hw, y), Vector2(c.x + hw * 0.9, y + h * 0.5),
		Vector2(c.x + r.x * 0.08, y + h * 0.3), Vector2(c.x - r.x * 0.08, y + h * 0.3), Vector2(c.x - hw * 0.9, y + h * 0.5)]), cols[1])
	line(ci, Vector2(c.x - hw, y - h * 0.55), Vector2(c.x + hw, y - h * 0.55), frame, maxf(1.0, r.y * 0.06))
	line(ci, Vector2(c.x - hw * 0.6, y - h * 0.32), Vector2(c.x - hw * 0.1, y - h * 0.32), Color(2.2, 2.2, 2.4, 0.7), maxf(1.0, r.y * 0.05))


const FEATHER_COLORS := [Color(0.1, 0.7, 0.35), Color(1.0, 0.82, 0.1), Color(0.95, 0.25, 0.4), Color(0.2, 0.45, 0.95), Color(0.95, 0.5, 0.15), Color(0.75, 0.3, 0.85)]

## Karneval: Stirnband mit Pailletten und einem Fächer bunter Federn, die mitwippen.
static func feather_crown(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var start := ci.get_instance_id() % FEATHER_COLORS.size()
	var base := c + Vector2(0, -r.y * 0.62)
	for k in 5:
		var a := -PI * 0.5 + (k - 2) * 0.32 + swing * 0.25
		var flen := r.y * (1.15 - absf(k - 2) * 0.14)
		var tip := base + Vector2.from_angle(a) * flen
		var n := Vector2.from_angle(a).orthogonal() * r.x * 0.17
		var col: Color = FEATHER_COLORS[(start + k) % FEATHER_COLORS.size()]
		fill(ci, PackedVector2Array([base, base.lerp(tip, 0.55) + n, tip, base.lerp(tip, 0.55) - n]), col)
		line(ci, base, tip, col.darkened(0.35), maxf(0.8, r.x * 0.04))
		dot(ci, base.lerp(tip, 0.75), maxf(1.0, r.x * 0.07), col.lightened(0.4))
	# Stirnband mit Pailletten
	var band := maxf(2.5, r.y * 0.2)
	line(ci, c + Vector2(-r.x * 0.92, -r.y * 0.48), c + Vector2(r.x * 0.92, -r.y * 0.48), Color(1.5, 1.2, 0.35), band)
	for k in 5:
		dot(ci, c + Vector2(-r.x * 0.7 + k * r.x * 0.35, -r.y * 0.48), maxf(0.8, band * 0.28), [Color(2.2, 0.5, 1.0), Color(0.5, 1.8, 2.2), Color(2.2, 2.2, 2.2)][k % 3])
	dot(ci, base, maxf(1.5, r.x * 0.13), Color(1.6, 1.3, 0.4))


const NIGHTCAP_COLORS := [Color(0.4, 0.55, 1.0), Color(1.0, 0.55, 0.75), Color(0.5, 0.85, 0.6), Color(0.75, 0.55, 1.0), Color(1.0, 0.8, 0.4)]

## Traumland: lange Zipfel-Schlafmütze mit Bommel, der Zipfel hängt nach hinten und schwingt.
static func nightcap(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0, col: Color = Color(0, 0, 0, 0)) -> void:
	if col.a <= 0.0:
		col = NIGHTCAP_COLORS[ci.get_instance_id() % NIGHTCAP_COLORS.size()]
	var peak := c + Vector2(-r.x * 0.2, -r.y * 1.35)
	var tip := c + Vector2(-r.x * (1.2 + swing * 0.5), -r.y * (0.6 - swing * 0.4))
	fill(ci, PackedVector2Array([c + Vector2(-r.x * 0.9, -r.y * 0.42), c + Vector2(r.x * 0.85, -r.y * 0.55), peak]), col)
	# der Zipfel kippt über die Spitze nach hinten und hängt herab
	var bend := peak + Vector2(-r.x * 0.45, -r.y * 0.05)
	var pts := PackedVector2Array()
	for i in 7:
		var u := i / 6.0
		pts.append(peak.lerp(bend, u).lerp(bend.lerp(tip, u), u))
	stroke(ci, pts, col, maxf(2.0, r.x * 0.38))
	stroke(ci, PackedVector2Array([c + Vector2(r.x * 0.5, -r.y * 0.5), peak + Vector2(r.x * 0.05, r.y * 0.1)]), col.lightened(0.3), maxf(1.0, r.x * 0.1))
	disc(ci, c + Vector2(0, -r.y * 0.5), Vector2(r.x * 0.95, r.y * 0.2), Color(0.98, 0.97, 1.0), -0.06)
	dot(ci, tip, maxf(2.0, r.x * 0.24), Color(0.98, 0.97, 1.0))


const MUSKETEER_COLORS := [Color(0.55, 0.1, 0.14), Color(0.16, 0.22, 0.5), Color(0.2, 0.2, 0.22), Color(0.4, 0.22, 0.12)]

## Burg: breitkrempiger Musketierhut mit grossem, wippendem Federbusch.
static func musketeer_hat(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var col: Color = MUSKETEER_COLORS[ci.get_instance_id() % MUSKETEER_COLORS.size()]
	var base := c + Vector2(0, -r.y * 0.55)
	disc(ci, base + Vector2(0, -r.y * 0.3), Vector2(r.x * 0.62, r.y * 0.45), col)   # Kopfteil
	disc(ci, base, Vector2(r.x * 1.35, r.y * 0.26), col.darkened(0.2), -0.12)       # Krempe
	line(ci, base + Vector2(-r.x * 0.6, -r.y * 0.12), base + Vector2(r.x * 0.6, -r.y * 0.2), Color(1.4, 1.05, 0.35), maxf(1.5, r.y * 0.12))
	# Federbusch: von vorne oben im Bogen nach hinten
	var plume := Color(1.05, 1.02, 0.95) if col.v < 0.3 else Color(1.0, 0.95, 0.85)
	for k in 8:
		var u := k / 7.0
		var p := base + Vector2(r.x * (0.35 - u * 1.5) + swing * r.x * 0.5 * u, -r.y * (0.75 + sin(u * PI) * 0.45) + u * u * r.y * 0.5)
		disc(ci, p, Vector2(r.x * (0.32 - u * 0.12), r.y * 0.17), plume.darkened(u * 0.15), -0.4 + u * 0.9)


## Taucherhaube aus Messing mit rundem Sichtfenster, Schrauben und aufsteigenden Blasen.
static func diving_helmet(ci: CanvasItem, c: Vector2, r: Vector2) -> void:
	var brass := Color(0.95, 0.65, 0.25)
	var rr := r * 1.08
	disc(ci, c, rr, Color(0.6, 0.9, 1.1, 0.14))
	stroke(ci, closed(ellipse(c, rr, 0.0, 22)), brass, maxf(2.0, r.x * 0.2))
	stroke(ci, closed(ellipse(c + Vector2(r.x * 0.12, 0), r * 0.68, 0.0, 18)), brass.darkened(0.15), maxf(1.2, r.x * 0.1))
	for i in 6:
		dot(ci, c + Vector2(r.x * 0.12, 0) + Vector2.from_angle(i * TAU / 6.0) * r * 0.68, maxf(1.0, r.x * 0.08), brass.lightened(0.3))
	var shine := PackedVector2Array()
	for i in 6:
		var a := lerpf(-2.6, -1.8, i / 5.0)
		shine.append(c + Vector2(cos(a) * rr.x * 0.75, sin(a) * rr.y * 0.75))
	stroke(ci, shine, Color(1.8, 1.9, 2.2, 0.6), maxf(1.5, r.x * 0.12))
	line(ci, c + Vector2(-rr.x * 0.7, rr.y * 0.92), c + Vector2(rr.x * 0.7, rr.y * 0.92), brass.darkened(0.2), maxf(3.0, r.y * 0.3))
	# Blasen steigen aus dem Ventil oben
	var t := Time.get_ticks_msec() / 1000.0 + float(ci.get_instance_id() % 7)
	for i in 3:
		var u := fposmod(t * 0.6 + i / 3.0, 1.0)
		var p := c + Vector2(r.x * 0.3 + sin(u * 9.0 + i) * 3.0, -rr.y - 2.0 - u * r.y * 1.6)
		ci.draw_arc(p, maxf(1.5, r.x * 0.12) * (0.6 + u * 0.6), 0.0, TAU, 8, Color(1.4, 1.8, 2.3, 0.7 * (1.0 - u)), 1.2, true)


## Schweizerfähnchen an einem Stäbchen hinter dem Kopf; es flattert nach hinten.
static func swiss_flag(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var base := c + Vector2(-r.x * 0.55, r.y * 0.1)
	var top := c + Vector2(-r.x * 0.8 + swing * r.x * 0.4, -r.y * 1.75)
	line(ci, base, top, Color(0.55, 0.4, 0.22), maxf(1.2, r.x * 0.1))
	dot(ci, top, maxf(1.2, r.x * 0.1), Color(1.6, 1.3, 0.5))
	var s := maxf(6.0, r.x * 0.85)
	var down := (base - top).normalized()
	var back := Vector2(-1.0, 0.15 + swing * 0.5).normalized()
	var a := top + down * s * 0.1
	var b := a + back * s
	fill(ci, PackedVector2Array([a, b, b + down * s, a + down * s]), Color(0.86, 0.07, 0.1))
	var m := a + back * s * 0.5 + down * s * 0.5
	var w := maxf(1.2, s * 0.16)
	line(ci, m - down * s * 0.3, m + down * s * 0.3, Color(1.05, 1.05, 1.05), w)
	line(ci, m - back * s * 0.3, m + back * s * 0.3, Color(1.05, 1.05, 1.05), w)


## Rote Papierlaterne, die an einem Punkt hängt und schaukelt (swing = Winkel).
static func paper_lantern(ci: CanvasItem, top: Vector2, s: float, swing: float = 0.0) -> void:
	var down := Vector2(sin(-swing), cos(swing))
	var side := down.orthogonal()
	var c := top + down * 13.0 * s
	var gold := Color(1.4, 1.0, 0.3)
	line(ci, top, top + down * 4.0 * s, Color(0.2, 0.15, 0.1), maxf(1.0, s))
	disc(ci, c, Vector2(9.5, 11.5) * s, Color(0.85, 0.1, 0.08), swing)
	disc(ci, c + side * 2.0 * s, Vector2(5.0, 9.5) * s, Color(1.6, 0.5, 0.3), swing)   # leuchtet von innen
	for k in [-1.0, 1.0]:
		line(ci, c - down * 10.0 * s + side * k * 5.0 * s, c + down * 10.0 * s + side * k * 5.0 * s, Color(0.55, 0.05, 0.05), maxf(0.8, s * 0.9))
	line(ci, c - down * 11.0 * s - side * 5.0 * s, c - down * 11.0 * s + side * 5.0 * s, gold, 3.0 * s)
	line(ci, c + down * 11.0 * s - side * 5.0 * s, c + down * 11.0 * s + side * 5.0 * s, gold, 3.0 * s)
	line(ci, c + down * 12.0 * s, c + down * 19.0 * s, gold, maxf(1.0, 1.6 * s))   # Quaste


const SCARF_COLORS := [Color(0.85, 0.12, 0.15), Color(0.2, 0.45, 0.9), Color(0.15, 0.6, 0.35), Color(0.95, 0.7, 0.15), Color(0.6, 0.25, 0.75)]

## Gestreifter Wollschal unter dem Kopf; das Ende flattert nach hinten.
## Die Farbe hängt an der Figur, damit nicht alle gleich aussehen.
static func scarf(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var col: Color = SCARF_COLORS[ci.get_instance_id() % SCARF_COLORS.size()]
	var stripe := Color(0.97, 0.97, 1.0)
	var neck := Vector2(c.x, c.y + r.y * 0.82)
	var w := maxf(2.5, r.y * 0.24)
	# Ende hinten, schwingt mit
	var root := neck + Vector2(-r.x * 0.45, w * 0.3)
	var tail_dir := Vector2(-0.45, 1.0).normalized().rotated(swing * 0.8)
	var tail_len := r.y * 0.95
	var side := tail_dir.orthogonal() * w * 0.8
	var end := root + tail_dir * tail_len
	fill(ci, PackedVector2Array([root - side, root + side, end + side, end - side]), col.darkened(0.1))
	line(ci, root.lerp(end, 0.55) - side, root.lerp(end, 0.55) + side, stripe, maxf(1.2, w * 0.35))
	for k in 3:
		var f := end + side * (k - 1.0) * 0.8
		line(ci, f, f + tail_dir * w * 0.9, col.lightened(0.3), maxf(1.0, w * 0.22))   # Fransen
	# Wickel um den Hals mit Streifen
	DrawUtil.disc(ci, neck, Vector2(r.x * 0.82, w * 1.1), col)
	line(ci, neck + Vector2(-r.x * 0.5, -w * 0.2), neck + Vector2(-r.x * 0.2, w * 0.4), stripe, maxf(1.2, w * 0.35))
	line(ci, neck + Vector2(r.x * 0.15, -w * 0.4), neck + Vector2(r.x * 0.45, w * 0.3), stripe, maxf(1.2, w * 0.35))


## Rote Nikolausmütze auf einem Kopf (gleiche Mitte/Radien wie die Weltraumhaube),
## die Spitze hängt nach hinten.
static func santa_hat(ci: CanvasItem, c: Vector2, r: Vector2, swing: float = 0.0) -> void:
	var band_y := c.y - r.y * 0.5
	var red := Color(0.85, 0.08, 0.1)
	var cone := PackedVector2Array()
	cone.append(Vector2(c.x - r.x * 0.8, band_y))
	cone.append(Vector2(c.x - r.x * 0.55, band_y - r.y * 0.75))
	cone.append(Vector2(c.x - r.x * 0.05, band_y - r.y * 1.05))
	cone.append(Vector2(c.x + r.x * 0.45, band_y - r.y * 0.8))
	cone.append(Vector2(c.x + r.x * 0.8, band_y))
	fill(ci, cone, red)
	# Zipfel nach hinten
	var tip_base := Vector2(c.x - r.x * 0.3, band_y - r.y * 0.9)
	var tip := tip_base + (Vector2(c.x - r.x * 1.15, band_y - r.y * 0.25) - tip_base).rotated(swing)
	fill(ci, PackedVector2Array([Vector2(c.x - r.x * 0.55, band_y - r.y * 0.75),
		Vector2(c.x - r.x * 0.05, band_y - r.y * 1.05), tip]), red.darkened(0.12))
	# weisser Rand und Bommel
	DrawUtil.disc(ci, Vector2(c.x, band_y), Vector2(r.x * 0.92, r.y * 0.2), Color(0.96, 0.96, 1.0))
	DrawUtil.dot(ci, tip, maxf(2.5, r.x * 0.2), Color(0.96, 0.96, 1.0))


## Gläserne Weltraumhaube (Mond-Karte) um einen Kopf.
static func helmet(ci: CanvasItem, c: Vector2, r: Vector2) -> void:
	DrawUtil.disc(ci, c, r, Color(0.6, 0.85, 1.25, 0.16))
	stroke(ci, closed(ellipse(c, r, 0.0, 20)), Color(0.85, 0.95, 1.4, 0.8), 2.0)
	var shine := PackedVector2Array()
	for i in 8:
		var a := lerpf(-2.7, -1.75, i / 7.0)
		shine.append(c + Vector2(cos(a) * r.x * 0.72, sin(a) * r.y * 0.72))
	stroke(ci, shine, Color(1.8, 1.9, 2.2, 0.7), 2.5)
	var collar_y := c.y + r.y * 0.82
	var half := r.x * 0.58
	line(ci, Vector2(c.x - half, collar_y), Vector2(c.x + half, collar_y), Color(0.78, 0.8, 0.88), 3.5)
	var top := c + Vector2(r.x * 0.45, -r.y * 0.9)
	line(ci, top, top + Vector2(3, -8), Color(0.75, 0.78, 0.85), 1.5)
	DrawUtil.dot(ci, top + Vector2(3, -9), 2.2, Color(2.6, 0.5, 0.4))
