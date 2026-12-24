class_name Campus
extends Node3D
## What stands round the hall: a paved yard with its chillers, generators and transformers, the power line, sister halls, a ring road
## under lamps, trees, and hills on the horizon. Scenery only. Built once per hall size; the yard's machines follow what the hall owns.

const Y := -0.25   ## the yard lies a step below the raised floor
var _key := ""
var _fans: Array = []   # [MultiMesh, [Transform3D]]
var _t := 0.0
var _tall: Array = []   # the lorry and the generators: big things that step aside for the camera
var ground: ShaderMaterial
static var _noise: NoiseTexture2D

static func noise() -> NoiseTexture2D:
	if _noise == null:
		var f := FastNoiseLite.new(); f.frequency = 0.02; f.fractal_octaves = 4; _noise = NoiseTexture2D.new(); _noise.seamless = true; _noise.width = 256; _noise.height = 256; _noise.generate_mipmaps = true; _noise.noise = f
	return _noise

static func _h(a: float, b: float) -> float: return fposmod(sin(a * 127.1 + b * 311.7) * 43758.5453, 1.0)

func build(r: Rect2, cool: int, power: int, mood: Dictionary, hills_col: Color) -> void:
	var tier := Settings.quality; var key := str([r, cool, power, tier])
	if ground != null: ground.set_shader_parameter("lamps", float(mood.get("lamps", 1.0)))
	if key == _key: _hills_tint(hills_col); return
	_key = key; _fans.clear(); _tall.clear()
	for c in get_children(): c.queue_free()
	var x0 := r.position.x; var x1 := r.end.x; var z0 := r.position.y; var z1 := r.end.y; var yard := Vector4(x0 - 13.0, z0 - 17.0, x1 + 9.0, z1 + 8.0)
	# the slab the hall stands on, and the ground
	ground = ShaderMaterial.new(); ground.shader = load("res://assets/shaders/campus_ground.gdshader"); ground.set_shader_parameter("asphalt", load("res://assets/kit/asphalt.webp")); ground.set_shader_parameter("grass", load("res://assets/kit/grass.webp"))
	ground.set_shader_parameter("yard", yard); ground.set_shader_parameter("lamps", float(mood.get("lamps", 1.0)))
	var slab := MeshInstance3D.new(); var sb := BoxMesh.new(); sb.size = Vector3(r.size.x + 0.9, 0.24, r.size.y + 0.9); slab.mesh = sb; slab.position = Vector3(r.get_center().x, Y + 0.12, r.get_center().y); slab.material_override = HallKit.paint("c_8b8f90_85_0"); add_child(slab)
	var c2 := r.get_center(); var step := 60.0
	for i in range(-2, 3):   # near ground in tiles (the Mobile renderer lights a mesh with a few lamps only), far ground in one piece round them
		for j in range(-2, 3): _tile(Vector2(c2.x + i * step, c2.y + j * step), Vector2(step, step))
	for q: Rect2 in [Rect2(-900, -900, 1800, 750), Rect2(-900, 150, 1800, 750), Rect2(-900, -150, 750, 300), Rect2(150, -150, 750, 300)]: _tile(c2 + q.get_center(), q.size)
	# the machines: chillers left, generators and transformers behind
	var ch: Array = []; var n_ch := clampi(int(ceil(cool / 2.0)) + 1, 2, 6); var fan: Array = []
	for k in n_ch:
		var p := Vector3(x0 - 6.4, Y, z0 + 3.0 + k * 3.6 + 0.0)
		if p.z > z1 + 4.0: break
		ch.append(HallKit.at(p, PI)); for q in 5: for s in [-0.56, 0.56]: fan.append(HallKit.at(p + Vector3(2.44 - q * 1.22, 2.46, s), 0.0))
	HallKit.many(self, "chiller", ch, tier >= 2); var fm := HallKit.many(self, "fan", fan, false)
	if fm != null and tier >= 1: _fans = [fm.multimesh, fan]
	var tr: Array = []; var gx := x0 + 3.6; var n_g := clampi(power + 1, 2, 5)
	for k in n_g:
		if gx > x1 + 3.0: break
		_tall.append(HallKit.put(self, "genset", Vector3(gx, Y, z0 - 6.2), 0.0, tier >= 2)); gx += 8.4
	for k in 2: tr.append(HallKit.at(Vector3(x0 - 5.5 + 0.0, Y, z0 - 5.0 - k * 5.0), PI * 0.5))
	HallKit.many(self, "oil_transformer", tr, tier >= 2)
	_pipes(x0, z0, ch)
	var by := yard.w - 1.4 - 6.0; var cz := ceilf((yard.y + 24.0) / 2.6) * 2.6 + 1.3; var cars := [[], [], []]
	while cz < by - 1.0:   # the staff's cars, some bays free
		if _h(cz, 3.0) > 0.38: (cars[posmod(int(cz / 2.6), 3)] as Array).append(HallKit.at(Vector3(yard.z - 3.1, Y, cz), PI if _h(cz, 6.0) > 0.4 else 0.0))
		cz += 2.6
	for k in 3: HallKit.many(self, ["car_a", "car_b", "car_c"][k], cars[k], tier >= 2)
	_tall.append(HallKit.put(self, "truck", Vector3(x0 + 0.5, Y, z1 + 4.4), PI, tier >= 2))
	if tier <= 0: _hills(c2, hills_col); return
	# the line comes in from behind; its wires hang in curves
	var py: Array = []; var pz := z0 - 46.0
	for k in range(-3, 4): py.append(HallKit.at(Vector3(x0 - 5.0 + k * 78.0, Y, pz - absf(k) * 6.0), PI * 0.5))
	HallKit.many(self, "pylon", py, false); _wires(py, tr)
	# sister halls: one right, one behind it, one far left; the ring road's lamps; trees
	var sis: Array = [HallKit.at(Vector3(x1 + 56.0, Y, c2.y - 6.0), PI * 0.5), HallKit.at(Vector3(x1 + 92.0, Y, c2.y - 6.0), PI * 0.5), HallKit.at(Vector3(c2.x + 14.0, Y, z1 + 62.0), 0.0), HallKit.at(Vector3(x0 - 66.0, Y, c2.y + 4.0), PI * 0.5), HallKit.at(Vector3(c2.x + 42.0, Y, z0 - 92.0), 0.0)]
	HallKit.many(self, "sister", sis, false)
	var lp: Array = []; var e := 9.0 + 7.4; var ry := Vector4(yard.x - e, yard.y - e, yard.z + e, yard.w + e)
	for s in [0, 1]:
		var x := ceilf(ry.x / 24.0) * 24.0 + 12.0
		while x < ry.z: lp.append(HallKit.at(Vector3(x, Y, ry.y if s == 0 else ry.w), 0.0 if s == 0 else PI)); x += 24.0
		var z := ceilf(ry.y / 24.0) * 24.0 + 12.0
		while z < ry.w: lp.append(HallKit.at(Vector3(ry.x if s == 0 else ry.z, Y, z), PI * 0.5 if s == 0 else -PI * 0.5)); z += 24.0
	HallKit.many(self, "lamp", lp, false)
	var kinds := ["fir_a_lod1", "fir_b_lod1", "broad_a_lod1", "broad_b_lod1"]; var tf := [[], [], [], []]; var n := 150 if tier == 1 else (260 if tier == 2 else 420); var made := 0
	for i in n * 4:
		if made >= n: break
		var a := _h(i, 1.0) * TAU; var d := 24.0 + pow(_h(i, 2.0), 1.4) * 170.0; var p2 := Vector2(c2.x + cos(a) * (d + r.size.x * 0.5), c2.y + sin(a) * (d + r.size.y * 0.5))
		if noise_at(p2) < 0.02 and d < 120.0: continue
		var ds := maxf(maxf(ry.x - p2.x, p2.x - ry.z), maxf(ry.y - p2.y, p2.y - ry.w))
		if ds < 3.0 or absf(p2.y - pz) < 9.0: continue
		var bad := false
		for s2: Transform3D in sis:
			var lo := s2.affine_inverse() * Vector3(p2.x, Y, p2.y)
			if absf(lo.x) < 28.0 and absf(lo.z) < 16.0: bad = true
		if bad: continue
		var kd := int(_h(i, 5.0) * 2.0) + (0 if noise_at(p2 * 0.5 + Vector2(90, 0)) > 0.0 else 2); (tf[kd] as Array).append(HallKit.at(Vector3(p2.x, Y - 0.1, p2.y), _h(i, 3.0) * TAU, 0.55 + 0.45 * _h(i, 4.0))); made += 1
	for k in 4: HallKit.many(self, kinds[k], tf[k], false)
	_hills(c2, hills_col)

