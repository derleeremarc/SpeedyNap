extends SceneTree
## Bilder aller Menüseiten (mit Fenster starten):
##   godot --path . --resolution 1280x720 -s tests/menu_shots.gd -- <ausgabeordner>
## Fortschritt wird nur im Speicher gesetzt (nichts wird gespeichert).

var out := "user://menu_shots"
var step := -1
var frames := 0

const PAGES := [
	["home", false],
	["campaign", true],
	["campaign_medium", true],
	["waves", false],
	["loadout_campaign", true],
	["loadout_waves", false],
]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	_setup.call_deferred()


## Erst nach dem Laden der Einstellungen (das Game-Autoload ist dann bereit).
func _setup() -> void:
	var g = root.get_node("Game")
	g.persist = false
	root.get_node("L").lang = "de"
	g.campaign_progress = [12, 3, 0, 0]
	g.campaign_done = 12
	g.diff_open = 1
	g.campaign_scores = [[5200, 6100, 7000, 6900, 8800, 9100, 9900, 10400, 12100, 13800, 14100, 15600], [7000, 8100, 9400], [], []]
	g.campaign_level = 12
	_next()


func _next() -> void:
	step += 1
	frames = 0
	if step >= PAGES.size():
		quit()
		return
	var g = root.get_node("Game")
	var page: String = PAGES[step][0]
	g.campaign = PAGES[step][1]
	g.campaign_diff = 1 if page == "campaign_medium" else 0
	g.show_setup = true
	g.menu_page = page.split("_")[0]
	g.sync_loadout()
	change_scene_to_file("res://scenes/main.tscn")


func _process(_d: float) -> bool:
	frames += 1
	if frames == 30:
		root.get_texture().get_image().save_png(out.path_join("%s.png" % PAGES[step][0]))
		_next()
	return false
