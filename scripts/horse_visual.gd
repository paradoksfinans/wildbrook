class_name HorseVisual
extends Node3D
## The horse one sees: coat from its genes, and every gait made by turning its parts.

const MODEL := preload("res://models/horse.glb")
const COAT := preload("res://shaders/coat.gdshader")

## stride length in m, part of the stride on the ground, reach of the hip, lift of the lower leg, bounce, pitch
## (a pony: short legs, short quick strides)
const WALK := [1.25, 0.62, 0.38, 0.75, 0.016, 0.012]
const TROT := [1.95, 0.46, 0.48, 1.15, 0.045, 0.015]
const GALLOP := [4.6, 0.30, 0.74, 1.45, 0.09, 0.085]
const PHASE_WALK := {"BL": 0.0, "FL": 0.25, "BR": 0.5, "FR": 0.75}
const PHASE_TROT := {"BL": 0.0, "FL": 0.5, "BR": 0.5, "FR": 0.0}
const PHASE_GALLOP := {"BL": 0.0, "BR": 0.13, "FL": 0.42, "FR": 0.56}

var speed := 0.0             # m/s over the ground, sets the gait
var graze := 0.0             # 1 lowers the head to the ground
var nod := 0.0               # a moment of attention: lifts the head
var turn := 0.0              # bends the neck to a side, radians
var leap := -1.0             # 0 to 1 through a jump over a hurdle
var rest := 0.0              # 1 lies down
var rear := 0.0              # 1 stands on its hind legs for joy
var effort := 0.0            # 1 stretches the neck in a race
var parts := {}
var seat: Node3D
var size := 1.0
var hoof := Callable()       # called at each footfall

var _cycle := 0.0
var _time := randf() * 20.0
var _blend := 0.0            # 0 walk, 1 trot, 2 gallop
var _graze := 0.0
var _turn := 0.0
var _move := 0.0
var _beat := 0
var _ear := 0.0
var _lie := 0.0
var _up := 0.0
var _rest := {}
var _coat: ShaderMaterial
var _model: Node3D
var _owed := 0.0
var _rest_for := 0.0


func _ready() -> void:
	_build()


func _build() -> void:
	if _model != null:
		return
	_model = MODEL.instantiate()
	add_child(_model)
	for n: Node in _model.find_children("*", "Node3D", true, false):
		parts[str(n.name)] = n
		_rest[str(n.name)] = (n as Node3D).position
	seat = parts["Seat"]


func show_horse(h: Dictionary, grown := true) -> void:
	var look := Genetics.look_of(h.genes)
	show_look(look, h.get("seed", 1.0))
	size = look.scale * (1.0 if grown else 0.56)
	scale = Vector3.ONE * size
	(parts["Head"] as Node3D).scale = Vector3.ONE * (1.07 if grown else 1.28)
	set_dirt(clampf((55.0 - h.needs.clean) / 60.0, 0.0, 0.8))


func show_look(look: Dictionary, pattern_seed := 1.0) -> void:
	_build()
	_coat = ShaderMaterial.new()
	_coat.shader = COAT
	_coat.set_shader_parameter("coat", look.coat)
	_coat.set_shader_parameter("patches", 1.0 if look.patches else 0.0)
	_coat.set_shader_parameter("spots", 1.0 if look.spots else 0.0)
	_coat.set_shader_parameter("seed", pattern_seed)
	_coat.set_shader_parameter("roan", 1.0 if look.get("roan", false) else 0.0)
	_coat.set_shader_parameter("stars", 1.0 if look.get("stars", false) else 0.0)
	_coat.set_shader_parameter("moon", 1.0 if look.get("moon", false) else 0.0)
	var socks: bool = fmod(pattern_seed, 1.0) < 0.55 or look.patches
	var flat := {
		"Mane": _paint(look.mane, 0.8), "Leg": _paint(look.leg, 0.7), "Sock": _paint(Color("f0eadd") if socks else look.leg, 0.75),
		"Hoof": _paint(Color("55483e"), 0.5), "Muzzle": _paint((look.coat as Color).darkened(0.42).lerp(Color("8a6a5e"), 0.25), 0.75),
		"Eye": _paint(look.eye, 0.12)}
	if look.get("moon", false):
		for k: String in ["Mane", "Eye"]:
			flat[k].emission_enabled = true
			flat[k].emission = Color("9fc4ff")
			flat[k].emission_energy_multiplier = 0.55
	var tones := {}
	for k: String in flat:
		tones[k] = flat[k].albedo_color
	for id: String in parts:
		var m := parts[id] as MeshInstance3D
		if m == null:
			continue
		if not id in ["Saddle", "Bridle"]:
			m.set_instance_shader_parameter("pivot", _pivot(id))
			if Bake.wear(m, tones, _coat):
				continue
		for i in m.mesh.get_surface_count():
			var mat := m.mesh.surface_get_material(i)
			var key := mat.resource_name if mat != null else ""
			if key == "Coat":
				m.set_surface_override_material(i, _coat)
				m.set_instance_shader_parameter("pivot", _pivot(id))
			elif flat.has(key):
				m.set_surface_override_material(i, flat[key])
	(parts["Blaze"] as Node3D).visible = fmod(pattern_seed * 7.0, 1.0) < 0.5
	saddle(false)


