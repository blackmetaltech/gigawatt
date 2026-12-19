class_name ProcureScreen
extends Control
## Procurement: Guided planner (platform -> how many -> how to buy -> hall check -> BOM -> order) and the advanced Parts bin.

var app
static var next_tab := OS.get_environment("GW_PTAB")
var tab := "plan"
var road_open := ""
var plat := ""
var want := 64
var tier_sel := ""
var pmsg: Dictionary = {}
var kind := "accelerator"
var vendor := "all"
var future := false
var sel := ""
var qty := 8
var spares := true
var bmsg := ""
var folds := {}
const KINDS := ["accelerator", "cpu", "nic", "switch", "cable", "chassis", "rack", "power", "cooling", "storage", "memory", "nvme"]
const TIER := {"diy": ["DIY", "Build it yourself"], "oem": ["OEM", "OEM integrated rack"], "turnkey": ["TURNKEY", "Turnkey / reference"]}

func _ready() -> void: set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

const BK := preload("res://ui/build_keep.gd")
func refresh() -> void: BK.refresh(self, app, _rebuild)

func _rebuild() -> void:
	if showroom != null and showroom.get_parent() != null: showroom.get_parent().remove_child(showroom)   # keep the turntable (and its spin) across refreshes
	for c in get_children(): c.queue_free()
	if next_tab != "": tab = next_tab; next_tab = ""
	var root := VBoxContainer.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_theme_constant_override("separation", 10); add_child(root)
	var hd := Kit.head_row(8); root.add_child(hd)
	if Layout.phone:   # the drawer tab already says Procure: three even tabs, no title that looks like a button
		hd.add_theme_constant_override("separation", 10)
		for t in [["plan", "Plan"], ["parts", "Parts"], ["road", "Roadmap"]]:
			var tb := Kit.btn(t[1], func(): tab = t[0]; refresh(), Kit.on_kind() if tab == t[0] else "", 15); tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hd.add_child(tb)
		if tab == "road": _roadmap(root)
		elif tab == "plan": _planner(root)
		else: _parts(root)
		return
	hd.add_child(Kit.label("PROCUREMENT", 26, Kit.TX))
	hd.add_child(Kit.btn("Guided planner", func(): tab = "plan"; refresh(), Kit.on_kind() if tab == "plan" else ""))
	hd.add_child(Kit.btn("Parts bin (advanced)", func(): tab = "parts"; refresh(), Kit.on_kind() if tab == "parts" else ""))
	hd.add_child(Kit.btn("Roadmap", func(): tab = "road"; refresh(), Kit.on_kind() if tab == "road" else ""))
	if tab == "road": _roadmap(root)
	elif tab == "plan": _planner(root)
	else: _parts(root)

# ---------- guided planner ----------
func _state(p: String) -> Dictionary:
	var b: Bridge = app.b; var ts := b.templates.filter(func(t): return t.platform == p)
	var a: Dictionary = ts[0]; var y := b.year(); var from: float = a.availableFrom; var eol = a.get("eolAfter")
	var pre := false; var ships := 0
	if y < from:
		var qq: Dictionary = b.q("quote", [a.id, 1]); pre = qq.unavailable.is_empty(); ships = int(qq.get("ships", 0))
	return {"ts": ts, "from": from, "live": (y >= from and (eol == null or y <= float(eol))) or pre, "future": y < from, "pre": pre, "ships": ships}

var showroom: Showroom

func _vendor_of(chassis: String) -> String:
	return "nvidia" if chassis.begins_with("nv") else ("cerebras" if chassis.begins_with("cb") else ("tenstorrent" if chassis.begins_with("tt") else ("intel" if chassis.begins_with("int") else "amd")))

