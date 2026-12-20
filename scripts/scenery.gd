class_name Scenery
extends Node3D
## Builds the valley: ground, water, grass, trees, houses, fences, track. Lamps and windows glow at night.

const GRASS := preload("res://shaders/grass.gdshader")
const LEAF := preload("res://shaders/leaf.gdshader")

var grass_material := ShaderMaterial.new()
var apple_trees: Array = []      # [Node3D, name]
var carrots: Array = []          # [Node3D, name]
var mills: Array[Node3D] = []     # turning sails
var ores: Array = []             # [Node3D, name]: ore and crystal to mine
var shells: Array = []           # [Node3D, name]
var gates := {}                  # region -> [barrier model, its box]
var lamps: Array[OmniLight3D] = []
var _glass: StandardMaterial3D
var _panes: StandardMaterial3D
var _rng := RandomNumberGenerator.new()


func build() -> void:
	_rng.seed = 77
	_glass = HorseVisual._paint(Color("ffe2a0"), 0.3)
	_glass.emission = Color("ffc66b")
	_panes = HorseVisual._paint(Color("8fc6d6"), 0.15)
	_panes.metallic_specular = 0.6
	_panes.emission = Color("ffc870")
	_ground()
	_water()
	_farm()
	_village()
	_pasture()
	_field()
	_whisperwood()
	Regions.build(self)
	_track()
	for id: String in ["bed", "reed", "rock", "haybale", "crate", "bench", "podium", "stump", "pen", "hedge", "bigrock", "icerock", "parasol", "flag"]:
		_batch(id)
	_trees()
	_grass()
	_flowers()


func night(on: bool) -> void:
	for m: StandardMaterial3D in [_glass, _panes]:
		m.emission_enabled = on
		m.emission_energy_multiplier = 2.2
	for l in lamps:
		l.visible = on


func _process(delta: float) -> void:
	for b in mills:
		b.rotation.z += delta * 0.45
	_grow_grass()


func place(id: String, x: float, z: float, turn := 0.0, size := 1.0, y := NAN) -> Node3D:
	var n: Node3D = (load("res://models/%s.glb" % id) as PackedScene).instantiate()
	add_child(n)
	n.position = Vector3(x, Land.ground(x, z) if is_nan(y) else y, z)
	n.rotation.y = deg_to_rad(turn)
	n.scale = Vector3.ONE * size
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			match m.mesh.surface_get_material(i).resource_name:
				"Window": m.set_surface_override_material(i, _panes)
				"LampGlass": m.set_surface_override_material(i, _glass)
				"Leaf": m.set_surface_override_material(i, _leaf(Color("3f9a35"), Color("b4e04c"), 1.1, 3.0))
		if id in ["mushroom", "glowshroom", "basket", "carrot", "sign", "log", "trough", "rack", "lamp", "bunting", "board", "doghouse"]:
			m.visibility_range_end = 60.0
	return n


