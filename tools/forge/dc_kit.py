"""The machines round a GIGAWATT hall, modelled in Blender: python dc_kit.py OUTDIR (pip install bpy). Metres, y up, standing on y = 0, front to +z.
A surface's name is its paint: c_RRGGBB_rough_metal[_glow] (roughness and metal in percent, glow = emission energy), read by godot/world/hall_kit.gd."""
import bpy, sys, math, random
from mathutils import Vector, Matrix
OUT = sys.argv[-1]; PARTS = []; MATS = {}
def reset():
    global PARTS, MATS; bpy.ops.wm.read_factory_settings(use_empty=True); PARTS = []; MATS = {}
def P(hexc, rough=50, metal=0, glow=None): return f'c_{hexc}_{rough}_{metal}' + (f'_{glow}' if glow else '')
def fin(o, mat, bev=0.0, seg=3):
    if mat not in MATS: MATS[mat] = bpy.data.materials.new(mat)
    o.data.materials.clear(); o.data.materials.append(MATS[mat])
    if bev: m = o.modifiers.new('b', 'BEVEL'); m.width = bev; m.segments = seg; m.limit_method = 'ANGLE'; m.angle_limit = math.radians(40)
    PARTS.append(o); return o
V = lambda p: Vector((p[0], -p[2], p[1]))
def cyl(a, b, r, mat, r2=None, n=28, bev=0.0):
    a, b = V(a), V(b); d = b - a; bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r, radius2=r if r2 is None else r2, depth=d.length, location=(a + b) / 2); o = bpy.context.object; o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = d.to_track_quat('Z', 'Y'); return fin(o, mat, bev)
def box(c, s, mat, bev=.0015, rot=None):
    bpy.ops.mesh.primitive_cube_add(size=1, location=V(c)); o = bpy.context.object; o.scale = (s[0], s[2], s[1])
    if rot: o.rotation_euler = (rot[0], -rot[2], rot[1])
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True); return fin(o, mat, bev)
def ball(c, r, mat, s=(1, 1, 1), n=24): bpy.ops.mesh.primitive_uv_sphere_add(segments=n, ring_count=n // 2, radius=r, location=V(c)); o = bpy.context.object; o.scale = (s[0], s[2], s[1]); return fin(o, mat)
def tor(c, axis, R, r, mat, n=36, m=10): bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=n, minor_segments=m, location=V(c)); o = bpy.context.object; o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = V(axis).to_track_quat('Z', 'Y'); return fin(o, mat)
def lathe(prof, c, axis, mat, n=40):
    vs, fs = [], []
    for r, h in prof:
        for k in range(n): a = k / n * math.tau; vs.append((r * math.cos(a), r * math.sin(a), h))
    for i in range(len(prof) - 1):
        for k in range(n): j = (k + 1) % n; fs.append((i * n + k, i * n + j, (i + 1) * n + j, (i + 1) * n + k))
    me = bpy.data.meshes.new('l'); me.from_pydata(vs, [], fs); o = bpy.data.objects.new('l', me); bpy.context.collection.objects.link(o); o.location = V(c); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = V(axis).to_track_quat('Z', 'Y'); return fin(o, mat)
