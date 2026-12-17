class_name Regions
extends RefCounted
## What stands in the six outer regions, and the fences and gates between them.

const FIELDS: Array[Rect2] = [Rect2(-64, 64, 40, 28), Rect2(16, 64, 34, 28), Rect2(-66, 136, 34, 18)]   # flower stripes
const MANOR := Vector2(228.0, -13.0)
const SHOW := Rect2(202.0, 20.0, 45.0, 24.0)                  # the paddock of the stud farm
const FERRY := Vector2(-0.355, -0.935)                         # direction from the lake's middle to the ferry


static func kept_free(x: float, z: float, room: float) -> bool:
	var p := Vector2(x, z)
	for f in FIELDS:
		if f.grow(room).has_point(p):
			return true
	var lake := p.distance_to(Land.LAKE)
	return lake < Land.LAKE_R + 7.0 + room or p.distance_to(Land.ICE) < Land.ICE_R + 3.0 + room or ((p - Land.RING) * Vector2(0.62, 1.0)).length() < 23.0 + room \
		or SHOW.grow(2.0 + room).has_point(p) or p.distance_to(Vector2(226, 4)) < 16.0 + room or p.distance_to(Vector2(104, -194)) < 9.0 + room


## Ground where no grass grows.
static func bare(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	var lake := p.distance_to(Land.LAKE)
	return lake < Land.LAKE_R + 8.0 and lake > Land.ISLE_R - 5.0 or p.distance_to(Land.ICE) < Land.ICE_R


static func build(s: Scenery) -> void:
	_borders(s)
	_sunny(s)
	_lake(s)
	_silver(s)
	_frost(s)
	_arena(s)
	_ranch(s)


# --- borders ------------------------------------------------------------------

static func _borders(s: Scenery) -> void:
	_fence(s, Vector2(-72, 52), Vector2(178, 52), [-12.0, 90.0], true)
	_fence(s, Vector2(-72, -140), Vector2(178, -140), [34.0], true)
	_fence(s, Vector2(58, 52), Vector2(58, 162), [], false)
	_fence(s, Vector2(30, -250), Vector2(30, -140), [-181.0], false)
	_fence(s, Vector2(178, -140), Vector2(178, 52), [-49.0, 6.0], false)
	_fence(s, Vector2(178, -40), Vector2(288, -40), [], false)
	for id: String in Land.AREAS:
		var a: Dictionary = Land.AREAS[id]
		if a.has("gate"):
			var g: Array = a.gate
			s.place("gate", g[0], g[1], g[2])
			var bar := s.place("barrier", g[0], g[1], g[2])
			var along := Vector2(1, 0).rotated(-deg_to_rad(g[2]))
			for k: float in [-1.9, 1.9]:
				Land.add_circle(g[0] + along.x * k, g[1] + along.y * k, 0.35)
			s.gates[id] = [bar, Land.add_box(g[0], g[1], 3.6, 0.8, deg_to_rad(g[2]))]


## A fence from a to b along one axis, with gaps at gates and, across the brook, only a hidden bar.
static func _fence(s: Scenery, a: Vector2, b: Vector2, gaps: Array, east: bool) -> void:
	var length := a.distance_to(b)
	var d := 1.0
	var from := 0.0
	while d < length:
		var p := a.lerp(b, d / length)
		var here := p.x if east else p.y
		var gap := false
		for g: float in gaps:
			gap = gap or absf(here - g) < 2.4
		if gap:
			if d - 1.0 > from:
				_bar(a.lerp(b, from / length), a.lerp(b, (d - 1.0) / length), east)
			from = d + 1.0
		elif not (east and absf(p.x - Land.brook_x(p.y)) < 4.5 and p.y > Land.SPRING_Z):
			s.place("fence", p.x, p.y, 0 if east else 90)
		if d - from > 18.0:
			_bar(a.lerp(b, from / length), a.lerp(b, (d + 1.0) / length), east)
			from = d + 1.0
		d += 2.0
	if length > from:
		_bar(a.lerp(b, from / length), b, east)


static func _bar(a: Vector2, b: Vector2, east: bool) -> void:
	var mid := (a + b) * 0.5
	var l := a.distance_to(b)
	Land.add_box(mid.x, mid.y, l if east else 0.3, 0.3 if east else l)


static func _solid(s: Scenery, id: String, x: float, z: float, turn: float, w: float, d: float, size := 1.0) -> Node3D:
	var n := s.place(id, x, z, turn, size)
	Land.add_box(x, z, w * size, d * size, deg_to_rad(turn))
	return n


static func _round(s: Scenery, id: String, x: float, z: float, turn: float, r: float, size := 1.0) -> Node3D:
	var n := s.place(id, x, z, turn, size)
	Land.add_circle(x, z, r * size)
	return n


# --- Sonnenfelder ---------------------------------------------------------------

static func _sunny(s: Scenery) -> void:
	var rows: Array = [["lavender", "tulips", "sunflower"], ["sunflower", "tulips", "lavender"], ["tulips", "lavender", "tulips"]]
	var lists := {"lavender": [] as Array[Transform3D], "tulips": [] as Array[Transform3D], "sunflower": [] as Array[Transform3D]}
	for f in FIELDS.size():
		var r := FIELDS[f]
		var k := 0
		var z := r.position.y + 1.4
		while z < r.end.y:
			var id: String = rows[f][(k / 2) % 3]
			var x := r.position.x + 0.8
			while x < r.end.x:
				var px := x + s._rng.randf_range(-0.2, 0.2)
				var pz := z + s._rng.randf_range(-0.2, 0.2)
				var size := s._rng.randf_range(1.35, 1.7) if id != "sunflower" else s._rng.randf_range(1.0, 1.25)
				if Land.worn(px, pz).r < 0.2:
					lists[id].append(Transform3D(Basis(Vector3.UP, s._rng.randf() * TAU if id != "sunflower" else s._rng.randf_range(-0.5, 0.5)).scaled(Vector3.ONE * size), Vector3(px, Land.ground(px, pz), pz)))
				x += 1.2
			z += 1.6
			k += 1
	for id: String in lists:
		s.spread(s._mesh_of(id, null), lists[id], 62.0)
	_solid(s, "cottage3", -33, 103, 60, 6.2, 5.2)
	_round(s, "scarecrow", -44, 78.0, 15, 0.3, 1.1)
	_round(s, "scarecrow", 34, 77.0, -20, 0.3, 1.1)
	for p: Array in [[40, 98, 10], [42, 99, 10], [44, 98.4, -5]]:
		_solid(s, "beehive", p[0], p[1], p[2], 0.9, 0.8)
	_solid(s, "picnic", -24, 118, 20, 1.9, 1.8)
	_round(s, "windspin", -26.4, 98.4, 30, 0.2, 1.2)
	_round(s, "windspin", 12.6, 66, 0, 0.2, 1.2)
	_solid(s, "swing", 4.5 + 9.0, 118, 70, 3.0, 0.5)
	for p: Array in [[-18, 98], [-19.4, 97.2], [30, 100], [31.6, 100.6], [18, 140], [24, 149]]:
		_round(s, "haybale", p[0], p[1], p[0] * 40.0, 0.75)
	s.place("mill", 47, 134, -30)
	Land.add_circle(47, 134, 2.9)
	s.mills.append(s.get_child(s.get_child_count() - 1).find_child("Blades", true, false))
	s.place("bunting", -16, 70, 80)
	s._lamp(-16.4, 58)
	s._lamp(-14, 101)


# --- Kristallsee and Paradiesinsel ------------------------------------------------

static func _pier(s: Scenery, at: Vector2, into: Vector2) -> void:
	var turn := atan2(into.x, into.y)
	s.place("pier", at.x, at.y, rad_to_deg(turn), 1.0, 0.06)
	Land.add_pier(at.x, at.y, turn)


static func _lake(s: Scenery) -> void:
	var c := Land.LAKE
	for k in 2:
		_pier(s, c + FERRY * (40.6 - 3.3 * k), -FERRY)
		_pier(s, c + Vector2(0.75, -0.66) * (40.6 - 3.3 * k), -Vector2(0.75, -0.66))
	_pier(s, c + FERRY * 16.8, FERRY)
	for i in 17:
		var a := 0.4 + i * TAU / 17.0
		var d := Vector2(cos(a), sin(a))
		if d.dot(FERRY.normalized()) > 0.9 or d.dot(Vector2(0.75, -0.66)) > 0.95:
			continue
		var q := c + d * (48.0 + 1.6 * (i % 2))
		if i % 3 == 0:
			s.place("parasol", q.x, q.y, rad_to_deg(-a) + 90.0)
			Land.add_circle(q.x, q.y, 0.3)
		else:
			_round(s, "palm", q.x, q.y, i * 77.0, 0.35, 1.0 + 0.12 * (i % 3))
	for i in 12:
		var a := 1.1 + i * 2.4
		var q := c + Vector2(cos(a), sin(a)) * 45.2
		s.shells.append([s.place("shells", q.x, q.y, i * 60.0, 1.5), "shell%d" % i])
	for q: Array in [[103.0, 64.0, 200], [146.0, 78.0, 150]]:
		_solid(s, "bench", q[0], q[1], q[2], 1.7, 0.6)
	_solid(s, "cabin", 110, 62, 20, 5.0, 4.2)
	_solid(s, "stall", 84, 70, 110, 3.0, 1.6)
	s._lamp(100.5, 72)
	s._lamp(88, 60)
	# the island
	for p: Array in [[-9, -4, 1.1], [-6, 7, 1.25], [5, 9.5, 1.0], [10, 2, 1.2], [7, -8, 1.1], [-2, -9.8, 0.95]]:
		_round(s, "palm", c.x + p[0], c.y + p[1], p[0] * 50.0, 0.35, p[2])
	for p: Array in [[0.5, 1.0], [-4.5, 2.5], [4.0, -3.5]]:
		s.place("tulips", c.x + p[0], c.y + p[1], p[0] * 60.0, 1.7)
	_solid(s, "minifountain", c.x + 1.5, c.y + 4.0, 0, 2.4, 2.4)
	s.place("parasol", c.x - 11.0, c.y + 3.0, 120)


# --- Silberberge -------------------------------------------------------------------

static func _silver(s: Scenery) -> void:
	_solid(s, "cave", 104, -205, 0, 6.5, 6.0, 1.15)
	_solid(s, "cabin", 84, -193, 30, 5.0, 4.2)
	for p: Array in [[58, -160, 0.8], [66, -190, 1.1], [56, -212, 1.3], [78, -224, 1.5], [118, -216, 1.4], [134, -200, 1.2], [150, -180, 1.4], [128, -164, 0.9], [98, -158, 0.8], [160, -216, 1.6], [110, -236, 1.6], [42, -232, 1.2], [166, -154, 1.0], [144, -240, 1.4]]:
		_solid(s, "bigrock", p[0], p[1], p[0] * 31.0, 5.2, 3.0, p[2])
	var n := 0
	for p: Array in [[70, -168], [84, -180], [94, -200], [114, -198], [122, -184], [140, -190], [62, -202], [88, -214], [132, -222], [154, -200]]:
		var o := _round(s, "ore", p[0], p[1], p[0] * 53.0, 0.8, 1.15)
		s.ores.append([o, "ore%d" % n, "ore"])
		n += 1
	for p: Array in [[99, -199.5], [110.5, -200.5], [75, -206], [126, -206], [146, -212], [60, -178], [118, -172], [100, -226]]:
		var o := _round(s, "crystal", p[0], p[1], p[0] * 47.0, 0.6, s._rng.randf_range(1.0, 1.4))
		_glow(s, o, ["Crystal1", "Crystal2", "Crystal3"], 0.55)
		s.ores.append([o, "ore%d" % n, "crystal"])
		n += 1
	for p: Array in [[97, -190, 40], [111, -190, 120]]:
		_round(s, "crate", p[0], p[1], p[2], 0.5)
	s._lamp(98.5, -196)
	s._lamp(110, -194)
	s._lamp(44, -150)


## Makes the named materials of a placed model shine by themselves.
static func _glow(_s: Scenery, n: Node3D, names: Array, strength: float) -> void:
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		for i in m.mesh.get_surface_count():
			var mat := m.mesh.surface_get_material(i) as StandardMaterial3D
			if mat != null and mat.resource_name in names:
				var g: StandardMaterial3D = mat.duplicate()
				g.emission_enabled = true
				g.emission = g.albedo_color
				g.emission_energy_multiplier = strength
				m.set_surface_override_material(i, g)


# --- Frosttal ------------------------------------------------------------------------

static func _frost(s: Scenery) -> void:
	var ice := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = Land.ICE_R - 0.6
	m.bottom_radius = Land.ICE_R - 0.4
	m.height = 0.12
	m.radial_segments = 40
	m.rings = 1
	var mat := HorseVisual._paint(Color("a5e2f7"), 0.08)
	mat.metallic_specular = 0.8
	m.material = mat
	ice.mesh = m
	ice.position = Vector3(Land.ICE.x, 0.02, Land.ICE.y)
	s.add_child(ice)
	_solid(s, "cabin", -4, -209, -35, 5.0, 4.2)
	_round(s, "igloo", -46, -214, 35, 2.2, 1.0)
	_round(s, "igloo", -54, -203, 80, 2.0, 0.85)
	for i in 13:
		var a := 0.3 + i * TAU / 13.0
		var q := Land.ICE + Vector2(cos(a), sin(a)) * (13.5 + 1.5 * (i % 2))
		if Land.worn(q.x, q.y).r < 0.1 and q.x < -16.0:
			_round(s, "icerock", q.x, q.y, i * 61.0, 0.7, 0.55 + 0.2 * (i % 3))
	for p: Array in [[-60, -170, 1.4], [-50, -232, 1.6], [-20, -236, 1.5], [14, -226, 1.3], [-36, -160, 1.1], [8, -158, 1.0], [-64, -236, 1.8]]:
		_round(s, "icerock", p[0], p[1], p[0] * 33.0, 1.0, p[2])
	_round(s, "snowman", 1.5, -202.5, -30, 0.5)
	_round(s, "snowman", -10, -190, 20, 0.5, 0.8)
	_round(s, "xmastree", -13, -216, 0, 1.7, 0.9)
	_solid(s, "bench", -15.2, -198, -60, 1.7, 0.6)
	s._lamp(-9.6, -199)
	s._lamp(18, -184)
	s._lamp(-40, -207)


# --- Königliche Arena ------------------------------------------------------------------

static func _arena(s: Scenery) -> void:
	s.place("royalgate", 199, -59.4, -63)
	var along := Vector2(1, 0).rotated(deg_to_rad(63))
	for k: float in [-3.6, 3.6]:
		Land.add_circle(199 + along.x * k, -59.4 + along.y * k, 1.15)
	var c := Land.RING
	var n := 44
	for i in n:
		var a := i * TAU / n
		var p := c + Vector2(cos(a) * 30.0, sin(a) * 16.0)
		var q := c + Vector2(cos(a + TAU / n) * 30.0, sin(a + TAU / n) * 16.0)
		var mid := (p + q) * 0.5
		if mid.distance_to(Vector2(216, -78)) < 3.6:
			continue
		var turn := -atan2(q.y - p.y, q.x - p.x)
		var f := s.place("pen", mid.x, mid.y, rad_to_deg(turn))
		f.scale.x = p.distance_to(q) / 3.0
		Land.add_box(mid.x, mid.y, p.distance_to(q), 0.25, turn)
	for x: float in [222.0, 242.0]:
		_solid(s, "stand", x, -115.5, 0, 14.2, 4.6)
	_solid(s, "stand", 246, -69.5, 180, 14.2, 4.6)
	s.place("pavilion", 273, -92, 0)
	for i in 8:
		var a := (i + 0.5) * TAU / 8.0
		Land.add_circle(273 + cos(a) * 3.0, -92 + sin(a) * 3.0, 0.3)
	for p: Array in [[206, -100], [206, -84], [258, -108], [258, -76], [232, -111], [229, -71.5], [193, -52], [205, -69]]:
		_round(s, "flag", p[0], p[1], 20, 0.15)
	for p: Array in [[188, -57, 64], [192.5, -65, 64], [208, -72, 130], [212, -66, 130]]:
		_solid(s, "hedge", p[0], p[1], p[2], 2.2, 0.8, 1.1)
	_solid(s, "statue", 214, -60, -40, 1.2, 1.6, 1.5)
	_solid(s, "tent", 196, -82, 60, 4.2, 4.2)
	_solid(s, "tent", 196, -92, 90, 4.2, 4.2)
	s.place("bunting", 204, -76, 60)
	s._lamp(190, -53.5)
	s._lamp(207, -63)
	s._lamp(220, -72)


# --- Großes Gestüt -----------------------------------------------------------------------

static func _ranch(s: Scenery) -> void:
	_solid(s, "manor", MANOR.x, MANOR.y, 0, 9.4, 6.4, 1.15)
	_solid(s, "stable", 251, 4, -90, 10.7, 6.4)
	_solid(s, "minifountain", 226, 5, 0, 2.5, 2.5, 1.2)
	_solid(s, "statue", 215, -5, 45, 1.2, 1.6, 1.2)
	var r := SHOW
	var x := r.position.x + 1.5
	while x < r.end.x:
		for z: float in [r.position.y, r.end.y]:
			s.place("pen", x, z)
		x += 3.0
	var z := r.position.y + 1.5
	while z < r.end.y:
		for side: float in [r.position.x, r.end.x]:
			s.place("pen", side, z, 90)
		z += 3.0
	for zz: float in [r.position.y, r.end.y]:
		Land.add_box(r.get_center().x, zz, r.size.x, 0.25)
	for side: float in [r.position.x, r.end.x]:
		Land.add_box(side, r.get_center().y, 0.25, r.size.y)
	_solid(s, "trough", 220, 23.5, 0, 2.3, 0.9)
	_solid(s, "rack", 232, 24.0, 0, 2.1, 1.1)
	for p: Array in [[186, 2.4, 90], [190, 2.6, 90], [194, 2.6, 90], [186, 9.6, 90], [190, 9.4, 90], [194, 9.4, 90]]:
		_solid(s, "hedge", p[0], p[1], p[2] - 90.0, 2.2, 0.8)
	for p: Array in [[218, 14, 10], [236, 14, -10]]:
		_solid(s, "flowerbed", p[0], p[1], p[2], 2.0, 1.0, 1.2)
	s.place("rosearch", 200, 6, 90, 1.5)
	for k: float in [-1.65, 1.65]:
		Land.add_circle(200, 6 + k, 0.25)
	_round(s, "flag", 214.5, 12, 0, 0.15)
	_round(s, "flag", 238, 12, 0, 0.15)
	for p: Array in [[246.5, -3.0], [246.8, -1.4]]:
		_round(s, "haybale", p[0], p[1], 30, 0.75)
	s._lamp(217, 1)
	s._lamp(235, 1)
	s._lamp(183, 3.6)