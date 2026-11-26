class_name Hud
extends CanvasLayer
## Bedienoberfläche: Leckerlis, Welle, Schlaftiefe, Bau- und Turm-Menü mit Turmbildern,
## Upgrade-Knopf, Startmenü (Karte, Schwierigkeit, Sprache) und Punkte-Abrechnung.

signal start_wave_pressed
signal speed_pressed
signal sound_pressed
signal sheep_pressed
signal dj_pressed
signal upgrades_pressed
signal build_pressed(type_id: String)
signal upgrade_pressed
signal sell_pressed
signal close_pressed
signal restart_pressed
signal next_pressed      ## Kampagne: weiter zum nächsten Level
signal retry_pressed     ## Kampagne: Level nochmal
signal setup_map(step: int)
signal setup_difficulty(index: int)
signal setup_mode(waves: int)   ## 6, 12, 18, 0 = Endlos, -1 = Kampagne
signal setup_privacy
signal setup_language(lang: String)
signal setup_play
signal loadout_open
signal loadout_done(types: Array)
signal abort_pressed      ## laufendes Spiel abbrechen, zurück ins Menü
signal quit_pressed       ## Spiel ganz beenden


## Zeigt einen echten Turm (in einer bestimmten Stufe) als Bild im Menü.
## Schaf-Symbol für den Kauf-Knopf oben.
class SheepIcon extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		Sheep.paint(self, Vector2(size.x / 2.0 - 3.0, size.y * 0.4), 0.72, 0.0, false)


## DJ-Pult-Symbol für den Kauf-Knopf oben.
class DJIcon extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(size.x / 2.0, size.y * 0.42)
		# Schallplatte
		draw_circle(c, 15.0, Color(0.06, 0.06, 0.08), true, -1.0, true)
		for r: float in [8.5, 11.0, 13.5]:
			draw_arc(c, r, 0.0, TAU, 24, Color(0.3, 0.3, 0.36), 1.0, true)
		draw_circle(c, 5.5, Color(1.0, 0.35, 0.65), true, -1.0, true)
		draw_circle(c, 1.5, Color(0.06, 0.06, 0.08), true, -1.0, true)
		draw_arc(c, 12.0, -2.4, -1.7, 8, Color(1.6, 1.6, 1.9, 0.7), 1.5, true)
		# Kopfhörer darüber
		draw_arc(c + Vector2(0, -1), 18.0, PI + 0.3, TAU - 0.3, 18, Color(0.85, 0.85, 0.95), 3.0, true)
		for side: float in [-1.0, 1.0]:
			draw_colored_polygon(DrawUtil.ellipse(c + Vector2(side * 17.5, 2), Vector2(4.5, 7.5)), Color(0.85, 0.85, 0.95))
			draw_circle(c + Vector2(side * 17.5, 2), 2.2, Color(2.0, 0.6, 2.0), true, -1.0, true)


class TowerPreview extends Control:
	var type_id := "yarn"
	var level := 0
	var scale_factor := 1.15
	var _tower: Node2D

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tower = Tower.new()
		_tower.setup(type_id)
		_tower.remove_from_group("towers")  # nur ein Bild, kein echter Turm
		_tower.level = level
		_tower.aim = -0.6
		_tower.anim_t = 0.4
		_tower.scale = Vector2.ONE * scale_factor
		_tower.process_mode = Node.PROCESS_MODE_DISABLED
		add_child(_tower)
		resized.connect(_place)
		_place()

	func _place() -> void:
		if _tower != null:
			_tower.position = Vector2(size.x / 2.0, size.y * 0.62)


var root: Control
var safe: Control   ## wie root, aber mit Abstand zu Notch, Kamera-Aussparung und Home-Balken
var treats_label: Label
var wave_label: Label
var sleep_bar: ProgressBar
var sleep_fill: StyleBoxFlat
var wave_button: Button
var speed_button: Button
var sound_button: Button
var sheep_button: Button
var sheep_price: Label
var dj_button: Button
var dj_price: Label
var upgrades_button: Button
var pause_button: Button
var world_rank_label: Label
var menu_panel: PanelContainer
var menu_box: VBoxContainer
var setup_overlay: Control
var _menu_refresh := Callable()
var _upgrades_available := 0
var _t := 0.0


func _ready() -> void:
	layer = 10
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	add_child(root)
	safe = Control.new()
	safe.set_anchors_preset(Control.PRESET_FULL_RECT)
	safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(safe)
	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)
	_build_top_bar()
	_build_upgrades_button()
	_build_pause_button()
	process_mode = Node.PROCESS_MODE_ALWAYS   # Pausen-Menü muss auch bei angehaltenem Spiel gehen
	Board.synced.connect(_on_board_synced)
	Game.treats_changed.connect(_on_treats_changed)
	Game.sleep_changed.connect(_on_sleep_changed)
	Game.wave_changed.connect(_on_wave_changed)


func _process(delta: float) -> void:
	_t += delta
	if _upgrades_available > 0:
		var p := 1.0 + 0.25 * (0.5 + 0.5 * sin(_t * 5.0))
		upgrades_button.modulate = Color(p, p * 0.95, p * 0.7)
	else:
		upgrades_button.modulate = Color.WHITE


# ---------------------------------------------------------------- Aufbau

