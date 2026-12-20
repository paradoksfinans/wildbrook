class_name Person
extends Node3D
## A person of the valley: one model in many clothes, moved by turning its parts.

const MODEL := preload("res://models/folk.glb")

enum Pose { STAND, RIDE, CARE, CHEER, CHOP }

var speed := 0.0
var pose := Pose.STAND
var gallop := 0.0            # riding: 0 sits upright, 1 leans over the neck
var wave := 0.0              # a greeting that fades
var parts := {}
var step := Callable()
var look_to: Node3D          # what the eyes and the head follow
var talking := 0.0           # seconds the mouth still moves

var _t := randf() * 10.0
var _cycle := 0.0
var _move := 0.0
var _run := 0.0
var _rot := {}
var _half := 0
var _blink := randf_range(1.0, 4.0)
var _gaze := Vector2.ZERO
var _shift := 0.0
var _hip := 0.74
var tones := {}              # colours of the clothes by material
var _owed := 0.0
var _rest_for := 0.0


func _ready() -> void:
	_build()


func _build() -> void:
	if not parts.is_empty():
		return
	var m := MODEL.instantiate()
	add_child(m)
	for n: Node in m.find_children("*", "Node3D", true, false):
		parts[str(n.name)] = n
		_rot[str(n.name)] = Vector3.ZERO
	_hip = (parts["Hips"] as Node3D).position.y
	_brow = (parts["Brows"] as Node3D).position.y
	dress({})


## clothes: skin, shirt, vest, pants, hair, hat, band, apron (colors); wear "hat", "helmet", "cap" or "";
## style "Short", "Long", "Bob", "Braids", "Bun" or ""; on: names of extra parts (VestPart, Scarf, Apron, Skirt, Beard, Moustache, Glasses)
func dress(c: Dictionary) -> void:
	_build()
	var mats := {}
	for key: String in ["Skin", "Shirt", "Vest", "Pants", "Hair", "Hat", "Band", "Boots", "Cheek", "Apron"]:
		var id := key.to_lower()
		if c.has(id):
			mats[key] = HorseVisual._paint(c[id], 0.85)
	if c.has("skin"):
		mats["Cheek"] = HorseVisual._paint((c.skin as Color).lerp(Color("d8603f"), 0.28), 0.85)
	tones.merge(mats.keys().reduce(func(o: Dictionary, k: String) -> Dictionary:
		o[k] = mats[k].albedo_color
		return o, {}), true)
	for id: String in parts:
		var m := parts[id] as MeshInstance3D
		if m == null:
			continue
		if id != "Eyes" and Bake.wear(m, tones, Bake.cloth()):
			continue
		for i in m.mesh.get_surface_count():
			var key := m.mesh.surface_get_material(i).resource_name
			if mats.has(key):
				m.set_surface_override_material(i, mats[key])
	var wear: String = c.get("wear", "hat")
	var style: String = c.get("style", "Long" if c.get("long", false) else "Short")
	for s: String in ["Short", "Long", "Bob", "Braids", "Bun"]:
		(parts["Hair" + s] as Node3D).visible = s == style
	for w: Array in [["Hat", "hat"], ["Helmet", "helmet"], ["Cap", "cap"]]:
		(parts[w[0]] as Node3D).visible = wear == w[1]
	var on: Array = c.get("on", ["VestPart", "Scarf"])
	for x: String in ["VestPart", "Scarf", "Apron", "Skirt", "Beard", "Moustache", "Glasses"]:
		(parts[x] as Node3D).visible = x in on
	(parts["Talk"] as Node3D).visible = false
	scale = Vector3.ONE * c.get("size", 1.0)