def tube(pts, r, mat, n=10):
    cu = bpy.data.curves.new('t', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = r; cu.bevel_resolution = n // 4; cu.use_fill_caps = True; sp = cu.splines.new('NURBS'); sp.points.add(len(pts) - 1); sp.use_endpoint_u = True; sp.order_u = 3; sp.resolution_u = 6
    for q, p in zip(sp.points, pts): v = V(p); q.co = (v.x, v.y, v.z, 1)
    ob = bpy.data.objects.new('t', cu); bpy.context.collection.objects.link(ob); me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(ob); o = bpy.data.objects.new('t', me); bpy.context.collection.objects.link(o); return fin(o, mat)
def leaf(base, yaw, pitch, L, W, mat, droop=.8, n=6):
    vs, fs = [], []; h = Vector((math.cos(yaw), 0, math.sin(yaw))); sd = Vector((-h.z, 0, h.x)); p = Vector(base)
    for i in range(n + 1):
        t = i / n; a = pitch - droop * t; w = W * math.sin(min(1, t * 1.1 + .08) * math.pi) ** .8 * .5
        if i: p = p + (h * math.cos(a) + Vector((0, math.sin(a), 0))) * L / n
        up = Vector((0, math.cos(a), 0)) - h * math.sin(a); [vs.append(tuple(V(p + sd * q * w + up * abs(q) * w * .35))) for q in (-1, 0, 1)]
    for i in range(n): [fs.append((i * 3 + k, i * 3 + k + 1, i * 3 + k + 4, i * 3 + k + 3)) for k in (0, 1)]
    me = bpy.data.meshes.new('f'); me.from_pydata(vs, [], fs); o = bpy.data.objects.new('f', me); bpy.context.collection.objects.link(o); m = o.modifiers.new('s', 'SOLIDIFY'); m.thickness = .0006; return fin(o, mat)
def save(name, sharp=38):
    dg = bpy.context.evaluated_depsgraph_get(); bpy.ops.object.select_all(action='DESELECT')
    for o in PARTS:
        me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); mw = o.matrix_world.copy(); o.modifiers.clear(); o.data = me; me.transform(mw); o.matrix_world = Matrix.Identity(4); o.select_set(True)
    bpy.context.view_layer.objects.active = PARTS[0]; bpy.ops.object.join(); o = bpy.context.object; o.data.polygons.foreach_set('use_smooth', [True] * len(o.data.polygons)); o.data.set_sharp_from_angle(angle=math.radians(sharp)); o.name = name
    bpy.ops.export_scene.gltf(filepath=f'{OUT}/{name}.glb', export_format='GLB', use_selection=True, export_yup=True); print(name, sum(len(p.vertices) - 2 for p in o.data.polygons), 'tris')


W_, G_, D_, K_, S_, A_, GL_ = P('d9dcdc', 45), P('8e9496', 50), P('3a3f43', 55), P('16181a', 60), P('b4b8bb', 30, 100), P('9aa0a4', 40, 90), P('10161a', 8)
BL, RD_, YL, GR = P('1f6fd0', 38), P('d23a2a', 38), P('f0b41e', 40), P('2f9e58', 40)
LB, LG, LA, LW = P('4cc4ff', 30, 0, 2), P('40ff80', 30, 0, 3), P('ffb030', 30, 0, 3), P('fff2d8', 30, 0, 3)
def bolts(c, ax, R, n, r=.008, mat=S_):
    c = Vector(c); a = Vector(ax).normalized(); u = a.orthogonal().normalized(); v = a.cross(u)
    for k in range(n): q = c + (u * math.cos(k / n * math.tau) + v * math.sin(k / n * math.tau)) * R; cyl(q, q + a * r, r, mat, n=6)
