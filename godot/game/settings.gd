class_name Settings
extends RefCounted
## User preferences (user://settings.cfg): volume, display, graphics, accessibility.

static var volume := 0.8
## Music and effects sit under the master volume. music_mode: "auto" (mood-driven shuffle), "off", or a catalog song id (loops that genre).
static var music_volume := 0.7
static var sfx_volume := 0.9
static var music_mode := "auto"
## UI size relative to the automatic size for this screen (1.0 = auto). Text boost multiplies on top. Both are limited so the
## interface never gets narrower than its layout needs (Layout.MIN_LOGICAL); see effective_ui_scale().
static var ui_scale := 1.0
static var text_boost := 1.0
## Layout class: "auto" picks desktop, handheld or phone from the device; or force one.
static var layout := "auto"
static var drawer_frac := -1.0   # share of the screen width a drawer takes, set by dragging its edge; -1 = the layout's default (30% on phones)
static var colorblind := false
static var reduced_motion := false
static var muted := false
static var high_contrast := false
## UI colour theme id (see Kit.THEMES).
static var theme := "midnight"
## The Site screen is shown for the first new game only; after that new games reuse the last look (Menu ▸ Change look edits it).
static var site_seen := false
## Graphics card: "auto" = the best one Vulkan offers (a discrete GPU when there is one), "dgpu" or "igpu" to force. Linux; applied by restarting.
static var gpu := "auto"
static var site_last := {}
## Graphics preset: -1 = auto-detect, else 0 Potato, 1 Low, 2 Balanced, 3 High, 4 Ultra.
static var preset := -1
## 3D render scale override (0 = the preset's own value). The UI always renders at native resolution.
static var render_scale := 0.0
## Display: 0 windowed, 1 fullscreen (borderless), 2 exclusive fullscreen.
static var window_mode := 1
## 0 off, 1 on, 2 adaptive
static var vsync := 1
## 0 = the preset's cap (display refresh or 40 on a Deck)
static var fps_cap := 0
## Guided first run: "on" until finished or dismissed, then "off" (restart it from the menu).
static var tutorial := "on"
static var tutorial_step := 0
const PATH := "user://settings.cfg"
const TIER_NAMES := ["Potato", "Low", "Balanced", "High", "Ultra"]

## Resolved at start: what the hardware looks like.
static var adapter := ""
static var integrated := false
static var deck := false
static var compat := false      # OpenGL compatibility renderer (no Forward+ effects)
static var detected := 2        # preset chosen by auto-detect

## The active tier (0-4), with the GW_QUALITY override (0-4) for benchmarks and tests.
static var quality: int:
	get:
		if OS.has_environment("GW_QUALITY"): return clampi(int(OS.get_environment("GW_QUALITY")), 0, 4)
		return detected if preset < 0 else clampi(preset, 0, 4)

static func detect() -> void:
	adapter = RenderingServer.get_video_adapter_name()
	var t := int(RenderingServer.get_video_adapter_type())   # RenderingDevice.DeviceType: 1 integrated, 2 discrete
	var low := adapter.to_lower()
	deck = OS.get_environment("SteamDeck") == "1" or "vangogh" in low or "custom gpu 0405" in low or "van gogh" in low
	integrated = t == 1 or "radeon graphics" in low or "uhd" in low or "iris" in low or "intel" in low
	compat = RenderingServer.get_current_rendering_method() != "forward_plus"
	detected = 2
	if deck: detected = 1
	elif compat: detected = 1
	elif integrated: detected = 1
	elif t == 2: detected = 4 if _high_end(low) else 3

## True for discrete cards fast enough for Ultra at 4K (RTX 3080 and up, 4070 and up, 5070 and up; RX 7800 XT and up, 9070 and up; Arc B-series is left at High).
static func _high_end(low: String) -> bool:
	var re := RegEx.new(); re.compile("(rtx|rx) ?(\\d{4})")
	var m := re.search(low)
	if m == null: return "quadro" in low or "rtx a" in low or "titan" in low
	var n := int(m.get_string(2)); var series := n / 1000; var model := n % 1000
	if m.get_string(1) == "rtx": return (series >= 4 and model >= 70) or (series == 3 and model >= 80)
	return (series == 7 and model >= 800) or series >= 9 and model >= 700