func _ground() -> void:
	var m := MeshInstance3D.new()
	m.mesh = Land.mesh()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/land.gdshader")
	mat.set_shader_parameter("mask", ImageTexture.create_from_image(Land.mask))
	mat.set_shader_parameter("origin", Vector2(Land.X0, Land.Z0))
	mat.set_shader_parameter("extent", Vector2(Land.SIZE_X, Land.SIZE_Z))
	mat.set_shader_parameter("water_level", Land.WATER)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	# far mountains, pale with distance
	for p: Array in [[-90, -380, 1.8, 20], [50, -420, 2.3, 80], [190, -400, 2.0, 150], [330, -370, 1.9, 210], [440, -230, 1.8, 300], [460, -50, 1.5, 70], [450, 130, 1.5, 130],
			[330, 320, 1.6, 40], [150, 350, 1.5, 200], [-30, 340, 1.4, 260], [-220, 230, 1.4, 250], [-250, 40, 1.4, 120], [-240, -170, 1.7, 10], [-210, -320, 1.9, 330]]:
		var peak := place("mountain", p[0], p[1], p[3], p[2], -6.0)
		for c: MeshInstance3D in peak.find_children("*", "MeshInstance3D", true, false):
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _water() -> void:
	var path := Path3D.new()
	path.name = "BrookPath"
	path.curve = Curve3D.new()
	var z := Land.SPRING_Z - 4.0
	while z <= Land.Z0 + Land.SIZE_Z - 4.0:
		path.curve.add_point(Vector3(Land.brook_x(z), Land.WATER, z), Vector3(0, 0, -2.6), Vector3(0, 0, 2.6))
		z += 8.0
	add_child(path)
	for body in 4:
		var pond := body > 0
		var middle: Vector2 = [Land.POND, Land.POND, Land.POND2, Land.LAKE][body]
		var round_: float = [Land.POND_R, Land.POND_R, Land.POND2_R, Land.LAKE_R][body]
		var w := WasdWater3D.new()
		w.preset = "lake"
		w.shallow_color = Color("8deee2") if body < 3 else Color("84f2e4")
		w.deep_color = Color("1f9bb8") if body < 3 else Color("1593c9")
		w.color_depth = 1.0
		w.clarity = 3.0
		w.reflection = WasdWater3D.Reflection.SKY
		w.wave_count = 4
		w.wave_height = 0.04
		w.flat_shading = true
		w.cell = 0.9 if body < 3 else 1.9
		w.shore_foam = 0.55
		w.shore_foam_width = 0.12
		w.caustics = 0.25
		w.underwater_effect = false
		if pond:
			w.shape = WasdWater3D.Shape.DISC
			w.size = Vector2.ONE * (round_ * 2.0 + 1.0)
			w.position = Vector3(middle.x, Land.WATER, middle.y)
		else:
			w.shape = WasdWater3D.Shape.PATH
			w.size = Vector2(9.0, 1.0)
			w.flow = Vector2(0.0, 0.7)
		add_child(w)
		if not pond:
			w.path = w.get_path_to(path)
			w.rebuild()
	for b in Land.BRIDGES:
		place("bridge", Land.brook_x(b), b, 0, 1.0, 0.0)
		for s: float in [-1.0, 1.0]:
			Land.add_box(Land.brook_x(b), b + s * 2.1, 10.6, 0.3)
	for i in 34:
		var zz := _rng.randf_range(-58.0, 48.0)
		if absf(zz) < 5.0:
			continue
		var side := -1.0 if i % 2 == 0 else 1.0
		place("reed" if i % 3 else "rock", Land.brook_x(zz) + side * _rng.randf_range(2.9, 3.8), zz, _rng.randf() * 360.0, _rng.randf_range(0.7, 1.1) * (1.0 if i % 3 else 0.6))
	for i in 11:
		var a := i * TAU / 11.0 + 0.2
		if absf(angle_difference(a, PI * 0.5)) > 0.35:
			place("reed" if i % 4 else "rock", Land.POND.x + cos(a) * 6.4, Land.POND.y + sin(a) * 6.4, i * 70.0, 1.0 if i % 4 else 0.7)
		if absf(angle_difference(a, 0.0)) > 0.45:
			place("reed" if i % 3 else "rock", Land.POND2.x + cos(a) * 5.2, Land.POND2.y + sin(a) * 5.2, i * 50.0, 1.0 if i % 3 else 0.8)