def flange(p, ax, r, mat): a = Vector(ax).normalized(); p = Vector(p); cyl(p - a * .014, p + a * .014, r * 1.6, mat, n=24, bev=.002); bolts(p + a * .014, a, r * 1.33, 8)
def louvres(c, w, h, n, mat=G_, back=K_, d=.02): box(c, (w, h, .006), back, 0); [box((c[0], c[1] - h / 2 + (k + .5) * h / n, c[2] + d * .5), (w - .01, h / n * .42, d), mat, 0, (.6, 0, 0)) for k in range(n)]
def handle(c, h=.16): tube([(c[0], c[1] - h / 2, c[2]), (c[0], c[1] - h / 2, c[2] + .03), (c[0], c[1] + h / 2, c[2] + .03), (c[0], c[1] + h / 2, c[2])], .006, S_, 8)
# ---- cooling unit: a tall cabinet that breathes in at the top and blows under the floor
reset(); box((0, .05, 0), (.93, .10, .86), D_, .004); box((0, 1.12, 0), (.95, 2.0, .88), W_, .014)
for s in (-1, 1): box((s * .236, .62, .441), (.455, .92, .012), W_, .006); handle((s * .035, .70, .447)); louvres((s * .236, .36, .448), .36, .28, 7)
louvres((0, 1.62, .442), .82, .82, 18); box((0, 1.13, .444), (.90, .075, .012), BL, .003); box((.24, 1.13, .452), (.17, .055, .006), GL_, .001); box((.24, 1.13, .456), (.145, .038, .002), LB, 0); cyl((-.33, 1.13, .448), (-.33, 1.13, .458), .012, LG, n=14); cyl((-.28, 1.13, .448), (-.28, 1.13, .458), .012, K_, n=14)
for s in (-1, 1): box((s * .476, 1.35, 0), (.004, 1.2, .62), G_, .002)
box((0, 2.14, 0), (.80, .05, .72), D_, .006)
for q in (-.2, .2): tor((q, 2.168, 0), (0, 1, 0), .165, .010, S_, 32, 8); cyl((q, 2.13, 0), (q, 2.17, 0), .05, K_); [box((q, 2.166, 0), (.32, .012, .03), D_, 0, (0, a, 0)) for a in (0, math.pi / 3, 2 * math.pi / 3)]
save('crah')
# ---- coolant distribution unit: pumps behind glass, a supply and a return main on its roof
reset(); box((0, .05, 0), (.93, .10, .86), D_, .004); box((0, 1.05, -.16), (.95, 1.9, .56), P('c4c9cc', 32, 85), .010); box((0, 1.05, .124), (.88, 1.76, .010), P('2a3036', 50), .002); [box((s * .455, 1.05, .26), (.04, 1.9, .30), P('c4c9cc', 32, 85), .006) for s in (-1, 1)]; box((0, 1.98, .26), (.95, .04, .30), P('c4c9cc', 32, 85), .006); box((0, .125, .26), (.95, .05, .30), P('c4c9cc', 32, 85), .006); box((0, 1.66, .20), (.5, .3, .14), D_, .01); [cyl((-.15 + k * .1, 1.58, .27), (-.15 + k * .1, 1.58, .278), .012, LG if k else LA, n=12) for k in range(4)]
for s, m in ((-1, BL), (1, RD_)):
    cyl((s * .22, .40, .33), (s * .22, .62, .33), .085, m, bev=.01); cyl((s * .22, .62, .33), (s * .22, .72, .33), .055, D_); cyl((s * .22, .72, .33), (s * .22, 1.62, .33), .032, m); flange((s * .22, .78, .33), (0, 1, 0), .032, m); flange((s * .22, 1.40, .33), (0, 1, 0), .032, m)
    cyl((s * .22, 1.05, .33), (s * .22, 1.05, .40), .045, S_, bev=.004); cyl((s * .22, 1.05, .40), (s * .22, 1.05, .402), .038, W_)
    cyl((s * .24, 1.98, -.08), (s * .24, 2.32, -.08), .055, m); flange((s * .24, 2.08, -.08), (0, 1, 0), .055, m); flange((s * .24, 2.30, -.08), (0, 1, 0), .055, m)