## Linux: make sure the game is on the right GPU. Vulkan fails when VK_ICD_FILENAMES names a missing driver file (then the engine silently
## falls back to OpenGL on the integrated GPU), and the Graphics card setting can force the discrete or integrated GPU. Both are fixed by starting
## the same executable again through `env`; returns true when a new process was started (the caller quits).
static func ensure_gpu() -> bool:
	if OS.get_name() != "Linux" or OS.has_environment("GW_NOREEXEC") or "--gw-relaunched" in OS.get_cmdline_args(): return false
	var icd := OS.get_environment("VK_ICD_FILENAMES"); var stale := false
	if icd != "":
		for f in icd.split(":"):
			if not FileAccess.file_exists(f): stale = true
	var env := PackedStringArray()
	if stale and gpu == "auto": env.append_array(["-u", "VK_ICD_FILENAMES"])
	elif gpu != "auto" and (stale or int(RenderingServer.get_video_adapter_type()) != (2 if gpu == "dgpu" else 1) or compat):
		var d := "/usr/share/vulkan/icd.d/"
		var want: Array = ["nvidia_icd.json"] if gpu == "dgpu" else ["radeon_icd.json", "radeon_icd.x86_64.json", "intel_icd.x86_64.json", "intel_icd.json"]
		var file := ""
		for w in want:
			if FileAccess.file_exists(d + w): file = d + w; break
		if file == "": return false
		env.append("VK_ICD_FILENAMES=" + file)
		if gpu == "dgpu": env.append_array(["__NV_PRIME_RENDER_OFFLOAD=1", "__VK_LAYER_NV_optimus=NVIDIA_only", "__GLX_VENDOR_LIBRARY_NAME=nvidia"])
		elif int(RenderingServer.get_video_adapter_type()) == 1 and not compat: return false
	if env.is_empty() or not (compat or gpu != "auto"): return false
	var args := PackedStringArray(); args.append_array(env); args.append(OS.get_executable_path()); args.append_array(OS.get_cmdline_args()); args.append("--gw-relaunched")
	return OS.create_process("/usr/bin/env", args) > 0

## A warning for the title screen when the game is not on the Vulkan renderer (usually a stale VK_ICD_FILENAMES makes Vulkan fail, and the game silently runs on the integrated GPU through OpenGL).
static func gpu_warning() -> String:
	if not compat or RenderingServer.get_current_rendering_method() != "gl_compatibility": return ""   # Forward Mobile (phones) is Vulkan, not a fallback
	var v := OS.get_environment("VK_ICD_FILENAMES")
	var why := "Vulkan could not start"
	if v != "" and not FileAccess.file_exists(v.split(":")[0]): why = "VK_ICD_FILENAMES points at a missing file (%s)" % v.split(":")[0]
	return "Running on %s with OpenGL (slow). %s. Start with scripts/gigawatt.sh, or unset VK_ICD_FILENAMES." % [adapter, why]

## Per-tier knobs. Everything the hall and the viewport read comes from here.
static func tier() -> Dictionary:
	var q := quality
	var fp := not compat
	var d := {
		"scale": [0.67, 0.75, 1.0, 1.0, 1.0][q], "aa": ["none", "fxaa", "fxaa", "msaa2", "msaa4"][q],
		"shadows": q >= 1, "shadow_size": [2048, 2048, 4096, 4096, 8192][q], "ssao": fp and q >= 2, "ssil": fp and q >= 3, "ssr": fp and q >= 3, "fog": fp and q >= 3,
		"glow": q >= 1, "lights": [0, 8, 24, 999, 999][q], "labels_far": q >= 2, "smoke": q >= 1, "grain_anim": q >= 2,
		"tex": [512, 512, 512, 1024, 1024][q], "normal_maps": q >= 1, "full_maps": q >= 2, "aniso": q >= 3, "reflections": fp and q >= 3, "fps": [40 if deck else 60, 40 if deck else 60, 40 if deck else 0, 40 if deck else 0, 40 if deck else 0][q],
		"face_lod": [2, 1, 1, 0, 0][q], "vis_scale": [0.5, 0.7, 1.0, 1.3, 1.6][q],
	}
	# Auto scale for weak GPUs on big panels: aim for about 1.3 megapixels of 3D.
	var rs := render_scale
	if rs <= 0.0:
		rs = d.scale
		if preset < 0 and q <= 1:
			var px := DisplayServer.window_get_size()   # the real render surface (a window, or the whole screen in fullscreen)
			var mp := float(maxi(1, px.x * px.y))
			rs = clampf(sqrt(1.3e6 / mp), 0.4, 1.0)
	d.scale = rs
	d["fsr"] = not integrated and not compat   # FSR costs about 10 ms at 4K on a small iGPU; plain bilinear upscaling is nearly free
	if OS.has_environment("GW_TIER_SET"):   # dev/bench: GW_TIER_SET="lights=8,tex=1024,ssao=0"
		for kv in OS.get_environment("GW_TIER_SET").split(","):
			var p := kv.split("=")
			if p.size() == 2 and d.has(p[0]): d[p[0]] = (float(p[1]) if "." in p[1] else (int(p[1]) if p[1].is_valid_int() else p[1])) if not (d[p[0]] is bool) else (p[1] == "1")
	return d

