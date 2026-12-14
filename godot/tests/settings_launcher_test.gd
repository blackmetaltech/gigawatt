extends SceneTree
## The launcher's profile (BM.settings) is only the default: seeds graphics until the player saves a graphics choice, then settings.cfg wins.
## Run: HOME=$(mktemp -d) godot --headless --path godot -s res://tests/settings_launcher_test.gd -- --bm-quality=ultra --bm-scale=0.75 --bm-vsync=0 --bm-fps=90
var fails := 0
func ck(name: String, ok: bool) -> void:
	print(("  ok   " if ok else "  FAIL ") + name)
	if not ok: fails += 1
func reset() -> void:
	Settings.preset = -1; Settings.render_scale = 0.0; Settings.vsync = 1; Settings.fps_cap = 0; Settings.window_mode = 1; Settings.gfx_chosen = false; Settings._seed = {}
func _init() -> void:
	run.call_deferred()
func run() -> void:
	await process_frame   # autoloads join the tree after _init
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Settings.PATH))
	reset(); Settings.load_all()
	ck("fresh run takes the launcher's quality, scale, vsync and fps", Settings.preset == 4 and is_equal_approx(Settings.render_scale, 0.75) and Settings.vsync == 0 and Settings.fps_cap == 90)
	Settings.volume = 0.5; Settings.save_all()
	ck("saving something else does not freeze the launcher's values", not Settings.gfx_chosen)
	reset(); Settings.load_all()
	ck("so a new launcher profile still applies on the next run", Settings.preset == 4 and Settings.volume == 0.5)
	Settings.preset = 1; Settings.save_all()
	ck("a graphics change in the game is remembered as the player's", Settings.gfx_chosen)
	reset(); Settings.load_all()
	ck("and wins over the launcher afterwards", Settings.preset == 1 and Settings.gfx_chosen)
	ck("settings.cfg is written through BmSave (a backup appears on the second write)", FileAccess.file_exists("user://settings.cfg.bak1"))
	var f := FileAccess.open("user://settings.cfg", FileAccess.WRITE); f.store_string("[a\nvolume="); f.close()
	reset(); Settings.load_all()
	ck("a torn settings.cfg falls back to its backup", Settings.volume == 0.5)
	print("%d failed" % fails)
	quit(1 if fails > 0 else 0)
