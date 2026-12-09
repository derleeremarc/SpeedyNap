extends SceneTree
## Stärkerer Spieler-Bot fürs Balancing (spielt ungefähr wie ein geübter Spieler):
## - wählt eine sinnvolle Turm-Auswahl (Boden und Luft), baut auf die Plätze mit der besten
##   Wegabdeckung, die stärksten Türme auf die besten Plätze,
## - baut zuerst 6 Türme, rüstet dann die Türme auf den besten Plätzen auf und baut den Rest,
## - kauft ein Schaf erst, wenn Speedy fast wach ist,
## - startet auf Leicht die nächste Welle erst, wenn das Geld verbaut ist.
## Umgebungsvariablen: SN_CAMPAIGN (Level, 0 = erstes), SN_MAP, SN_DIFF, SN_WAVES, SN_HP (Faktor).
## Ausgabe: eine Zeile "BOT ...".

const PREFER := ["yarn", "bricks", "laser", "cucumber", "sprinkler", "chili", "flak", "waffle", "marbles", "gong", "snowball", "bubbles", "portal", "dryer", "catnip"]
const STRONG := ["laser", "bricks"]

var main
var Game
var frames := 0
var act_t := 0
var tower_types := {}
var order: Array = []      ## Plätze nach Abdeckung (beste zuerst)
var hp_factor := float(OS.get_environment("SN_HP")) if OS.get_environment("SN_HP") != "" else 1.0
var diff := int(OS.get_environment("SN_DIFF")) if OS.get_environment("SN_DIFF") != "" else 1
var waves := int(OS.get_environment("SN_WAVES")) if OS.get_environment("SN_WAVES") != "" else 12
var last_wave := -1
var built := 0
## SN_WAVELOG=1: je Welle Schlaf am Anfang und Ende, tiefster Wert, Leckerlis und Turmwert
var wave_sleep := 0.0
var wave_min := 100.0
var wave_log: Array = []


func _initialize() -> void:
	var g = root.get_node("Game")
	g.persist = false
	g.pending_map = OS.get_environment("SN_MAP") if OS.get_environment("SN_MAP") != "" else "garden"


func _setup_first_frame() -> void:
	var g = root.get_node("Game")
	g.persist = false
	g.campaign = false
	if OS.get_environment("SN_CAMPAIGN") != "":
		g.campaign = true
		g.campaign_done = int(OS.get_environment("SN_CAMPAIGN"))
		g.campaign_level = g.campaign_done
		g.campaign_progress = [g.campaign_done, g.campaign_done, g.campaign_done, g.campaign_done]
		g.campaign_diff = diff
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
		var avail: Array = Game.available_towers()
		var pick: Array = []
		for t in PREFER:
			if avail.has(t) and pick.size() < Game.max_towers():
				pick.append(t)
		Game.loadout = pick
		main._on_setup_play()
		var pts: PackedVector2Array = main.curve.get_baked_points()
		for i in main.spots.size():
			var n := 0
			for p in pts:
				if p.distance_to(main.spots[i]["pos"]) < 180.0:
					n += 1
			order.append([i, n])
		order.sort_custom(func(a, b): return a[1] > b[1])
		Engine.time_scale = 4.0
	if main == null:
		return false
	if OS.get_environment("SN_DEBUG") != "" and frames % 200 == 0:
		var bosses := []
		for e in main.get_tree().get_nodes_in_group("enemies"):
			if e.boss or Game.wave >= 5:
				bosses.append("%s %d/%d p%d dead%s vis%s pos%s" % [e.type_id, int(e.hp), int(e.max_hp), int(e.progress), e.dead, e.visible, e.position])
		print("DBG f", frames, " w", Game.wave, " sleep ", int(Game.sleep), " treats ", Game.treats, " built ", built, " ", bosses)
	if Game.wave != last_wave:
		if last_wave > 0:
			_log_wave(last_wave)
		last_wave = Game.wave
		main.hp_mult *= hp_factor
		wave_sleep = Game.sleep
		wave_min = Game.sleep
	wave_min = minf(wave_min, Game.sleep)
	act_t += 1
	if act_t >= 10:
		act_t = 0
		var acted := _act()
		if not acted and not main.wave_active and not Game.over and Game.wave < Game.total_waves():
			main._start_wave()
	if Game.wave == 0 and frames > 400 and not main.wave_active:
		main._start_wave()
	if Game.over or (Game.wave >= Game.total_waves() and not main.wave_active) or frames > 80000:
		print("BOT ", ("L%d " % (Game.campaign_level + 1)) if Game.campaign else "", Game.map_id, " diff=", diff,
			" hp*", hp_factor, " | Welle ", Game.wave, "/", Game.total_waves(), " | Schlaf ", int(Game.sleep),
			" | over=", Game.over, " | Türme ", built, " | Schafe ", Game.sheep_bought, " | ", ",".join(Game.loadout))
		if OS.get_environment("SN_WAVELOG") != "":
			_log_wave(Game.wave)
			print("WAVES ", " ".join(wave_log))
		return true
	return false