func _farm() -> void:
	place("farmhouse", -40, -13)
	Land.add_box(-40, -13, 7.6, 5.8)
	Land.add_box(-42.1, -9.2, 0.4, 1.8)
	Land.add_box(-37.9, -9.2, 0.4, 1.8)
	place("stable", -20, -14)
	Land.add_box(-20, -14, 10.7, 6.4)
	place("well", -30.5, -7.5, 20)
	Land.add_circle(-30.5, -7.5, 1.1)
	for p: Array in [[-12.6, -10.4, 10], [-11.4, -11.8, 80], [-12.4, -13.2, 40]]:
		place("haybale", p[0], p[1], p[2])
		Land.add_circle(p[0], p[1], 0.75)
	place("haybale", -12.0, -11.8, 60, 1.0, 1.2)
	place("crate", -35.0, -9.6, 15)
	place("crate", -34.2, -10.2, 70)
	Land.add_circle(-34.6, -9.9, 0.7)
	place("bench", -45.0, -8.9, 0)
	Land.add_box(-45.0, -8.9, 1.7, 0.5)
	# the paddock
	var r := Land.PADDOCK
	var x := r.position.x + 1.0
	while x < r.end.x:
		if absf(x - Land.GATE_X) > 2.2:
			place("fence", x, r.position.y)
			Land.add_box(x, r.position.y, 2.0, 0.25)
		place("fence", x, r.end.y)
		Land.add_box(x, r.end.y, 2.0, 0.25)
		x += 2.0
	var z := r.position.y + 1.0
	while z < r.end.y + 1.0:
		for side: float in [r.position.x, r.end.x]:
			var hz := minf(z, r.end.y - 1.0)
			place("fence", side, hz, 90)
			Land.add_box(side, hz, 0.25, 2.0)
		z += 2.0
	place("trough", -24.0, 11.2)
	Land.add_box(-24.0, 11.2, 2.3, 0.9)
	place("rack", -43.5, 12.2, 8)
	Land.add_box(-43.5, 12.2, 2.1, 1.1)
	# carrots in raised beds, clear of the pond's bank
	for row in 2:
		for k in 2:
			var bx := -51.4 + k * 3.6
			var bz := -4.4 + row * 2.6
			place("bed", bx, bz)
			Land.add_box(bx, bz, 3.0, 1.1)
			for j in 5:
				var c := place("carrot", bx - 1.15 + j * 0.575, bz + (0.22 if j % 2 else -0.22), j * 50.0, 1.15, Land.ground(bx, bz) + 0.25)
				carrots.append([c, "carrot%d%d%d" % [row, k, j]])
	# orchard
	for i in 7:
		var ax: float = [-57, -50, -59, -51.5, -60, -53, -56][i]
		var az: float = [-13, -15.5, -19.5, -22, -26.5, -28.5, -34][i]
		var t := place("apple", ax, az, i * 50.0, 1.1)
		apple_trees.append([t, "apple%d" % i])
		Land.add_circle(ax, az, 0.4)
	place("mill", -14, -38, 25)
	Land.add_circle(-14, -38, 2.9)
	mills.append(get_child(get_child_count() - 1).find_child("Blades", true, false))
	place("sign", -13.4, -2.4, 10)
	_lamp(-35.6, -4.0)
	_lamp(-25.5, -4.6)
	_lamp(-7.5, -2.8)


var beds: Array[Vector3] = []       # the middle of each field bed
var logs: Array = []                # [Node3D, name]: wood to chop
var shrooms: Array = []             # [Node3D, name, item]
var perches: Array[Vector3] = []    # stumps where owls sit
var glow_lights: Array[OmniLight3D] = []


func _pasture() -> void:
	var r := Land.PASTURE
	var x := r.position.x + 1.0
	while x < r.end.x:
		place("fence", x, r.position.y)
		Land.add_box(x, r.position.y, 2.0, 0.25)
		if absf(x - Land.PASTURE_GATE_X) > 1.1:
			place("fence", x, r.end.y)
			Land.add_box(x, r.end.y, 2.0, 0.25)
		x += 2.0
	var z := r.position.y + 1.0
	while z < r.end.y:
		for side: float in [r.position.x, r.end.x]:
			place("fence", side, z, 90)
			Land.add_box(side, z, 0.25, 2.0)
		z += 2.0
	place("coop", -41.5, -45.5, 12)
	Land.add_box(-41.5, -45.5, 2.6, 1.7, deg_to_rad(12))
	place("shed", -27.0, -46.6)
	Land.add_box(-27.0, -45.4, 4.9, 0.4)
	Land.add_box(-27.0, -47.9, 4.9, 0.4)
	for s: float in [-1.0, 1.0]:
		Land.add_box(-27.0 + s * 2.4, -46.6, 0.3, 2.8)
	place("trough", -36.0, -30.2, 4)
	Land.add_box(-36.0, -30.2, 2.3, 0.9)
	place("rack", -23.6, -35.5, 90)
	Land.add_box(-23.6, -35.5, 1.1, 2.1)
	place("haybale", -33.8, -47.6, 30)
	Land.add_circle(-33.8, -47.6, 0.75)
	place("basket", -39.2, -42.9, 0, 0.9)
	place("doghouse", -46.2, -6.4, 35)
	Land.add_circle(-46.2, -6.4, 0.75)
	_lamp(-26.6, -24.6)
	place("sign", -25.6, -22.6, 60)


func _field() -> void:
	for j in 4:
		for i in 3:
			var at := Vector3(-66.4 + i * 4.0, 0, 11.6 + j * 3.1)
			at.y = Land.ground(at.x, at.z)
			place("bed", at.x, at.z)
			Land.add_box(at.x, at.z, 3.0, 1.1)
			beds.append(at)
	place("crate", -55.6, 24.6, 20)
	Land.add_circle(-55.6, 24.6, 0.5)
	place("basket", -56.8, 24.4, 0)
	# piers for fishing
	place("pier", Land.POND.x, Land.POND.y + 6.8, 180, 1.0, 0.06)
	Land.add_pier(Land.POND.x, Land.POND.y + 6.8, PI)
	place("pier", Land.POND2.x + 5.4, Land.POND2.y + 0.6, -90, 1.0, 0.06)
	Land.add_pier(Land.POND2.x + 5.4, Land.POND2.y + 0.6, -PI * 0.5)


