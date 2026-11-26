extends SceneTree
## Weltrangliste unter schwierigen Bedingungen: ohne Verbindung (SN_API auf eine ungültige
## Adresse) oder mit dem echten Server. Öffnet die Liste, wechselt schnell die Tabellen,
## schliesst sie über "Mitmachen" (öffnet die Einstellungen), lädt die Szene neu, während
## noch Anfragen laufen, und öffnet die Liste erneut.

var main
var frames := 0
var phase := 0
var log_lines: Array = []

func _initialize() -> void:
	root.get_node("Game").persist = false

func _process(_d: float) -> bool:
	frames += 1
	if frames == 1:
		root.get_node("Game").campaign = false
		root.get_node("Game").show_setup = true
		change_scene_to_file("res://scenes/main.tscn")
	if frames == 5:
		main = current_scene
		main.hud.show_leaderboard()
		print("Liste geöffnet")
	if frames == 8:
		# schnell durch die Tabellen klicken (jeder Knopf löst eine Anfrage aus)
		for b in _buttons():
			if b.text in ["Kampagne", "Campaign", "Endlos", "Endless", "Schwer", "Hard"]:
				b.pressed.emit()
		print("Tabellen gewechselt")
	if frames == 12:
		for b in _buttons():
			if b.text in ["Mitmachen", "Join"]:
				b.pressed.emit()
				print("über Mitmachen geschlossen")
				break
	if frames == 14:
		# neues Spiel, während Anfragen noch unterwegs sind
		root.get_node("Game").pending_map = "china"
		reload_current_scene()
	if frames == 20:
		main = current_scene
		main.hud.show_leaderboard()
		print("Liste erneut geöffnet")
	if frames == 600:
		var texts: Array = []
		for b in _buttons():
			pass
		for l in _labels():
			if l.text != "" and l.get_parent() is GridContainer or l.text.begins_with("Dein") or l.text.begins_with("Your"):
				texts.append(l.text)
		print("Anzeige: ", " | ".join(texts.slice(0, 12)))
		for b in _buttons():
			if b.text in ["Fertig", "Done"]:
				b.pressed.emit()
		print("geschlossen")
	if frames == 900:
		print("ENDE ohne Absturz")
		return true
	return false


## Nur die Knöpfe der Weltranglisten-Tafel (nicht das Startmenü dahinter).
func _buttons() -> Array:
	for l in _labels():
		if l.text in ["Weltrangliste", "Leaderboard"] and l.get_parent() is VBoxContainer:
			return l.get_parent().find_children("*", "Button", true, false)
	return []


func _labels() -> Array:
	return root.find_children("*", "Label", true, false)