func _aim(id: String, r: Vector3, k: float) -> void:
	_rot[id] = (_rot[id] as Vector3).lerp(r, k)
	(parts[id] as Node3D).rotation = _rot[id]


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_owed += delta
	_rest_for -= delta
	if _rest_for > 0.0:
		return
	_rest_for = Bake.pause_for(self)
	delta = _owed
	_owed = 0.0
	_t += delta
	var v := absf(speed)
	_move = move_toward(_move, 1.0 if v > 0.1 else 0.0, delta * 6.0)
	_run = move_toward(_run, 1.0 if v > 5.6 else 0.0, delta * 4.0)
	_cycle = fposmod(_cycle + v / lerpf(1.75, 2.9, _run) * delta, 1.0)
	if int(_cycle * 2.0) != _half:
		_half = int(_cycle * 2.0)
		if _move > 0.5 and step.is_valid():
			step.call()
	wave = move_toward(wave, 0.0, delta * 0.5)
	_face(delta)
	var k := 1.0 - exp(-delta * 16.0)
	var hips: Node3D = parts["Hips"]
	var a := _cycle * TAU
	var breath := sin(_t * 1.7)
	match pose:
		Pose.RIDE:
			var rock := sin(_t * 9.0) * 0.05 * gallop
			hips.position = Vector3(0, _hip, 0)
			_aim("Torso", Vector3(0.10 + gallop * 0.55 + rock, 0, 0), k)
			_aim("Head", Vector3(-0.05 - gallop * 0.42 - rock, 0, 0), k)
			for s: String in ["L", "R"]:
				var o := 1.0 if s == "L" else -1.0
				_aim("Leg" + s, Vector3(-1.0 - gallop * 0.25, 0, 0.52 * o), k)
				_aim("Leg" + s + "2", Vector3(1.15 + gallop * 0.5, 0, -0.30 * o), k)
				_aim("Arm" + s, Vector3(-0.62 - gallop * 0.35 + rock, 0, 0.10 * o), k)
				_aim("Arm" + s + "2", Vector3(-0.75 + gallop * 0.2, 0, -0.22 * o), k)
		Pose.CARE:
			var r := sin(_t * 6.0)
			hips.position = Vector3(0, _hip, 0)
			_aim("Torso", Vector3(0.22, 0.1 * r, 0), k)
			_aim("Head", Vector3(-0.05, 0, 0), k)
			_aim("ArmR", Vector3(-1.35 + 0.25 * r, 0.3, 0), k)
			_aim("ArmR2", Vector3(-0.45 - 0.2 * r, 0, 0), k)
			_aim("ArmL", Vector3(-0.35, 0, 0.1), k)
			_aim("ArmL2", Vector3(-0.5, 0, 0), k)
			for s: String in ["L", "R"]:
				_aim("Leg" + s, Vector3(-0.12 if s == "L" else 0.12, 0, 0), k)
				_aim("Leg" + s + "2", Vector3(0.1, 0, 0), k)
		Pose.CHOP:
			# both hands on the axe: up over the head, then a quick blow down to the log
			swing += delta
			var c := fposmod(swing / 0.45, 1.0)
			var up := smoothstep(0.0, 0.55, c) * (1.0 - smoothstep(0.6, 0.72, c))
			var kk := 1.0 - exp(-delta * 30.0)
			hips.position = Vector3(0, _hip - 0.03 * (1.0 - up), 0)
			_aim("Torso", Vector3(0.45 - 0.55 * up, 0, 0), kk)
			_aim("Head", Vector3(-0.2 + 0.15 * up, 0, 0), kk)
			for s: String in ["L", "R"]:
				var o := 1.0 if s == "L" else -1.0
				_aim("Arm" + s, Vector3(lerpf(-0.75, -3.05, up), 0, -0.3 * o), kk)
				_aim("Arm" + s + "2", Vector3(lerpf(-0.1, -0.35, up), 0, 0), kk)
				_aim("Leg" + s, Vector3(-0.1 if s == "L" else 0.12, 0, 0.1 * o), k)
				_aim("Leg" + s + "2", Vector3(0.15, 0, 0), k)
		Pose.CHEER:
			var j := absf(sin(_t * 5.0))
			hips.position = Vector3(0, _hip + 0.09 * j, 0)
			_aim("Torso", Vector3(-0.04, 0.12 * sin(_t * 2.5), 0), k)
			_aim("Head", Vector3(-0.1, 0, 0), k)
			for s: String in ["L", "R"]:
				var o := 1.0 if s == "L" else -1.0
				_aim("Arm" + s, Vector3(-2.7 + 0.3 * sin(_t * 10.0 + o), 0, 0.35 * o), k)
				_aim("Arm" + s + "2", Vector3(-0.5, 0, 0), k)
				_aim("Leg" + s, Vector3(-0.1 * j, 0, 0.04 * o), k)
				_aim("Leg" + s + "2", Vector3(0.2 * j, 0, 0), k)
		_:
			var reach := lerpf(0.52, 0.92, _run) * _move
			var bob := lerpf(0.022, 0.05, _run)
			hips.position = Vector3(0, _hip - bob * _move + bob * absf(sin(a)) * _move, 0)
			# the weight moves from one foot to the other while standing
			_shift = lerpf(_shift, signf(sin(_t * 0.23)), 1.0 - exp(-delta * 1.6))
			var lean := _shift * (1.0 - _move)
			hips.position.x = 0.022 * lean
			hips.rotation = Vector3(0, 0.10 * sin(a) * _move, 0.03 * sin(a) * _move + 0.035 * lean)
			_aim("Torso", Vector3(0.03 + 0.17 * _run * _move + 0.014 * breath, -0.2 * sin(a) * _move + _gaze.x * 0.25, -0.03 * sin(a) * _move - 0.05 * lean), k)
			_aim("Head", Vector3(-0.10 * _run * _move + 0.02 * sin(_t * 0.6) + _gaze.y, _gaze.x + 0.1 * sin(a) * _move, 0.05 * _shift * (1.0 - _move)), k)
			for s: String in ["L", "R"]:
				var o := 1.0 if s == "L" else -1.0
				var p := a if s == "L" else a + PI
				var swing := maxf(cos(p), 0.0)       # the leg comes forward while it lifts
				_aim("Leg" + s, Vector3(-reach * sin(p) - 0.12 * _run * _move, 0, 0.015 * o - 0.035 * lean), k)
				_aim("Leg" + s + "2", Vector3((0.10 + lerpf(0.75, 1.55, _run) * swing) * _move + 0.02, 0, 0), k)
				_aim("Arm" + s, Vector3(lerpf(0.42, 0.75, _run) * sin(p) * _move + 0.02 * breath, 0, (0.14 + 0.02 * breath) * o), k)
				_aim("Arm" + s + "2", Vector3(-0.18 - 1.15 * _run * _move - 0.15 * _move, 0, 0), k)
			if wave > 0.0:
				_aim("ArmR", Vector3(-0.2, 0, -2.5), k)
				_aim("ArmR2", Vector3(0, 0, -0.35 + 0.45 * sin(_t * 9.0)), k)


