extends SceneTree
## Balance-Test: ein einfacher "Spieler-Bot" spielt mit echten Leckerlis.
## Er baut reihum die gewählten Türme auf die Plätze mit der besten Wegabdeckung,
## rüstet mit dem Rest auf und kauft ein Schaf, wenn Speedy unruhig wird.
## Umgebungsvariablen: SN_MAP, SN_DIFF, SN_WAVES, SN_LOADOUT (kommagetrennt),
## SN_HP (Faktor auf die Gegner-Lebenspunkte, zum Vergleichen), SN_BOSSES (feste Endgegner-Reihenfolge).

var main
var Game
var frames := 0
var act_t := 0
var next_type := 0
var order: Array = []
var tower_types := {}
var last_wave := -1
var hp_factor := float(OS.get_environment("SN_HP")) if OS.get_environment("SN_HP") != "" else 1.0
var diff := int(OS.get_environment("SN_DIFF")) if OS.get_environment("SN_DIFF") != "" else 1
var waves := int(OS.get_environment("SN_WAVES")) if OS.get_environment("SN_WAVES") != "" else 12


func _initialize() -> void:
	var g = root.get_node("Game")
	g.persist = false
	g.pending_map = OS.get_environment("SN_MAP") if OS.get_environment("SN_MAP") != "" else "garden"
	# Szene erst im ersten Bild laden: dann sind die gespeicherten Einstellungen schon
	# gelesen und werden nicht nachträglich über die Test-Einstellungen geschrieben.


func _setup_first_frame() -> void:
	var g = root.get_node("Game")
	g.persist = false
	g.campaign = false
	# SN_CAMPAIGN=n: Kampagnen-Level n (0 = erstes) mit den bis dahin freigeschalteten Türmen
	if OS.get_environment("SN_CAMPAIGN") != "":
		g.campaign = true
		g.campaign_done = int(OS.get_environment("SN_CAMPAIGN"))
		g.campaign_level = g.campaign_done
		g.campaign_progress = [g.campaign_done, g.campaign_done, g.campaign_done, g.campaign_done]
		g.campaign_diff = diff
		g.campaign_loadout = []
		g.sync_loadout()
	change_scene_to_file("res://scenes/main.tscn")


func _process(_d: float) -> bool:
	frames += 1
	if frames == 1:
		_setup_first_frame()
	if frames == 5:
		main = current_scene
		tower_types = load("res://scripts/tower.gd").TYPES
		Game = root.get_node("Game")
		Game.persist = false
		Game.difficulty = diff
		Game.endless = false
		Game.wave_count = waves
		if OS.get_environment("SN_LOADOUT") != "":
			Game.loadout = Array(OS.get_environment("SN_LOADOUT").split(",")).filter(func(t): return Game.available_towers().has(t))
		main._on_setup_play()
		if OS.get_environment("SN_BOSSES") != "":
			main.boss_bag = Array(OS.get_environment("SN_BOSSES").split(","))
		# Plätze nach Wegabdeckung sortieren
		var pts: PackedVector2Array = main.curve.get_baked_points()
		for i in main.spots.size():
			var n := 0
			for p in pts:
				if p.distance_to(main.spots[i]["pos"]) < 160.0:
					n += 1
			order.append([i, n])
		order.sort_custom(func(a, b): return a[1] > b[1])
		Engine.time_scale = 4.0
	if main == null:
		return false
	if Game.wave != last_wave:
		last_wave = Game.wave
		main.hp_mult *= hp_factor
	act_t += 1
	if act_t >= 20:
		act_t = 0
		_act()
	if not main.wave_active and not Game.over and Game.wave < Game.total_waves() and (Game.wave == 0 or diff == 0):
		main._start_wave()
	if Game.over or (Game.wave >= Game.total_waves() and not main.wave_active) or frames > 60000:
		print("BALANCE ", ("L%d " % (Game.campaign_level + 1)) if Game.campaign else "", Game.map_id, " diff=", diff, " hp*", hp_factor, " loadout=", ",".join(Game.loadout),
			" | Welle ", Game.wave, "/", Game.total_waves(), " | Schlaf ", int(Game.sleep), " | over=", Game.over,
			" | Türme ", _tower_count(), " | Schafe ", Game.sheep_bought, " | Leckerlis ", Game.treats)
		var sc: Dictionary = Game.final_score()
		print("SCORE kills=", sc["kill_pts"], " treats=", sc["treat_pts"], " sleep=", sc["sleep_pts"], " total=", sc["total"])
		return true
	return false


func _tower_count() -> int:
	var n := 0
	for s in main.spots:
		if s["tower"] != null:
			n += 1
	return n


func _act() -> void:
	if Game.over:
		return
	if Game.sleep <= 70.0 and main._sheep_available():
		main._buy_sheep()
	# 1. freien Platz bebauen
	for entry in order:
		var i: int = entry[0]
		if main.spots[i]["tower"] != null:
			continue
		var type_id: String = Game.loadout[next_type % Game.loadout.size()]
		if Game.treats >= int(tower_types[type_id]["levels"][0]["cost"]):
			main.selected_spot = i
			main._on_build(type_id)
			main._deselect()
			next_type += 1
			return
		break
	# 2. günstigstes Upgrade (erst wenn die Hälfte der Plätze bebaut ist)
	if _tower_count() < main.spots.size() / 2:
		return
	var best := -1
	var best_cost := 1 << 30
	for i in main.spots.size():
		var t = main.spots[i]["tower"]
		if t != null and t.can_upgrade() and t.upgrade_cost() < best_cost:
			best = i
			best_cost = t.upgrade_cost()
	if best >= 0 and Game.treats >= best_cost:
		main.selected_spot = best
		main._on_upgrade()
		main._deselect()