func _showroom(c1: VBoxContainer, platforms: Array, t: Dictionary, f: Dictionary, checks: Array) -> void:
	var b: Bridge = app.b; var st := _state(plat)
	if showroom == null: showroom = Showroom.new()
	var row: BoxContainer = VBoxContainer.new() if Layout.touch else HBoxContainer.new()   # touch: preview above, facts below
	row.add_theme_constant_override("separation", 10); c1.add_child(row)
	var left := VBoxContainer.new(); left.size_flags_horizontal = Control.SIZE_EXPAND_FILL; left.size_flags_stretch_ratio = 1.7; left.add_theme_constant_override("separation", 6); row.add_child(left)
	left.add_child(showroom)
	var vh := get_viewport().get_visible_rect().size.y   # short landscape phones: a smaller turntable, the facts stay in view
	showroom.custom_minimum_size.y = 400.0 if not Layout.compact else clampf(vh * 0.27, 120.0, 280.0)
	showroom.set_spec(RackModel.spec_from_template(b, t, f), not st.live)
	var tb := HBoxContainer.new(); tb.add_theme_constant_override("separation", 8); left.add_child(tb)
	var door_b := Kit.btn("Door: open" if showroom.door_open else "Door: closed", func(): showroom.set_door(not showroom.door_open); app.sfx("click"); refresh(), Kit.on_kind() if showroom.door_open else "", 14)
	var cab_b := Kit.btn("Cables: on" if showroom.cables_on else "Cables: off", func(): showroom.set_cables(not showroom.cables_on); app.sfx("click"); refresh(), Kit.on_kind() if showroom.cables_on else "", 14)
	tb.add_theme_constant_override("separation", 10); tb.add_child(door_b)
	tb.add_child(cab_b)
	if not Layout.phone: tb.add_child(Kit.label("Drag to spin" if Layout.touch else "Drag to spin · wheel to zoom", 13, Kit.DIM))
	# overlay card: what it is, and whether your hall can take it
	var card := PanelContainer.new(); card.add_theme_stylebox_override("panel", Kit.card_sb(Kit.accent, Kit.PANEL_FILL, 2, 12)); card.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(card)
	var cv := VBoxContainer.new(); cv.add_theme_constant_override("separation", 6); card.add_child(cv)
	var vend := _vendor_of(str(t.tray.chassisId))
	var hr := HBoxContainer.new(); hr.add_theme_constant_override("separation", 8); cv.add_child(hr); hr.add_child(Logo.make(vend.capitalize(), 34.0)); hr.add_child(Kit.label(plat, 17, Kit.TX if st.live else Kit.DIM, true))
	var status := "In stock" if st.live and not st.pre else ("PRE-ORDER · ships %s" % Kit.date_of(st.ships) if st.pre else ("Ships %d (locked)" % int(st.from) if st.future else "End of sale"))
	cv.add_child(Kit.chip(status.to_upper(), Kit.GR if st.live else Kit.AM, 12))
	cv.add_child(Kit.stats([["Accel / rack", str(int(f.accels))], ["Power", "%d kW" % int(f.kWPerRack)], ["Memory", "%s TB" % Kit.num(f.memGB / 1000.0, 1)], ["Cooling", str(t.rack.cooling)]], 2))
	var ok := true; for c in checks: if not c.ok: ok = false
	var lamp := HBoxContainer.new(); lamp.add_theme_constant_override("separation", 8); cv.add_child(lamp)
	var dot := ColorRect.new(); dot.color = Kit.GR if ok else Kit.RD; dot.custom_minimum_size = Vector2(14, 14); dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER; lamp.add_child(dot)
	lamp.add_child(Kit.label("Your hall can take it" if ok else "Your hall needs work first", 14, Kit.GR if ok else Kit.RD, true))
	# carousel: one row that scrolls sideways, with ◀ ▶ that step to the previous / next platform. A vertical wheel or drag over it
	# scrolls the page, never gets trapped turning into a sideways scroll.
	var crow := HBoxContainer.new(); crow.add_theme_constant_override("separation", 6); c1.add_child(crow)
	var pi := platforms.find(plat)
	var prv := Kit.btn("◀", func(): plat = platforms[posmod(pi - 1, platforms.size())]; tier_sel = ""; app.sfx("click"); refresh(), "", 16); prv.custom_minimum_size.x = maxf(44.0, Layout.tap()); prv.tooltip_text = "Previous platform"
	var nxt := Kit.btn("▶", func(): plat = platforms[posmod(pi + 1, platforms.size())]; tier_sel = ""; app.sfx("click"); refresh(), "", 16); nxt.custom_minimum_size.x = maxf(44.0, Layout.tap()); nxt.tooltip_text = "Next platform"
	var sc := ScrollContainer.new(); sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.custom_minimum_size = Vector2(0, 92); sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	crow.add_child(prv); crow.add_child(sc); crow.add_child(nxt)
	sc.gui_input.connect(_wheel_to_page.bind(sc))
	var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 8); sc.add_child(hb)
	var sel_i := 0
	for i in platforms.size():
		var p: String = platforms[i]; var ps := _state(p); var a: Dictionary = ps.ts[0]; var on: bool = p == plat
		if on: sel_i = i
		var chip := PanelContainer.new(); chip.custom_minimum_size = Vector2(200, 0)
		chip.add_theme_stylebox_override("panel", Kit.sb(Kit.SEL if on else Kit.PANEL, Kit.CY if on else Kit.LINE, 8, 2 if on else 1, 8))
		var ch := HBoxContainer.new(); ch.add_theme_constant_override("separation", 8); chip.add_child(ch)
		var lg := Logo.make(_vendor_of(str(a.tray.chassisId)).capitalize(), 28.0); lg.modulate = Color(1, 1, 1, 1.0 if ps.live else 0.45); ch.add_child(lg)
		var cvv := VBoxContainer.new(); cvv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ch.add_child(cvv)
		cvv.add_child(Kit.label(p, 13, Kit.TX if ps.live else Kit.DIM, true))
		cvv.add_child(Kit.label("PRE-ORDER" if ps.pre else ("ships %d" % int(ps.from) if ps.future else ("end of sale" if not ps.live else "available")), 13, Kit.GR if ps.live else Kit.AM))
		var click := Button.new(); click.flat = true; click.set_anchors_preset(Control.PRESET_FULL_RECT); click.focus_mode = Kit.focus_mode()
		click.pressed.connect(func(): plat = p; tier_sel = ""; app.sfx("click"); refresh())   # locked ones too: they show as silhouettes
		chip.add_child(click); hb.add_child(chip)
	sc.scroll_horizontal = maxi(0, sel_i * 208 - 200)