## Jumps into a pose without the soft passage, as when mounting.
func snap() -> void:
	for id: String in _rot:
		_rot[id] = Vector3.ZERO
	(parts["Hips"] as Node3D).rotation = Vector3.ZERO


## Blinks, looks around or at somebody, and speaks.
func _face(delta: float) -> void:
	_blink -= delta
	var eyes: Node3D = parts["Eyes"]
	eyes.scale.y = 0.12 if _blink < 0.0 else 1.0
	if _blink < -0.12:
		_blink = randf_range(0.3, 0.5) if randf() < 0.15 else randf_range(2.0, 5.5)
	var want := Vector2(0.22 * sin(_t * 0.41) * maxf(sin(_t * 0.17), 0.0), 0.0)
	if look_to != null and is_instance_valid(look_to) and look_to.is_inside_tree():
		var at := global_transform.affine_inverse() * (look_to.global_position + Vector3(0, 1.2, 0))
		if Vector2(at.x, at.z).length() < 7.0 and at.z > -0.3:
			want = Vector2(clampf(atan2(at.x, maxf(at.z, 0.05)), -0.9, 0.9), clampf(-atan2(at.y - 1.25, maxf(Vector2(at.x, at.z).length(), 0.5)), -0.35, 0.35))
	_gaze = _gaze.lerp(want, 1.0 - exp(-delta * 5.0))
	if talking <= 0.0 and (parts["Talk"] as Node3D).visible:
		(parts["Talk"] as Node3D).visible = false
		(parts["Smile"] as Node3D).visible = true
	if talking > 0.0:
		talking -= delta
		var open := talking > 0.0 and sin(_t * 17.0) + sin(_t * 11.3) > 0.1
		(parts["Talk"] as Node3D).visible = open
		(parts["Smile"] as Node3D).visible = not open
		(parts["Talk"] as Node3D).scale.y = 0.7 + 0.4 * sin(_t * 13.0)
		(parts["Brows"] as Node3D).position.y = _brow + 0.008 * maxf(sin(_t * 2.1), 0.0)


var _brow := 0.256
var swing := 0.0             # seconds into chopping wood
var _axe: Node3D


## An axe in the right hand, for chopping wood.
func hold_axe(on: bool) -> void:
	_build()
	if on and _axe == null:
		_axe = Node3D.new()
		var wood := HorseVisual._paint(Color("b98a55"), 0.85)
		var steel := HorseVisual._paint(Color("a7b0ba"), 0.4)
		var handle := CylinderMesh.new()
		handle.top_radius = 0.024
		handle.bottom_radius = 0.03
		handle.height = 0.74
		handle.radial_segments = 6
		handle.rings = 1
		handle.material = wood
		var head := BoxMesh.new()
		head.size = Vector3(0.045, 0.12, 0.15)
		head.material = steel
		var edge := BoxMesh.new()
		edge.size = Vector3(0.03, 0.17, 0.05)
		edge.material = steel
		for part: Array in [[handle, Vector3(0, 0.26, 0)], [head, Vector3(0, 0.57, 0.06)], [edge, Vector3(0, 0.57, 0.15)]]:
			var mi := MeshInstance3D.new()
			mi.mesh = part[0]
			mi.position = part[1]
			_axe.add_child(mi)
		# the handle runs on from the hand along the arm, a little to the front; the blade leads the blow
		_axe.rotation = Vector3(PI - 0.7, 0, 0)
		(parts["HandR"] as Node3D).add_child(_axe)
	if _axe != null:
		_axe.visible = on
	if on:
		swing = 0.0


## How far below a saddle's seat the person's feet hang when riding.
func seat_drop() -> float:
	_build()
	return _hip * scale.y + 0.04