func _whisperwood() -> void:
	place("woodgate", -31.5, -74.0, 14)
	for s: float in [-1.0, 1.0]:
		Land.add_circle(-31.5 + s * 2.1, -74.0 - s * 0.5, 0.45)
	for k in 7:
		var a := k * TAU / 7.0 + 0.35
		var sx := Land.STONES.x + cos(a) * 6.4
		var sz := Land.STONES.y + sin(a) * 6.4
		place("standstone", sx, sz, rad_to_deg(atan2(-cos(a), -sin(a))), _rng.randf_range(0.85, 1.25))
		Land.add_circle(sx, sz, 0.6)
	for p: Array in [[-46, -82, 1.0], [-24, -86, 1.15], [-42, -101, 1.2], [-21, -104, 0.95], [-27, -118, 1.1], [-54, -112, 1.15], [-52, -128, 1.0], [-30, -130, 0.95], [-63, -86, 1.1], [-16, -124, 1.1]]:
		place("bigtree", p[0], p[1], p[0] * 37.0, p[2])
		Land.add_circle(p[0], p[1], 0.95 * p[2])
	var n := 0
	for p: Array in [[-23, -57, 40], [-14.5, -56, 100], [-27.5, -92, 20], [-47, -87.5, 70], [-34, -103.5, 130], [-49, -107, 10], [-22, -112, 60], [12, -24, 35], [-64, -40, 80]]:
		var l := place("log", p[0], p[1], p[2])
		Land.add_box(p[0], p[1], 2.2, 0.5, deg_to_rad(p[2]))
		logs.append([l, "log%d" % n])
		n += 1
	for p: Array in [[-34.5, -85.5], [-26.5, -101], [-45.5, -113], [-56, -90.5]]:
		place("stump", p[0], p[1], p[0] * 20.0)
		Land.add_circle(p[0], p[1], 0.5)
		perches.append(Vector3(p[0], Land.ground(p[0], p[1]) + 0.46, p[1]))
	n = 0
	for p: Array in [[-36, -81], [-29.5, -88.5], [-43, -90], [-25, -97], [-36.5, -97], [-47.5, -100.5], [-30, -112], [-24.5, -107.5], [-55, -106], [-58, -88], [-38, -129], [-20, -92]]:
		shrooms.append([place("mushroom", p[0], p[1], p[0] * 50.0, 1.5), "shroom%d" % n, "mushroom"])
		n += 1
	for p: Array in [[-46.8, -117], [-40.5, -126], [-33.6, -122], [-62, -105], [-18, -116], [-51, -121]]:
		var g := place("glowshroom", p[0], p[1], p[0] * 50.0, 1.7)
		for m: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false) + ([g] if g is MeshInstance3D else []):
			for i in m.mesh.get_surface_count():
				if m.mesh.surface_get_material(i).resource_name == "Fruit":
					var glow := HorseVisual._paint(Color("7fd8d0"), 0.6)
					glow.emission_enabled = true
					glow.emission = Color("58e0d4")
					glow.emission_energy_multiplier = 1.3
					m.set_surface_override_material(i, glow)
		shrooms.append([g, "shroom%d" % n, "glowshroom"])
		n += 1
		var l := OmniLight3D.new()
		l.light_color = Color("6fe8dc")
		l.light_energy = 1.1
		l.omni_range = 4.5
		l.position = Vector3(p[0], Land.ground(p[0], p[1]) + 0.7, p[1])
		add_child(l)
		l.visible = false
		lamps.append(l)


