class_name Land
extends RefCounted
## The shape of the valley: heights, paths, brook, race track, and what blocks the way.
## x runs east, z runs south. Everything is a static function, so every script can ask.

const X0 := -130.0
const Z0 := -310.0
const SIZE_X := 480.0
const SIZE_Z := 556.0
const CELL := 2.0
const WATER := -0.55

const PLAY := Rect2(-72.0, -140.0, 250.0, 192.0)
## The regions of the world. Each lies behind a gate until it is opened: gate [x, z, turn], spot: where the map drops you.
const AREAS := {
	"valley": {"name": "Wildbrook-Tal", "rect": Rect2(-72, -140, 250, 192), "spot": Vector2(-33, 3)},
	"village": {"name": "Wildbrook", "rect": Rect2(0, 0, 0, 0), "spot": Vector2(22.4, 0.7)},
	"sunny": {"name": "Sonnenfelder", "rect": Rect2(-72, 52, 130, 110), "spot": Vector2(-12, 62), "gate": [-12, 52, 0]},
	"lake": {"name": "Kristallsee", "rect": Rect2(58, 52, 120, 130), "spot": Vector2(92, 62), "gate": [90, 52, 0]},
	"island": {"name": "Paradiesinsel", "rect": Rect2(0, 0, 0, 0), "spot": Vector2(107, 118)},
	"silver": {"name": "Silberberge", "rect": Rect2(30, -250, 148, 110), "spot": Vector2(42, -150), "gate": [34, -140, 0]},
	"frost": {"name": "Frosttal", "rect": Rect2(-72, -250, 102, 110), "spot": Vector2(20, -181), "gate": [30, -181, 90]},
	"arena": {"name": "Königliche Arena", "rect": Rect2(178, -140, 110, 100), "spot": Vector2(188, -54), "gate": [178, -49, 90]},
	"ranch": {"name": "Großes Gestüt", "rect": Rect2(178, -40, 110, 92), "spot": Vector2(188, 6), "gate": [178, 6, 90]}}
const LAKE := Vector2(118.0, 118.0)
const LAKE_R := 42.0
const ISLE_R := 17.0
const ICE := Vector2(-26.0, -205.0)
const ICE_R := 11.0
const RING := Vector2(232.0, -92.0)                   # the show ring of the arena
const BRIDGES: Array[float] = [0.0, 104.0]
const SPRING_Z := -150.0                              # north of it the brook has not begun
const PADDOCK := Rect2(-50.0, 9.0, 32.0, 23.0)
const GATE_X := -32.0
const POND := Vector2(-62.0, -6.0)
const POND_R := 8.0
const PLAZA := Vector2(26.0, 0.0)                     # the fountain in the middle of the village
## The village was once built wider around this point. vil() draws a spot of that plan into the compact village:
## the middle moves west toward the farm and all around it closes in. Far from it, nothing moves.
const OLD_PLAZA := Vector2(42.0, 0.0)
const SQUEEZE := 0.72
const PASTURE := Rect2(-47.0, -50.0, 26.0, 24.0)
const PASTURE_GATE_X := -30.0
const FIELD := Rect2(-68.5, 9.5, 13.0, 14.0)
const WOOD := Rect2(-69.0, -137.0, 60.0, 62.0)       # the Whisperwood
const POND2 := Vector2(-57.0, -99.0)
const POND2_R := 6.5
const STONES := Vector2(-40.0, -119.0)                # the old stone circle

const TRACK := Vector2(95.0, -95.0)
const TRACK_HALF := 45.0
const TRACK_R := 28.0
const TRACK_W := 6.5
const LAP := 4.0 * TRACK_HALF + TAU * TRACK_R

