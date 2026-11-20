class_name Hud
extends CanvasLayer
## Bedienoberfläche: Leckerlis, Welle, Schlaftiefe, Bau- und Turm-Menü.

signal start_wave_pressed
signal speed_pressed
signal sound_pressed
signal food_pressed
signal build_pressed(type_id: String)
signal upgrade_pressed
signal sell_pressed
signal close_pressed
signal restart_pressed

var root: Control
var treats_label: Label
var wave_label: Label
var sleep_bar: ProgressBar
var sleep_fill: StyleBoxFlat
var wave_button: Button
var speed_button: Button
var sound_button: Button
var food_button: Button
var menu_panel: PanelContainer
var menu_box: VBoxContainer
var _menu_refresh := Callable()


func _ready() -> void:
	layer = 10
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	add_child(root)
	_build_top_bar()
	Game.treats_changed.connect(_on_treats_changed)
	Game.sleep_changed.connect(_on_sleep_changed)
	Game.wave_changed.connect(_on_wave_changed)


# ---------------------------------------------------------------- Aufbau

func _make_theme() -> Theme:
	var th := Theme.new()
	th.default_font_size = 20
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.07, 0.06, 0.13, 0.85)
	panel.set_corner_radius_all(14)
	panel.set_content_margin_all(12)
	panel.border_color = Color(0.5, 0.45, 0.9, 0.5)
	panel.set_border_width_all(2)
	th.set_stylebox("panel", "PanelContainer", panel)

	var btn := StyleBoxFlat.new()
	btn.bg_color = Color(0.27, 0.21, 0.5)
	btn.set_corner_radius_all(10)
	btn.content_margin_left = 16
	btn.content_margin_right = 16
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


func _build_top_bar() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	root.add_child(margin)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	margin.add_child(row)

	var left := PanelContainer.new()
	row.add_child(left)
	var left_box := HBoxContainer.new()
	left_box.add_theme_constant_override("separation", 24)
	left.add_child(left_box)
	treats_label = _label("Leckerlis: 0", 22, Color(1.0, 0.85, 0.4))
	left_box.add_child(treats_label)
	wave_label = _label("Welle 0 / 10", 22, Color(0.85, 0.85, 1.0))
	left_box.add_child(wave_label)

	row.add_child(_spacer())

	var center := PanelContainer.new()
	row.add_child(center)
	var cbox := VBoxContainer.new()
	cbox.add_theme_constant_override("separation", 2)
	center.add_child(cbox)
	var sl := _label("Schlaftiefe", 15, Color(0.8, 0.78, 1.0))
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cbox.add_child(sl)
	sleep_bar = ProgressBar.new()
	sleep_bar.custom_minimum_size = Vector2(280, 18)
	sleep_bar.max_value = Game.MAX_SLEEP
	sleep_bar.value = Game.MAX_SLEEP
	sleep_bar.show_percentage = false
	sleep_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cbox.add_child(sleep_bar)

	row.add_child(_spacer())

	speed_button = Button.new()
	speed_button.text = "x1"
	speed_button.custom_minimum_size = Vector2(64, 52)
	speed_button.pressed.connect(func(): speed_pressed.emit())
	row.add_child(speed_button)
	sound_button = Button.new()
	sound_button.text = "Ton an"
	sound_button.add_theme_font_size_override("font_size", 15)
	sound_button.custom_minimum_size = Vector2(76, 52)
	sound_button.pressed.connect(func(): sound_pressed.emit())
	row.add_child(sound_button)
	food_button = Button.new()
	food_button.text = "Nassfutter\n40"
	food_button.add_theme_font_size_override("font_size", 15)
	food_button.custom_minimum_size = Vector2(120, 52)
	food_button.tooltip_text = "Speedy frisst im Schlaf und schläft danach tiefer. Nur zwischen den Wellen."
	food_button.pressed.connect(func(): food_pressed.emit())
	row.add_child(food_button)
	wave_button = Button.new()
	wave_button.text = "Welle 1 starten"
	wave_button.custom_minimum_size = Vector2(180, 52)
	wave_button.pressed.connect(func(): start_wave_pressed.emit())
	row.add_child(wave_button)


func _new_menu() -> void:
	hide_menu()
	menu_panel = PanelContainer.new()
	menu_panel.anchor_left = 0.5
	menu_panel.anchor_right = 0.5
	menu_panel.anchor_top = 1.0
	menu_panel.anchor_bottom = 1.0
	menu_panel.offset_top = -14
	menu_panel.offset_bottom = -14
	menu_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	menu_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(menu_panel)
	menu_box = VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 8)
	menu_panel.add_child(menu_box)


func _close_button() -> Button:
	var b := Button.new()
	b.text = "X"
	b.custom_minimum_size = Vector2(60, 72)
	b.pressed.connect(func(): close_pressed.emit())
	return b


# ---------------------------------------------------------------- Öffentliche API