func _village() -> void:
	# the village stands close around its fountain: every spot below is drawn in by Land.vil()
	# notes of the villagers, and Greta's stall with her animals
	_vput("board", 46.0, -6.4, -8, Vector2(1.9, 0.3))
	_vput("stall", 53.4, 8.6, 205, Vector2(3.0, 1.6))
	for p: Array in [[56.0, 7.6, 205], [57.8, 6.75, 205]]:
		_vput("fence", p[0], p[1], p[2], Vector2(2.0, 0.25))
	_vput("haybale", 58.6, 9.2, 60, Vector2.ZERO, 0.75)
	place("fountain", Land.PLAZA.x, Land.PLAZA.y)
	Land.add_circle(Land.PLAZA.x, Land.PLAZA.y, 2.3)
	for h: Array in [["cottage3", 29, -14, 25], ["cottage0", 58.5, -14.5, -20], ["cottage1", 72, 4.0, -70], ["cottage2", 40.5, 27, 180], ["cottage0", 26.5, 15, 130], ["cottage1", 57, 17, 215]]:
		_vput(h[0], h[1], h[2], h[3], Vector2(6.2, 5.2))
	_vput("stall", 50.5, -7.0, -25, Vector2(3.0, 1.6))
	for b: Array in [[38.0, 6.2, 200], [47.0, 6.0, 160], [36.2, -4.4, 60]]:
		_vput("bench", b[0], b[1], b[2], Vector2.ZERO, 0.7)
	for c: Array in [[32.6, -11.0, 10], [33.6, -11.4, 60], [53.2, -7.6, 20]]:
		_vput("crate", c[0], c[1], c[2], Vector2.ZERO, 0.5)
	_vput("bunting", 42, -9.5, 0)
	_vput("bunting", 33.2, 6.2, 60)
	_vput("sign", 45.8, -11.5, 80)
	# a small show ring at the breeder's
	for i in 8:
		var fx := 60.0 + (i % 4) * 2.0
		_vput("fence", fx, -2.5 if i < 4 else -6.5, 0, Vector2(2.0, 0.25))
	for zz: float in [-3.5, -5.5]:
		_vput("fence", 67.0, zz, 90, Vector2(2.0, 0.25))
	for l: Vector2 in [Vector2(36.0, 3.2), Vector2(48.5, 3.4), Vector2(40.6, -7.2), Vector2(21.0, -1.6), Vector2(45.0, -21.0), Vector2(64.0, -42.0)]:
		var at := Land.vil(l.x, l.y)
		_lamp(at.x, at.y)


## Places a model of the village plan where vil() puts it, with a box (size along and across) or a circle that blocks the way.
func _vput(id: String, x: float, z: float, turn := 0.0, box := Vector2.ZERO, round := 0.0) -> Node3D:
	var at := Land.vil(x, z)
	var n := place(id, at.x, at.y, turn)
	if box != Vector2.ZERO:
		Land.add_box(at.x, at.y, box.x, box.y, deg_to_rad(turn))
	if round > 0.0:
		Land.add_circle(at.x, at.y, round)
	return n

func _track() -> void:
	var step := 3.0
	for side: float in [-1.0, 1.0]:
		var d := side * (Land.TRACK_W + 0.4)
		var s := 0.0
		while s < Land.LAP:
			var a: Vector3 = Land.track_point(s, d)[0]
			# the outer rail opens at the entrance
			if not (side > 0.0 and a.z > -62.0 and absf(a.x - 72.0) < 4.0):
				var b: Vector3 = Land.track_point(s + step, d)[0]
				var mid := (a + b) * 0.5
				var len := a.distance_to(b)
				var r := place("rail", mid.x, mid.z, rad_to_deg(-atan2(b.z - a.z, b.x - a.x)))
				r.scale.x = len / 3.0
				r.set_meta("batch", true)
				Land.add_box(mid.x, mid.z, len, 0.2, -atan2(b.z - a.z, b.x - a.x))
			s += step
	_batch("rail")
	_batch("fence")
	var line: Array = Land.track_point(60.0, 0.0)
	place("arch", line[0].x, line[0].z, 90)
	place("stand", line[0].x - 2.0, -53.8, 180)
	Land.add_box(line[0].x - 2.0, -53.8, 14.2, 4.6)
	for k in 4:
		place("bunting", 62.0 + k * 6.3 + (24.0 if k > 1 else 0.0), -58.2, 0)
	place("podium", 86.0, -84.0, 0)
	for k in 7:
		var a := k * TAU / 7.0
		place("bush", 95.0 + cos(a) * 34.0, -95.0 + sin(a) * 12.0, k * 60.0, 1.2)


## Joins all copies of a model placed so far into one draw.
func _batch(id: String) -> void:
	var name_ := id.capitalize()
	var list: Array[Transform3D] = []
	var mesh: Mesh
	for n: Node in get_children():
		if n is Node3D and n.scene_file_path == "res://models/%s.glb" % id:
			var m := n.find_child(name_, true, false) as MeshInstance3D
			if m == null and n is MeshInstance3D:
				m = n
			if m == null:
				continue
			mesh = m.mesh
			list.append(global_transform.affine_inverse() * m.global_transform)
			n.queue_free()
	if mesh != null:
		_many(mesh, list)