box((0, 1.05, .420), (.84, 1.70, .006), P('dceaf0', 6), 0)
for s in (-1, 1): box((s * .425, 1.05, .424), (.03, 1.72, .014), S_, .003)
for y in (.205, 1.895): box((0, y, .424), (.88, .03, .014), S_, .003)
box((0, 1.72, .430), (.30, .17, .02), D_, .006); box((0, 1.72, .441), (.26, .13, .003), LB, 0); handle((.385, 1.05, .432), .3); save('cdu')
# ---- switchgear: two columns of breakers with their handles, meters and the painted single line
reset(); box((0, .05, 0), (.83, .10, .86), D_, .004); box((0, 1.20, 0), (.85, 2.2, .88), P('c9cdc9', 48), .010)
for s in (-1, 1):
    box((s * .207, 2.02, .442), (.395, .42, .012), W_, .005); box((s * .207, 2.07, .450), (.16, .10, .008), GL_, .002); box((s * .207, 2.075, .455), (.13, .055, .002), LA if s < 0 else LB, 0); [cyl((s * .207 - .06 + k * .06, 1.93, .448), (s * .207 - .06 + k * .06, 1.93, .458), .011, (RD_, LG, LA)[k], n=14) for k in range(3)]
    for r in range(4): y = 1.58 - r * .40; box((s * .207, y, .442), (.395, .375, .012), W_, .005); box((s * .207, y + .05, .452), (.15, .20, .02), K_, .006); box((s * .207, y + .06, .470), (.035, .085, .03), (RD_ if (r + s) % 3 else GR), .006); box((s * .207, y - .125, .449), (.20, .035, .002), P('f2f2ea', 70), 0); box((s * .207 + .12, y + .05, .4495), (.012, .26, .002), YL, 0)
    handle((s * .012 + s * .02, 1.2, .447), .2)
louvres((0, .16, .443), .74, .07, 3); [box((x, 2.32, -.1), (.16, .05, .3), S_, .006) for x in (-.2, .2)]; save('switchgear')
# ---- dry transformer in its mesh cabinet
reset(); box((0, .05, 0), (.83, .10, .86), D_, .004); box((0, .90, -.02), (.85, 1.6, .82), P('5f6b70', 50), .010); box((0, .86, .394), (.74, 1.24, .004), K_, 0)
for k in (-1, 0, 1): cyl((k * .23, .34, .40), (k * .23, 1.32, .40), .10, P('a4492c', 45), bev=.012); [tor((k * .23, .45 + q * .19, .40), (0, 1, 0), .101, .006, P('d9b46a', 50), 24, 6) for q in range(5)]
[box((-.37 + k * .037, .86, .505), (.004, 1.24, .004), S_, 0) for k in range(21)]; [box((0, .26 + k * .12, .505), (.74, .004, .004), S_, 0) for k in range(11)]; [box((s * .385, .86, .46), (.03, 1.30, .10), P('5f6b70', 50), .003) for s in (-1, 1)]; [box((0, y, .46), (.80, .03, .10), P('5f6b70', 50), .003) for y in (.225, 1.495)]
box((0, 1.60, .392), (.22, .12, .004), YL, 0); save('transformer')
# ---- fire extinguisher on its board; a steel double door with lit windows; a tool trolley
reset(); box((0, 1.05, .01), (.30, .80, .02), P('e8e8e4', 60), .004); cyl((0, .74, .10), (0, 1.18, .10), .075, RD_, bev=.02); cyl((0, 1.18, .10), (0, 1.26, .10), .022, S_); box((0, 1.29, .12), (.03, .03, .13), K_, .005); tube([(.03, 1.26, .10), (.11, 1.20, .12), (.105, .95, .12), (.09, .82, .12)], .010, K_); box((0, 1.40, .022), (.22, .06, .002), RD_, 0); save('extinguisher')
reset(); [box(c, s, D_, .006) for c, s in (((-1.02, 1.1, .02), (.08, 2.28, .16)), ((1.02, 1.1, .02), (.08, 2.28, .16)), ((0, 2.2, .02), (2.12, .08, .16)))]
for s in (-1, 1): box((s * .495, 1.08, .02), (.97, 2.14, .05), P('56707e', 48), .006); box((s * .40, 1.55, .048), (.22, .62, .006), D_, .003); box((s * .40, 1.55, .052), (.17, .56, .004), P('ffe9c4', 30, 0, 1.2), 0); box((s * .10, 1.05, .062), (.03, .40, .03), S_, .008); box((s * .495, .16, .047), (.93, .26, .004), S_, .002)
save('door')
reset(); [(box((0, y, 0), (.82, .025, .46), RD_, .006)) for y in (.16, .50, .86)]; [cyl((x, .10, z), (x, .92, z), .012, S_, n=10) for x in (-.38, .38) for z in (-.20, .20)]; [cyl((x - .015, .055, z), (x + .015, .055, z), .05, K_, n=18) for x in (-.34, .34) for z in (-.19, .19)]; tube([(.38, .92, -.20), (.50, .98, -.20), (.50, .98, .20), (.38, .92, .20)], .012, S_); box((-.15, .93, .02), (.34, .02, .24), D_, .006); box((-.15, 1.04, -.10), (.34, .22, .014), D_, .006, (-.25, 0, 0)); box((-.15, 1.04, -.092), (.31, .19, .004), LB, 0, (-.25, 0, 0)); box((.20, .93, .05), (.14, .12, .20), YL, .012); box((-.1, .565, 0), (.40, .10, .28), BL, .01); save('trolley')
# ---- outside. Air-cooled chiller: V coils under a deck of fans
reset(); F = P('cfd4d5', 45); [box((x, .22, z), (.16, .44, .16), D_, .01) for x in (-2.8, 0, 2.8) for z in (-1.0, 1.0)]; box((0, .50, 0), (6.2, .16, 2.3), D_, .01)
for s in (-1, 1): box((0, 1.42, s * .86), (6.0, 1.72, .10), P('4a5358', 70, 30), 0, (s * .20, 0, 0)); [box((-2.9 + k * .205, 1.42, s * .925), (.012, 1.70, .02), A_, 0, (s * .20, 0, 0)) for k in range(29)]
for x in (-3.05, 3.05): box((x, 1.42, 0), (.12, 1.78, 2.2), F, .01)
box((0, 2.36, 0), (6.24, .14, 2.36), F, .012)
for k in range(5):
    for z in (-.56, .56): x = -2.44 + k * 1.22; lathe([(.50, .0), (.52, .10), (.48, .22), (.47, .22), (.47, .02)], (x, 2.42, z), (0, 1, 0), F, 28); cyl((x, 2.44, z), (x, 2.46, z), .47, K_, n=28); [tor((x, 2.63, z), (0, 1, 0), r, .006, S_, 24, 4) for r in (.16, .30, .44)]; [box((x, 2.63, z), (.96, .008, .012), S_, 0, (0, a, 0)) for a in (0, math.pi / 2)]
