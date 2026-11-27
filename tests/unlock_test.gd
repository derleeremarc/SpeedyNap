extends SceneTree
## Freischalten der Schwierigkeiten: Level 10 auf einer Stufe öffnet die nächste.
##   godot --headless --path . -s tests/unlock_test.gd

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var g = root.get_node("Game")
	g.persist = false
	g.diff_open = 0
	g.campaign = true
	g.campaign_progress = [0, 0, 0, 0]
	g.campaign_scores = [[], [], [], []]
	var fails := 0
	var results := []
	# Leicht: Level 1 bis 10 gewinnen
	g.campaign_diff = 0
	for i in 10:
		g.campaign_level = i
		results.append(g.campaign_win(1000)["new_diff"])
	fails += int(results[8] != -1 or results[9] != 1 or not g.diff_unlocked(1, true) or g.diff_unlocked(2, true))
	print("Leicht Level 9 -> %d, Level 10 -> %d, Mittel offen %s, Schwer offen %s" % [results[8], results[9], g.diff_unlocked(1, true), g.diff_unlocked(2, true)])
	# Mittel: Level 1 bis 10
	g.campaign_diff = 1
	for i in 10:
		g.campaign_level = i
		g.campaign_win(1000)
	fails += int(not g.diff_unlocked(2, true) or g.diff_unlocked(3, false))
	print("Mittel 10 geschafft: Schwer offen %s, Extrem offen %s" % [g.diff_unlocked(2, true), g.diff_unlocked(3, false)])
	g.campaign_diff = 2
	for i in 10:
		g.campaign_level = i
		g.campaign_win(1000)
	fails += int(not g.diff_unlocked(3, false) or g.visible_difficulties() != 4)
	print("Schwer 10 geschafft: Extrem offen %s" % g.diff_unlocked(3, false))
	print("ENDE Fehler: %d" % fails)
	quit(1 if fails > 0 else 0)