## The launcher's graphics profile (BM.settings, set from --bm-* and BLACKMETAL_PROFILE) is only the DEFAULT: it seeds the graphics values
## until the player changes one of them in the game and it is saved; after that settings.cfg wins and the launcher is ignored.
static var gfx_chosen := false
static var _seed := {}

static func _bm_settings() -> Dictionary:
	var ml := Engine.get_main_loop()
	var bm: Node = (ml as SceneTree).root.get_node_or_null("BM") if ml is SceneTree else null
	return bm.settings if bm != null and bm.get("settings") is Dictionary else {}

static func _seed_from_launcher() -> void:
	var b := _bm_settings()
	var q := {"low": 1, "medium": 2, "high": 3, "ultra": 4}
	if b.has("quality") and q.has(str(b.quality)): preset = q[str(b.quality)]
	if b.has("render_scale") and float(b.render_scale) > 0.0: render_scale = clampf(float(b.render_scale), 0.25, 1.0)
	if b.has("vsync"): vsync = 1 if int(b.vsync) != 0 else 0
	if b.has("fps_cap") and int(b.vsync if b.has("vsync") else 1) == 0: fps_cap = maxi(0, int(b.fps_cap))
	var args := OS.get_cmdline_args()
	if "--windowed" in args or "-w" in args: window_mode = 0
	elif "--fullscreen" in args or "-f" in args: window_mode = 1
	_seed = _gfx()

static func _gfx() -> Dictionary:
	return {"preset": preset, "render_scale": render_scale, "vsync": vsync, "fps_cap": fps_cap, "window_mode": window_mode}

static func load_all() -> void:
	detect()
	var c := ConfigFile.new()
	var text := BmSave.read_text(PATH)   # the file, or its newest readable backup
	if text == "" or c.parse(text) != OK:
		_seed_from_launcher()
		return
	volume = clampf(float(c.get_value("a", "volume", 0.8)), 0.0, 1.0)
	music_volume = clampf(float(c.get_value("a", "music_volume", 0.7)), 0.0, 1.0); sfx_volume = clampf(float(c.get_value("a", "sfx_volume", 0.9)), 0.0, 1.0); music_mode = str(c.get_value("a", "music_mode", "auto"))
	ui_scale = clampf(float(c.get_value("a", "ui_size", 1.0)), 0.7, 2.0)   # relative to auto (older files stored an absolute "ui_scale": ignored)
	text_boost = clampf(float(c.get_value("a", "text_boost", 1.0)), 1.0, 1.5)
	colorblind = bool(c.get_value("a", "colorblind", false)); reduced_motion = bool(c.get_value("a", "reduced_motion", false)); high_contrast = bool(c.get_value("a", "high_contrast", false))
	theme = str(c.get_value("a", "theme", "midnight")); drawer_frac = float(c.get_value("a", "drawer_frac", -1.0)); if drawer_frac > 0.0: drawer_frac = clampf(drawer_frac, 0.2, 0.92)
	layout = str(c.get_value("a", "layout", "auto")); if not layout in ["auto", "desktop", "handheld", "phone"]: layout = "auto"
	gpu = str(c.get_value("a", "gpu", "auto")); if not gpu in ["auto", "dgpu", "igpu"]: gpu = "auto"
	site_seen = bool(c.get_value("a", "site_seen", false)); var sl = c.get_value("a", "site_last", {}); site_last = sl if sl is Dictionary else {}
	preset = int(c.get_value("a", "preset", -1)); render_scale = float(c.get_value("a", "render_scale", 0.0))
	window_mode = clampi(int(c.get_value("a", "window_mode", 1)), 0, 2); vsync = clampi(int(c.get_value("a", "vsync", 1)), 0, 2); fps_cap = int(c.get_value("a", "fps_cap", 0))
	muted = bool(c.get_value("a", "muted", false)); tutorial = str(c.get_value("a", "tutorial", "on")); tutorial_step = int(c.get_value("a", "tutorial_step", 0))
	# files from before gfx_chosen existed: any non-default graphics value was the player's
	gfx_chosen = bool(c.get_value("a", "gfx_chosen", preset != -1 or render_scale != 0.0 or vsync != 1 or fps_cap != 0 or window_mode != 1))
	if not gfx_chosen: _seed_from_launcher()

