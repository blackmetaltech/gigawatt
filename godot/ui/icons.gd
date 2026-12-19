class_name Icons
## Line icons for the dock, drawn in code on a 24-unit grid (no image files): one stroke weight, round joins. Icons.draw(ci, "dash", rect, colour).
## Names are the dock's screen ids: dash, contracts, shop, facility, ops, design, network, codex.
const SHAPES := {
	# a hall seen from above: a floor outline and three rows of racks
	"dash": [[[3, 4], [21, 4], [21, 20], [3, 20], [3, 4]], [[7, 8.5], [17, 8.5]], [[7, 12], [17, 12]], [[7, 15.5], [17, 15.5]]],
	# a signed contract: a sheet with a folded corner, two lines and a signature stroke
	"contracts": [[[6, 3], [15, 3], [19, 7], [19, 21], [6, 21], [6, 3]], [[15, 3], [15, 7], [19, 7]], [[9, 11], [16, 11]], [[9, 14], [16, 14]], [[9, 18], [11, 16.5], [12.5, 18.5], [14, 17], [16, 18]]],
	# a crate on a pallet
	"shop": [[[4, 8], [12, 4], [20, 8], [20, 17], [12, 21], [4, 17], [4, 8]], [[4, 8], [12, 12], [20, 8]], [[12, 12], [12, 21]], [[8, 6], [16, 10]]],
	# a power bolt in a building outline
	"facility": [[[3, 21], [3, 9], [9, 12], [9, 9], [15, 12], [15, 4], [21, 4], [21, 21], [3, 21]], [[13, 14], [10.5, 17.5], [13.5, 17.5], [11, 20.5]]],
	# a wrench
	"ops": [[[14.5, 4], [11.5, 7], [12.5, 10], [4.5, 18], [4.5, 20], [6, 20.5], [14, 12], [17, 13], [20, 10], [17.5, 9.5], [16, 8], [17, 5.5], [14.5, 4]]],
	# a chip: a package with pins on four sides and a die
	"design": [[[7, 7], [17, 7], [17, 17], [7, 17], [7, 7]], [[10, 10], [14, 10], [14, 14], [10, 14], [10, 10]], [[9.5, 4], [9.5, 7]], [[14.5, 4], [14.5, 7]], [[9.5, 17], [9.5, 20]], [[14.5, 17], [14.5, 20]], [[4, 9.5], [7, 9.5]], [[4, 14.5], [7, 14.5]], [[17, 9.5], [20, 9.5]], [[17, 14.5], [20, 14.5]]],
	# a fat tree: one spine, two leaves, four racks
	"network": [[[10, 3], [14, 3], [14, 7], [10, 7], [10, 3]], [[5, 11], [9, 11], [9, 15], [5, 15], [5, 11]], [[15, 11], [19, 11], [19, 15], [15, 15], [15, 11]], [[11, 7], [7, 11]], [[13, 7], [17, 11]], [[5, 15], [4, 20]], [[9, 15], [10, 20]], [[15, 15], [14, 20]], [[19, 15], [20, 20]]],
	# an open book
	"codex": [[[12, 6], [9, 4.5], [3, 5], [3, 18.5], [9, 18], [12, 20], [15, 18], [21, 18.5], [21, 5], [15, 4.5], [12, 6]], [[12, 6], [12, 20]], [[6, 9], [9, 8.7]], [[6, 12], [9, 11.7]], [[15, 8.7], [18, 9]], [[15, 11.7], [18, 12]]],
}
static func has(name: String) -> bool: return SHAPES.has(name)
static func draw(ci: CanvasItem, name: String, r: Rect2, col: Color, weight := 1.7) -> void:
	if not SHAPES.has(name): return
	var k := minf(r.size.x, r.size.y) / 24.0; var o := r.position + (r.size - Vector2(24, 24) * k) * 0.5
	for stroke in SHAPES[name]:
		var pts := PackedVector2Array()
		for q in stroke: pts.append(o + Vector2(float(q[0]), float(q[1])) * k)
		ci.draw_polyline(pts, col, maxf(1.2, weight * k), true)