static var _fn: FastNoiseLite
static func noise_at(p: Vector2) -> float:
	if _fn == null: _fn = FastNoiseLite.new(); _fn.seed = 9; _fn.frequency = 0.018
	return _fn.get_noise_2d(p.x, p.y)

func _tile(c: Vector2, s: Vector2) -> void:
	var mi := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = s; mi.mesh = pm; mi.material_override = ground; mi.position = Vector3(c.x, Y, c.y); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)

static func rod(a: Vector3, b: Vector3) -> Transform3D:   # a unit cylinder (radius 1, height 1) stretched from a to b; scale its x and z by the radius
	var d := b - a; var y := d.normalized(); var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.UP).normalized(); return Transform3D(Basis(x, d, x.cross(y)), (a + b) * 0.5)

func _tubes(list: Array, r: float, mat: Material, sides := 12) -> void:
	if list.is_empty(): return
	var cm := CylinderMesh.new(); cm.top_radius = 1.0; cm.bottom_radius = 1.0; cm.height = 1.0; cm.radial_segments = sides; cm.rings = 1
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = cm; mm.instance_count = list.size()
	for i in list.size(): var t := rod(list[i][0], list[i][1]); t.basis.x *= r; t.basis.z *= r; mm.set_instance_transform(i, t)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)