func _planner(root: Control) -> void:
	var b: Bridge = app.b
	var platforms := []
	for t in b.templates:
		if not platforms.has(t.platform): platforms.append(t.platform)
	if plat == "" or not platforms.has(plat):
		plat = platforms[0]
		for p in platforms:
			if _state(p).live: plat = p; break
	var ts: Array = _state(plat).ts
	var t: Dictionary = ts[1] if ts.size() > 1 else ts[0]
	for x in ts:
		if x.id == tier_sel: t = x
	var f: Dictionary = b.q("templateFacts", [t.id])
	var racks := int(b.q("racksFor", [t.id, want]))
	var q: Dictionary = b.q("quote", [t.id, racks])
	var checks: Array = b.q("hallChecks", [t.id, racks])
	var cant_afford: bool = q.cost > b.g.cash
	var lr := Kit.cols2(root)   # one scrolling column: the drawer is too narrow for three
	# --- step 1: the platform showroom (turntable rack + overlay card) and a one-row carousel
	var c1: VBoxContainer = lr[0]
	c1.add_child(Kit.chip("1 · PLATFORM", Kit.accent, 13))
	_showroom(c1, platforms, t, f, checks)
	# --- column 2: description, how many, how to buy
	var c2: VBoxContainer = lr[0]
	if Layout.phone:
		var mp := Kit.fold_panel("More: how this works", "p_help", folds, func(): refresh(), false, c2, true)
		mp[1].add_child(Kit.label("Pick a platform, say how many accelerators you want, then choose DIY (cheapest), OEM, or turnkey (priciest, fastest). Check the hall can feed and cool it before you order.", 13, Kit.DIM, true)); mp[1].add_child(Kit.terms_tip(app))
	else: c2.add_child(Kit.tip("Pick a platform (a GPU generation, pre-engineered), say how many accelerators you want, then choose DIY (cheapest, you integrate), an OEM rack, or a turnkey one (priciest, fastest). Check the hall can feed and cool it before you order."))
	if not Layout.phone: c2.add_child(Kit.terms_tip(app))
	var pa := Kit.panel(plat, false, c2)
	if Layout.phone:
		pa[1].add_child(Kit.label(str(t.codex.summary), 14, Kit.TX, true))
		var mx := Kit.fold_panel("More: details", "p_more", folds, func(): refresh(), false, pa[1], true)
		mx[1].add_child(Kit.label(t.codex.explain, 13, Kit.DIM, true))
		mx[1].add_child(Kit.stats([["Accel / rack", str(int(f.accels))], ["Scale-up", str(int(f.scaleUp))], ["Memory / rack", "%s TB" % Kit.num(f.memGB / 1000.0, 1)], ["Power / rack", "%d kW" % int(f.kWPerRack)]], 2))
	else:
		pa[1].add_child(Kit.label(t.codex.explain, 14, Kit.TX, true))
		pa[1].add_child(Kit.stats([["Accel / rack", str(int(f.accels))], ["Scale-up", str(int(f.scaleUp))], ["Memory / rack", "%s TB" % Kit.num(f.memGB / 1000.0, 1)], ["Power / rack", "%d kW" % int(f.kWPerRack)]]))
	var ph := Kit.panel("2 · How many accelerators?", false, c2)
	# whole racks only: the slider runs from 1 rack to 64 racks of this platform; − / + step one rack; the number is the accelerator count
	var per := maxi(1, int(f.accels))
	var vr := HBoxContainer.new(); vr.add_theme_constant_override("separation", 10); ph[1].add_child(vr)
	lbl_hint = Kit.label(Kit.num(racks * per), 28, Kit.CY); vr.add_child(lbl_hint)
	vr.add_child(Kit.label("accelerators  ·  %s of %d" % ["1 rack" if racks == 1 else "%d racks" % racks, per], 14, Kit.DIM, true))
	var hr := HBoxContainer.new(); hr.add_theme_constant_override("separation", 10); ph[1].add_child(hr)
	# Kit.slider adds the − / + step buttons and a finger-sized thumb on touch layouts; one step = one rack.
	var sl := Kit.slider(clampi(racks, 1, 64), 1, 64, 1, func(_v): pass)
	sl.exp_edit = false; sl.set_value_no_signal(clampi(racks, 1, 64))   # linear: one notch per rack
	if not Layout.touch:   # mouse / pad: explicit − / + as well
		var mb := Kit.btn("−", func(): want = clampi(racks - 1, 1, 64) * per; app.sfx("click"); refresh(), "", 18); mb.disabled = racks <= 1; hr.add_child(mb)
	Kit.on_set(sl, func(v): want = int(v) * per; app.sfx("click"); refresh())
	sl.value_changed.connect(func(v): if is_instance_valid(lbl_hint): lbl_hint.text = Kit.num(int(v) * per))
	hr.add_child(sl)
	if not Layout.touch:
		var pb := Kit.btn("+", func(): want = clampi(racks + 1, 1, 64) * per; app.sfx("click"); refresh(), "", 18); pb.disabled = racks >= 64; hr.add_child(pb)
	var pf: float = f.tflopsFp8 if f.tflopsFp8 > 0 else f.tflopsBf16
	ph[1].add_child(Kit.label(("= %d rack%s · %s PFLOPS · %d kW" % [racks, "s" if racks > 1 else "", Kit.num(racks * pf / 1000.0, 1), int(racks * f.kWPerRack)]) if Layout.phone else "= %d rack%s · %s PFLOPS %s · %s TB memory · %d kW" % [racks, "s" if racks > 1 else "", Kit.num(racks * pf / 1000.0, 1), "FP8" if f.tflopsFp8 > 0 else "BF16", Kit.num(racks * f.memGB / 1000.0, 1), int(racks * f.kWPerRack)], 14, Kit.DIM, true))
	var pt := Kit.panel("3 · How do you want to buy it?", false, c2)
	var tg := GridContainer.new(); tg.columns = 1 if Layout.phone else 3; tg.add_theme_constant_override("h_separation", 10); tg.add_theme_constant_override("v_separation", 10); pt[1].add_child(tg)
	for x in ts:
		var qq: Dictionary = b.q("quote", [x.id, racks]); var on2: bool = x.id == t.id
		var tc := PanelContainer.new(); tc.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tc.add_theme_stylebox_override("panel", Kit.sb(Kit.SEL if on2 else Kit.PANEL, Kit.CY if on2 else Kit.LINE, 10, 2 if on2 else 1, 10))
		var tv := VBoxContainer.new(); tv.add_theme_constant_override("separation", 3); tc.add_child(tv)
		tv.add_child(Kit.label(TIER[x.tier][0], 13, Kit.CY))
		var tname: String = x.name if x.tier == "turnkey" else (("%s rack" % x.integrator.capitalize()) if x.tier == "oem" else TIER[x.tier][1])
		tv.add_child(Kit.label(tname, 14, Kit.TX, true)); tv.add_child(Kit.label(Kit.usd(qq.cost), 18, Kit.CY))
		tv.add_child(Kit.label("%d mo lead · +%d%%" % [qq.lead, int(round(x.premium * 100.0))], 12, Kit.DIM)); if not Layout.phone: tv.add_child(Kit.label(x.tagline, 12, Kit.TX, true))
		var tb := Button.new(); tb.flat = true; tb.set_anchors_preset(Control.PRESET_FULL_RECT); tb.focus_mode = Kit.focus_mode(); tb.pressed.connect(func(): tier_sel = x.id; app.sfx("click"); refresh()); tc.add_child(tb)
		tg.add_child(tc)
	if not Layout.phone: pt[1].add_child(Kit.label("⚖  " + t.codex.tradeoffs[0], 13, Kit.DIM, true))
	# --- column 3: hall check, BOM, order
	var c3: VBoxContainer = lr[0]
	var hc := Kit.panel("4 · Does your hall have room?", true, c3)
	for c in checks: hc[1].add_child(Kit.issue("info" if c.ok else "error", "✓ OK · %s" % c.label if c.ok else "✗ Action needed · %s" % c.label, "" if (Layout.phone and c.ok) else c.detail))
	hc[1].add_child(Kit.btn("Open Build →", func(): app.go("facility"), "", 14))
	var bm := Kit.panel("Bill of materials · %d rack%s" % [racks, "s" if racks > 1 else ""], false, c3)
	var rows := []
	for l in q.lines: rows.append(["%d× %s" % [l.n, l.name], Kit.label(Kit.usd(l.total), 14, Kit.TX)])
	var tbl := Kit.table(["Part", "Cost"], rows)
	if Layout.phone:
		var bf := Kit.fold_panel("Parts list (%d)" % rows.size(), "p_bom", folds, func(): refresh(), false, bm[1], true); bf[1].add_child(tbl)
	else: bm[1].add_child(tbl)
	var tot := HBoxContainer.new(); tot.add_child(Kit.label("TOTAL", 16)); var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tot.add_child(sp); tot.add_child(Kit.label(Kit.usd(q.cost), 18, Kit.CY)); bm[1].add_child(tot)
	bm[1].add_child(Kit.label("Cash %s · arrives ~%s" % [Kit.usd(b.g.cash), Kit.date_of(b.g.month + q.lead)], 13, Kit.DIM, true))
	if q.capped.size() > 0: bm[1].add_child(Kit.label("Allocation limits: " + ", ".join(q.capped), 13, Kit.AM, true))
	var is_pre: bool = q.get("preorder", false)
	if is_pre and Layout.phone: bm[1].add_child(Kit.label("PRE-ORDER: ships %s, cancel refunds 90%%." % Kit.date_of(int(q.ships)), 13, Kit.GR, true))
	elif is_pre: bm[1].add_child(Kit.label("PRE-ORDER: ships %s. You queue behind the hyperscalers at the launch premium, delivery lands after the ship date, and cancelling refunds 90%%." % Kit.date_of(int(q.ships)), 13, Kit.GR, true))
	var ob := Kit.btn("NOT ENOUGH CASH" if cant_afford else "%s %d RACK%s · %s" % ["PRE-ORDER" if is_pre else "ORDER", racks, "S" if racks > 1 else "", Kit.usd(q.cost)], func():
		if not BK.gate("order", 1200): return   # a fast double click (or a second tap while the screen rebuilds) never orders twice
		pmsg = b.act("buyTemplate", [t.id, racks]); app.sfx(("cash_big" if racks >= 20 else "order") if pmsg.ok else "error"); refresh(), "go", 17)
	ob.disabled = cant_afford or q.unavailable.size() > 0 or not q.get("orderable", true); ob.custom_minimum_size = Vector2(0, 52)
	if not pmsg.is_empty():   # the confirmation sits ABOVE the order button so it is never cut off at the bottom of the drawer
		bm[1].add_child(Kit.label(pmsg.message, 14, Kit.GR if pmsg.ok else Kit.RD, true))
		if pmsg.ok: bm[1].add_child(Kit.btn("Next: deploy it from the Warehouse →", func(): app.go("stock"), "pri", 14))
	if Layout.phone: bm[1].add_child(Control.new()); bm[1].get_child(bm[1].get_child_count() - 1).custom_minimum_size = Vector2(0, 6)
	bm[1].add_child(ob)
	if ob.disabled and not cant_afford and str(q.get("blocker", "")) != "": bm[1].add_child(Kit.label(str(q.blocker), 13, Kit.AM, true))   # say why the button is off