func show_build_menu() -> void:
	_new_menu()
	menu_box.add_child(_label("Was soll hier hin?", 20, Color(0.85, 0.85, 1.0)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	menu_box.add_child(row)
	var buttons: Array = []
	for id in Tower.TYPES:
		var info: Dictionary = Tower.TYPES[id]
		var cost: int = info["levels"][0]["cost"]
		var col := VBoxContainer.new()
		row.add_child(col)
		var b := Button.new()
		b.text = "%s\n%d Leckerlis" % [info["name"], cost]
		b.custom_minimum_size = Vector2(210, 72)
		b.pressed.connect(func(): build_pressed.emit(id))
		col.add_child(b)
		var d := _label(info["desc"], 14, Color(0.75, 0.75, 0.88))
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(210, 0)
		col.add_child(d)
		buttons.append([b, cost])
	row.add_child(_close_button())
	_menu_refresh = func():
		for entry in buttons:
			entry[0].disabled = Game.treats < entry[1]
	_menu_refresh.call()


func show_tower_menu(t: Tower) -> void:
	_new_menu()
	var info := t.info()
	var s := t.stats()
	menu_box.add_child(_label("%s  -  Stufe %d" % [s["title"], t.level + 1], 20, Color(1.0, 0.9, 0.5)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	menu_box.add_child(row)
	if t.can_upgrade():
		var next: Dictionary = info["levels"][t.level + 1]
		var cost: int = next["cost"]
		var ub := Button.new()
		ub.text = "Upgrade: %s\n%d Leckerlis" % [next["title"], cost]
		ub.custom_minimum_size = Vector2(320, 72)
		ub.pressed.connect(func(): upgrade_pressed.emit())
		row.add_child(ub)
		_menu_refresh = func(): ub.disabled = Game.treats < cost
	else:
		var max_label := _label("Maximale Stufe!", 20, Color(1.0, 0.85, 0.4))
		max_label.custom_minimum_size = Vector2(320, 72)
		max_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		max_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(max_label)
		_menu_refresh = Callable()
	var sb := Button.new()
	sb.text = "Verkaufen\n+%d" % t.sell_value()
	sb.custom_minimum_size = Vector2(150, 72)
	sb.pressed.connect(func(): sell_pressed.emit())
	row.add_child(sb)
	row.add_child(_close_button())
	if _menu_refresh.is_valid():
		_menu_refresh.call()


func hide_menu() -> void:
	_menu_refresh = Callable()
	if menu_panel != null:
		menu_panel.queue_free()
		menu_panel = null


func set_wave_button(enabled: bool, next_wave: int) -> void:
	wave_button.disabled = not enabled
	wave_button.text = "Welle %d starten" % next_wave if enabled else "Welle läuft..."


func set_speed(factor: float) -> void:
	speed_button.text = "x%d" % int(factor)


func set_sound(on: bool) -> void:
	sound_button.text = "Ton an" if on else "Ton aus"


func set_food(enabled: bool, cost: int) -> void:
	food_button.disabled = not enabled
	food_button.text = "Nassfutter\n%d Leckerlis" % cost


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


func show_end(victory: bool) -> void:
	hide_menu()
	var overlay := ColorRect.new()
	overlay.color = Color(0.03, 0.02, 0.08, 0.0)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	center.add_child(box)
	var title_text := "Speedy hat durchgeschlafen!" if victory else "Speedy ist aufgewacht!"
	var sub_text := "Alle %d Wellen abgewehrt. Schnurr." % Game.TOTAL_WAVES if victory \
		else "Er hat es bis Welle %d geschafft. Jetzt ist er sauer." % Game.wave
	var title := _label(title_text, 52, Color(1.0, 0.85, 0.4) if victory else Color(1.0, 0.45, 0.4))
	title.add_theme_constant_override("outline_size", 12)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var sub := _label(sub_text, 24, Color(0.85, 0.85, 1.0))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)
	var again := Button.new()
	again.text = "Nochmal spielen"
	again.custom_minimum_size = Vector2(280, 64)
	again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	again.pressed.connect(func(): restart_pressed.emit())
	box.add_child(again)
	overlay.modulate.a = 0.0
	overlay.color.a = 0.7
	var tw := overlay.create_tween()
	tw.tween_property(overlay, "modulate:a", 1.0, 0.6)


# ---------------------------------------------------------------- Signale

func _on_treats_changed(value: int) -> void:
	treats_label.text = "Leckerlis: %d" % value
	if _menu_refresh.is_valid():
		_menu_refresh.call()


func _on_sleep_changed(value: float) -> void:
	var tw := sleep_bar.create_tween()
	tw.tween_property(sleep_bar, "value", value, 0.3).set_trans(Tween.TRANS_CUBIC)
	var ratio := value / Game.MAX_SLEEP
	sleep_fill.bg_color = Color(1.0, 0.35, 0.3).lerp(Color(0.55, 0.45, 1.0), ratio)


func _on_wave_changed(wave: int, total: int) -> void:
	wave_label.text = "Welle %d / %d" % [wave, total]