## Walked earth: each path is a line of points and a half width.
const PATHS: Array = [
	[1.7, [Vector2(-40, -6), Vector2(-38, 0), Vector2(-30, 1.5), Vector2(-14, 1), Vector2(2, 0), Vector2(20, 1), Vector2(42, 0)]],
	[1.4, [Vector2(-20, -7), Vector2(-21, 0.5)]],
	[1.3, [Vector2(-32, 1), Vector2(-32, 11)]],
	[1.2, [Vector2(-38, -1), Vector2(-48, -3)]],
	[1.6, [Vector2(42, 0), Vector2(43, -18), Vector2(52, -34), Vector2(66, -46), Vector2(72, -56)]],
	[1.4, [Vector2(42, 0), Vector2(56, 3), Vector2(70, 8)]],
	[1.3, [Vector2(42, 0), Vector2(41, 14), Vector2(40, 22)]],
	[1.3, [Vector2(42, 0), Vector2(30, -9)]],
	[1.3, [Vector2(42, 0), Vector2(57, -10)]],
	[1.3, [Vector2(-29, 1), Vector2(-28.6, -11), Vector2(-28.5, -21), Vector2(-30, -27)]],
	[1.2, [Vector2(-28.5, -21), Vector2(-19.5, -24.5), Vector2(-18.8, -42), Vector2(-20, -55), Vector2(-29, -66), Vector2(-32, -76)]],
	[1.1, [Vector2(-32, -76), Vector2(-38, -88), Vector2(-30, -99), Vector2(-33, -108), Vector2(-40, -114)]],
	[0.9, [Vector2(-38, -88), Vector2(-46, -93), Vector2(-50.5, -96)]],
	[1.2, [Vector2(-48, -3), Vector2(-53.5, 5), Vector2(-55, 12), Vector2(-55, 22)]],
	[1.4, [Vector2(-13, 1), Vector2(-11.5, 28), Vector2(-12, 52), Vector2(-14, 80), Vector2(-18, 104), Vector2(-5, 104), Vector2(20, 104), Vector2(36, 112)]],
	[1.2, [Vector2(-18, 104), Vector2(-34, 112), Vector2(-46, 130)]],
	[1.4, [Vector2(70, 8), Vector2(80, 24), Vector2(90, 52), Vector2(93, 62), Vector2(99, 68)]],
	[1.5, [Vector2(70, 8), Vector2(96, 13), Vector2(130, 9), Vector2(178, 6), Vector2(200, 6), Vector2(226, 6)]],
	[1.5, [Vector2(72, -56), Vector2(86, -47), Vector2(130, -45), Vector2(178, -49), Vector2(200, -60), Vector2(216, -74)]],
	[1.3, [Vector2(20, 1), Vector2(17, -26), Vector2(14.5, -60), Vector2(12.4, -95), Vector2(17, -126), Vector2(34, -140), Vector2(46, -156), Vector2(72, -176), Vector2(104, -190)]],
	[1.2, [Vector2(46, -156), Vector2(44, -174), Vector2(30, -181), Vector2(6, -184), Vector2(-12, -196)]],
]

static var _noise: FastNoiseLite
static var _heights := PackedFloat32Array()
static var _nx := 0
static var _nz := 0
static var mask: Image
static var circles: Array[Vector3] = []          # x, z, radius
static var boxes: Array = []                     # [Transform2D inverse, half size]
static var piers: Array = []                     # like boxes: planks to stand on over water
static var _near_circles := {}                   # Vector2i of a 6 m cell -> what stands there
static var _near_boxes := {}
const HASH := 6.0


static func build() -> void:
	circles.clear()
	boxes.clear()
	_near_circles.clear()
	_near_boxes.clear()
	piers.clear()
	_noise = FastNoiseLite.new()
	_noise.seed = 11
	_noise.frequency = 0.02
	_noise.fractal_octaves = 3
	_nx = int(SIZE_X / CELL) + 1
	_nz = int(SIZE_Z / CELL) + 1
	_heights.resize(_nx * _nz)
	for j in _nz:
		for i in _nx:
			_heights[j * _nx + i] = _shape(X0 + i * CELL, Z0 + j * CELL)
	_paint_mask()


static func vil(x: float, z: float) -> Vector2:
	var p := Vector2(x, z)
	var d := p - OLD_PLAZA
	return p.lerp(PLAZA + d * SQUEEZE, 1.0 - smoothstep(30.0, 50.0, d.length()))