var lbl_hint: Label

## A vertical wheel over the sideways carousel scrolls the page instead (Godot would turn it into a sideways scroll and trap it).
func _wheel_to_page(e: InputEvent, sc: ScrollContainer) -> void:
	var mb := e as InputEventMouseButton
	if mb == null or not mb.pressed or mb.shift_pressed or not (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN): return
	var p: Node = sc.get_parent()
	while p != null and not p is ScrollContainer: p = p.get_parent()
	if p != null: (p as ScrollContainer).scroll_vertical += int((-1.0 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0) * 60.0 * maxf(1.0, mb.factor))
	sc.accept_event()


# ---------- roadmap: keynotes, what shipped, what is coming ----------
func _roadmap(root: Control) -> void:
	var b: Bridge = app.b
	var L: Dictionary = b.q("launches"); var now: int = int(b.g.month)
	var col: VBoxContainer = Kit.cols2(root)[0]
	if not Layout.phone: col.add_child(Kit.tip("Hardware is announced at keynotes months before it ships. After the keynote you can PRE-ORDER (launch premium, delivery after the ship date, cancel for 90% back). Wait and you pay the going rate and the queue behind the hyperscalers. Each card explains the technology and what it changes in your hall."))
	var upcoming: Array = L.list.filter(func(k): return int(k.month) > now)
	if not upcoming.is_empty():
		var nx: Dictionary = upcoming[0]
		col.add_child(Kit.label("Next keynote: %s · %s" % [nx.venue, Kit.date_of(int(nx.month))], 15, Kit.AM, true))
	var past: Array = L.list.filter(func(k): return int(k.month) <= now); past.reverse()
	if past.is_empty(): col.add_child(Kit.label("No keynotes yet. They appear here as they happen.", 13, Kit.DIM))
	for k in past:
		var open: bool = road_open == str(k.id)
		var card := PanelContainer.new(); card.add_theme_stylebox_override("panel", Kit.card_sb(Kit.AM if open else Kit.PANEL_EDGE, Kit.PANEL_FILL, 2 if open else 1, 12)); col.add_child(card)
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); card.add_child(v)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); v.add_child(h)
		h.add_child(Kit.chip("%s · %s" % [Kit.date_of(int(k.month)), str(k.venue)], Kit.AM, 12))
		var pre: bool = k.items.any(func(i): return i.state == "preorder")
		if pre: h.add_child(Kit.chip("PRE-ORDER OPEN", Kit.GR, 12))
		v.add_child(Kit.label(str(k.title), 16, Kit.TX, true)); if not Layout.phone or open: v.add_child(Kit.label(str(k.headline), 13, Kit.DIM, true))
		if open:
			KeynoteOverlay.body(v, k)
			if k.items.size() > 0: v.add_child(Kit.btn("Look at these parts in the Parts bin →", func(): tab = "parts"; kind = "accelerator"; vendor = "all"; sel = str(k.items[0].id); road_open = ""; future = true; refresh(), "pri", 14))
		v.add_child(Kit.btn("Hide" if open else "Read the keynote", func(): road_open = "" if open else str(k.id); refresh(), "", 13))

