class_name FacilityScreen
extends Control
## Build: floor placement, power & cooling gauges, install/buy plant, outage protection, internet, hall checks, new halls.
var app
static var ffolds := {}   # which sections are closed (true, the default)
var plant_kind := "cooling"
var design := ""
var msg := ""
var sp_state := {"sp": true}
var nh_name := "Hall 2"
var nh_cool := "dlc"
var nh_slots := 20
var _focus := ""
var _focus_panel: Control
var _scroll: ScrollContainer
func _tap(c: Control) -> Control:
	if Layout.phone: c.custom_minimum_size.y = maxf(c.custom_minimum_size.y, Layout.tap())
	return c
## Label + action: side by side on desktop, stacked (action full width) on phone.
func _pair() -> BoxContainer:
	var r: BoxContainer = VBoxContainer.new() if Layout.phone else HBoxContainer.new(); r.add_theme_constant_override("separation", 10 if Layout.phone else 8); return r

## Called by the Datacenter 101 "Show me where" button: jump to the relevant section of this screen.
func focus_concept(cid: String) -> void:
	plant_kind = "power" if ["power", "ups"].has(cid) else "cooling"
	_focus = "plant"; refresh()

func _ready() -> void: set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE

func on_slot(slot: int) -> void:
	var b: Bridge = app.b; var h: Dictionary = b.g.halls[app.hall.hall_i]
	var taken: bool = h.racks.any(func(r): return int(r.slot) == slot)
	if design == "" or taken: app._inspect(slot); return   # a rack is there (or nothing is chosen to place): inspect it instead of buying another
	msg = b.act("placeRack", [h.id, design]).message; app.sfx("rack_place"); refresh()

func _gauge(parent: Control, label: String, v: float, mx: float, unit: String) -> void:
	var h := HBoxContainer.new(); parent.add_child(h); h.add_child(Kit.label(label, 13, Kit.DIM)); var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(sp)
	h.add_child(Kit.label("%s / %s %s" % [Kit.num(v), Kit.num(mx), unit], 13)); parent.add_child(Kit.bar(v, mx))

const BK := preload("res://ui/build_keep.gd")
func refresh() -> void: BK.refresh(self, app, _rebuild)