## vil() for a point on the ground.
static func vil3(x: float, z: float) -> Vector3:
	var p := vil(x, z)
	return Vector3(p.x, 0.0, p.y)


static func brook_x(z: float) -> float:
	return 5.0 * sin(z * 0.045) + 2.5 * sin(z * 0.11 + 1.0)


## 1 where the brook runs, 0 beyond its spring in the north
static func _runs(z: float) -> float:
	return smoothstep(SPRING_Z - 3.0, SPRING_Z + 4.0, z)


static func outside(x: float, z: float) -> float:
	var best := INF
	for id: String in AREAS:
		var r: Rect2 = AREAS[id].rect
		if r.size.x > 0.0:
			best = minf(best, Vector2(maxf(maxf(r.position.x - x, x - r.end.x), 0.0), maxf(maxf(r.position.y - z, z - r.end.y), 0.0)).length_squared())
	return sqrt(best)


static func _shape(x: float, z: float) -> float:
	var n := _noise.get_noise_2d(x, z)
	var brook := absf(x - brook_x(z)) + 60.0 * (1.0 - _runs(z))
	var lake := Vector2(x, z).distance_to(LAKE)
	var pond := Vector2(x, z).distance_to(POND)
	# calm ground where people built, soft waves elsewhere
	var calm := 1.0
	calm = minf(calm, smoothstep(34.0, 60.0, Vector2(x + 34.0, (z - 4.0) * 1.1).length()))
	calm = minf(calm, smoothstep(30.0, 50.0, Vector2(x, z).distance_to(PLAZA)))
	calm = minf(calm, smoothstep(TRACK_R + 22.0, TRACK_R + 36.0, track_distance(x, z)))
	calm = minf(calm, smoothstep(5.0, 18.0, brook))
	calm = minf(calm, smoothstep(POND_R + 2.0, POND_R + 14.0, pond))
	var pond2 := Vector2(x, z).distance_to(POND2)
	calm = minf(calm, smoothstep(POND2_R + 1.5, POND2_R + 9.0, pond2))
	calm = minf(calm, smoothstep(17.0, 32.0, Vector2(x, z).distance_to(PASTURE.get_center())))
	calm = minf(calm, smoothstep(9.0, 20.0, Vector2(x, z).distance_to(STONES)))
	calm = minf(calm, smoothstep(8.0, 17.0, Vector2(x, z).distance_to(FIELD.get_center())))
	calm = minf(calm, smoothstep(LAKE_R + 3.0, LAKE_R + 16.0, lake))
	calm = minf(calm, smoothstep(ICE_R + 1.0, ICE_R + 12.0, Vector2(x, z).distance_to(ICE)))
	calm = minf(calm, smoothstep(34.0, 52.0, Vector2(x, z).distance_to(RING)))
	calm = minf(calm, smoothstep(26.0, 44.0, Vector2(x, z).distance_to(Vector2(226, 6))))
	# no hollow of the open land reaches down to the colour of a bank
	var soft := n * 1.6 + 0.25
	if soft < 0.3:
		soft = 0.3 * exp((soft - 0.3) / 0.3)
	var h := soft * calm
	# the Silver Mountains climb in soft steps
	var up := smoothstep(0.0, 1.0, (-150.0 - z) / 26.0) * smoothstep(0.0, 1.0, (x - 33.0) / 20.0)
	if up > 0.0:
		h += up * (3.2 + 3.4 * smoothstep(-190.0, -214.0, z) + 1.4 * n)
	# hills around the valley
	var out := outside(x, z)
	if out > 0.0:
		var k := clampf(out / 55.0, 0.0, 1.3)
		h += pow(k, 1.5) * (20.0 + 16.0 * n) * smoothstep(5.0, 34.0, brook)
	h -= 1.7 * (1.0 - smoothstep(1.6, 5.2, brook))
	h -= 1.6 * (1.0 - smoothstep(POND_R - 3.5, POND_R + 1.0, pond))
	h -= 1.6 * (1.0 - smoothstep(POND2_R - 3.5, POND2_R + 1.0, pond2))
	h -= 2.2 * (1.0 - smoothstep(LAKE_R - 8.0, LAKE_R + 2.0, lake))
	h += (2.75 + 0.5 * n) * (1.0 - smoothstep(ISLE_R - 5.0, ISLE_R + 3.5, lake))
	return h


