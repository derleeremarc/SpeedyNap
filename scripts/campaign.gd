class_name Campaign
## Kampagne: Level für Level vom Wohnzimmer bis auf den Mond - und danach geht die Reise
## weiter auf die Alp und nach China. Jedes Level hat eine
## eigene Karte, Wellenzahl, feste Endgegner, erlaubte Gegner und schaltet einen Turm frei.

## Mit diesen Türmen beginnt die Kampagne
const START_TOWERS := ["yarn", "sprinkler"]

## map: Karte, waves: Anzahl Wellen, cap: höchste Wellen-Vorlage (Main.WAVES),
## hp/speed: Zähigkeit und Tempo (auf Leicht), bosses: {Welle: [Endgegner]}, enemies: neu erlaubte Gegner,
## reward: diese Türme werden nach dem Sieg freigeschaltet.
static var LEVELS: Array = [
	{"map": "living", "waves": 4, "cap": 3, "hp": 0.7, "speed": 0.95,
		"bosses": {4: ["robot"]}, "enemies": ["mouse", "kitten", "chicken"], "reward": ["cucumber"]},
	{"map": "bedroom", "waves": 5, "cap": 4, "hp": 0.75, "speed": 0.95,
		"bosses": {5: ["kids"]}, "enemies": ["crow", "snail"], "reward": ["laser"]},
	{"map": "office", "waves": 6, "cap": 5, "hp": 0.8, "speed": 1.0,
		"bosses": {3: ["robot"], 6: ["mistress"]}, "enemies": ["raccoon", "bees"], "reward": ["bubbles"]},
	{"map": "garden", "waves": 7, "cap": 6, "hp": 0.85, "speed": 1.0,
		"bosses": {4: ["master"], 7: ["neighbor"]}, "enemies": ["marmot", "beaver", "duck", "cow"], "reward": ["catnip"]},
	{"map": "city", "waves": 8, "cap": 7, "hp": 0.9, "speed": 1.0,
		"bosses": {4: ["postman"], 8: ["witnesses"]}, "enemies": ["terrier", "cloud"], "reward": ["chili"]},
	{"map": "xmas", "waves": 8, "cap": 8, "hp": 0.95, "speed": 1.0,
		"bosses": {4: ["santa"], 8: ["krampus"]}, "enemies": [], "reward": ["waffle", "snowball"]},
	{"map": "school", "waves": 9, "cap": 9, "hp": 1.0, "speed": 1.0,
		"bosses": {5: ["kids"], 9: ["teacher"]}, "enemies": [], "reward": ["bricks"]},
	{"map": "mountain", "waves": 10, "cap": 10, "hp": 1.05, "speed": 1.02,
		"bosses": {4: ["skier"], 7: ["rasta"], 10: ["snowcat"]}, "enemies": [], "reward": ["dryer"]},
	{"map": "dino", "waves": 11, "cap": 11, "hp": 1.12, "speed": 1.04,
		"bosses": {6: ["neighbor"], 11: ["trex"]}, "enemies": [], "reward": ["portal"]},
	{"map": "moon", "waves": 12, "cap": 11, "hp": 1.22, "speed": 1.05,
		"bosses": {4: ["mistress"], 8: ["doppelganger"], 12: ["ufo"]}, "enemies": [], "reward": ["gong"]},
	# Neue Level kommen hinten dazu (so bleibt der gespeicherte Fortschritt gültig).
	# Ab hier steigt der "Druck" nur noch sanft (tools/difficulty_table.gd), damit Extrem
	# sehr schwer, aber nicht unmöglich bleibt; "hp" ist deshalb nicht mehr stetig steigend.
	{"map": "alp", "waves": 12, "cap": 11, "hp": 1.2, "speed": 1.05,
		"bosses": {5: ["neighbor"], 9: ["master"], 12: ["alphorn"]}, "enemies": [], "reward": ["flak"]},
	{"map": "china", "waves": 13, "cap": 12, "hp": 1.19, "speed": 1.06,
		"bosses": {4: ["kids"], 8: ["witnesses"], 13: ["dragon"]}, "enemies": [], "reward": ["marbles"]},
	{"map": "rock", "waves": 13, "cap": 12, "hp": 1.22, "speed": 1.07,
		"bosses": {5: ["guitarist"], 9: ["kids"], 13: ["drummer"]}, "enemies": [], "reward": []},
	{"map": "ocean", "waves": 14, "cap": 13, "hp": 1.12, "speed": 1.08,
		"bosses": {5: ["shark"], 9: ["doppelganger"], 14: ["whale"]}, "enemies": [], "reward": []},
	{"map": "ireland", "waves": 14, "cap": 13, "hp": 1.1, "speed": 1.09,
		"bosses": {5: ["gnome"], 10: ["rasta"], 14: ["horseman"]}, "enemies": [], "reward": []},
	{"map": "oktoberfest", "waves": 14, "cap": 13, "hp": 1.17, "speed": 1.1,
		"bosses": {5: ["kids"], 10: ["neighbor"], 14: ["waitress"]}, "enemies": [], "reward": []},
	{"map": "ship", "waves": 15, "cap": 14, "hp": 1.15, "speed": 1.1,
		"bosses": {5: ["rasta"], 10: ["doppelganger"], 15: ["pirate"]}, "enemies": [], "reward": []},
	{"map": "castle", "waves": 15, "cap": 14, "hp": 1.12, "speed": 1.11,
		"bosses": {5: ["master"], 10: ["witnesses"], 15: ["knight"]}, "enemies": [], "reward": []},
	{"map": "dream", "waves": 15, "cap": 14, "hp": 1.25, "speed": 1.12,
		"bosses": {5: ["skier"], 10: ["doppelganger"], 15: ["sandman"]}, "enemies": [], "reward": []},
	{"map": "beach", "waves": 15, "cap": 14, "hp": 1.21, "speed": 1.12,
		"bosses": {5: ["kids"], 10: ["rasta"], 15: ["crab"]}, "enemies": [], "reward": []},
	{"map": "glacier", "waves": 16, "cap": 15, "hp": 1.3, "speed": 1.13,
		"bosses": {5: ["skier"], 10: ["snowcat"], 16: ["polarbear"]}, "enemies": [], "reward": []},
	{"map": "gym", "waves": 16, "cap": 15, "hp": 1.31, "speed": 1.13,
		"bosses": {5: ["kids"], 10: ["neighbor"], 16: ["gymbro"]}, "enemies": [], "reward": []},
	{"map": "retro", "waves": 16, "cap": 15, "hp": 1.3, "speed": 1.14,
		"bosses": {5: ["robot"], 10: ["ufo"], 16: ["retrobot"]}, "enemies": [], "reward": []},
	{"map": "carnival", "waves": 17, "cap": 16, "hp": 1.26, "speed": 1.15,
		"bosses": {5: ["guitarist"], 10: ["rasta"], 17: ["capoeira"]}, "enemies": [], "reward": []},
]