func _many(mesh: Mesh, list: Array[Transform3D], tints: Array[Color] = [], zone := 70.0) -> void:
	var groups := {}
	for i in list.size():
		var key := Vector2i(floori(list[i].origin.x / zone), floori(list[i].origin.z / zone))
		if not groups.has(key):
			groups[key] = []
		groups[key].append(i)
	for key: Vector2i in groups:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = not tints.is_empty()
		mm.mesh = mesh
		mm.instance_count = groups[key].size()
		for j in groups[key].size():
			mm.set_instance_transform(j, list[groups[key][j]])
			if mm.use_colors:
				mm.set_instance_color(j, tints[groups[key][j]])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		add_child(mi)


func _leaf(low: Color, high: Color, bottom: float, top: float, evergreen := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = LEAF
	m.set_shader_parameter("low", low)
	m.set_shader_parameter("high", high)
	m.set_shader_parameter("bottom", bottom)
	m.set_shader_parameter("top", top)
	m.set_shader_parameter("sway", 0.03)
	m.set_shader_parameter("evergreen", evergreen)
	return m


func _mesh_of(id: String, leaf: ShaderMaterial) -> Mesh:
	var n: Node = (load("res://models/%s.glb" % id) as PackedScene).instantiate()
	var found := n.find_children("*", "MeshInstance3D", true, false)
	var src: MeshInstance3D = n if n is MeshInstance3D else found[0]
	var mesh: Mesh = src.mesh.duplicate()
	for i in mesh.get_surface_count():
		if mesh.surface_get_material(i).resource_name == "Leaf":
			mesh.surface_set_material(i, leaf)
	n.free()
	return mesh


func _free_spot(x: float, z: float, room: float) -> bool:
	var w := Land.worn(x, z)
	if w.r + w.g + w.b > 0.02:
		return false
	if Land.PASTURE.grow(room + 0.6).has_point(Vector2(x, z)) or Land.FIELD.grow(room).has_point(Vector2(x, z)) or Vector2(x, z).distance_to(Land.POND2) < Land.POND2_R + room + 0.6 or Vector2(x, z).distance_to(Land.STONES) < 8.0 + room:
		return false
	if Land.PADDOCK.grow(room + 1.0).has_point(Vector2(x, z)) or Land.track_distance(x, z) < Land.TRACK_R + Land.TRACK_W + 4.0:
		return false
	if absf(x - Land.brook_x(z)) < 4.5 + room or Vector2(x, z).distance_to(Land.POND) < Land.POND_R + room + 1.0:
		return false
	for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var c := Land.worn(x + o.x * room, z + o.y * room)
		if c.r + c.g > 0.1:
			return false
	if Regions.kept_free(x, z, room):
		return false
	var at := Vector2i(floori(x / Land.HASH), floori(z / Land.HASH))
	for ci in range(-1, 2):
		for cj in range(-1, 2):
			var key := at + Vector2i(ci, cj)
			for c: Vector3 in Land._near_circles.get(key, []):
				if Vector2(x - c.x, z - c.y).length() < c.z + room:
					return false
			for b: Array in Land._near_boxes.get(key, []):
				var q: Vector2 = (b[0] as Transform2D) * Vector2(x, z)
				if absf(q.x) < b[1].x + room + 0.8 and absf(q.y) < b[1].y + room + 0.8:
					return false
	return true


## Which trees grow where: [kind, share] for every region
const GROWS := {
	"sunny": [["gold", 0.34], ["oak", 0.24], ["cherry", 0.16], ["bush", 0.26]], "lake": [["birch", 0.36], ["cherry", 0.30], ["gold", 0.10], ["bush", 0.24]],
	"silver": [["pine", 0.70], ["birch", 0.12], ["maple", 0.18]], "frost": [["pine", 0.92], ["birch", 0.08]],
	"arena": [["cherry", 0.52], ["maple", 0.14], ["bush", 0.34]], "ranch": [["oak", 0.34], ["maple", 0.20], ["cherry", 0.18], ["bush", 0.28]],
	"wood": [["pine", 0.36], ["oak", 0.26], ["maple", 0.10], ["birch", 0.12], ["bush", 0.16]], "hill": [["pine", 0.56], ["oak", 0.20], ["maple", 0.12], ["birch", 0.12]],
	"valley": [["oak", 0.30], ["birch", 0.18], ["cherry", 0.14], ["maple", 0.08], ["pine", 0.10], ["bush", 0.20]]}


func _trees() -> void:
	var kinds := {
		"oak": _mesh_of("oak", _leaf(Color("2f8f35"), Color("a6e04a"), 2.0, 5.3)),
		"birch": _mesh_of("birch", _leaf(Color("58ac38"), Color("d8ee5c"), 2.0, 5.5)),
		"pine": _mesh_of("pine", _leaf(Color("1f7052"), Color("5fbb66"), 0.8, 5.0, 1.0)),
		"bush": _mesh_of("bush", _leaf(Color("379638"), Color("98dc4c"), 0.0, 1.0)),
		"cherry": _mesh_of("oak", _leaf(Color("ea6f9c"), Color("ffc4da"), 2.0, 5.3, 1.0)),
		"maple": _mesh_of("oak", _leaf(Color("d2442c"), Color("ff9a3c"), 2.0, 5.3, 1.0)),
		"gold": _mesh_of("birch", _leaf(Color("e89a1e"), Color("ffe25a"), 2.0, 5.5, 1.0))}
	var spots := {}
	var tints := {}
	for k: String in kinds:
		spots[k] = [] as Array[Transform3D]
		tints[k] = [] as Array[Color]
	var patch := FastNoiseLite.new()
	patch.seed = 4
	patch.frequency = 0.022
	var tries := 0
	var placed := 0
	var taken := {}
	while tries < 13500 and placed < 1500:
		tries += 1
		var x := _rng.randf_range(Land.X0 + 12.0, Land.X0 + Land.SIZE_X - 12.0)
		var z := _rng.randf_range(Land.Z0 + 12.0, Land.Z0 + Land.SIZE_Z - 12.0)
		var out := Land.outside(x, z)
		if out > 62.0:
			continue
		var inside := out == 0.0
		var n := patch.get_noise_2d(x, z)
		var chance := 0.55 if not inside else clampf((n - 0.02) * 1.6, 0.012, 0.5)
		# an open view south of the farm and the village, where the camera stands
		if inside and z > -4.0 and z < 46.0 and x > -58.0 and x < 78.0:
			chance *= 0.10
		var deep := Land.WOOD.has_point(Vector2(x, z))
		if deep:
			chance = 0.85
		if _rng.randf() > chance or not _free_spot(x, z, 2.6):
			continue
		var key := Vector2i(floori(x / 3.1), floori(z / 3.1))
		var close := false
		for i in range(-1, 2):
			for j in range(-1, 2):
				close = close or taken.has(key + Vector2i(i, j)) and (taken[key + Vector2i(i, j)] as Vector2).distance_squared_to(Vector2(x, z)) < 9.5
		if close:
			continue
		taken[key] = Vector2(x, z)
		placed += 1
		var y := Land.ground(x, z)
		var area := Land.area_at(x, z)
		var grows := "wood" if deep else ("hill" if not inside else area)
		if not inside and x < 30.0 and z < -150.0:
			grows = "frost"
		var roll := _rng.randf()
		var kind := "oak"
		for g: Array in GROWS.get(grows, GROWS.valley):
			kind = g[0]
			roll -= g[1]
			if roll <= 0.0:
				break
		var s := _rng.randf_range(0.85, 1.35) * (1.18 if deep else 1.0)
		spots[kind].append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(s, s * _rng.randf_range(0.9, 1.12), s)), Vector3(x, y, z)))
		var v := _rng.randf_range(0.90, 1.12)
		tints[kind].append(Color(v * _rng.randf_range(0.95, 1.12), v, v * 0.95))
		if inside:
			Land.add_circle(x, z, 0.45 * s if kind != "bush" else 0.8 * s)
	for k: String in kinds:
		_many(kinds[k], spots[k], tints[k], 60.0)