static func save_all() -> void:
	var defaults := {"preset": -1, "render_scale": 0.0, "vsync": 1, "fps_cap": 0, "window_mode": 1}
	if not gfx_chosen and _gfx() != (defaults if _seed.is_empty() else _seed): gfx_chosen = true   # the player changed a graphics option
	var c := ConfigFile.new()
	var w := _gfx() if gfx_chosen else defaults   # still the launcher's default: write the game's own defaults, not the seeded values
	c.set_value("a", "volume", volume); c.set_value("a", "music_volume", music_volume); c.set_value("a", "sfx_volume", sfx_volume); c.set_value("a", "music_mode", music_mode)
	c.set_value("a", "muted", muted); c.set_value("a", "ui_size", ui_scale); c.set_value("a", "text_boost", text_boost)
	c.set_value("a", "colorblind", colorblind); c.set_value("a", "reduced_motion", reduced_motion); c.set_value("a", "high_contrast", high_contrast)
	c.set_value("a", "theme", theme); c.set_value("a", "layout", layout); c.set_value("a", "drawer_frac", drawer_frac); c.set_value("a", "gpu", gpu); c.set_value("a", "site_seen", site_seen); c.set_value("a", "site_last", site_last); c.set_value("a", "preset", w.preset); c.set_value("a", "render_scale", w.render_scale); c.set_value("a", "window_mode", w.window_mode); c.set_value("a", "vsync", w.vsync); c.set_value("a", "fps_cap", w.fps_cap)
	c.set_value("a", "tutorial", tutorial); c.set_value("a", "tutorial_step", tutorial_step); c.set_value("a", "gfx_chosen", gfx_chosen)
	BmSave.write_text(PATH, c.encode_to_text())   # atomic, with three backups (the old c.save could leave a torn file)

## UI scale actually used (the window's content_scale_factor): the automatic size for this screen and layout, times the player's
## UI size and text boost, limited so the logical viewport never gets smaller than the layout needs. Monotonic in both sliders.
static func effective_ui_scale(window: Window) -> float:
	Layout.update(window)
	var sz := Vector2(window.size)
	var s0 := maxf(minf(sz.x / 1920.0, sz.y / 1080.0), 0.01)   # the project's canvas_items stretch scale
	return total_ui_scale(window) / s0

## Pixels per logical pixel after UI size and text boost (clamped).
static func total_ui_scale(window: Window) -> float:
	var auto_t := Layout.total_scale(window)
	var t := auto_t * ui_scale * text_boost
	return clampf(t, 0.25, maxf(Layout.max_total(window), 0.25))

## What the two sliders actually give on this screen, relative to auto (1.0 = auto): for the Settings readout.
static func ui_pct_used(window: Window) -> float:
	return total_ui_scale(window) / maxf(0.01, Layout.total_scale(window))

## The largest UI size x text boost this screen allows (relative to auto).
static func ui_pct_max(window: Window) -> float:
	return Layout.max_total(window) / maxf(0.01, Layout.total_scale(window))

## Push the current values into the engine (call after load and after every change).
static func apply(window: Window) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	window.content_scale_factor = effective_ui_scale(window)
	if not OS.has_environment("GW_NODISPLAY"):
		var wm: int = [Window.MODE_WINDOWED, Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN][window_mode]
		if window.mode != wm and not OS.has_environment("GW_SHOT") and not OS.has_environment("GW_SMOKE"): window.mode = wm
	if not OS.has_environment("GW_NODISPLAY"): DisplayServer.window_set_vsync_mode([DisplayServer.VSYNC_DISABLED, DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_ADAPTIVE][vsync])
	apply_fps()

static var idle := false        # set by the app shell: paused and untouched for a while
static var focused := true
static func apply_fps() -> void:
	if OS.has_environment("GW_NOTHROTTLE"): Engine.max_fps = 0; return   # benchmarks and tests
	var cap: int = fps_cap if fps_cap > 0 else int(tier().fps)
	if cap >= 1000: cap = 0
	if not focused: cap = 10 if cap == 0 or cap > 10 else cap
	elif idle: cap = 30 if cap == 0 or cap > 30 else cap
	Engine.max_fps = cap

## Written to user://logs/gigawatt.log at start; also what the "Copy diagnostics" button copies.
static func diagnostics(window: Window) -> String:
	var v := str(ProjectSettings.get_setting("application/config/version", "dev"))
	return "GIGAWATT %s\nOS: %s %s\nRenderer: %s (%s)\nAdapter: %s  (integrated=%s deck=%s)\nWindow: %s  scale=%.2f  ui=%.2f\nPreset: %s%s  3D scale=%.2f  vsync=%d fpscap=%d\nGodot: %s" % [
		v, OS.get_name(), OS.get_version(), RenderingServer.get_current_rendering_method(), RenderingServer.get_current_rendering_driver_name(), adapter, str(integrated), str(deck),
		str(window.size), window.content_scale_factor, effective_ui_scale(window), TIER_NAMES[quality], " (auto)" if preset < 0 else "", float(tier().scale), vsync, fps_cap, Engine.get_version_info().string]

static func write_log(window: Window) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://logs"))
	var f := FileAccess.open("user://logs/gigawatt.log", FileAccess.WRITE)
	if f != null: f.store_string(diagnostics(window) + "\n"); f.close()