static func count() -> int:
	return LEVELS.size()


# ---------------------------------------------------------------- Wellenkurve
# Gilt für Kampagne und freies Spiel. Ziel: kein Sprung nach dem ersten Endgegner und
# trotzdem bis zur letzten Welle fordernd (sonst sind die Türme ab Welle 10 voll
# ausgebaut und man schaut nur noch zu).

## Zähigkeit der Gegner je Wellen-Vorlage: linear, ab Vorlage 7 etwas steiler.
static func wave_hp(t: float) -> float:
	return 1.0 + CURVE["hp_lin"] * t + CURVE["hp_quad"] * pow(maxf(0.0, t - CURVE["hp_quad_start"]), 2.0)


## Leckerlis je besiegtem normalem Gegner: ab Vorlage 6 schrittweise weniger (bis -30 %),
## damit nicht schon Mitte Level alles voll ausgebaut ist.
static func reward_scale(t: float) -> float:
	return maxf(CURVE["reward_min"], 1.0 - CURVE["reward_decay"] * maxf(0.0, t - CURVE["reward_start"]))


## Gewünschtes Gegner-Leben (ohne Endgegner, ohne Zähigkeit) einer Wellen-Vorlage:
## eine glatte Kurve statt der zackigen Vorlagen. Mit Endgegner kommen weniger normale Gegner.
## Kennzahlen der Kurven (zur Laufzeit veränderbar: Test-Einstellungen, siehe Tuning)
static var CURVE := {
	"hp_lin": 0.15, "hp_quad": 0.012, "hp_quad_start": 6.0,
	"reward_decay": 0.035, "reward_start": 5.0, "reward_min": 0.7,
	"target_base": 180.0, "target_lin": 170.0, "target_quad": 24.0,
	"boss_share": 0.6, "count_min": 0.6, "count_max": 2.2,
	"endless_hp": 0.15,
	"boss_base": 850.0, "boss_step": 170.0, "boss_mid_min": 0.15, "boss_mid_pow": 1.3,
}

static func wave_target(t: int) -> float:
	return CURVE["target_base"] + CURVE["target_lin"] * t + CURVE["target_quad"] * t * t


## Gruppen einer Welle so vergrössern bzw. verkleinern, dass ihr Leben der Kurve folgt.
## Die Abstände werden etwas enger bzw. weiter, damit die Welle ähnlich lang bleibt.
static func scale_groups(groups: Array, t: int) -> Array:
	var raw := 0.0
	var has_boss := false
	for g in groups:
		var d: Dictionary = Enemy.TYPES.get(g[0], {})
		if g[0] == "BOSS" or d.get("boss", false):
			has_boss = true
		elif not d.is_empty():
			raw += float(d["hp"]) * int(g[1])
	if raw <= 0.0:
		return groups
	var k := clampf(wave_target(t) * (float(CURVE["boss_share"]) if has_boss else 1.0) / raw,
		CURVE["count_min"], CURVE["count_max"])
	var out: Array = []
	for g in groups:
		var d: Dictionary = Enemy.TYPES.get(g[0], {})
		if g[0] == "BOSS" or d.get("boss", false):
			out.append(g)
			continue
		var n := maxi(1, int(round(int(g[1]) * k)))
		out.append([g[0], n, float(g[2]) * sqrt(float(g[1]) / n)])
	return out


