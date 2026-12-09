extends SceneTree
## Schwierigkeit der Kampagne als Zahl: wie viel Gegner-Leben (mal Tempo) eine Welle hat,
## verglichen mit allen Leckerlis, die man bis zu ihrem Beginn verdienen kann.
## Ausgegeben wird je Level und Stufe der höchste Wert über alle Wellen ("Druck").
##   godot --headless --path . -s tools/difficulty_table.gd


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var waves_table: Array = load("res://scripts/main.gd").WAVES
	var camp = load("res://scripts/campaign.gd")
	var types: Dictionary = load("res://scripts/enemy.gd").TYPES
	var g = root.get_node("Game")
	print("Level              Leicht    Mittel    Schwer    Extrem")
	for i in camp.count():
		var lv: Dictionary = camp.level(i)
		var row := "%2d %-13s" % [i + 1, lv["map"]]
		for d in 4:
			var dhp: float = float(lv["hp"]) * float(g.CAMPAIGN_HP[d])
			var spd: float = float(lv["speed"]) * float(g.CAMPAIGN_SPEED[d])
			var treats := 200.0
			var worst := 0.0
			var worst_w := 0
			var worst_nb := 0.0
			var tpl: Array = camp.templates(i)
			for w in range(1, int(lv["waves"]) + 1):
				var hp_mult: float = camp.wave_hp(float(tpl[w - 1])) * dhp
				var hp := 0.0
				var gain := 0.0
				var hp_nb := 0.0
				for grp in camp.scale_groups(camp.wave_groups(i, w, waves_table), tpl[w - 1]):
					var t: Dictionary = types[grp[0]]
					var m: float = hp_mult
					if t.get("boss", false):
						m *= float(camp.boss_scale(i, grp[0], w))
					hp += float(t.get("total_hp", t["hp"])) * m * int(grp[1])
					if not t.get("boss", false):
						hp_nb += float(t["hp"]) * m * int(grp[1])
					gain += float(t["reward"]) * int(grp[1]) * (1.0 if t.get("boss", false) else camp.reward_scale(float(tpl[w - 1])))
				if hp * spd / treats > worst:
					worst_w = w
				worst = maxf(worst, hp * spd / treats)
				worst_nb = maxf(worst_nb, hp_nb * spd / treats)
				treats += gain
			row += "  %6.2f w%-2d o.B.%5.2f" % [worst, worst_w, worst_nb] if OS.get_environment("SN_DETAIL") != "" else "  %8.2f" % worst
		print(row)
	quit()