box((-3.18, 1.35, .4), (.16, 1.3, 1.1), W_, .01); box((-3.27, 1.60, .4), (.01, .22, .3), LB, 0)
for z, m in ((-.35, BL), (-.75, RD_)): cyl((-3.1, .80, z), (-3.55, .80, z), .09, m, n=18); tube([(-3.55, .80, z), (-3.78, .80, z), (-3.78, .58, z), (-3.78, 0, z)], .09, m, 12); flange((-3.35, .80, z), (1, 0, 0), .09, m)
save('chiller')
reset(); [tuple(box((0, .07, 0), (.90, .008, .13), P('30363a', 60), 0, (.25 * (1 if q % 2 else 1), q * math.pi / 3, 0)) for q in range(3))]; cyl((0, .03, 0), (0, .11, 0), .10, K_, n=14); save('fan')
# standby generator in its housing
reset(); C = P('e2e4e0', 48); box((0, .32, 0), (7.0, .64, 2.3), P('2c3236', 55), .02); box((0, 1.90, 0), (6.9, 2.5, 2.4), C, .03); box((0, .72, 0), (6.94, .16, 2.44), YL, .005)
for s in (-1, 1):
    for x in (-2.4, -.8, .8): box((x, 1.85, s * 1.205), (1.3, 2.0, .03), C, .01); box((x + .5, 1.75, s * 1.225), (.05, .22, .03), K_, .008)
    for k in range(12): box((2.55, 1.02 + k * .15, s * 1.215), (1.35, .055, .05), G_, 0, (s * .5, 0, 0))
    box((2.55, 1.85, s * 1.203), (1.40, 1.9, .012), K_, 0)
