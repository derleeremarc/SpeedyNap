extends Node
## Übersetzungen (Autoload "L"). L.t("KEY") liefert den Text in der aktuellen Sprache,
## L.arr("KEY") eine Liste (z.B. zufällige Sprüche).

const LANGS := ["de", "en"]

const S := {
	# --- HUD
	"TREATS": ["Leckerlis: %d", "Treats: %d"],
	"WAVE": ["Welle %d / %d", "Wave %d / %d"],
	"SLEEP": ["Schlaftiefe", "Sleep depth"],
	"SOUND_ON": ["Ton an", "Sound on"],
	"SOUND_OFF": ["Ton aus", "Sound off"],
	"WAVE_START": ["Welle %d starten", "Start wave %d"],
	"WAVE_AUTO": ["Welle %d (%d s)", "Wave %d (%d s)"],
	"WAVE_RUNNING": ["Welle läuft...", "Wave running..."],
	"UPGRADES": ["Upgrades: %d", "Upgrades: %d"],
	"UPGRADES_TIP": ["Springt zum nächsten Turm, den du dir aufrüsten kannst.",
		"Jumps to the next tower you can afford to upgrade."],
	"BUILD_TITLE": ["Was soll hier hin?", "What goes here?"],
	"COST": ["%d Leckerlis", "%d treats"],
	"LEVEL": ["%s  -  Stufe %d", "%s  -  Level %d"],
	"UPGRADE_TO": ["Upgrade:\n%s", "Upgrade:\n%s"],
	"MAX_LEVEL": ["Maximale Stufe!", "Max level!"],
	"SELL": ["Verkaufen\n+%d", "Sell\n+%d"],
	"TOO_POOR": ["Zu wenig Leckerlis!", "Not enough treats!"],
	# --- Banner
	"BANNER_START": ["Psst... Speedy schläft.", "Shh... Speedy is asleep."],
	"BANNER_WAVE": ["Welle %d", "Wave %d"],
	"BANNER_BOSS": ["Welle %d - ENDGEGNER: %s!", "Wave %d - BOSS: %s!"],
	"BANNER_CLEARED": ["Welle geschafft!  +%d Leckerlis", "Wave cleared!  +%d treats"],
	# --- Ende & Punkte
	"END_WIN": ["Speedy hat durchgeschlafen!", "Speedy slept right through!"],
	"END_WIN_SUB": ["Alle %d Wellen abgewehrt. Schnurr.", "All %d waves repelled. Purr."],
	"END_LOSE": ["Speedy ist aufgewacht!", "Speedy woke up!"],
	"END_LOSE_SUB": ["Er hat es bis Welle %d geschafft. Jetzt ist er sauer.", "He made it to wave %d. Now he's grumpy."],
	"PLAY_AGAIN": ["Nochmal spielen", "Play again"],
	"SCORE_KILLS": ["Verjagte Störenfriede (%d)", "Pests chased away (%d)"],
	"SCORE_TREATS": ["Übrige Leckerlis (%d)", "Leftover treats (%d)"],
	"SCORE_SLEEP": ["Schlaftiefe (%d %%)", "Sleep depth (%d %%)"],
	"SCORE_DIFF": ["Schwierigkeit: %s", "Difficulty: %s"],
	"SCORE_TOTAL": ["Punkte", "Score"],
	"NEW_RECORD": ["NEUER REKORD!", "NEW HIGH SCORE!"],
	"RECORD": ["Rekord: %d", "Best: %d"],
	"NO_RECORD": ["Noch kein Rekord", "No high score yet"],
	# --- Startmenü
	"MODE": ["Modus", "Mode"],
	"MODE_NORMAL": ["12 Wellen", "12 Waves"],
	"MODE_ENDLESS": ["Endlos", "Endless"],
	"NORMAL_DESC": ["Überstehe alle 12 Wellen.", "Survive all 12 waves."],
	"ENDLESS_DESC": ["Nach Welle 12 geht es ohne Pause weiter, bis Speedy aufwacht.",
		"After wave 12 it keeps going without a break until Speedy wakes up."],
	"ENDLESS_TIME": ["Endlos %s", "Endless %s"],
	"ENDLESS_BUTTON": ["ENDLOS!", "ENDLESS!"],
	"BANNER_ENDLESS": ["ENDLOS! Wie lange schläft Speedy noch?", "ENDLESS! How long can Speedy sleep?"],
	"BANNER_ENDLESS_BOSS": ["Achtung: %s!", "Watch out: %s!"],
	"SCORE_ENDLESS": ["Endlos durchgeschlafen (%s)", "Endless survived (%s)"],
	"END_ENDLESS_SUB": ["Er hat %s im Endlos-Modus durchgeschlafen.", "He slept through %s of endless mode."],
	"MAP": ["Karte", "Map"],
	"DIFFICULTY": ["Schwierigkeit", "Difficulty"],
	"LANGUAGE": ["Sprache", "Language"],
	"PLAY": ["Los geht's!", "Let's go!"],
	"PRIVACY": ["Datenschutz & Disclaimer", "Privacy & Disclaimer"],
	"EASY": ["Leicht", "Easy"],
	"MEDIUM": ["Mittel", "Medium"],
	"HARD": ["Schwer", "Hard"],
	"EASY_DESC": ["Du startest jede Welle selbst.", "You start every wave yourself."],
	"MEDIUM_DESC": ["Stärkere Gegner. Wellen starten nach 10 s automatisch. Punkte x1.5",
		"Tougher pests. Waves start automatically after 10 s. Score x1.5"],
	"HARD_DESC": ["Noch stärkere Gegner. Wellen starten nach 5 s automatisch. Punkte x2",
		"Even tougher pests. Waves start automatically after 5 s. Score x2"],
	"MAP_GARDEN": ["Garten", "Garden"],
	"MAP_LIVING": ["Wohnzimmer", "Living room"],
	"MAP_OFFICE": ["Büro", "Office"],
	"MAP_BEDROOM": ["Schlafzimmer", "Bedroom"],
	# --- Türme
	"T_YARN": ["Wollknäuel-Werfer", "Yarn Launcher"],
	"T_YARN_DESC": ["Wirft Wollknäuel. Trifft Boden und Luft.", "Throws balls of yarn. Hits ground and air."],
	"T_YARN_2": ["Knäuel-Kanone", "Yarn Cannon"],
	"T_YARN_3": ["Doppel-Knäuel-Gatling", "Twin Yarn Gatling"],
	"T_SPRINKLER": ["Rasensprenger", "Lawn Sprinkler"],
	"T_SPRINKLER_DESC": ["Nasse Flächenattacke, bremst. Nur Bodengegner.", "Wet area attack, slows. Ground only."],
	"T_SPRINKLER_2": ["Hochdruck-Sprenger", "High-Pressure Sprinkler"],
	"T_SPRINKLER_3": ["Monsun-Maschine 3000", "Monsoon Machine 3000"],
	"T_CUCUMBER": ["Gurkenkatapult", "Cucumber Catapult"],
	"T_CUCUMBER_DESC": ["Legt explosive Gurken auf den Weg. Katzen hassen das!", "Lays explosive cucumbers on the path. Cats hate them!"],
	"T_CUCUMBER_2": ["Essiggurken-Mörser", "Pickle Mortar"],
	"T_CUCUMBER_3": ["Gewürzgurken-Großbatterie", "Gherkin Grand Battery"],
	"T_LASER": ["Laserpointer", "Laser Pointer"],
	"T_LASER_DESC": ["Dauerstrahl auf alles. Katzen jagen den Punkt!", "Constant beam on everything. Cats chase the dot!"],
	"T_LASER_2": ["Laser-Kanone", "Laser Cannon"],
	"T_LASER_3": ["Disco-Laser-Inferno", "Disco Laser Inferno"],
	"T_CHILI": ["Chili-Flammenwerfer", "Chili Flamethrower"],
	"T_CHILI_DESC": ["Feuriger Flammenstrahl auf kurze Distanz. Setzt Gegner in Brand.", "Fiery short-range flame jet. Sets pests on fire."],
	"T_CHILI_2": ["Habanero-Hitze", "Habanero Heat"],
	"T_CHILI_3": ["Carolina-Reaper-Inferno", "Carolina Reaper Inferno"],
	# --- Gegner
	"E_MOUSE": ["Maus", "Mouse"],
	"E_CROW": ["Krähe", "Crow"],
	"E_KITTEN": ["Kätzchen", "Kitten"],
	"E_RACCOON": ["Waschbär", "Raccoon"],
	"E_TERRIER": ["Terrier", "Terrier"],
	"E_MARMOT": ["Murmeltier", "Marmot"],
	"E_BEES": ["Bienenschwarm", "Bee Swarm"],
	"E_BEAVER": ["Biber", "Beaver"],
	"E_MASTER": ["Herrchen", "Cat Dad"],
	"E_MISTRESS": ["Frauchen", "Cat Mom"],
	"E_ROBOT": ["Staubsaugerroboter", "Robot Vacuum"],
	"E_DOPPELGANGER": ["Speedys Doppelgänger", "Speedy's Doppelganger"],
	# --- Sprüche im Spiel
	"WOOF": ["WAU!", "WOOF!"],
	"WHISTLE": ["PFIFF!", "WHEEET!"],
	"BAD_KITTY": ["Böser Büsi!", "Bad kitty!"],
	"MASTER_LEAVES": ["Na gut... schlaf weiter.", "Fine... keep sleeping."],
	"MISTRESS_START": ["Zeit fürs Workout!", "Workout time!"],
	"MISTRESS_LEAVES": ["Training beendet. Duschen!", "Workout done. Shower time!"],
	"GNAW": ["*knabber*", "*gnaw*"],
	"THWACK": ["*KLATSCH*", "*THWACK*"],
	"BZZZ": ["Bzzzz!", "Bzzzz!"],
	"BOSS_LEAVES": ["Pfff! Ich geh ja schon...", "Pfff! Fine, I'm leaving..."],
	"ROBOT_DIES": ["*piep* Akku leer... *piiiep*", "*beep* Battery low... *beeeep*"],
	"STOLEN": ["-%d Leckerlis geklaut!", "-%d treats stolen!"],
	"SNUGGLE": ["*kuschel*", "*snuggle*"],
	"IS_THAT_SPEEDY": ["Ist das... Speedy?!", "Is that... Speedy?!"],
	"ROBOT_START": ["*piep* Reinigung gestartet.", "*beep* Cleaning started."],
	"YUM_CUCUMBER": ["Mjam, Gurke!", "Yum, cucumber!"],
	"SLURP_BOOM": ["Schlürf... BUMM!", "Slurp... BOOM!"],
	"EEK_CUCUMBER": ["IIIH, GURKE!!", "EEEK, CUCUMBER!!"],
	"SNORE": ["Rrrrchh... pfff", "Zzzrrrk... pfff"],
	"WAKE": ["MRRRAU!!", "MRRROW!!"],
}