static func level(i: int) -> Dictionary:
	return LEVELS[clampi(i, 0, LEVELS.size() - 1)]


## Türme, die nach so vielen geschafften Levels zur Verfügung stehen.
static func unlocked_towers(done: int) -> Array:
	var list: Array = START_TOWERS.duplicate()
	for i in mini(done, LEVELS.size()):
		list.append_array(LEVELS[i]["reward"])
	return list


## Gegner, die in Level i vorkommen dürfen (was frühere Level eingeführt haben, bleibt).
## Ab Level 6 sind alle dabei.
static func allowed_enemies(i: int) -> Array:
	if i >= 5:
		return []   # leer = alle
	var list: Array = []
	for k in i + 1:
		list.append_array(LEVELS[k]["enemies"])
	return list


## Welche Wellen-Vorlage in welcher Welle gespielt wird: gleichmässig von 0 bis "cap".
static func templates(i: int) -> Array:
	var lv := level(i)
	var n: int = lv["waves"]
	var cap: int = lv["cap"]
	var list: Array = []
	for w in n:
		list.append(int(round(float(w) * cap / maxf(1.0, n - 1.0))))
	return list


## Gegnergruppen einer Welle: die Vorlage ohne ihre Endgegner, nicht erlaubte Gegner
## durch erlaubte ersetzt (mit gleich viel Leben insgesamt), dazu die Endgegner des Levels.
static func wave_groups(i: int, wave: int, waves_table: Array) -> Array:
	var lv := level(i)
	var tpl: int = templates(i)[wave - 1]
	var allowed := allowed_enemies(i)
	var out: Array = []
	for group in waves_table[tpl]:
		var type_id: String = group[0]
		if type_id == "BOSS":
			continue
		var n: int = group[1]
		var delay: float = group[2]
		if not allowed.is_empty() and not allowed.has(type_id):
			var repl := _replacement(type_id, allowed)
			var ratio := float(Enemy.TYPES[type_id]["hp"]) / float(Enemy.TYPES[repl]["hp"])
			n = clampi(int(round(n * ratio)), 1, n * 3)
			delay = delay * float(group[1]) / float(n)
			type_id = repl
		out.append([type_id, n, delay])
	var bosses: Array = lv["bosses"].get(wave, [])
	for b in bosses:
		# Endgegner kommt nach der ersten Gruppe, wie in den normalen Wellen
		out.insert(mini(1, out.size()), [b, 1, 1.0])
	return out


## Erlaubter Ersatz: fliegt, wenn das Original fliegt (falls möglich), und hat
## möglichst ähnlich viel Leben.
static func _replacement(type_id: String, allowed: Array) -> String:
	var flying: bool = Enemy.TYPES[type_id]["flying"]
	var hp: float = Enemy.TYPES[type_id]["hp"]
	var best := ""
	var best_d := INF
	for pass_flying in [true, false]:
		for a in allowed:
			if pass_flying and bool(Enemy.TYPES[a]["flying"]) != flying:
				continue
			var d := absf(log(float(Enemy.TYPES[a]["hp"]) / hp))
			if d < best_d:
				best_d = d
				best = a
		if best != "":
			return best
	return allowed[0]


## Endgegner kommen in der Kampagne oft früher als im freien Spiel. Ihr Leben richtet
## sich deshalb nach dem Level: am Anfang etwa so zäh wie der Saugroboter, auf dem Mond voll.
## Bosse mitten im Level (nicht in der letzten Welle) sind nochmals etwas schwächer.
static func boss_scale(i: int, type_id: String, wave: int) -> float:
	var target: float = CURVE["boss_base"] + CURVE["boss_step"] * i
	# Zwischenbosse: je früher im Level, desto schwächer (man hat noch wenig gebaut)
	var n := int(level(i)["waves"])
	var lo: float = CURVE["boss_mid_min"]
	var mid := lo + (1.0 - lo) * pow(float(wave) / n, CURVE["boss_mid_pow"]) if wave < n else 1.0
	# der Festdrache besteht aus fünf Teilen: zählt wird das Leben aller zusammen
	var hp: float = Enemy.TYPES[type_id].get("total_hp", Enemy.TYPES[type_id]["hp"])
	return minf(1.0, target / hp) * mid


## Namen der Endgegner eines Levels (für das Menü).
static func boss_names(i: int) -> Array:
	var names: Array = []
	var bosses: Dictionary = level(i)["bosses"]
	var keys := bosses.keys()
	keys.sort()
	for w in keys:
		for b in bosses[w]:
			names.append(L.t(Enemy.TYPES[b]["name"]))
	return names
