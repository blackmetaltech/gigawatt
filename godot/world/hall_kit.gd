class_name HallKit
extends RefCounted
## The machines and yard pieces modelled by tools/forge/dc_kit.py. A surface is named by its paint (c_RRGGBB_rough_metal[_glow]); every
## model is one ArrayMesh with its materials set once, so many copies are one MultiMesh.

const DIR := "res://assets/kit/"
static var _meshes := {}
static var _paints := {}

static func paint(key: String) -> StandardMaterial3D:
	if _paints.has(key): return _paints[key]
	var w := key.split("_"); var c := Color.html(w[1]); var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = float(w[2]) / 100.0; m.metallic = float(w[3]) / 100.0; m.metallic_specular = 0.4
	if float(w[2]) < 9.0: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color.a = 0.16
	if w.size() > 4: m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = float(w[4])
	_paints[key] = m; return m

static func leaf(tex: String, tint: Vector3) -> ShaderMaterial:
	var k := "leaf_" + tex
	if not _meshes.has(k): var m := ShaderMaterial.new(); m.shader = load("res://assets/shaders/leaf.gdshader"); m.set_shader_parameter("leaf", load(DIR + tex)); m.set_shader_parameter("tint", tint); _meshes[k] = m
	return _meshes[k]

static func mesh(name: String) -> ArrayMesh:
	if _meshes.has(name): return _meshes[name]
	var root: Node = (load(DIR + name + ".glb") as PackedScene).instantiate(); var mi: MeshInstance3D = root.find_children("*", "MeshInstance3D", true, false)[0]
	var m: ArrayMesh = mi.mesh.duplicate(); root.free()
	for i in m.get_surface_count():
		var n := m.surface_get_material(i).resource_name if m.surface_get_material(i) != null else ""
		if n.begins_with("c_"): m.surface_set_material(i, paint(n))
		elif n.begins_with("Leaves"): m.surface_set_material(i, leaf("leaf_fir.webp" if name.begins_with("fir") else "leaf_broad.webp", Vector3(0.62, 0.80, 0.62) if name.begins_with("fir") else Vector3(0.85, 0.95, 0.60)))
		else: var b := StandardMaterial3D.new(); b.albedo_color = Color(0.20, 0.15, 0.12); b.roughness = 0.95; m.surface_set_material(i, b)
	_meshes[name] = m; return m

static func put(parent: Node3D, name: String, at: Vector3, turn := 0.0, shadow := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh(name); mi.position = at; mi.rotation.y = turn
	if not shadow: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi); return mi

static func many(parent: Node3D, name: String, tfs: Array, shadow := true) -> MultiMeshInstance3D:
	if tfs.is_empty(): return null
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh(name); mm.instance_count = tfs.size()
	for i in tfs.size(): mm.set_instance_transform(i, tfs[i])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm
	if not shadow: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi); return mi

static func at(p: Vector3, turn := 0.0, k := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * k), p)