[box((3.46, 1.02 + k * .15, 0), (.05, .055, 2.0), G_, 0, (0, 0, -.5)) for k in range(13)]; cyl((-2.2, 3.15, .3), (-2.2, 3.95, .3), .16, S_, n=20); cyl((-2.2, 3.35, .3), (-2.2, 3.60, .3), .24, D_, n=24, bev=.03); box((-2.2, 3.98, .3), (.36, .02, .36), S_, .003, (0, 0, .3)); box((-3.47, 1.9, .5), (.03, .5, .7), K_, .01); box((-3.49, 2.0, .5), (.01, .16, .3), LG, 0); save('genset')
# oil transformer with radiators and bushings
reset(); T = P('7d8a8c', 48); box((0, .10, 0), (4.6, .20, 3.4), P('8f918c', 85), .02); box((0, 1.40, 0), (2.4, 2.2, 1.4), T, .05); box((0, 2.56, 0), (2.5, .12, 1.5), T, .02)
for s in (-1, 1): [box((-1.0 + k * .13, 1.35, s * 1.02), (.035, 1.75, .52), T, .008) for k in range(16)]; [cyl((-1.05, y, s * .88), (1.05, y, s * .88), .05, T, n=14) for y in (.62, 2.08)]
for k in (-1, 0, 1):
    x = k * .72; [tor((x, 2.72 + q * .11, .25), (0, 1, 0), .085 - q * .004, .035, P('7a3a26', 22), 20, 8) for q in range(8)]; cyl((x, 2.60, .25), (x, 3.62, .25), .06, P('7a3a26', 22), n=16); cyl((x, 3.60, .25), (x, 3.80, .25), .022, B_ if False else P('c08a4a', 35, 100), n=10)
cyl((-.95, 3.05, -.45), (.95, 3.05, -.45), .24, T, bev=.03); [cyl((x, 2.6, -.45), (x, 2.9, -.45), .05, T, n=12) for x in (-.6, .6)]; box((1.30, 1.3, .2), (.24, .9, .6), W_, .012); box((1.43, 1.5, .2), (.008, .16, .24), LG, 0); save('oil_transformer')
# lattice tower: legs, cross bracing, three pairs of arms with strings of discs
reset(); M = P('98a0a2', 45, 70); H = 30.0
def leg(y): return 2.6 * (1 - y / 24.0) + .42 if y < 24 else .42
ys = [0, 5, 9.4, 13.2, 16.4, 19.2, 21.8, 24, 26, 28, 30]
def bar(a, b, w=.06): cyl(a, b, w, M, n=4)
for i in range(len(ys) - 1):
    a, b = ys[i], ys[i + 1]; p, q = leg(a), leg(b); A = [(-p, a, -p), (p, a, -p), (p, a, p), (-p, a, p)]; B2 = [(-q, b, -q), (q, b, -q), (q, b, q), (-q, b, q)]
    for k in range(4): j = (k + 1) % 4; bar(A[k], B2[k], .10 if a < 24 else .07); bar(A[k], B2[j], .045); bar(A[j], B2[k], .045); bar(B2[k], B2[j], .045)
bar((0, 30, 0), (0, 31.6, 0), .05)
for y, L in ((20.6, 5.2), (24.4, 6.4), (28.2, 4.6)):
    for s in (-1, 1):
        for z in (-.42, .42): bar((s * .42, y, z), (s * L, y + .3, 0), .06); bar((s * .42, y + 1.5, z), (s * L, y + .3, 0), .05)
        [cyl((s * L, y + .1 - k * .17, 0), (s * L, y + .02 - k * .17, 0), .14, P('8fb0b4', 15), n=10, r2=.06) for k in range(8)]
