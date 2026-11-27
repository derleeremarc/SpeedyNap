extends SceneTree
## Ablauf des Startmenüs: Startseite -> Kampagnenkarte -> Level -> (Turmwahl) -> Spiel,
## zurück ins Menü, Wellenmodus mit Kartenwechsel und Turmwahl.
##   godot --headless --path . -s tests/menu_flow_test.gd

var step := 0
var frames := 0
var fails := 0


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var g = root.get_node("Game")
	g.persist = false
	g.campaign = false
	g.free_map = "garden"
	g.campaign_progress = [0, 0, 0, 0]
	g.campaign_done = 0
	g.campaign_level = 0
	g.show_setup = true
	g.menu_page = "home"
	change_scene_to_file("res://scenes/main.tscn")


func _check(ok: bool, what: String) -> void:
	print(("OK   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _overlay_has(cls: String) -> bool:
	var hud = current_scene.hud
	if hud.setup_overlay == null or not is_instance_valid(hud.setup_overlay):
		return false
	if cls == "":
		return true
	for n in hud.setup_overlay.find_children("*", cls, true, false):
		return true
	return false


func _process(_d: float) -> bool:
	frames += 1
	if frames < 8 or current_scene == null:
		return false
	frames = 0
	var g = root.get_node("Game")
	var main = current_scene
	step += 1
	match step:
		1:
			_check(g.map_id == "garden" and _overlay_has(""), "Startseite auf der zuletzt gewählten Karte")
			main._on_menu_page("campaign")
		2:
			_check(_overlay_has("CampaignMap"), "Kampagnenkarte offen")
			# Level 1: noch nichts zu wählen -> gleich los (mit der Karte des Levels)
			main._on_campaign_pick(0, 0)
		3:
			_check(g.campaign and g.map_id == "living" and not g.show_setup, "Level 1 läuft im Wohnzimmer")
			main._restart()
		4:
			_check(_overlay_has("CampaignMap"), "Menü führt zurück auf die Kampagnenkarte")
			# viele Türme frei: jetzt kommt die Turmwahl
			g.campaign_done = 12
			g.campaign_progress = [12, 0, 0, 0]
			main._on_campaign_pick(4, 0)
		5:
			_check(g.map_id == "city" and g.show_setup and g.menu_page == "loadout" and _overlay_has("GridContainer"), "Level 5: Turmwahl auf der Stadt-Karte")
			main._on_loadout_play(["yarn", "laser", "bricks", "chili", "dryer"])
			_check(not g.show_setup and g.loadout.has("chili"), "Spiel startet mit der Auswahl")
			main._restart()
		6:
			main._on_menu_page("waves")
		7:
			_check(not g.campaign and g.map_id == "garden" and _overlay_has(""), "Wellenmodus mit eigener Karte")
			main._on_setup_map(1)
		8:
			_check(g.map_id == g.free_map and g.free_map != "garden" and g.menu_page == "waves", "Kartenwechsel im Wellenmodus")
			main._on_menu_page("loadout")
		9:
			_check(_overlay_has("GridContainer"), "Turmwahl im Wellenmodus")
			main._on_loadout_play(g.loadout)
			_check(not g.show_setup, "Wellenmodus startet")
		10:
			print("ENDE Fehler: %d" % fails)
			quit(1 if fails > 0 else 0)
	return false