func _tuft() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var a := i * TAU / 5.0 + 0.3
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x) * 0.032
		var root := out * 0.055
		var h: float = [0.36, 0.28, 0.40, 0.25, 0.32][i]
		var mid := root + out * 0.04 + Vector3(0, h * 0.55, 0)
		var top := root + out * 0.15 + Vector3(0, h, 0)
		for v: Vector3 in [root - side, root + side, mid + side * 0.8, root - side, mid + side * 0.8, mid - side * 0.8, mid - side * 0.8, mid + side * 0.8, top]:
			st.add_vertex(v)
	return st.commit()


const CELL := 16.0
var _tuft_mesh: ArrayMesh
var _meadow := {}                # cells whose grass has grown
var _grass_rng := RandomNumberGenerator.new()


func _grass() -> void:
	grass_material.shader = GRASS
	_tuft_mesh = _tuft()
	_tuft_mesh.surface_set_material(0, grass_material)


## Grass grows around the camera, the nearest cells first and few per frame, so the start stays short.
func _grow_grass() -> void:
	var cam := get_viewport().get_camera_3d()
	if _tuft_mesh == null or cam == null:
		return
	var ahead := cam.global_position - cam.global_basis.z * 16.0
	var c := Vector2i(floori(ahead.x / CELL), floori(ahead.z / CELL))
	var made := 0
	for ring in 6:
		for i in range(-ring, ring + 1):
			for j in range(-ring, ring + 1):
				if maxi(absi(i), absi(j)) == ring and not _meadow.has(c + Vector2i(i, j)):
					_meadow[c + Vector2i(i, j)] = true
					if _sow_cell(c + Vector2i(i, j)):
						made += 1
						if made >= 2:
							return