## Distance from the middle line of the stadium's two curve centers.
static func track_distance(x: float, z: float) -> float:
	var px := clampf(x - TRACK.x, -TRACK_HALF, TRACK_HALF)
	return Vector2(x - TRACK.x - px, z - TRACK.y).length()


static func ground(x: float, z: float) -> float:
	var fx := clampf((x - X0) / CELL, 0.0, _nx - 1.001)
	var fz := clampf((z - Z0) / CELL, 0.0, _nz - 1.001)
	var i := int(fx)
	var j := int(fz)
	fx -= i
	fz -= j
	var a := _heights[j * _nx + i]
	var b := _heights[j * _nx + i + 1]
	var c := _heights[(j + 1) * _nx + i]
	var d := _heights[(j + 1) * _nx + i + 1]
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fz)


static func on_bridge(x: float, z: float) -> bool:
	for b in BRIDGES:
		if absf(z - b) < 1.9 and absf(x - brook_x(b)) < 5.6:
			return true
	return false


## Height to stand on, with the bridge's gentle arch.
static func floor_at(x: float, z: float) -> float:
	if on_bridge(x, z):
		var t := (x - brook_x(0.0 if z < 50.0 else BRIDGES[1])) / 5.4
		return maxf(ground(x, z), 0.08 + 0.55 * maxf(1.0 - t * t, 0.0))
	var y := ground(x, z)
	if y < 0.1 and on_pier(x, z):
		return maxf(y, 0.12)
	return y


static func on_pier(x: float, z: float) -> bool:
	for b: Array in piers:
		var q: Vector2 = (b[0] as Transform2D) * Vector2(x, z)
		if absf(q.x) < b[1].x and absf(q.y) < b[1].y:
			return true
	return false


static func add_pier(x: float, z: float, turn: float) -> void:
	piers.append([Transform2D(-turn, Vector2(x, z)).affine_inverse(), Vector2(0.75, 1.55)])


static func walkable(x: float, z: float) -> bool:
	if not PLAY.grow(-2.0).has_point(Vector2(x, z)) and not _within(x, z):
		return false
	return on_bridge(x, z) or ground(x, z) > -0.42 or on_pier(x, z)


## True two meters inside the borders of all regions together.
static func _within(x: float, z: float) -> bool:
	for o: Vector2 in [Vector2(2, 0), Vector2(-2, 0), Vector2(0, 2), Vector2(0, -2)]:
		var p := Vector2(x, z) + o
		var ok := false
		for id: String in AREAS:
			if (AREAS[id].rect as Rect2).has_point(p):
				ok = true
				break
		if not ok:
			return false
	return true


## The region at a place.
static func area_at(x: float, z: float) -> String:
	var p := Vector2(x, z)
	if p.distance_to(LAKE) < ISLE_R + 6.0:
		return "island"
	for id: String in AREAS:
		if (AREAS[id].rect as Rect2).has_point(p):
			return "village" if id == "valley" and p.distance_to(PLAZA) < 28.0 else id
	return "valley"


## Takes away a box that add_box made, such as a gate that opens.
static func remove_box(b: Array) -> void:
	boxes.erase(b)
	for key: Vector2i in _near_boxes:
		for k in range(_near_boxes[key].size() - 1, -1, -1):
			if is_same(_near_boxes[key][k], b):
				_near_boxes[key].remove_at(k)


static func _cells(store: Dictionary, at: Vector2, reach: float, what: Variant) -> void:
	reach += 1.2
	for i in range(floori((at.x - reach) / HASH), floori((at.x + reach) / HASH) + 1):
		for j in range(floori((at.y - reach) / HASH), floori((at.y + reach) / HASH) + 1):
			var key := Vector2i(i, j)
			if not store.has(key):
				store[key] = []
			store[key].append(what)