const A := {
	"CAT_LINES": [["Ich bin Speedy!", "Miau? *unschuldig*", "Hier ist nix zu sehen", "Ich wohn hier!"],
		["I'm Speedy!", "Meow? *innocent*", "Nothing to see here", "I live here!"]],
	"KITTEN_LINES": [["*tapst heim*", "Mamaaa!", "mii!", "*schmoll*"],
		["*pads home*", "Mommyyy!", "mew!", "*pout*"]],
	# Der erste und dritte Eintrag sind Miau-Laute (dazu spielt ein Sound)
	"DREAM_LINES": [["miau...", "*schmatz*", "mrrr...", "...Thunfisch...", "*schnurr*"],
		["meow...", "*smack*", "mrrr...", "...tuna...", "*purr*"]],
	"MISTRESS_LINES": [["Nur noch 5 km!", "Sprint!", "Puh...", "Spinning!"], ["Just 5 more km!", "Sprint!", "Phew...", "Spinning!"]],
	"HIT_LINES": [["?!", "Hmpf!", "*grummel*", "Mrrr?!"], ["?!", "Hmph!", "*grumble*", "Mrrr?!"]],
}

var lang := "de"


func _index() -> int:
	return maxi(0, LANGS.find(lang))


func t(key: String) -> String:
	if not S.has(key):
		return key
	return S[key][_index()]


func arr(key: String) -> Array:
	return A[key][_index()] if A.has(key) else []


## Sprache des Systems bzw. Browsers: Deutsch, sonst Englisch.
func system_lang() -> String:
	return "de" if OS.get_locale_language() == "de" else "en"
