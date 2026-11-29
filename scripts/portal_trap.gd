class_name PortalTrap
extends Node2D
## Portalfalle der Portal-Kanone: ein oranges Portal liegt eine Weile auf dem Weg.
## Bodengegner, die hineinlaufen, verschwinden darin. Ist das Portal voll oder die Zeit um,
## schliesst es sich und alle kommen ein gutes Stück weiter hinten aus einem blauen Portal.
## Ein Endgegner füllt das Portal allein (es schliesst sofort hinter ihm).

signal closed

var curve: Curve2D
var at := 0.0          ## Stelle auf dem Weg
var life := 3.0        ## so lange bleibt es höchstens offen
var cap := 4           ## so viele Gegner passen hinein
var back := 220.0      ## so weit zurück kommen sie heraus
var damage := 10.0     ## Schaden beim Durchreisen
var captured: Array = []
var _t := 0.0
var _closing := -1.0   ## >= 0: schliesst sich gerade
var _used := 0


## Der Knoten sitzt etwas höher als das Portal: so wird er in der nach y sortierten Welt
## vor den Figuren gezeichnet, die darauf stehen (gezeichnet wird mit SHIFT nach unten).
const SHIFT := Vector2(0, 40)


func _ready() -> void:
	position = curve.sample_baked(at) - SHIFT


func _process(delta: float) -> void:
	_t += delta
	if _closing >= 0.0:
		_closing += delta
		if _closing >= 0.25:
			queue_free()
		queue_redraw()
		return
	for n in Game.enemies():
		var e := n as Enemy
		if e == null or e.curve != curve or e.flying or e.trap != null or not e.can_warp():
			continue
		if e.type_id == "dragon" or e.type_id == "dragon_seg":
			continue
		if absf(e.progress - at) < 14.0 + e.radius * 0.3:
			captured.append(e)
			e.trap_capture(self)
			_used += cap if e.boss else 1
			Sfx.play("portal", -12.0, 1.3, 0.1, 0.12)
			if _used >= cap:
				break
	if _used >= cap or _t >= life:
		_close()
	queue_redraw()


func _close() -> void:
	if _closing >= 0.0:
		return
	_closing = 0.0
	if not captured.is_empty():
		Sfx.play("portal", -6.0, 0.8, 0.05, 0.2)
	for e in captured:
		if is_instance_valid(e) and not e.dead:
			e.trap_release(back, damage)
	captured.clear()
	closed.emit()


## Falls der Turm verkauft wird: niemand bleibt im Portal stecken.
func _exit_tree() -> void:
	for e in captured:
		if is_instance_valid(e) and not e.dead:
			e.trap_release(back, damage)
	captured.clear()


func _draw() -> void:
	var open := minf(1.0, _t / 0.2)
	if _closing >= 0.0:
		open = 1.0 - _closing / 0.25
	var r := Vector2(34.0, 15.0) * open
	if r.x < 1.0:
		return
	var col := Color(2.6, 1.2, 0.3)
	draw_set_transform(SHIFT)
	draw_colored_polygon(DrawUtil.ellipse(Vector2.ZERO, r * 1.3), Color(col.r, col.g, col.b, 0.2))
	draw_colored_polygon(DrawUtil.ellipse(Vector2.ZERO, r), Color(0.35, 0.15, 0.05, 0.9))
	for k in 3:
		var a := _t * 7.0 + k * TAU / 3.0
		var pts := PackedVector2Array()
		for j in 8:
			var u := a + j * 0.22
			var rr := 1.0 - j * 0.07
			pts.append(Vector2(cos(u) * r.x * rr, sin(u) * r.y * rr))
		draw_polyline(pts, Color(col.r, col.g, col.b, 0.7), 2.0, true)
	draw_polyline(DrawUtil.closed(DrawUtil.ellipse(Vector2.ZERO, r)), col, 3.0, true)
	# Restzeit als Bogen, Füllstand als Punkte
	var left := clampf(1.0 - _t / life, 0.0, 1.0)
	DrawUtil.arc(self, Vector2.ZERO, 40.0 * open, -PI / 2.0, -PI / 2.0 + TAU * left, 24, Color(2.4, 1.6, 0.6, 0.8), 2.5)
	var n := mini(cap, 12)
	for i in n:
		var x := (i - (n - 1) * 0.5) * 7.0
		var full := i < mini(_used, cap)
		DrawUtil.dot(self, Vector2(x, 24), 2.6, Color(2.6, 1.4, 0.4) if full else Color(0.4, 0.3, 0.25, 0.8))