func _pivot(id: String) -> Vector3:
	var at := Vector3.ZERO
	var n: Node3D = parts[id]
	while n != null and n != _model:
		at += _rest.get(str(n.name), Vector3.ZERO)
		n = n.get_parent() as Node3D
	return at


static func _paint(c: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic_specular = 0.3
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	return m


func set_dirt(v: float) -> void:
	if _coat != null:
		_coat.set_shader_parameter("dirt", v)


func saddle(on: bool, cloth := Color("e8734f")) -> void:
	(parts["Saddle"] as Node3D).visible = on
	(parts["Bridle"] as Node3D).visible = on
	var m := parts["Saddle"] as MeshInstance3D
	for i in m.mesh.get_surface_count():
		if m.mesh.surface_get_material(i).resource_name == "Cloth":
			m.set_surface_override_material(i, _paint(cloth, 0.9))


func muzzle() -> Vector3:
	return (parts["Mouth"] as Node3D).global_position


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_owed += delta
	_rest_for -= delta
	if _rest_for > 0.0:
		return
	_rest_for = Bake.pause_for(self) if not hoof.is_valid() or speed < 3.0 else 0.0
	delta = _owed
	_owed = 0.0
	_time += delta
	var v := absf(speed) / maxf(size, 0.3)
	var want := 0.0
	if v > 7.0: want = 2.0
	elif v > 2.4: want = 1.0
	_blend = move_toward(_blend, want, delta * 3.2)
	_move = move_toward(_move, 1.0 if v > 0.12 else 0.0, delta * 4.5)
	_graze = lerpf(_graze, graze * (1.0 - _move * 0.7), 1.0 - exp(-delta * 3.0))
	_turn = lerpf(_turn, turn, 1.0 - exp(-delta * 4.0))
	nod = move_toward(nod, 0.0, delta * 0.9)
	var g: Array = []
	for i in 6:
		g.append(lerpf(WALK[i], TROT[i], _blend) if _blend <= 1.0 else lerpf(TROT[i], GALLOP[i], _blend - 1.0))
	var stride: float = maxf(g[0], v / 2.5) if _blend > 1.5 else g[0]
	_cycle = fposmod(_cycle + v / stride * delta * signf(speed + 0.0001), 1.0)
	var beat := int(_cycle * (4.0 if _blend != 1.0 else 2.0))
	if beat != _beat and _move > 0.5:
		_beat = beat
		if hoof.is_valid() and not (_blend > 1.5 and beat == 3):
			hoof.call()
	for leg: String in ["FL", "FR", "BL", "BR"]:
		var ph: float = lerpf(PHASE_WALK[leg], PHASE_TROT[leg], minf(_blend, 1.0))
		if _blend > 1.0:
			ph = lerpf(PHASE_TROT[leg], PHASE_GALLOP[leg], _blend - 1.0)
		var t := fposmod(_cycle - ph, 1.0)
		var duty: float = g[1]
		var hip: float
		var knee := 0.0
		if t < duty:
			hip = lerpf(-g[2], g[2], t / duty)
			knee = 0.05
		else:
			var s := (t - duty) / (1.0 - duty)
			hip = lerpf(g[2], -g[2], smoothstep(0.0, 1.0, s))
			knee = g[3] * sin(PI * pow(s, 0.8))
		var back := leg.begins_with("B")
		if back:
			knee *= 0.72
			hip -= 0.04
		(parts["Leg" + leg] as Node3D).rotation.x = hip * _move + (0.02 * sin(_time * 0.5) if back else 0.0)
		(parts["Leg" + leg + "2"] as Node3D).rotation.x = knee * _move
	var body: Node3D = parts["Body"]
	var wave := sin(_cycle * TAU)
	var twice := sin(_cycle * TAU * 2.0 + 0.8)
	var lift: float = twice if _blend < 1.5 else sin(_cycle * TAU + 2.2)
	body.position = _rest["Body"] + Vector3(0, g[4] * lift * _move + 0.004 * sin(_time * 1.6), 0)
	body.rotation = Vector3(-g[5] * sin(_cycle * TAU + 0.6) * _move, 0, 0.012 * wave * _move * (2.0 - _blend))
	_lie = lerpf(_lie, rest * (1.0 - _move), 1.0 - exp(-delta * 1.8))
	if _lie > 0.01:
		body.position.y -= 0.40 * _lie
		body.rotation.z += 0.07 * _lie
		for leg: String in ["FL", "FR", "BL", "BR"]:
			var front := leg.begins_with("F")
			(parts["Leg" + leg] as Node3D).rotation.x = lerpf((parts["Leg" + leg] as Node3D).rotation.x, -1.15 if front else -1.25, _lie)
			(parts["Leg" + leg + "2"] as Node3D).rotation.x = lerpf((parts["Leg" + leg + "2"] as Node3D).rotation.x, 2.35 if front else 1.75, _lie)
	_up = lerpf(_up, rear, 1.0 - exp(-delta * 5.0))
	if _up > 0.01:
		body.rotation.x -= 0.62 * _up
		body.position.y += 0.28 * _up
		for leg: String in ["FL", "FR"]:
			(parts["Leg" + leg] as Node3D).rotation.x = lerpf(0.0, -0.75 + 0.25 * sin(_time * 9.0 + (0.0 if leg == "FL" else 2.0)), _up)
			(parts["Leg" + leg + "2"] as Node3D).rotation.x = 1.5 * _up
		for leg: String in ["BL", "BR"]:
			(parts["Leg" + leg] as Node3D).rotation.x = 0.55 * _up
	if leap >= 0.0:
		var arc := sin(leap * PI)
		body.position.y += 1.15 * arc
		body.rotation.x = -0.34 * cos(leap * PI) * minf(arc * 2.5, 1.0)
		for leg: String in ["FL", "FR", "BL", "BR"]:
			var front := leg.begins_with("F")
			var tuck := arc if front else clampf(sin((leap - 0.18) * PI), 0.0, 1.0)
			(parts["Leg" + leg] as Node3D).rotation.x = lerpf((parts["Leg" + leg] as Node3D).rotation.x, -0.95 if front else 0.75 - 1.2 * leap, tuck)
			(parts["Leg" + leg + "2"] as Node3D).rotation.x = lerpf((parts["Leg" + leg + "2"] as Node3D).rotation.x, 1.75 if front else 0.9, tuck)
	var neck: Node3D = parts["Neck"]
	var head: Node3D = parts["Head"]
	var chew := sin(_time * 5.5) * 0.02 * _graze
	var reach := effort * 0.26 + maxf(_blend - 1.0, 0.0) * 0.16
	neck.rotation.x = _graze * 1.52 + reach - nod * 0.22 + (0.055 * sin(_cycle * TAU * (2.0 if _blend < 1.0 else 1.0)) * _move) + 0.025 * sin(_time * 0.7) + chew
	neck.rotation.y = _turn * 0.55
	head.rotation.x = -_graze * 0.66 - reach * 0.75 + 0.03 * sin(_time * 0.9 + 1.0) - chew * 2.0
	head.rotation.y = _turn * 0.45
	_ear = move_toward(_ear, 1.0 if fmod(_time, 5.3) < 0.28 else 0.0, delta * 9.0)
	(parts["EarL"] as Node3D).rotation = Vector3(0.5 * effort, 0.5 * _ear, 0)
	(parts["EarR"] as Node3D).rotation = Vector3(0.5 * effort, -0.5 * (1.0 if fmod(_time, 7.1) < 0.25 else 0.0), 0)
	var fly := clampf(v / 12.0, 0.0, 1.0)
	var tail: Node3D = parts["Tail"]
	tail.rotation = Vector3(fly * 0.95 + 0.06 * sin(_cycle * TAU * 2.0) * _move, 0.10 * sin(_time * 1.3), 0.22 * sin(_time * 1.9) * (0.35 + 0.65 * float(fmod(_time, 6.0) < 2.2)))
	(parts["Tail2"] as Node3D).rotation = Vector3(-fly * 0.35 + 0.1 * sin(_cycle * TAU * 2.0 - 0.9) * _move, 0, 0.25 * sin(_time * 1.9 - 0.7) * (0.35 + 0.65 * float(fmod(_time, 6.0) < 2.6)))