# ---------- parts bin ----------
func _parts(root: Control) -> void:
	var b: Bridge = app.b
	var offers: Dictionary = b.q("offersAll")
	var bar: BoxContainer = VBoxContainer.new() if Layout.phone else HBoxContainer.new(); bar.add_theme_constant_override("separation", 10 if Layout.phone else 6); root.add_child(bar)
	if Layout.phone:
		var ko := Kit.option(KINDS.map(func(k): return [k, k.capitalize()]), kind, func(k): kind = k; vendor = "all"; sel = ""; refresh()); ko.custom_minimum_size.y = Layout.tap(); bar.add_child(ko)
	else:
		for k in KINDS: bar.add_child(Kit.btn(k, func(): kind = k; vendor = "all"; sel = ""; refresh(), Kit.on_kind() if k == kind else "", 14))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not Layout.phone: bar.add_child(sp)
	var vendors := []
	for it in b.items.values():
		if it.kind == kind and not vendors.has(it.vendor): vendors.append(it.vendor)
	vendors.sort(); var vopts := [["all", "all vendors"]]; for v in vendors: vopts.append([v, v])
	var vo := Kit.option(vopts, vendor, func(v): vendor = v; refresh()); vo.custom_minimum_size.y = Layout.tap(); bar.add_child(vo)
	var fc := Kit.check("show unreleased/EOL", future, func(on): future = on; refresh()); fc.custom_minimum_size.y = Layout.tap(); bar.add_child(fc)
	var cols: Container = VBoxContainer.new() if Layout.phone else Kit.cols_row(); root.add_child(cols)   # phone drawer: plain stack (fit_split sizes for a full-width screen)
	if Layout.phone: cols.add_theme_constant_override("separation", 14)
	var list: Array = []
	for it in b.items.values():
		if it.kind != kind or (vendor != "all" and it.vendor != vendor): continue
		var o: Dictionary = offers[it.id]
		if future or o.available: list.append(o)
	list.sort_custom(func(a, c): return a.item.availableFrom < c.item.availableFrom)
	var lp := PanelContainer.new(); lp.add_theme_stylebox_override("panel", Kit.sb(Kit.PANEL, Kit.LINE, 12, 1, 8)); lp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; lp.size_flags_stretch_ratio = 1.5; cols.add_child(lp)
	var lc := Kit.column(lp, 0, true, true)
	if not Layout.phone: lc.add_child(Kit.label("%-34s %-44s %9s %6s %6s" % ["PART", "KEY SPECS", "PRICE", "LEAD", "STOCK"], 12, Kit.DIM))
	else: lc.add_theme_constant_override("separation", 10)
	for o in list:
		var it: Dictionary = o.item
		var specs := " · ".join(Kit.specs_of(it).slice(0, 2).map(func(s): return "%s:%s" % [s[0], s[1]]))
		var txt := "%-34s %-44s %9s %6s %6s" % [str(it.name).left(34), specs.left(44), Kit.usd(o.unitPrice) if o.available else "—", ("%s mo" % o.leadMonths) if o.available else "", str(int(b.g.inventory.get(it.id, 0)))]
		if Layout.phone: txt = "%s\n%s · %s · have %d" % [str(it.name), Kit.usd(o.unitPrice) if o.available else "unavailable", ("%s mo lead" % o.leadMonths) if o.available else "not shipping", int(b.g.inventory.get(it.id, 0))]
		var rb := Kit.btn(txt, func(): sel = it.id; bmsg = ""; refresh(), Kit.on_kind() if sel == it.id else "", 13); rb.alignment = HORIZONTAL_ALIGNMENT_LEFT; rb.clip_text = not Layout.phone
		if Layout.phone: rb.custom_minimum_size.y = 64
		if not o.available: rb.modulate = Color(1, 1, 1, 0.5)
		lc.add_child(rb)
		var sub := "    %s · %d" % [it.vendor, int(it.availableFrom)]
		if o.get("preorder", false): sub += " · PRE-ORDER, ships %s" % Kit.date_of(int(o.ships))
		elif o.get("opens") != null and not o.available: sub += " · announced, orders open %s" % Kit.date_of(int(o.opens))
		if not Layout.phone or o.get("preorder", false): lc.add_child(Kit.label(sub.strip_edges() if Layout.phone else sub, 11, Kit.GR if o.get("preorder", false) else Kit.DIM))
	var dc := Kit.column(cols, 0 if Layout.phone else 460, false, true); Kit.fit_split(cols, app, [700, 460])
	if Layout.phone and sel != "": cols.move_child(dc, 0)   # the picked part's detail and BUY sit above the long list
	if sel != "" and offers.has(sel):
		var o: Dictionary = offers[sel]; var it: Dictionary = o.item
		var dp := Kit.panel(BK.ell(it.name, 40), true, dc)
		var rows := []; for s in Kit.specs_of(it): rows.append([Kit.label(s[0], 13, Kit.DIM), Kit.label(s[1], 13)])
		dp[1].add_child(Kit.table([], rows)); Kit.codex_card(dp[1], it.codex)
		if o.available:
			var disc := float(b.q("volumeDiscount", [it.id, qty, o.unitPrice])); var total: float = o.unitPrice * qty * (1.0 - disc)
			var sq := int(b.q("spareQty", [it.id, qty])); var spare_cost: float = (sq * o.unitPrice) if spares else 0.0
			var h: BoxContainer = VBoxContainer.new() if Layout.phone else HBoxContainer.new(); h.add_theme_constant_override("separation", 10 if Layout.phone else 8); dp[1].add_child(h)
			h.add_child(Kit.label("Qty", 14, Kit.DIM)); h.add_child(Kit.spin(qty, 1, 100000, 1, func(v): qty = int(v); refresh()))
			var buy := Kit.btn("BUY %s" % Kit.usd(total + spare_cost), func():
				if not BK.gate("buy", 1000): return
				var m := b.act("buy", [it.id, qty])
				if m.ok and spares and sq > 0: b.act("buy", [it.id, sq, true])
				bmsg = m.message; app.sfx("buy" if m.ok else "bad"); refresh(), "go", 15)
			buy.disabled = total + spare_cost > b.g.cash; h.add_child(buy)
			if sq > 0: h.add_child(Kit.check("+ %d spare%s" % [sq, "s" if sq > 1 else ""], spares, func(on): spares = on; refresh()))
			var line := "%s ea" % Kit.usd(o.unitPrice)
			if Layout.phone: line = "%s ea · arrives in %s mo" % [Kit.usd(o.unitPrice), o.leadMonths]
			if disc > 0 and not Layout.phone: line += " · −%d%% volume" % int(round(disc * 100.0))
			if not Layout.phone: line += " · arrives in %s mo" % o.leadMonths
			if o.get("preorder", false): line += " · PRE-ORDER: ships %s, launch premium, cancel refunds 90%%" % Kit.date_of(int(o.ships))
			if o.get("qtyCap") != null and not Layout.phone: line += " · allocation %s/qtr" % Kit.num(o.qtyCap)
			dp[1].add_child(Kit.label(line, 13, Kit.DIM, true))
		else: dp[1].add_child(Kit.label(str(o.get("reason", "")), 14, Kit.AM, true))
		if bmsg != "": dp[1].add_child(Kit.label(bmsg, 13, Kit.DIM, true))
	else:
		var np := Kit.panel("", false, dc); np[1].add_child(Kit.label("Select a part to see specs, the engineering story and tradeoffs.", 14, Kit.DIM, true))
	var op := Kit.panel("Open orders", false, dc)
	if b.g.orders.is_empty(): op[1].add_child(Kit.label("None", 13, Kit.DIM))
	elif not Layout.phone: op[1].add_child(Kit.label("Every open order, including ones placed from Customers / Easy Path. Cancelling refunds 90%.", 11, Kit.DIM, true))
	var seen := {}
	for o in b.g.orders:
		if o.get("batch") != null:
			if seen.has(o.batch): continue
			seen[o.batch] = true
		var row: BoxContainer = VBoxContainer.new() if Layout.phone else HBoxContainer.new(); row.add_theme_constant_override("separation", 10 if Layout.phone else 6); op[1].add_child(row)
		var is_batch: bool = o.get("batch") != null
		var title: String
		var cost := 0.0
		if is_batch:
			var rd: Dictionary = {}
			for r in b.g.racks: if r.id == "rack-" + str(o.templateId): rd = r
			title = "%d × %s (full BOM)" % [int(o.racks), rd.get("name", str(o.templateId))]
			for x in b.g.orders: if x.get("batch") == o.batch: cost += x.qty * x.unitPrice
		else:
			title = "%d × %s%s" % [int(o.qty), b.item(o.itemId).get("name", o.itemId), " (spare)" if o.get("spare", false) else ""]
			cost = o.qty * o.unitPrice
		var lb := Kit.label("%s · %s · arrives %s" % [title, Kit.usd(cost), Kit.date_of(o.arriveMonth)], 12, Kit.TX, true); lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(lb)
		var cur: int = int(o.racks) if is_batch else int(o.qty)
		if cur > 1 and not Layout.phone:
			row.add_child(Kit.btn("−1", func(): bmsg = b.act("reduceOrder", [o.id, cur - 1]).message; app.sfx("click"); refresh(), "", 11))
			if cur > 3: row.add_child(Kit.btn("half", func(): bmsg = b.act("reduceOrder", [o.id, cur / 2]).message; app.sfx("click"); refresh(), "", 11))
		if Layout.phone and cur > 1: row.add_child(Kit.btn("−1 rack" if is_batch else "Order one fewer", func(): bmsg = b.act("reduceOrder", [o.id, cur - 1]).message; app.sfx("click"); refresh(), "", 13))
		row.add_child(Kit.btn("Cancel", func(): Kit.confirm(self, "Cancel %s? You get 90%% back." % title, func(): bmsg = b.act("cancelOrder", [o.id]).message; app.sfx("sell"); refresh(), "Cancel order"), "danger", 11))
	if bmsg != "" and sel == "": op[1].add_child(Kit.label(bmsg, 12, Kit.DIM, true))