save('pylon', 20)
reset(); cyl((0, 0, 0), (0, .4, 0), .13, D_, n=16); cyl((0, .4, 0), (0, 7.4, 0), .07, A_, r2=.05, n=14); tube([(0, 7.4, 0), (0, 7.9, 0), (0, 8.0, .4), (0, 8.0, 1.3)], .04, A_, 8); box((0, 7.98, 1.6), (.26, .07, .7), D_, .02); box((0, 7.94, 1.6), (.20, .01, .56), P('ffe2b0', 30, 0, 9), 0); save('lamp')
# a sister hall seen from outside: precast panels, a lit entrance, louvre bays, plant on the roof
reset(); C2 = P('6f787c', 70); box((0, 4.5, 0), (46, 9, 22), C2, .05); box((0, 9.2, 0), (46.4, .6, 22.4), P('4a5256', 60), .04)
for s in (-1, 1):
    for k in range(9): x = -20.4 + k * 5.1; box((x, 4.6, s * 11.03), (4.9, 8.6, .08), P(('7a8488', '727b80')[k % 2], 70), .03); 
    for k in (1, 2, 4, 5, 7): x = -20.4 + k * 5.1; box((x, 5.6, s * 11.08), (4.0, 4.2, .05), K_, 0); [box((x, 3.7 + q * .35, s * 11.14), (4.0, .12, .10), A_, 0, (s * .5, 0, 0)) for q in range(12)]
    for k in (0, 3, 6, 8): x = -20.4 + k * 5.1; box((x, 6.6, s * 11.09), (3.6, .9, .04), P('bfe4ff' if k != 3 else 'ffd9a0', 30, 0, 1.6), 0)
    box((0, 8.4, s * 11.10), (45, .16, .06), P('2f8cff', 30, 0, 2.5), 0)
for k in range(6): x = -18 + k * 7.2; box((x, 10.4, 3), (4.6, 1.9, 3), F, .05); [cyl((x + q, 11.35, 3), (x + q, 11.55, 3), .9, D_, n=20) for q in (-1.15, 1.15)]; box((x, 10.1, -5), (2.2, 1.2, 2.2), G_, .04)
save('sister')
# ---- the technician: limbs hang from their joints (y = 0 is the hip, the shoulder), torso and head stand in the body's frame
V1, V2, NV, SK, BT = P('ff7a14', 70), P('e8ecef', 40, 0, .5), P('232a38', 85), P('b98566', 60), P('1a1712', 70)
def limb(pts, mat, n=14):
    for (a, ra), (b, rb) in zip(pts, pts[1:]): cyl(a, b, ra, mat, r2=rb, n=n)
    for a, ra in pts: ball(a, ra, mat, n=14)
reset(); limb([((0, 0, 0), .088), ((0, -.42, .012), .066), ((0, -.76, 0), .052)], NV); box((0, -.825, .035), (.10, .11, .26), BT, .03); save('tech_leg', 60)
reset(); limb([((0, 0, 0), .062), ((0, -.28, -.01), .050)], V1); limb([((0, -.28, -.01), .046), ((0, -.52, .03), .034)], NV); ball((0, -.585, .04), .045, SK, (.8, 1.25, .9)); save('tech_arm', 60)
reset(); ball((0, 1.22, 0), .185, V1, (.92, 1.55, .64)); ball((0, 1.41, -.005), .20, V1, (1.02, .52, .52)); ball((0, .95, 0), .160, NV, (1.0, .72, .74)); cyl((0, 1.48, 0), (0, 1.60, .005), .055, SK)
[lathe([(.205, y - .022), (.208, y), (.205, y + .022)], (0, 0, 0), (0, 1, 0), V2) for y in ()]; 
for y, w, d in ((1.10, .160, .111), (1.24, .171, .119)):
    vs = [(w * math.cos(k / 32 * math.tau), w * 0 + y, d * math.sin(k / 32 * math.tau)) for k in range(33)]; tube(vs, .012, V2, 6)