func _rebuild() -> void:
	for c in get_children(): c.queue_free()
	var b: Bridge = app.b; var g: Dictionary = b.g
	var hi: int = clampi(app.hall.hall_i, 0, g.halls.size() - 1); var hall: Dictionary = g.halls[hi]
	var hs: Dictionary = b.q("hallStats", [hall.id])
	# ---- right column
	var rp := PanelContainer.new(); rp.set_anchors_preset(Control.PRESET_RIGHT_WIDE); rp.offset_left = -app.overlay_w() + 20.0; rp.add_theme_stylebox_override("panel", Kit.sb(Kit.deep(0.95), Kit.LINE, 12, 1, 12)); add_child(rp)
	var rv := VBoxContainer.new(); rv.add_theme_constant_override("separation", 8); rp.add_child(rv)
	rv.add_child(app.tab_strip("facility"))   # the only part that stays put: everything else scrolls (and is clipped by the scroller)
	var col := Kit.column(rv, 0, true)
	var hd := HFlowContainer.new(); hd.add_theme_constant_override("h_separation", 10 if Layout.phone else 6); hd.add_theme_constant_override("v_separation", 10 if Layout.phone else 4); col.add_child(hd)
	if not Layout.phone: hd.add_child(Kit.label("Facility", 28, Kit.TX))   # phone: the tab already says Build
	if g.halls.size() > 1 or not Layout.phone:
		for i in g.halls.size(): hd.add_child(Kit.btn("%s · %s" % [BK.ell(g.halls[i].name, 22), g.halls[i].coolingClass], func(): app.hall.hall_i = i; app.hall.rebuild(); refresh(), Kit.on_kind() if i == hi else "", 13))
	if g.get("mode", "operator") == "learner":
		var cp := Kit.row_card(col, "101", ffolds, func(): refresh(), "Datacenter 101", "What each piece of plant is for"); ConceptsView.build(app, cp[1], ["power", "cooling", "chiller", "liquid", "rdhx", "pue", "ups"], func(): refresh())
	var pc := Kit.panel("", false, col)
	_gauge(pc[1], "IT load", hs.kw, hall.itPowerKW, "kW"); _gauge(pc[1], "Heat rejection", hs.kw, hall.coolingKW, "kW")
	pc[1].add_child(Kit.stats([["PUE", "%.2f" % hs.pue], ["Racks", "%d/%d" % [hall.racks.size(), int(hall.rackSlots)]], ["Class", str(hall.coolingClass)]], 3))
	# floor space (the floor is endless: buy it in units, wait for commissioning)
	var used: int = hall.racks.size(); var total: int = int(hall.rackSlots)
	var fp := Kit.row_card(col, "floor", ffolds, func(): refresh(), "Floor space", "%d of %d rack positions used" % [used, total], "", Kit.TX, "Full" if used >= total else "%d free" % (total - used), Kit.RD if used >= total else Kit.GR)
	fp[1].add_child(Kit.bar(used, maxf(1.0, total), used >= total))
	for e in hall.get("expansions", []): fp[1].add_child(Kit.label("◔ +%d positions being fitted out · ready %s" % [int(e.units) * 10, Kit.date_of(e.readyMonth)], 12, Kit.AM, true))
	var fr: Container = VBoxContainer.new() if Layout.phone else HFlowContainer.new(); fr.add_theme_constant_override("h_separation" if not Layout.phone else "separation", 6 if not Layout.phone else 10); fp[1].add_child(fr)
	for n in [1, 5, 20]:
		var q: Dictionary = b.q("floorQuote", [n])
		var fb := Kit.btn("+%d positions · %s · %d mo" % [int(q.slots), Kit.usd(q.cost), int(q.months)], func(): msg = b.act("expandHall", [hall.id, n]).message; app.sfx("buy"); app.hall.rebuild(); refresh(), "", 12)
		fb.disabled = q.cost > g.cash; fr.add_child(fb)
	if not Layout.phone: fp[1].add_child(Kit.label("Space is sold in blocks and takes a few months to build out before racks can go in. Bigger orders take longer.", 11, Kit.DIM, true))
	# machine ledger: what every rack in this hall is doing
	var ml: Array = b.q("machineLedger").filter(func(m): return m.hallId == hall.id)
	var mp := Kit.row_card(col, "mach", ffolds, func(): refresh(), "Machines", "%s in %s" % [Kit.plural(ml.size(), "rack"), hall.name])
	if ml.is_empty(): mp[1].add_child(Kit.label("No racks deployed here yet.", 12, Kit.DIM))
	else:
		var mrows := []
		for m in ml:
			if Layout.phone:
				var dn: String = m.role
				if m.get("customer") != null: dn += " · %s" % m.customer
				elif m.get("cluster") != null: dn += " · " + str(m.cluster)
				var ml_c := Kit.GR if ["training", "serving"].has(m.role) else (Kit.RD if str(m.role).begins_with("failed") else Kit.DIM)
				mp[1].add_child(Kit.label("%s · slot %d · %s" % [m.design, int(m.slot + 1), m.status], 13, Kit.TX, true)); mp[1].add_child(Kit.label("%s · %s" % [m.serial, dn], 12, ml_c, true)); mp[1].add_child(Kit.hsep())
				continue
			var doing: String = m.role
			if m.get("customer") != null: doing += " · %s (%s)" % [m.customer, m.model]
			elif m.get("cluster") != null: doing += " · " + str(m.cluster)
			var dc := Kit.GR if ["training", "serving"].has(m.role) else (Kit.RD if str(m.role).begins_with("failed") else Kit.DIM)
			var dl := Kit.label(m.design, 12, Kit.TX, true); dl.custom_minimum_size = Vector2(150, 0)
			var gl := Kit.label(doing, 12, dc, true); gl.custom_minimum_size = Vector2(80, 0)
			mrows.append([Kit.label(m.serial, 12), dl, Kit.label("%d" % int(m.slot + 1), 12), Kit.label(m.status, 12, Kit.GR if m.status == "online" else Kit.AM), gl])
		if not Layout.phone: mp[1].add_child(Kit.table(["Serial", "Machine", "Slot", "Status", "Doing"], mrows))
	# install from inventory
	var ip := Kit.row_card(col, "inst", ffolds, func(): refresh(), "Install equipment", "Plant you own that is not fitted yet"); var any := false
	for id in g.inventory:
		var n: int = int(g.inventory[id]); var it: Dictionary = b.item(id)
		if n <= 0 or it.is_empty() or not (it.kind == "power" or it.kind == "cooling") or ["pdu", "power-shelf"].has(it.get("powerType", "")): continue
		any = true; var r := _pair(); ip[1].add_child(r); r.add_child(Kit.label("%d× %s" % [n, it.name], 13, Kit.TX, true)); r.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if Layout.phone: ip[1].add_child(Kit.hsep())
		r.add_child(Kit.btn("Install 1", func(): msg = b.act("installPower" if it.kind == "power" else "installCooling", [hall.id, id, 1]).message; app.sfx("buy"); refresh(), "", 12))
	if not any: ip[1].add_child(Kit.label("Buy transformers, UPS, CRAH/CDU/chillers below.", 12, Kit.DIM, true))
	var inst := []; for id in hall.powerEquip: inst.append("%d× %s" % [int(hall.powerEquip[id]), b.item(id).get("name", id)])
	for id in hall.coolingEquip: inst.append("%d× %s" % [int(hall.coolingEquip[id]), b.item(id).get("name", id)])
	if not Layout.phone: ip[1].add_child(Kit.label("Installed: " + (", ".join(inst) if inst.size() > 0 else "nothing"), 11, Kit.DIM, true))
	# buy plant
	var bp := Kit.row_card(col, "plant", ffolds, func(): refresh(), "Buy plant", "Power, cooling and backup for this hall")
	_focus_panel = bp[0]; _scroll = null
	var up: Node = col.get_parent()   # the column sits in a margin inside the scroller
	while up != null and _scroll == null: _scroll = up as ScrollContainer; up = up.get_parent()
	var tb := HBoxContainer.new(); tb.add_theme_constant_override("separation", 10 if Layout.phone else 4); bp[1].add_child(tb)
	for k in ["cooling", "power"]:
		var kb := Kit.btn(k, func(): plant_kind = k; refresh(), Kit.on_kind() if plant_kind == k else "", 12); kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tb.add_child(kb)
	var offers: Dictionary = b.q("offersAll")
	for it in b.items.values():
		if it.kind != plant_kind: continue
		if it.kind == "cooling" and it.serves != hall.coolingClass: continue
		if it.kind == "power" and ["pdu", "power-shelf"].has(it.get("powerType", "")): continue
		var o: Dictionary = offers[it.id]
		if not o.available: continue
		var r := _pair(); bp[1].add_child(r)
		var nm := VBoxContainer.new(); nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(nm); nm.add_child(Kit.label(it.name, 12, Kit.TX, true)); nm.add_child(Kit.label("%s kW · %s · %s mo" % [it.capacityKW, Kit.usd(o.unitPrice), o.leadMonths], 11, Kit.DIM))
		if Layout.phone: bp[1].add_child(Kit.hsep())
		var bu := Kit.btn("Buy 1" if not Layout.phone else "Buy 1 · " + Kit.usd(o.unitPrice), func(): msg = b.act("buy", [it.id, 1]).message; app.sfx("buy"); refresh(), "", 12); bu.disabled = o.unitPrice > g.cash; r.add_child(bu)
	if not Layout.phone: bp[1].add_child(Kit.label("Arrives in Warehouse, then use “Install 1” above.", 11, Kit.DIM))
	# outage protection
	var r: Dictionary = hs.resilience; var op := Kit.row_card(col, "out", ffolds, func(): refresh(), "Outage protection", "Tier %s" % r.tier, "", Kit.TX, "Full chain" if r.gaps.is_empty() else Kit.plural(r.gaps.size(), "gap"), Kit.GR if r.gaps.is_empty() else Kit.AM)
	var oh := HBoxContainer.new(); op[1].add_child(oh); oh.add_child(Kit.label("Tier: %s" % r.tier, 15)); var osp := Control.new(); osp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; oh.add_child(osp); oh.add_child(Kit.label(("rides through %d%% of outages" if not Layout.phone else "%d%% covered") % int(round(r.score * 100.0)), 12, Kit.DIM))
	op[1].add_child(Kit.bar(r.score, 1.0, r.score < 0.9))
	if not Layout.phone: op[1].add_child(Kit.label("UPS %s kW · battery %s kW · generator %s kW" % [Kit.num(r.upsKW), Kit.num(r.batteryKW), Kit.num(r.gensetKW)], 11, Kit.DIM))
	for gap in r.gaps: op[1].add_child(Kit.label("✗ " + str(gap), 12, Kit.AM, true))
	if r.gaps.is_empty(): op[1].add_child(Kit.label("✓ Full chain: UPS + battery + generator + transfer switch", 12, Kit.GR))
	# internet
	var ip2 := Kit.row_card(col, "inet", ffolds, func(): refresh(), "Internet", "Uplinks to the outside world")
	if g.get("uplinks") != null:
		var net: Dictionary = b.q("internet")
		var nh := HFlowContainer.new(); nh.add_theme_constant_override("h_separation", 12); ip2[1].add_child(nh); nh.add_child(Kit.label("%s Gb/s live · %d carrier%s" % [Kit.num(net.have), int(net.carriers), "" if net.carriers == 1 else "s"], 13)); nh.add_child(Kit.label("demand ~%.1f Gb/s · %s/mo" % [net.need, Kit.usd(net.mrc)], 12, Kit.DIM))
		ip2[1].add_child(Kit.bar(net.need, maxf(1.0, net.have), net.need > net.have * 0.8))
		if net.carriers < 2: ip2[1].add_child(Kit.label(("✗ Single carrier: one fiber cut takes every customer offline. Add a circuit from a different carrier." if not Layout.phone else "✗ Single carrier: one fiber cut = full outage."), 12, Kit.AM, true))
		for id in g.uplinks:
			if g.uplinks[id] > 0:
				var ur := _pair(); ip2[1].add_child(ur); var ul := Kit.label("%d× %s" % [int(g.uplinks[id]), b.item(id).get("name", id)], 12); ul.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ur.add_child(ul)
				ur.add_child(Kit.btn("cancel 1", func(): msg = b.act("dropUplink", [id]).message; refresh(), "", 11 if not Layout.phone else 12))
				if Layout.phone: ip2[1].add_child(Kit.hsep())
		for it in b.items.values():
			if it.kind != "uplink" or it.availableFrom * 12.0 - 2020.0 * 12.0 > g.month: continue
			var ur2 := _pair(); ip2[1].add_child(ur2)
			var nm2 := VBoxContainer.new(); nm2.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ur2.add_child(nm2); nm2.add_child(Kit.label(it.name, 12, Kit.TX, true)); nm2.add_child(Kit.label("%s install · %s/mo · %s" % [Kit.usd(it.priceUSD), Kit.usd(it.mrcUSD), it.carrier], 11, Kit.DIM))
			if Layout.phone: ip2[1].add_child(Kit.hsep())
			var ab := Kit.btn("Add" if not Layout.phone else "Add · " + Kit.usd(it.priceUSD), func(): msg = b.act("buyUplink", [it.id]).message; app.sfx("buy"); refresh(), "", 12); ab.disabled = it.priceUSD > g.cash; ur2.add_child(ab)
	else: ip2[1].add_child(Kit.label("Legacy save: unlimited internet.", 12, Kit.DIM))
	var hiss = b.q("validateHall", [hall.id]); var nbad: int = (hiss as Array).filter(func(i): return i is Dictionary and str(i.get("severity", "error")) != "info").size() if hiss is Array else 0
	var hc := Kit.row_card(col, "chk", ffolds, func(): refresh(), "Hall checks", "Problems the game found in this hall", "", Kit.TX, "All clear" if nbad == 0 else Kit.plural(nbad, "problem"), Kit.GR if nbad == 0 else Kit.RD); Kit.issues(hc[1], hiss)
	var nhp := Kit.row_card(col, "newh", ffolds, func(): refresh(), "Build a new hall", "A second building with its own power and cooling")
	var nr: Container = VBoxContainer.new() if Layout.phone else HFlowContainer.new(); nr.add_theme_constant_override("h_separation" if not Layout.phone else "separation", 6 if not Layout.phone else 10); nhp[1].add_child(nr)
	var le := LineEdit.new(); Kit.style_edit(le, true); _tap(le); le.text = nh_name; le.set_meta("key", "nh_name"); le.custom_minimum_size.x = 110; le.text_changed.connect(func(t): nh_name = t); nr.add_child(le)
	nr.add_child(_tap(Kit.option(["air", "rdhx", "dlc", "immersion"], nh_cool, func(v): nh_cool = v))); nr.add_child(_tap(Kit.spin(nh_slots, 4, 200, 1, func(v): nh_slots = int(v))))
	nr.add_child(Kit.btn("Build", func(): msg = b.act("buildHall", [nh_name, nh_cool, nh_slots]).message; app.sfx("buy"); app.hall.rebuild(); refresh(), "", 13))
	# ---- bottom-left placement strip
	# placement strip: top-left, right of the camera buttons, so toasts and the rack inspector (both bottom-left) never cover it
	var bl := PanelContainer.new(); bl.set_anchors_preset(Control.PRESET_TOP_LEFT); bl.offset_left = 70.0; bl.offset_top = 2.0; bl.offset_bottom = 2.0
	var room: float = app.vw() - (app.RAIL_W + 14.0 if Layout.phone else 28.0) - app.overlay_w() - 70.0 - 24.0
	bl.offset_right = 70.0 + clampf(room, 260.0, 720.0); bl.add_theme_stylebox_override("panel", Kit.sb(Kit.deep(0.94), Kit.CY, 12, 1, 10 if Layout.compact else 12)); add_child(bl)
	var bv := VBoxContainer.new(); bv.add_theme_constant_override("separation", 6); bl.add_child(bv)
	bv.add_child(Kit.label(("%s floor — choose a rack design, then PLACE RACK (or click the hall): it goes in the next free slot. Click a rack to inspect it." if not Layout.phone else "%s floor: pick a design, then place") % hall.name, 14, Kit.CY, true))
	var dr := _pair(); bv.add_child(dr)
	var dopts := [["", "choose rack design…"]]; for d in g.racks: dopts.append([d.id, d.name])
	if g.racks.is_empty(): bv.add_child(Kit.label("No rack designs yet: buy a system in Supply or save one in the Design Lab.", 12, Kit.DIM, true))
	dr.add_child(_tap(BK.slim(Kit.option(dopts, design, func(v): design = v; refresh()), 180.0)))
	var missing := []
	var ready_now := true   # the engine's own answer (it counts only parts not reserved for other designs)
	if design != "":
		var bom: Dictionary = b.q("rackBom", [design])
		for id in bom:
			if g.inventory.get(id, 0) < bom[id]: missing.append(id)
		var rr = b.q("rackReadiness", [design, 1])
		if rr is Dictionary: ready_now = bool(rr.get("buildableNow", true))
	var pb := Kit.btn("PLACE RACK", func():
		if not BK.gate("place", 700): return
		msg = b.act("placeRack", [hall.id, design]).message; app.sfx("rack_place"); refresh(), "go", 15); pb.disabled = design == "" or missing.size() > 0 or not ready_now; dr.add_child(pb)
	if design != "" and missing.size() == 0 and not ready_now: dr.add_child(Kit.label("these parts are reserved for another design", 12, Kit.AM))
	if missing.size() > 0: dr.add_child(Kit.label("missing " + Kit.plural(missing.size(), "part type"), 12, Kit.AM))
	if design != "" and missing.size() > 0:
		var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(0, 170 if not Layout.compact else 90); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; var mv := VBoxContainer.new(); mv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(mv); bv.add_child(sc)
		MissingParts.build(app, mv, design, 1, func(m): msg = m; refresh(), sp_state)
	if msg != "": bv.add_child(Kit.label(msg, 12, Kit.DIM, true))
	if _focus != "" and _scroll != null:
		_focus = ""; var sc := _scroll; var fpn := _focus_panel
		await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame
		if is_instance_valid(sc) and is_instance_valid(fpn): sc.ensure_control_visible(fpn)