func _make_theme() -> Theme:
	var th := Theme.new()
	th.default_font_size = 20
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.07, 0.06, 0.13, 0.88)
	panel.set_corner_radius_all(14)
	panel.set_content_margin_all(12)
	panel.border_color = Color(0.5, 0.45, 0.9, 0.5)
	panel.set_border_width_all(2)
	th.set_stylebox("panel", "PanelContainer", panel)

	var btn := StyleBoxFlat.new()
	btn.bg_color = Color(0.27, 0.21, 0.5)
	btn.set_corner_radius_all(10)
	btn.content_margin_left = 14
	btn.content_margin_right = 14
	btn.content_margin_top = 8
	btn.content_margin_bottom = 8
	btn.border_color = Color(0.6, 0.5, 1.0, 0.6)
	btn.set_border_width_all(2)
	var hover: StyleBoxFlat = btn.duplicate()
	hover.bg_color = Color(0.36, 0.28, 0.64)
	var pressed: StyleBoxFlat = btn.duplicate()
	pressed.bg_color = Color(0.18, 0.14, 0.34)
	var disabled: StyleBoxFlat = btn.duplicate()
	disabled.bg_color = Color(0.17, 0.16, 0.2, 0.8)
	disabled.border_color = Color(0.3, 0.3, 0.35, 0.5)
	th.set_stylebox("normal", "Button", btn)
	th.set_stylebox("hover", "Button", hover)
	th.set_stylebox("pressed", "Button", pressed)
	th.set_stylebox("disabled", "Button", disabled)
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_color", "Button", Color(1, 1, 1))
	th.set_color("font_disabled_color", "Button", Color(0.55, 0.55, 0.6))
	# "Gewählt"-Stil für Umschalt-Knöpfe im Startmenü
	var selected: StyleBoxFlat = btn.duplicate()
	selected.bg_color = Color(0.85, 0.65, 0.2)
	selected.border_color = Color(1.0, 0.9, 0.5)
	th.set_stylebox("normal", "SelectedButton", selected)
	th.set_stylebox("hover", "SelectedButton", selected)
	th.set_stylebox("pressed", "SelectedButton", selected)
	th.set_type_variation("SelectedButton", "Button")
	th.set_color("font_color", "SelectedButton", Color(0.1, 0.06, 0.15))
	th.set_color("font_hover_color", "SelectedButton", Color(0.1, 0.06, 0.15))
	# Gewählte Turmkarte in der Turmauswahl: goldener Rahmen
	var picked: StyleBoxFlat = btn.duplicate()
	picked.bg_color = Color(0.34, 0.26, 0.6)
	picked.border_color = Color(1.0, 0.82, 0.35)
	picked.set_border_width_all(4)
	th.set_stylebox("normal", "PickedCard", picked)
	th.set_stylebox("hover", "PickedCard", picked)
	th.set_stylebox("pressed", "PickedCard", picked)
	th.set_type_variation("PickedCard", "Button")

	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.1, 0.08, 0.18)
	bg.set_corner_radius_all(8)
	sleep_fill = StyleBoxFlat.new()
	sleep_fill.bg_color = Color(0.55, 0.45, 1.0)
	sleep_fill.set_corner_radius_all(8)
	th.set_stylebox("background", "ProgressBar", bg)
	th.set_stylebox("fill", "ProgressBar", sleep_fill)
	return th


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _button(text: String, min_size: Vector2, font_size: int, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	if font_size > 0:
		b.add_theme_font_size_override("font_size", font_size)
	b.pressed.connect(cb)
	return b


func _build_top_bar() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	safe.add_child(margin)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	margin.add_child(row)

	var left := PanelContainer.new()
	row.add_child(left)
	var left_box := HBoxContainer.new()
	left_box.add_theme_constant_override("separation", 22)
	left.add_child(left_box)
	treats_label = _label(L.t("TREATS") % 0, 22, Color(1.0, 0.85, 0.4))
	left_box.add_child(treats_label)
	wave_label = _label(L.t("WAVE") % [0, Game.total_waves()], 22, Color(0.85, 0.85, 1.0))
	left_box.add_child(wave_label)

	row.add_child(_spacer())

	var center := PanelContainer.new()
	row.add_child(center)
	var cbox := VBoxContainer.new()
	cbox.add_theme_constant_override("separation", 2)
	center.add_child(cbox)
	var sl := _label(L.t("SLEEP"), 15, Color(0.8, 0.78, 1.0))
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cbox.add_child(sl)
	sleep_bar = ProgressBar.new()
	sleep_bar.custom_minimum_size = Vector2(250, 18)
	sleep_bar.max_value = Game.MAX_SLEEP
	sleep_bar.value = Game.MAX_SLEEP
	sleep_bar.show_percentage = false
	sleep_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cbox.add_child(sleep_bar)

	row.add_child(_spacer())

	speed_button = _button("x1", Vector2(60, 52), 0, func(): speed_pressed.emit())
	row.add_child(speed_button)
	sound_button = _button(L.t("SOUND_ON"), Vector2(84, 52), 15, func(): sound_pressed.emit())
	row.add_child(sound_button)
	sheep_button = _button("", Vector2(66, 52), 0, func(): sheep_pressed.emit())
	var icon := SheepIcon.new()
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheep_button.add_child(icon)
	sheep_price = _label("50", 12, Color(1.0, 0.85, 0.4))
	sheep_price.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sheep_price.offset_top = -17
	sheep_price.offset_bottom = -1
	sheep_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sheep_button.add_child(sheep_price)
	row.add_child(sheep_button)
	dj_button = _button("", Vector2(66, 52), 0, func(): dj_pressed.emit())
	dj_button.tooltip_text = L.t("DJ_TIP")
	var dj_icon := DJIcon.new()
	dj_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	dj_button.add_child(dj_icon)
	dj_price = _label("100", 12, Color(1.0, 0.85, 0.4))
	dj_price.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dj_price.offset_top = -17
	dj_price.offset_bottom = -1
	dj_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dj_button.add_child(dj_price)
	row.add_child(dj_button)
	wave_button = _button(L.t("WAVE_START") % 1, Vector2(180, 52), 0, func(): start_wave_pressed.emit())
	row.add_child(wave_button)


func _build_upgrades_button() -> void:
	upgrades_button = _button(L.t("UPGRADES") % 0, Vector2(170, 56), 19, func(): upgrades_pressed.emit())
	upgrades_button.tooltip_text = L.t("UPGRADES_TIP")
	upgrades_button.anchor_left = 1.0
	upgrades_button.anchor_right = 1.0
	upgrades_button.anchor_top = 1.0
	upgrades_button.anchor_bottom = 1.0
	upgrades_button.offset_left = -182
	upgrades_button.offset_right = -12
	upgrades_button.offset_top = -68
	upgrades_button.offset_bottom = -12
	upgrades_button.disabled = true
	safe.add_child(upgrades_button)


## Bedienelemente am Rand aus Notch, Kamera-Aussparung und Home-Balken heraushalten.
func _apply_safe_area() -> void:
	var ins := safe_insets()
	safe.offset_left = ins.x
	safe.offset_top = ins.y
	safe.offset_right = -ins.z
	safe.offset_bottom = -ins.w


## Abstände (links, oben, rechts, unten) in Bildpunkten der Spielfläche.
## Zum Testen am PC: Umgebungsvariable SN_SAFE="links,oben,rechts,unten".
func safe_insets() -> Vector4:
	var test := OS.get_environment("SN_SAFE")
	if test != "":
		var v := test.split_floats(",")
		if v.size() == 4:
			return Vector4(v[0], v[1], v[2], v[3])
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	var win := Vector2(DisplayServer.window_get_size())
	var area := DisplayServer.get_display_safe_area()
	if win.x <= 0.0 or win.y <= 0.0 or area.size.x <= 0 or area.size.y <= 0:
		return Vector4.ZERO
	var k := get_viewport().get_visible_rect().size / win
	return Vector4(maxf(0.0, area.position.x * k.x), maxf(0.0, area.position.y * k.y),
		maxf(0.0, (win.x - area.end.x) * k.x), maxf(0.0, (win.y - area.end.y) * k.y))


## Unten links: Pause / Menü während des Spiels.
func _build_pause_button() -> void:
	pause_button = _button(L.t("PAUSE"), Vector2(110, 56), 19, show_pause)
	pause_button.anchor_top = 1.0
	pause_button.anchor_bottom = 1.0
	pause_button.offset_left = 12
	pause_button.offset_right = 122
	pause_button.offset_top = -68
	pause_button.offset_bottom = -12
	safe.add_child(pause_button)


## Spiel anhalten: Weiter oder abbrechen und zurück ins Menü.
func show_pause() -> void:
	if get_tree().paused:
		return
	get_tree().paused = true
	Game.set_idle(true)
	var parts := _overlay(0.7)
	var overlay: Control = parts[0]
	var box: VBoxContainer = parts[1]
	var title := _label(L.t("PAUSE_TITLE"), 36, Color(1.0, 0.86, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var resume := _button(L.t("RESUME"), Vector2(320, 60), 24, func():
		get_tree().paused = false
		Game.set_idle(false)
		overlay.queue_free())
	resume.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(resume)
	var hint := _label(L.t("ABORT_HINT"), 15, Color(0.8, 0.8, 0.95))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)
	var abort := _button(L.t("ABORT"), Vector2(320, 54), 0, func():
		get_tree().paused = false
		abort_pressed.emit())
	abort.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(abort)


## Dunkler Hintergrund über allem mit einer Tafel in der Mitte. Gibt [overlay, box] zurück.
func _overlay(alpha: float) -> Array:
	var overlay := ColorRect.new()
	overlay.color = Color(0.03, 0.02, 0.08, alpha)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	return [overlay, box]


func _new_menu() -> void:
	hide_menu()
	upgrades_button.visible = false
	menu_panel = PanelContainer.new()
	menu_panel.anchor_left = 0.5
	menu_panel.anchor_right = 0.5
	menu_panel.anchor_top = 1.0
	menu_panel.anchor_bottom = 1.0
	menu_panel.offset_top = -12
	menu_panel.offset_bottom = -12
	menu_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	menu_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	safe.add_child(menu_panel)
	menu_box = VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 6)
	menu_panel.add_child(menu_box)


func _close_button(height: float) -> Button:
	return _button("X", Vector2(54, height), 0, func(): close_pressed.emit())


## Eine Karte: Turmbild + Titel + Zeile darunter (+ optional Beschreibung).
func _card(type_id: String, level: int, title: String, line: String, desc: String, width: float) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(width, 204 if desc != "" else 150)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 6
	box.offset_right = -6
	box.offset_top = 4
	box.offset_bottom = -4
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(box)
	var pv := TowerPreview.new()
	pv.type_id = type_id
	pv.level = level
	pv.custom_minimum_size = Vector2(width - 12, 74)
	box.add_child(pv)
	var tl := _label(title, 16, Color(1.0, 0.92, 0.65))
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.custom_minimum_size = Vector2(width - 12, 0)
	box.add_child(tl)
	var ll := _label(line, 15, Color(1.0, 0.85, 0.4))
	ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(ll)
	if desc != "":
		var dl := _label(desc, 12, Color(0.78, 0.78, 0.9))
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.custom_minimum_size = Vector2(width - 12, 0)
		box.add_child(dl)
	return b


func _set_card_enabled(b: Button, enabled: bool) -> void:
	b.disabled = not enabled
	for c in b.get_children():
		c.modulate = Color(1, 1, 1, 1.0 if enabled else 0.45)


# ---------------------------------------------------------------- Bau- und Turm-Menü

func show_build_menu(can_swap: bool = false) -> void:
	_new_menu()
	menu_box.add_child(_label(L.t("BUILD_TITLE"), 18, Color(0.85, 0.85, 1.0)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	menu_box.add_child(row)
	var cards: Array = []
	for id in Tower.TYPES:
		if not Game.loadout.has(id):
			continue
		var info: Dictionary = Tower.TYPES[id]
		var cost: int = info["levels"][0]["cost"]
		var card := _card(id, 0, L.t(info["name"]), L.t("COST") % cost, L.t(info["desc"]), 166)
		card.pressed.connect(func(): build_pressed.emit(id))
		row.add_child(card)
		cards.append([card, cost])
	if can_swap:
		row.add_child(_button(L.t("SWAP_TOWERS"), Vector2(120, 204), 17, func(): loadout_open.emit()))
	row.add_child(_close_button(204))
	_menu_refresh = func():
		for entry in cards:
			_set_card_enabled(entry[0], Game.treats >= entry[1])
	_menu_refresh.call()


func show_tower_menu(t: Tower) -> void:
	_new_menu()
	var info := t.info()
	var s := t.stats()
	menu_box.add_child(_label(L.t("LEVEL") % [L.t(s["title"]), t.level + 1], 18, Color(1.0, 0.9, 0.5)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	menu_box.add_child(row)
	var current := PanelContainer.new()
	var cur_pv := TowerPreview.new()
	cur_pv.type_id = t.type_id
	cur_pv.level = t.level
	cur_pv.custom_minimum_size = Vector2(120, 132)
	current.add_child(cur_pv)
	row.add_child(current)
	if t.can_upgrade():
		var next: Dictionary = info["levels"][t.level + 1]
		var cost: int = next["cost"]
		var card := _card(t.type_id, t.level + 1, L.t("UPGRADE_TO") % L.t(next["title"]), L.t("COST") % cost, "", 240)
		card.pressed.connect(func(): upgrade_pressed.emit())
		row.add_child(card)
		_menu_refresh = func(): _set_card_enabled(card, Game.treats >= cost)
	else:
		var max_label := _label(L.t("MAX_LEVEL"), 20, Color(1.0, 0.85, 0.4))
		max_label.custom_minimum_size = Vector2(240, 150)
		max_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		max_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(max_label)
		_menu_refresh = Callable()
	row.add_child(_button(L.t("SELL") % t.sell_value(), Vector2(130, 150), 0, func(): sell_pressed.emit()))
	row.add_child(_close_button(150))
	if _menu_refresh.is_valid():
		_menu_refresh.call()


func hide_menu() -> void:
	_menu_refresh = Callable()
	if upgrades_button != null:
		upgrades_button.visible = true
	if menu_panel != null:
		menu_panel.queue_free()
		menu_panel = null


# ---------------------------------------------------------------- Startmenü

func show_setup(map_name: String, diff_index: int) -> void:
	hide_setup()
	pause_button.visible = false
	setup_overlay = ColorRect.new()
	(setup_overlay as ColorRect).color = Color(0.03, 0.02, 0.08, 0.45)
	setup_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	setup_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(setup_overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	setup_overlay.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)

	var title := _label("Speedy Nap", 38, Color(1.0, 0.86, 0.45))
	title.add_theme_constant_override("outline_size", 10)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	# Karte (Kampagne: Level)
	box.add_child(_section(L.t("CAMPAIGN_LEVEL") % [Game.campaign_level + 1, Campaign.count()] if Game.campaign else L.t("MAP")))
	var map_row := HBoxContainer.new()
	map_row.alignment = BoxContainer.ALIGNMENT_CENTER
	map_row.add_theme_constant_override("separation", 10)
	var prev := _button("<", Vector2(56, 50), 24, func(): setup_map.emit(-1))
	map_row.add_child(prev)
	var map_label := _label(map_name, 26, Color(1, 1, 1))
	map_label.custom_minimum_size = Vector2(240, 0)
	map_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_row.add_child(map_label)
	var next := _button(">", Vector2(56, 50), 24, func(): setup_map.emit(1))
	map_row.add_child(next)
	box.add_child(map_row)
	if Game.campaign:
		prev.disabled = Game.campaign_level <= 0
		next.disabled = Game.campaign_level >= Game.playable_level()
		var story := _label(L.t("STORY_%d" % (Game.campaign_level + 1)), 15, Color(0.9, 0.88, 1.0))
		story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		story.custom_minimum_size = Vector2(520, 0)
		box.add_child(story)
		# Wellen und Endgegner
		var info := _label(L.t("CAMPAIGN_INFO") % [Game.total_waves(), ", ".join(Campaign.boss_names(Game.campaign_level))], 14, Color(1.0, 0.75, 0.6))
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.custom_minimum_size = Vector2(600, 0)
		box.add_child(info)

	# Modus: 6, 12 oder 18 Wellen oder Endlos
	box.add_child(_section(L.t("MODE")))
	var mode_row := HBoxContainer.new()
	mode_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mode_row.add_theme_constant_override("separation", 10)
	for waves in [-1, 6, 12, 18, 0]:
		var label: String = L.t("MODE_CAMPAIGN") if waves < 0 else (L.t("MODE_ENDLESS") if waves == 0 else L.t("MODE_WAVES") % waves)
		var mb := _button(label, Vector2(118, 46), 0, func(): setup_mode.emit(waves))
		var chosen: bool = Game.campaign if waves < 0 else (not Game.campaign and (Game.endless if waves == 0 else (not Game.endless and Game.wave_count == waves)))
		if chosen:
			mb.theme_type_variation = "SelectedButton"
		mode_row.add_child(mb)
	box.add_child(mode_row)
	if not Game.campaign:
		var mode_desc := _label(L.t("ENDLESS_DESC") if Game.endless else L.t("NORMAL_DESC") % Game.wave_count, 14, Color(0.8, 0.8, 0.95))
		mode_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(mode_desc)
	_setup_difficulty(box, diff_index)

	# Türme
	box.add_child(_section(L.t("LOADOUT") % [Game.max_towers(), Game.available_towers().size()]))
	var lo_row := HBoxContainer.new()
	lo_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lo_row.add_theme_constant_override("separation", 6)
	for id in Game.loadout:
		var pv := TowerPreview.new()
		pv.type_id = id
		pv.scale_factor = 0.8
		pv.custom_minimum_size = Vector2(62, 50)
		lo_row.add_child(pv)
	if Game.available_towers().size() > Game.max_towers():
		lo_row.add_child(_button(L.t("SWAP"), Vector2(120, 46), 0, func(): loadout_open.emit()))
	box.add_child(lo_row)
	_setup_rest(box)


func _setup_difficulty(box: VBoxContainer, diff_index: int) -> void:
	box.add_child(_section(L.t("DIFFICULTY")))
	var diff_row := HBoxContainer.new()
	diff_row.alignment = BoxContainer.ALIGNMENT_CENTER
	diff_row.add_theme_constant_override("separation", 10)
	var locked := -1
	for i in Game.visible_difficulties():
		var key: String = Game.DIFFICULTIES[i]["key"]
		var b := _button(L.t(key), Vector2(130, 50), 0, func(): setup_difficulty.emit(i))
		if i == diff_index:
			b.theme_type_variation = "SelectedButton"
		if not Game.diff_unlocked(i):
			b.disabled = true
			b.text = L.t(key) + " *"
			if locked < 0:
				locked = i
		diff_row.add_child(b)
	box.add_child(diff_row)
	var desc_text: String = L.t(Game.DIFFICULTIES[diff_index]["key"] + "_DESC")
	if locked > 0:
		desc_text += "\n* " + L.t("DIFF_LOCKED") % [L.t(Game.DIFFICULTIES[locked]["key"]), L.t(Game.DIFFICULTIES[locked - 1]["key"])]
	var desc := _label(desc_text, 15, Color(0.8, 0.8, 0.95))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(560, 0)
	box.add_child(desc)
	if Game.campaign:
		# Bestwert dieses Levels und Kampagnen-Total auf dieser Stufe
		var lv := Game.level_score(Game.campaign_level)
		var lv_text: String = L.t("LEVEL_BEST") % lv if lv > 0 else (L.t("CAMPAIGN_DONE_NO_SCORE") if Game.campaign_level < Game.progress_of(diff_index) else L.t("CAMPAIGN_NOT_DONE"))
		var tot := _label(lv_text + "  ·  " + L.t("CAMPAIGN_TOTAL") % [L.t(Game.DIFFICULTIES[diff_index]["key"]), Game.campaign_total()], 16, Color(1.0, 0.85, 0.4))
		tot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(tot)
		return
	var best: int = Game.highscores[Game.record_index()]
	var rec := _label(L.t("RECORD") % best if best > 0 else L.t("NO_RECORD"), 16, Color(1.0, 0.85, 0.4))
	rec.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(rec)


func _setup_rest(box: VBoxContainer) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 4)
	box.add_child(spacer)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	row.add_child(_button(L.t("LEADERBOARD"), Vector2(150, 62), 0, func(): show_leaderboard()))
	row.add_child(_button(L.t("SETTINGS"), Vector2(150, 62), 0, func(): show_settings()))
	row.add_child(_button(L.t("PLAY"), Vector2(240, 62), 26, func(): setup_play.emit()))
	# Im Browser schliesst man den Tab, auf dem iPhone wischt man die App weg (Apple will keinen Beenden-Knopf)
	if not OS.has_feature("web") and not OS.has_feature("ios") and OS.get_environment("SN_NO_QUIT") == "":
		row.add_child(_button(L.t("QUIT"), Vector2(120, 62), 0, func(): quit_pressed.emit()))


## Einstellungen: Sprache, Weltrangliste (Name, mitmachen/austreten), Datenschutz.
func show_settings() -> void:
	var parts := _overlay(0.75)
	var overlay: Control = parts[0]
	var box: VBoxContainer = parts[1]
	var title := _label(L.t("SETTINGS"), 32, Color(1.0, 0.86, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(_section(L.t("LANGUAGE")))
	var lang_row := HBoxContainer.new()
	lang_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lang_row.add_theme_constant_override("separation", 10)
	for entry in [["de", "Deutsch"], ["en", "English"]]:
		var code: String = entry[0]
		var b := _button(entry[1], Vector2(130, 46), 0, func(): setup_language.emit(code))
		if code == L.lang:
			b.theme_type_variation = "SelectedButton"
		lang_row.add_child(b)
	box.add_child(lang_row)

	box.add_child(_section(L.t("LEADERBOARD")))
	var info := _label(L.t("BOARD_INFO"), 15, Color(0.85, 0.85, 1.0))
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.custom_minimum_size = Vector2(560, 0)
	box.add_child(info)
	var name_row := HBoxContainer.new()
	name_row.alignment = BoxContainer.ALIGNMENT_CENTER
	name_row.add_theme_constant_override("separation", 10)
	box.add_child(name_row)
	name_row.add_child(_label(L.t("BOARD_NAME"), 18, Color(0.85, 0.85, 1.0)))
	var edit := LineEdit.new()
	edit.text = Game.board_name
	edit.max_length = 16
	edit.placeholder_text = L.t("BOARD_NAME_HINT")
	edit.custom_minimum_size = Vector2(260, 46)
	name_row.add_child(edit)
	var status := _label(L.t("BOARD_ON") if Game.board_optin else L.t("BOARD_OFF"), 15, Color(1.0, 0.85, 0.4))
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(status)
	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	box.add_child(btn_row)
	var join := _button(L.t("BOARD_SAVE") if Game.board_optin else L.t("BOARD_JOIN"), Vector2(220, 50), 0, func(): pass)
	btn_row.add_child(join)
	var leave := _button(L.t("BOARD_LEAVE"), Vector2(220, 50), 0, func(): pass)
	leave.visible = Game.board_optin
	btn_row.add_child(leave)
	var refresh_buttons := func():
		join.disabled = edit.text.strip_edges() == ""
		join.text = L.t("BOARD_SAVE") if Game.board_optin else L.t("BOARD_JOIN")
		leave.visible = Game.board_optin
		status.text = (L.t("BOARD_ON_AS") % Game.board_name) if Game.board_optin else L.t("BOARD_OFF")
	edit.text_changed.connect(func(_t: String): refresh_buttons.call())
	join.pressed.connect(func():
		Board.join(edit.text)
		edit.text = Game.board_name
		edit.release_focus()
		refresh_buttons.call())
	leave.pressed.connect(func():
		Board.leave()
		refresh_buttons.call())
	refresh_buttons.call()

	var privacy := LinkButton.new()
	privacy.text = L.t("PRIVACY")
	privacy.add_theme_font_size_override("font_size", 14)
	privacy.add_theme_color_override("font_color", Color(0.7, 0.68, 0.95))
	privacy.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.4))
	privacy.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	privacy.pressed.connect(func(): setup_privacy.emit())
	box.add_child(privacy)
	var done := _button(L.t("DONE"), Vector2(220, 54), 22, func(): overlay.queue_free())
	done.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(done)


## Weltrangliste: Modus und Schwierigkeit wählen, die besten 20 und der eigene Platz.
func show_leaderboard() -> void:
	var parts := _overlay(0.8)
	var overlay: Control = parts[0]
	var box: VBoxContainer = parts[1]
	var title := _label(L.t("LEADERBOARD"), 32, Color(1.0, 0.86, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	# Start: das, was im Menü gerade gewählt ist
	var sel := {"mode": -1 if Game.campaign else (0 if Game.endless else Game.wave_count), "diff": Game.current_difficulty()}
	var mode_row := HBoxContainer.new()
	mode_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mode_row.add_theme_constant_override("separation", 8)
	box.add_child(mode_row)
	var diff_row := HBoxContainer.new()
	diff_row.alignment = BoxContainer.ALIGNMENT_CENTER
	diff_row.add_theme_constant_override("separation", 8)
	box.add_child(diff_row)
	var list_panel := PanelContainer.new()
	list_panel.custom_minimum_size = Vector2(560, 330)
	list_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(list_panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_panel.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 2)
	scroll.add_child(grid)
	var me_label := _label("", 17, Color(1.0, 0.85, 0.4))
	me_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(me_label)
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 12)
	box.add_child(bottom)
	if not Game.board_optin:
		bottom.add_child(_button(L.t("BOARD_JOIN"), Vector2(220, 54), 0, func():
			overlay.queue_free()
			show_settings()))
	var fn := {}   # Lambdas, die sich gegenseitig aufrufen (Variablen werden beim Erstellen kopiert)
	var close := _button(L.t("DONE"), Vector2(200, 54), 22, func(): overlay.queue_free())
	bottom.add_child(close)
	# Wie auch immer die Tafel verschwindet (Fertig, Mitmachen, neues Spiel): Antworten
	# vom Server, die danach noch eintreffen, dürfen sie nicht mehr anfassen.
	overlay.tree_exiting.connect(func():
		if Board.top_loaded.is_connected(fn["loaded"]):
			Board.top_loaded.disconnect(fn["loaded"])
		if Board.top_failed.is_connected(fn["failed"]):
			Board.top_failed.disconnect(fn["failed"]))

	var board_id := func() -> String:
		var d: int = sel["diff"]
		var m: int = sel["mode"]
		if m < 0:
			return "campaign_%d" % d
		if m == 0:
			return "endless_%d" % d
		return "w%d_%d" % [m, d]
	var show_rows := func(rows: Array):
		if not is_instance_valid(grid):
			return
		for c in grid.get_children():
			c.queue_free()
		for r in rows:
			var col: Color = r[3]
			grid.add_child(_label(r[0], 18, col))
			var n := _label(r[1], 18, col)
			n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			n.clip_text = true
			grid.add_child(n)
			var v := _label(r[2], 18, col)
			v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			grid.add_child(v)
	fn["loaded"] = func(board: String, data: Dictionary):
		if board != board_id.call() or not is_instance_valid(me_label):
			return
		var rows: Array = []
		var top = data.get("top")
		if not top is Array:
			top = []
		for e in top:
			if not e is Dictionary:
				continue
			var mine: bool = bool(e.get("me", false))
			rows.append(["%d." % int(e.get("rank", 0)), str(e.get("name", "?")), str(int(e.get("score", 0))),
				Color(2.0, 1.6, 0.5) if mine else Color(0.9, 0.9, 1.0)])
		if rows.is_empty():
			rows.append(["", L.t("BOARD_EMPTY"), "", Color(0.8, 0.8, 0.95)])
		show_rows.call(rows)
		var me = data.get("me")
		if me is Dictionary and me.has("rank") and me.has("score"):
			me_label.text = L.t("BOARD_MY_RANK") % [int(me["rank"]), int(data.get("count", 0)), int(me["score"])]
		elif Game.board_optin:
			me_label.text = L.t("BOARD_NO_ENTRY")
		else:
			me_label.text = L.t("BOARD_NOT_JOINED")
	fn["failed"] = func(board: String):
		if board == board_id.call() and is_instance_valid(me_label):
			show_rows.call([["", L.t("BOARD_OFFLINE"), "", Color(1.0, 0.6, 0.5)]])
			me_label.text = ""
	Board.top_loaded.connect(fn["loaded"])
	Board.top_failed.connect(fn["failed"])

	fn["rebuild"] = func():
		if not is_instance_valid(mode_row):
			return
		for c in mode_row.get_children():
			c.queue_free()
		for c in diff_row.get_children():
			c.queue_free()
		for m in [-1, 6, 12, 18, 0]:
			var label: String = L.t("MODE_CAMPAIGN") if m < 0 else (L.t("MODE_ENDLESS") if m == 0 else L.t("MODE_WAVES") % m)
			var mb := _button(label, Vector2(112, 44), 0, func():
				sel["mode"] = m
				fn["rebuild"].call())
			if m == sel["mode"]:
				mb.theme_type_variation = "SelectedButton"
			mode_row.add_child(mb)
		for d in Game.visible_difficulties():
			var db := _button(L.t(Game.DIFFICULTIES[d]["key"]), Vector2(120, 44), 0, func():
				sel["diff"] = d
				fn["rebuild"].call())
			if d == sel["diff"]:
				db.theme_type_variation = "SelectedButton"
			diff_row.add_child(db)
		show_rows.call([["", L.t("BOARD_LOADING"), "", Color(0.8, 0.8, 0.95)]])
		me_label.text = ""
		Board.load_top(board_id.call())
	fn["rebuild"].call()


## Turmauswahl: genau MAX_TOWER_TYPES von allen Türmen. Liegt über allem anderen.
func show_loadout() -> void:
	var picked: Array = Game.loadout.duplicate()
	var overlay := ColorRect.new()
	overlay.color = Color(0.03, 0.02, 0.08, 0.7)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var towers: Array = Game.available_towers()
	var max_n: int = Game.max_towers()
	var title := _label(L.t("LOADOUT_TITLE") % max_n, 30, Color(1.0, 0.86, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var hint := _label(L.t("LOADOUT_HINT"), 15, Color(0.8, 0.8, 0.95))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)
	var grid := GridContainer.new()
	# bis 12 Türme in zwei Reihen zu 6, mehr in zwei Reihen zu 7 (passt auch aufs iPad)
	grid.columns = 7 if towers.size() > 12 else (6 if towers.size() > 8 else 4)
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(grid)
	var count := _label("", 18, Color(1.0, 0.85, 0.4))
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(count)
	var done := _button(L.t("DONE"), Vector2(220, 54), 22, func():
		overlay.queue_free()
		loadout_done.emit(picked))
	done.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(done)
	var cards := {}
	var refresh := func():
		for id in cards:
			var c: Button = cards[id]
			var on: bool = picked.has(id)
			c.theme_type_variation = "PickedCard" if on else ""
			for ch in c.get_children():
				ch.modulate = Color(1, 1, 1, 1.0 if on else 0.5)
		count.text = L.t("LOADOUT_COUNT") % [picked.size(), max_n]
		done.disabled = picked.size() != max_n
	for id in towers:
		var info: Dictionary = Tower.TYPES[id]
		var card := _card(id, 0, L.t(info["name"]), L.t("COST") % int(info["levels"][0]["cost"]), L.t(info["desc"]), 158 if towers.size() > 12 else (178 if towers.size() > 8 else 200))
		card.pressed.connect(func():
			if picked.has(id):
				picked.erase(id)
			elif picked.size() < max_n:
				picked.append(id)
			else:
				return
			Sfx.play("swap", -4.0, 1.0 if picked.has(id) else 0.85, 0.03, 0.0)
			refresh.call())
		cards[id] = card
		grid.add_child(card)
	refresh.call()


func _section(text: String) -> Label:
	var l := _label(text, 15, Color(0.7, 0.68, 0.95))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func hide_setup() -> void:
	pause_button.visible = true
	if setup_overlay != null:
		setup_overlay.queue_free()
		setup_overlay = null


# ---------------------------------------------------------------- Knöpfe oben

func set_wave_button(enabled: bool, next_wave: int, countdown: int = -1) -> void:
	wave_button.disabled = not enabled
	if not enabled:
		wave_button.text = L.t("WAVE_RUNNING")
	elif countdown >= 0:
		wave_button.text = L.t("WAVE_AUTO") % [next_wave, countdown]
	else:
		wave_button.text = L.t("WAVE_START") % next_wave


## Endlos-Phase: statt der Welle die überlebte Zeit anzeigen.
func set_endless(seconds: int) -> void:
	wave_label.text = L.t("ENDLESS_TIME") % Game.format_time(seconds)
	wave_button.disabled = true
	wave_button.text = L.t("ENDLESS_BUTTON")


func set_speed(factor: float) -> void:
	speed_button.text = "x%d" % int(factor)


func set_sound(on: bool) -> void:
	sound_button.text = L.t("SOUND_ON") if on else L.t("SOUND_OFF")


func set_sheep(enabled: bool, cost: int) -> void:
	sheep_button.disabled = not enabled
	sheep_price.text = str(cost)
	for c in sheep_button.get_children():
		c.modulate = Color(1, 1, 1, 1.0 if enabled else 0.4)


func set_dj(enabled: bool, cost: int) -> void:
	dj_button.disabled = not enabled
	dj_price.text = str(cost)
	for c in dj_button.get_children():
		c.modulate = Color(1, 1, 1, 1.0 if enabled else 0.4)


func set_upgrades(count: int) -> void:
	_upgrades_available = count
	upgrades_button.disabled = count == 0
	upgrades_button.text = L.t("UPGRADES") % count


func banner(text: String, color: Color = Color.WHITE, size: int = 44) -> void:
	var l := _label(text, size, color)
	l.add_theme_constant_override("outline_size", 10)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.anchor_left = 0.0
	l.anchor_right = 1.0
	l.anchor_top = 0.3
	l.anchor_bottom = 0.3
	l.offset_top = -30
	l.offset_bottom = 30
	l.modulate.a = 0.0
	root.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.25)
	tw.parallel().tween_property(l, "offset_top", -50.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.4)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)


# ---------------------------------------------------------------- Ende & Punkte

func show_end(victory: bool, score: Dictionary) -> void:
	Game.set_idle(true)
	hide_menu()
	pause_button.visible = false
	var overlay := ColorRect.new()
	overlay.color = Color(0.03, 0.02, 0.08, 0.75)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	center.add_child(box)
	var title := _label(L.t("END_WIN") if victory else L.t("END_LOSE"), 48, Color(1.0, 0.85, 0.4) if victory else Color(1.0, 0.45, 0.4))
	title.add_theme_constant_override("outline_size", 12)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	if Game.campaign and victory:
		title.text = L.t("CAMPAIGN_ALL_DONE") if Game.campaign_level >= Campaign.count() - 1 else L.t("CAMPAIGN_WIN")
	var sub_text: String = L.t("END_WIN_SUB") % Game.total_waves() if victory else L.t("END_LOSE_SUB") % Game.wave
	if score.get("endless", false) and int(score["endless_time"]) > 0:
		sub_text = L.t("END_ENDLESS_SUB") % Game.format_time(score["endless_time"])
	var sub := _label(sub_text, 22, Color(0.85, 0.85, 1.0))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)

	# Punkte-Abrechnung
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(panel)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", 4)
	panel.add_child(grid)
	var rows := [
		[L.t("SCORE_KILLS") % score["kills"], str(score["kill_pts"])],
		[L.t("SCORE_TREATS") % score["treats"], str(score["treat_pts"])],
		[L.t("SCORE_SLEEP") % score["sleep"], str(score["sleep_pts"])],
	]
	if score.get("endless", false):
		rows.append([L.t("SCORE_ENDLESS") % Game.format_time(score["endless_time"]), str(score["endless_pts"])])
	rows.append([L.t("SCORE_DIFF") % L.t(Game.diff()["key"]), "x%s" % str(score["mult"])])
	for r in rows:
		grid.add_child(_label(r[0], 19, Color(0.85, 0.85, 1.0)))
		var v := _label(r[1], 19, Color(1, 1, 1))
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grid.add_child(v)
	grid.add_child(_label(L.t("SCORE_TOTAL"), 26, Color(1.0, 0.85, 0.4)))
	var total := _label("0", 26, Color(1.0, 0.85, 0.4))
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	grid.add_child(total)
	var target: int = score["total"]
	var tw_total := total.create_tween()
	tw_total.tween_method(func(v: float): total.text = str(int(v)), 0.0, float(target), 1.4).set_delay(0.5)

	if Game.campaign:
		if victory:
			var camp_text: String = (L.t("LEVEL_RECORD") + "  ·  ") if score.get("level_record", false) else ""
			camp_text += L.t("CAMPAIGN_TOTAL") % [L.t(Game.diff()["key"]), int(score.get("campaign_total", 0))]
			var camp := _label(camp_text, 20, Color(2.0, 1.6, 0.5) if score.get("level_record", false) else Color(0.85, 0.85, 1.0))
			camp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			box.add_child(camp)
			var nd: int = int(score.get("new_diff", -1))
			if nd > 0:
				var unlock := _label(L.t("DIFF_UNLOCKED") % L.t(Game.DIFFICULTIES[nd]["key"]), 24, Color(2.0, 1.7, 0.6))
				unlock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				box.add_child(unlock)
		_add_world_rank(box)
		_end_campaign_buttons(box, victory, score.get("unlocked", []))
	else:
		var rec_text: String = L.t("NEW_RECORD") if score["record"] else L.t("RECORD") % Game.highscores[Game.record_index()]
		var rec := _label(rec_text, 22 if score["record"] else 17, Color(2.0, 1.6, 0.5) if score["record"] else Color(0.8, 0.78, 1.0))
		rec.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(rec)
		_add_world_rank(box)
		var again := _button(L.t("PLAY_AGAIN"), Vector2(280, 60), 0, func(): restart_pressed.emit())
		again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(again)
	overlay.modulate.a = 0.0
	var tw := overlay.create_tween()
	tw.tween_property(overlay, "modulate:a", 1.0, 0.6)


## Platz in der Weltrangliste (kommt nach, sobald der Server geantwortet hat).
func _add_world_rank(box: VBoxContainer) -> void:
	world_rank_label = _label("", 17, Color(0.7, 0.9, 1.0))
	world_rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(world_rank_label)
	if Board.active():
		Board.sync()


func _on_board_synced(ranks: Dictionary) -> void:
	if world_rank_label == null or not is_instance_valid(world_rank_label):
		return
	var id := Game.board_id()
	if ranks.has(id):
		world_rank_label.text = L.t("WORLD_RANK") % int(ranks[id])


## Kampagne: neu freigeschalteter Turm, dann Weiter / Nochmal / Menü.
func _end_campaign_buttons(box: VBoxContainer, victory: bool, unlocked: Array) -> void:
	if not unlocked.is_empty():
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 10)
		var names: Array = []
		for id in unlocked:
			var pv := TowerPreview.new()
			pv.type_id = id
			pv.custom_minimum_size = Vector2(80, 64)
			row.add_child(pv)
			names.append(L.t(Tower.TYPES[id]["name"]))
		row.add_child(_label(L.t("UNLOCKED") % ", ".join(names), 24, Color(2.0, 1.7, 0.6)))
		box.add_child(row)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	box.add_child(buttons)
	if victory and Game.campaign_level < Campaign.count() - 1:
		buttons.add_child(_button(L.t("NEXT_LEVEL"), Vector2(220, 60), 0, func(): next_pressed.emit()))
	buttons.add_child(_button(L.t("RETRY"), Vector2(180, 60), 0, func(): retry_pressed.emit()))
	buttons.add_child(_button(L.t("MENU"), Vector2(150, 60), 0, func(): restart_pressed.emit()))


# ---------------------------------------------------------------- Signale

func _on_treats_changed(value: int) -> void:
	treats_label.text = L.t("TREATS") % value
	if _menu_refresh.is_valid():
		_menu_refresh.call()


func _on_sleep_changed(value: float) -> void:
	var tw := sleep_bar.create_tween()
	tw.tween_property(sleep_bar, "value", value, 0.3).set_trans(Tween.TRANS_CUBIC)
	var ratio := value / Game.MAX_SLEEP
	sleep_fill.bg_color = Color(1.0, 0.35, 0.3).lerp(Color(0.55, 0.45, 1.0), ratio)


func _on_wave_changed(wave: int, total: int) -> void:
	wave_label.text = L.t("WAVE") % [wave, total]