## Chilled-water mains along the chillers and through the wall.
func _pipes(x0: float, z0: float, ch: Array) -> void:
	if ch.is_empty(): return
	var za: float = (ch[0] as Transform3D).origin.z - 1.4; var zb: float = (ch[ch.size() - 1] as Transform3D).origin.z + 1.6; var x := x0 - 2.0
	for q in [[0.0, "c_1f6fd0_38_0", 0.55], [0.42, "c_d23a2a_38_0", 0.55]]:
		var l: Array = [[Vector3(x + q[0], Y + q[2], za), Vector3(x + q[0], Y + q[2], zb)], [Vector3(x + q[0], Y + q[2], za), Vector3(x + q[0], 3.2 + q[0], za)], [Vector3(x + q[0], 3.2 + q[0], za), Vector3(x0 - 0.1, 3.2 + q[0], za)]]
		for t: Transform3D in ch: l.append([Vector3(x + q[0], Y + q[2], t.origin.z + 0.35 + q[0]), Vector3(x0 - 3.2, Y + q[2] + 0.25, t.origin.z + 0.35 + q[0])])
		_tubes(l, 0.14, HallKit.paint(q[1]), 18)

func _wires(py: Array, tr: Array) -> void:
	var l: Array = []
	for i in py.size() - 1:
		var a: Vector3 = (py[i] as Transform3D).origin; var b: Vector3 = (py[i + 1] as Transform3D).origin
		for lv in [[20.6, 5.2], [24.4, 6.4], [28.2, 4.6]]:
			for s in [-1, 1]:
				var p := a + Vector3(0, lv[0] - 1.2, s * lv[1]); var q := b + Vector3(0, lv[0] - 1.2, s * lv[1]); var last := p
				for k in range(1, 11): var t := k / 10.0; var m := p.lerp(q, t); m.y -= 4.0 * 3.4 * t * (1.0 - t); l.append([last, m]); last = m
	if not tr.is_empty():   # three wires down to the transformers
		var c: Vector3 = (py[3] as Transform3D).origin
		for s in [-1, 0, 1]:
			var p := c + Vector3(s * 0.8, 19.4, 5.2); var q: Vector3 = (tr[1] as Transform3D).origin + Vector3(0.25, 3.7, -s * 0.72); var last := p
			for k in range(1, 9): var t := k / 8.0; var m := p.lerp(q, t); m.y -= 4.0 * 1.6 * t * (1.0 - t); l.append([last, m]); last = m
	_tubes(l, 0.022, HallKit.paint("c_1a1d20_60_40"), 4)

var _hill_m: Array = []
func _hills_tint(c: Color) -> void:
	for i in _hill_m.size(): (_hill_m[i] as StandardMaterial3D).albedo_color = c.darkened(0.55 - 0.22 * i)

## Three ranges, each paler than the one before it, as the haze takes them.
func _hills(c: Vector2, col: Color) -> void:
	_hill_m.clear(); var f := FastNoiseLite.new(); f.seed = 21; f.frequency = 1.0; f.fractal_octaves = 5
	for q in 3:
		var rad := 520.0 + q * 190.0; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var N := 240; var top := PackedFloat32Array()
		for i in N + 1: var a := TAU * float(i % N) / N; top.append(8.0 + (26.0 + q * 34.0) * clampf(0.5 + f.get_noise_3d(cos(a) * (2.0 + q), sin(a) * (2.0 + q), q * 7.0) * 1.1, 0.0, 1.0))
		for i in N:
			var a0 := TAU * float(i) / N; var a1 := TAU * float(i + 1) / N; var p0 := Vector3(cos(a0) * rad, 0, sin(a0) * rad); var p1 := Vector3(cos(a1) * rad, 0, sin(a1) * rad); var b := Vector3(0, -6, 0)
			for v: Vector3 in [p0 + b, p0 + Vector3(0, top[i], 0), p1 + b, p1 + b, p0 + Vector3(0, top[i], 0), p1 + Vector3(0, top[i + 1], 0)]: st.add_vertex(v)
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_fog = true; _hill_m.append(m)
		var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; mi.position = Vector3(c.x, Y, c.y); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	_hills_tint(col)

## The lorry and the generators are out of the picture while they stand between the camera and what it looks at.
func clear_view(cam: Vector3, target: Vector3) -> void:
	var a := Vector2(cam.x, cam.z)
	for n: MeshInstance3D in _tall:
		if not is_instance_valid(n): continue
		var t := Vector2(n.position.x, n.position.z); var q := Geometry2D.get_closest_point_to_segment(t, a, Vector2(target.x, target.z))
		n.visible = q.distance_to(t) > 8.0 and a.distance_to(t) > 13.0

func _process(dt: float) -> void:
	if _fans.is_empty() or Settings.reduced_motion: return
	_t += dt; var mm: MultiMesh = _fans[0]; var l: Array = _fans[1]
	for i in l.size(): mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _t * (7.0 + 0.6 * (i % 5)) + i), (l[i] as Transform3D).origin))