static func add_circle(x: float, z: float, r: float) -> void:
	circles.append(Vector3(x, z, r))
	_cells(_near_circles, Vector2(x, z), r, Vector3(x, z, r))


static func add_box(x: float, z: float, w: float, d: float, turn := 0.0) -> Array:
	var b := [Transform2D(-turn, Vector2(x, z)).affine_inverse(), Vector2(w, d) * 0.5]
	boxes.append(b)
	_cells(_near_boxes, Vector2(x, z), Vector2(w, d).length() * 0.5, b)
	return b


## Moves `to` out of everything solid; `from` is where the body stood.
static func slide(from: Vector3, to: Vector3, radius: float) -> Vector3:
	var p := Vector2(to.x, to.z)
	var cell := Vector2i(floori(p.x / HASH), floori(p.y / HASH))
	for c: Vector3 in _near_circles.get(cell, []):
		var d := p - Vector2(c.x, c.y)
		var r := c.z + radius
		if d.length_squared() < r * r and d.length_squared() > 0.0001:
			p = Vector2(c.x, c.y) + d.normalized() * r
	for b: Array in _near_boxes.get(cell, []):
		var inv: Transform2D = b[0]
		var q := inv * p
		var h: Vector2 = b[1] + Vector2(radius, radius)
		if absf(q.x) < h.x and absf(q.y) < h.y:
			if h.x - absf(q.x) < h.y - absf(q.y):
				q.x = h.x * signf(q.x)
			else:
				q.y = h.y * signf(q.y)
			p = inv.affine_inverse() * q
	if not walkable(p.x, p.y):
		if walkable(p.x, from.z):
			p.y = from.z
		elif walkable(from.x, p.y):
			p.x = from.x
		else:
			p = Vector2(from.x, from.z)
	return Vector3(p.x, floor_at(p.x, p.y), p.y)


## A point of the race track: `s` meters along the middle line, `d` meters outward.
## Returns [position, heading].
static func track_point(s: float, d: float) -> Array:
	s = fposmod(s, LAP)
	var arc := PI * TRACK_R
	var r := TRACK_R + d
	var p: Vector2
	var dir: Vector2
	if s < 2.0 * TRACK_HALF:
		p = Vector2(-TRACK_HALF + s, r)
		dir = Vector2(1, 0)
	elif s < 2.0 * TRACK_HALF + arc:
		var a := PI * 0.5 - (s - 2.0 * TRACK_HALF) / TRACK_R
		p = Vector2(TRACK_HALF, 0) + Vector2(cos(a), sin(a)) * r
		dir = Vector2(sin(a), -cos(a))
	elif s < 4.0 * TRACK_HALF + arc:
		p = Vector2(TRACK_HALF - (s - 2.0 * TRACK_HALF - arc), -r)
		dir = Vector2(-1, 0)
	else:
		var a := -PI * 0.5 - (s - 4.0 * TRACK_HALF - arc) / TRACK_R
		p = Vector2(-TRACK_HALF, 0) + Vector2(cos(a), sin(a)) * r
		dir = Vector2(sin(a), -cos(a))
	p += TRACK
	return [Vector3(p.x, ground(p.x, p.y), p.y), Vector3(dir.x, 0, dir.y)]


static func in_curve(s: float) -> bool:
	s = fposmod(s, LAP)
	var arc := PI * TRACK_R
	return (s > 2.0 * TRACK_HALF and s < 2.0 * TRACK_HALF + arc) or s > 4.0 * TRACK_HALF + arc