func _log_wave(w: int) -> void:
	var invested := 0
	for sp in main.spots:
		if sp["tower"] != null:
			invested += int(sp["tower"].invested)
	# Verlust in dieser Welle (Schafe zählen als gerettet: tiefster Wert gegen Anfang)
	wave_log.append("w%d:-%d(%d)$%d/%d" % [w, int(wave_sleep - wave_min), int(wave_min), Game.treats, invested])


## Eine Aktion; false = nichts mehr zu tun (Geld reicht für nichts Sinnvolles).
func _act() -> bool:
	if Game.over:
		return false
	if Game.sleep <= 30.0 and main._sheep_available():
		main._buy_sheep()
		return true
	var free_spot := -1
	var rank := 0
	for k in order.size():
		var i: int = order[k][0]
		if main.spots[i]["tower"] == null:
			free_spot = i
			rank = k
			break
	# 0. ab dem dritten Turm: ein Turm gegen Fliegendes nahe bei Speedy (Gewitterwolke)
	if built >= 2 and not _air_near_speedy():
		var near := -1
		var best := INF
		for i in main.spots.size():
			if main.spots[i]["tower"] == null:
				var dist: float = main.spots[i]["pos"].distance_to(main.speedy_pos)
				if dist < best:
					best = dist
					near = i
		var air: Array = Game.loadout.filter(func(t): return ["yarn", "flak", "laser"].has(t))
		if near >= 0 and best < 320.0 and not air.is_empty():
			var type_id: String = air[0]
			if Game.treats < int(tower_types[type_id]["levels"][0]["cost"]):
				return false
			main.selected_spot = near
			main._on_build(type_id)
			main._deselect()
			built += 1
			return true
	# 1. alle Plätze bebauen (starke Türme auf die besten), 2. dann aufrüsten, beste Plätze zuerst
	if free_spot >= 0:
		return _build(free_spot, rank)
	for k in order.size():
		var t = main.spots[order[k][0]]["tower"]
		if t != null and t.can_upgrade() and t.type_id != "catnip":
			if Game.treats >= t.upgrade_cost():
				main.selected_spot = order[k][0]
				main._on_upgrade()
				main._deselect()
				return true
			return false   # sparen
	return false


func _air_near_speedy() -> bool:
	for sp in main.spots:
		var t = sp["tower"]
		if t != null and tower_types[t.type_id]["air"] and sp["pos"].distance_to(main.speedy_pos) < 320.0:
			return true
	return false


func _build(spot: int, rank: int) -> bool:
	var strong: Array = Game.loadout.filter(func(t): return STRONG.has(t))
	var other: Array = Game.loadout.filter(func(t): return not STRONG.has(t))
	var type_id: String
	if rank < 4 and not strong.is_empty():
		type_id = strong[rank % strong.size()]
	elif not other.is_empty():
		type_id = other[(rank + built) % other.size()]
	else:
		type_id = Game.loadout[built % Game.loadout.size()]
	if Game.treats < int(tower_types[type_id]["levels"][0]["cost"]):
		return false
	main.selected_spot = spot
	main._on_build(type_id)
	main._deselect()
	built += 1
	return true