box((.09, 1.36, .106), (.07, .09, .01), P('f2f2ee', 60), .002, (-.2, 0, 0)); save('tech_torso', 60)
reset(); ball((0, 1.70, .005), .098, SK, (.92, 1.18, 1.02)); ball((0, 1.705, .10), .016, SK, (.8, 1.2, 1)); [ball((s * .034, 1.72, .092), .009, K_) for s in (-1, 1)]; lathe([(.150, 1.752), (.128, 1.760), (.124, 1.79), (.105, 1.838), (.066, 1.868), (0, 1.878)], (0, 0, -.004), (0, 1, 0), P('f4f4ee', 35)); box((0, 1.758, .13), (.16, .012, .07), P('f4f4ee', 35), .005); save('tech_head', 60)
# ---- a lorry backed up with racks, and cars for the bays
def wheel(x, z, r=.48): s = 1 if z > 0 else -1; cyl((x, r, z - s * .26), (x, r, z), r, K_, n=22, bev=.03); cyl((x, r, z), (x, r, z + s * .02), r * .55, S_, n=16)
reset(); box((-1.2, 2.35, 0), (7.4, 2.7, 2.5), P('eef0ee', 45), .04); box((-1.2, 1.55, 0), (7.42, .22, 2.52), P('1f6fd0', 40), .01); box((-.4, .86, 0), (9.0, .22, 1.0), K_, .02)
box((3.75, 1.75, 0), (1.9, 1.9, 2.4), P('1f6fd0', 30), .22); box((4.55, 2.15, 0), (.42, .85, 2.1), P('0c1218', 12), .12); [box((3.85, 2.2, s * 1.19), (1.0, .62, .06), P('0c1218', 12), .04) for s in (-1, 1)]; box((4.72, 1.0, 0), (.12, .4, 2.3), D_, .04); [box((4.79, 1.05, s * .85), (.03, .16, .30), P('fff2d8', 30, 0, 5), .005) for s in (-1, 1)]; [box((-4.92, 1.15, s * 1.05), (.03, .22, .16), P('ff3020', 30, 0, 3), .004) for s in (-1, 1)]
[wheel(x, z) for x in (3.6, -2.8, -3.9) for z in (-1.22, 1.22)]; save('truck')
for nm, col in (('car_a', 'b8bec4'), ('car_b', '2a4a7a'), ('car_c', '8a2420')):
    reset(); C = P(col, 25, 20)
    bpy.ops.mesh.primitive_cube_add(size=1, location=V((0, .62, 0))); o = bpy.context.object; o.scale = (4.4, 1.8, .62); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True); fin(o, C, .16, 4)
    me = bpy.data.meshes.new('c'); a = [(-1.75, .90, .84), (1.10, .90, .84), (.35, 1.46, .66), (-1.25, 1.46, .66)]; vs = [tuple(V((x, y, s * z))) for s in (1, -1) for x, y, z in a]; me.from_pydata(vs, [], [(0, 1, 2, 3), (7, 6, 5, 4), (3, 2, 6, 7), (1, 5, 6, 2), (0, 3, 7, 4), (0, 4, 5, 1)]); o = bpy.data.objects.new('c', me); bpy.context.collection.objects.link(o); fin(o, P('0c1218', 12), .07, 3); box((-.45, 1.462, 0), (1.45, .03, 1.24), C, .012)
    [wheel(x, z, .33) for x in (-1.35, 1.40) for z in (-.90, .90)]; [box((2.17, .70, s * .62), (.08, .12, .36), W_, .03) for s in (-1, 1)]; [box((-2.18, .74, s * .62), (.06, .12, .36), RD_, .02) for s in (-1, 1)]; save(nm)