func _sow_cell(cell: Vector2i) -> bool:
	var gx := cell.x * CELL
	var gz := cell.y * CELL
	if Land.outside(gx + CELL * 0.5, gz + CELL * 0.5) > 10.0 or Vector2(gx + 8.0, gz + 8.0).distance_to(Land.LAKE) < Land.LAKE_R - 12.0 and Vector2(gx + 8.0, gz + 8.0).distance_to(Land.LAKE) > Land.ISLE_R + 8.0:
		return false
	_grass_rng.seed = hash(cell)
	var list: Array[Transform3D] = []
	for i in 330:
		var x := gx + _grass_rng.randf() * CELL
		var z := gz + _grass_rng.randf() * CELL
		var w := Land.worn(x, z)
		if w.r > 0.22 or w.g > 0.25 or w.b > 0.5:
			continue
		var y := Land.ground(x, z)
		if y < -0.12 or Regions.bare(x, z):
			continue
		var s := _grass_rng.randf_range(0.65, 1.25)
		list.append(Transform3D(Basis(Vector3.UP, _grass_rng.randf() * TAU).scaled(Vector3(s * 1.15, s, s * 1.15)), Vector3(x, y - 0.02, z)))
	if not list.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _tuft_mesh
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 62.0
		mi.visibility_range_end_margin = 8.0
		add_child(mi)
	return true


func _flowers() -> void:
	var src := _mesh_of("flower", null)
	var colors: Array[Color] = [Color("ffffff"), Color("ffd21f"), Color("ff7a4d"), Color("6f8cff"), Color("ff86bd"), Color("b46cf0"), Color("ff4d5e")]
	for c in colors.size():
		var mesh: Mesh = src.duplicate()
		for i in mesh.get_surface_count():
			if mesh.surface_get_material(i).resource_name == "Petal":
				mesh.surface_set_material(i, HorseVisual._paint(colors[c], 0.8))
		var list: Array[Transform3D] = []
		for k in 64:
			var valley := k < 30
			var cx := _rng.randf_range(-66, 160) if valley else _rng.randf_range(-70, 284)
			var cz := _rng.randf_range(-70, 48) if valley else _rng.randf_range(-138, 176)
			if Land.outside(cx, cz) > 0.0:
				continue
			for i in 15:
				var x := cx + _rng.randfn(0, 2.2)
				var z := cz + _rng.randfn(0, 2.2)
				if _free_spot(x, z, 0.3) and Land.ground(x, z) > -0.1:
					list.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(1.1, 1.75)), Vector3(x, Land.ground(x, z), z)))
		spread(mesh, list, 60.0)


## Small things in groups that vanish with distance and cast no shadow.
func spread(mesh: Mesh, list: Array[Transform3D], far: float) -> void:
	var before := get_child_count()
	_many(mesh, list, [], 32.0)
	for i in range(before, get_child_count()):
		var mi := get_child(i) as MultiMeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = far
		mi.visibility_range_end_margin = 6.0

func _lamp(x: float, z: float) -> void:
	place("lamp", x, z)
	Land.add_circle(x, z, 0.2)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.76, 0.45)
	l.light_energy = 2.2
	l.omni_range = 9.0
	l.position = Vector3(x, Land.ground(x, z) + 2.7, z)
	l.visible = false
	add_child(l)
	lamps.append(l)


func smoke_spots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for n: Node in find_children("Smoke", "Node3D", true, false):
		out.append((n as Node3D).global_position)
	return out