## Mask over the land: red walked earth, green race track, blue darker garden ground.
static func _paint_mask() -> void:
	var step := 0.6
	var w := int(SIZE_X / step)
	var h := int(SIZE_Z / step)
	mask = Image.create(w, h, false, Image.FORMAT_RGB8)
	for path: Array in PATHS:
		var half: float = path[0]
		var pts: Array = path[1]
		for k in pts.size() - 1:
			_stroke(vil(pts[k].x, pts[k].y), vil(pts[k + 1].x, pts[k + 1].y), half, step)
	_dab(PLAZA, 7.5, step, 0)
	_dab(Vector2(-39, -6), 3.6, step, 0)
	_dab(Vector2(-20, -8), 4.6, step, 0)
	_dab(Vector2(72, -57), 4.0, step, 0)
	_dab(Vector2(-53, -3), 5.2, step, 2)
	for k in 4:
		_dab(Vector2(-64.5 + 4.5 * (k % 2), 13.0 + 7.0 * (k / 2)), 5.0, step, 2)
	_dab(Vector2(-30, -29), 2.8, step, 0)
	_dab(STONES, 5.0, step, 0)
	_dab(Vector2(226, 6), 9.0, step, 0)
	_dab(Vector2(104, -192), 7.0, step, 0)
	for k in 5:
		_dab(RING + Vector2(-14.0 + 7.0 * k, 0), 13.0, step, 1)
	# race track
	var r := TRACK_R + TRACK_W + 2.0
	for j in range(int((TRACK.y - r - Z0) / step), int((TRACK.y + r - Z0) / step) + 1):
		for i in range(int((TRACK.x - TRACK_HALF - r - X0) / step), int((TRACK.x + TRACK_HALF + r - X0) / step) + 1):
			var x := X0 + (i + 0.5) * step
			var z := Z0 + (j + 0.5) * step
			var v := 1.0 - smoothstep(TRACK_W - 0.4, TRACK_W + 0.5, absf(track_distance(x, z) - TRACK_R))
			if v > 0.0:
				_put(i, j, 1, v)


static func _put(i: int, j: int, channel: int, v: float) -> void:
	if i < 0 or j < 0 or i >= mask.get_width() or j >= mask.get_height():
		return
	var c := mask.get_pixel(i, j)
	if v > c[channel]:
		c[channel] = v
		mask.set_pixel(i, j, c)


static func _dab(at: Vector2, radius: float, step: float, channel: int) -> void:
	var n := int((radius + 2.0) / step)
	var ci := int((at.x - X0) / step)
	var cj := int((at.y - Z0) / step)
	for j in range(cj - n, cj + n + 1):
		for i in range(ci - n, ci + n + 1):
			var p := Vector2(X0 + (i + 0.5) * step, Z0 + (j + 0.5) * step)
			var edge := radius + _noise.get_noise_2d(p.x * 9.0, p.y * 9.0) * 1.2
			_put(i, j, channel, 1.0 - smoothstep(edge - 0.7, edge + 0.5, p.distance_to(at)))


static func _stroke(a: Vector2, b: Vector2, half: float, step: float) -> void:
	var lo := a.min(b) - Vector2.ONE * (half + 1.5)
	var hi := a.max(b) + Vector2.ONE * (half + 1.5)
	for j in range(int((lo.y - Z0) / step), int((hi.y - Z0) / step) + 1):
		for i in range(int((lo.x - X0) / step), int((hi.x - X0) / step) + 1):
			var p := Vector2(X0 + (i + 0.5) * step, Z0 + (j + 0.5) * step)
			var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))
			var edge := half + _noise.get_noise_2d(p.x * 9.0, p.y * 9.0) * 0.9
			_put(i, j, 0, 1.0 - smoothstep(edge - 0.7, edge + 0.5, d))


static func worn(x: float, z: float) -> Color:
	var i := int((x - X0) / SIZE_X * mask.get_width())
	var j := int((z - Z0) / SIZE_Z * mask.get_height())
	if i < 0 or j < 0 or i >= mask.get_width() or j >= mask.get_height():
		return Color.BLACK
	return mask.get_pixel(i, j)


static func mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in _nz:
		for i in _nx:
			st.add_vertex(Vector3(X0 + i * CELL, _heights[j * _nx + i], Z0 + j * CELL))
	for j in _nz - 1:
		for i in _nx - 1:
			var a := j * _nx + i
			if (i + j) % 2 == 0:
				for k: int in [a, a + 1, a + _nx, a + 1, a + _nx + 1, a + _nx]:
					st.add_index(k)
			else:
				for k: int in [a, a + 1, a + _nx + 1, a, a + _nx + 1, a + _nx]:
					st.add_index(k)
	st.generate_normals()
	return st.commit()
