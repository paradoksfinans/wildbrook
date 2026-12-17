class_name CritterVisual
extends Node3D
## Any animal but the horse: coat from its genes, gait, grazing, blinking ears and wings by turning its parts.

const COAT := preload("res://shaders/coat.gdshader")
## stride in m, reach of the leg, bounce, how far the head goes down to eat
const GAIT := {
	"chicken": [0.22, 0.65, 0.006, 1.5], "duck": [0.20, 0.5, 0.005, 1.1], "rabbit": [0.5, 0.5, 0.09, 0.35], "sheep": [0.7, 0.5, 0.012, 0.75], "goat": [0.75, 0.5, 0.014, 0.95],
	"pig": [0.5, 0.5, 0.012, 0.55], "alpaca": [0.95, 0.45, 0.014, 0.45], "cow": [1.2, 0.4, 0.014, 0.62], "donkey": [1.05, 0.45, 0.014, 0.8], "dog": [0.6, 0.65, 0.03, 0.7], "cat": [0.45, 0.6, 0.01, 0.6],
	"deer": [1.2, 0.5, 0.03, 0.95], "fox": [0.65, 0.6, 0.015, 0.6], "hedgehog": [0.10, 0.5, 0.003, 0.2], "squirrel": [0.3, 0.6, 0.05, 0.3], "owl": [1.0, 0.0, 0.0, 0.0], "frog": [0.3, 0.6, 0.09, 0.0],
	"bird": [0.12, 0.0, 0.02, 0.5], "butterfly": [1.0, 0.0, 0.0, 0.0], "fish": [1.0, 0.0, 0.0, 0.0],
	"pigeon": [0.14, 0.6, 0.006, 1.3], "falcon": [0.18, 0.5, 0.01, 0.7], "goose": [0.34, 0.5, 0.008, 1.2], "peacock": [0.36, 0.55, 0.006, 1.3], "flamingo": [0.6, 0.4, 0.008, 1.1], "parrot": [0.12, 0.5, 0.01, 0.8], "turtle": [0.22, 0.45, 0.004, 0.2],
	"capybara": [0.6, 0.5, 0.01, 0.6], "kangaroo": [1.1, 0.5, 0.22, 0.4], "redpanda": [0.5, 0.6, 0.014, 0.5], "penguin": [0.16, 0.5, 0.008, 0.6], "reindeer": [1.15, 0.45, 0.02, 0.85]}

var kind := ""
var speed := 0.0
var graze := 0.0
var nod := 0.0
var turn := 0.0
var sit := 0.0               # dogs, cats and tired animals rest
var fly := 0.0               # wings beat
var swim := false
var parts := {}

var _rest := {}
var _model: Node3D
var _cycle := 0.0
var _t := randf() * 30.0
var _move := 0.0
var _graze := 0.0
var _sit := 0.0
var _turn := 0.0
var _blink := randf_range(1.0, 5.0)
var _owed := 0.0
var _rest_for := 0.0


func show_kind(id: String, look: Dictionary, grown := true, pattern_seed := 1.0) -> void:
	if _model == null or kind != id:
		if _model != null:
			_model.queue_free()
		kind = id
		parts = {}
		_rest = {}
		var file: String = {"hare": "rabbit"}.get(id, Critters.model(id))
		_model = (load("res://models/%s.glb" % file) as PackedScene).instantiate()
		add_child(_model)
		if not _model is MeshInstance3D:
			for n: Node in _model.find_children("*", "Node3D", true, false):
				_keep(n)
		else:
			_keep(_model)
			for n: Node in _model.find_children("*", "Node3D", true, false):
				_keep(n)
	var coat := ShaderMaterial.new()
	coat.shader = COAT
	coat.set_shader_parameter("coat", look.coat)
	coat.set_shader_parameter("patches", 1.0 if look.get("patches", false) else 0.0)
	coat.set_shader_parameter("seed", pattern_seed)
	coat.set_shader_parameter("unit", Critters.KINDS[id].unit if Critters.KINDS.has(id) else 2.0)
	coat.set_shader_parameter("white", look.coat2 if look.get("patches", false) else Color("e6dcc7"))
	var tones := {"Coat2": look.coat2}
	var big := kind in ["sheep", "goat", "pig", "alpaca", "cow", "donkey", "deer", "dog", "fox", "peacock", "flamingo", "capybara", "kangaroo", "redpanda", "reindeer", "goose"]
	for id2: String in parts:
		var m := parts[id2] as MeshInstance3D
		if m == null:
			continue
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if id2 == "Body" or (big and id2 == "Head") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.set_instance_shader_parameter("pivot", _pivot(id2))
		Bake.wear(m, tones, coat)
	if parts.has("Antlers"):
		(parts["Antlers"] as Node3D).visible = look.get("antlers", true)
	# the smallest birds a little larger than life, so that one can tell them apart from afar
	var size: float = look.get("size", 1.0) * (1.0 if grown else 0.52) * (1.35 if kind in ["pigeon", "falcon", "parrot"] else 1.0)
	scale = Vector3.ONE * size
	if parts.has("Head"):
		(parts["Head"] as Node3D).scale = Vector3.ONE * (1.0 if grown else 1.28)


func _keep(n: Node) -> void:
	var id := str(n.name)
	if id == "t":
		id = "Tail"
	parts[id] = n
	_rest[id] = (n as Node3D).position


func _pivot(id: String) -> Vector3:
	var at := Vector3.ZERO
	var n: Node3D = parts[id]
	while n != null and n != self:
		at += _rest.get("Tail" if str(n.name) == "t" else str(n.name), Vector3.ZERO)
		n = n.get_parent() as Node3D
	return at


func _set_rot(id: String, r: Vector3) -> void:
	if parts.has(id):
		(parts[id] as Node3D).rotation = r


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
	var g: Array = GAIT.get({"hare": "rabbit"}.get(kind, kind), GAIT["sheep"])
	var v := absf(speed) / maxf(scale.x, 0.2)
	_move = move_toward(_move, 1.0 if v > 0.06 else 0.0, delta * 5.0)
	_graze = lerpf(_graze, graze * (1.0 - _move), 1.0 - exp(-delta * 3.5))
	_sit = lerpf(_sit, sit * (1.0 - _move), 1.0 - exp(-delta * 4.0))
	_turn = lerpf(_turn, turn, 1.0 - exp(-delta * 5.0))
	nod = move_toward(nod, 0.0, delta * 0.8)
	_cycle = fposmod(_cycle + v / (g[0] * (1.0 + v * 0.18)) * delta, 1.0)
	var a := _cycle * TAU
	var body: Node3D = parts.get("Body", _model)
	var rest: Vector3 = _rest.get("Body", Vector3.ZERO)
	var hop := kind in ["rabbit", "hare", "squirrel", "frog", "kangaroo"]
	var bounce: float = absf(sin(a * 0.5 if hop else a)) * g[2] * _move * minf(v, 1.6)
	body.position = rest + Vector3(0, bounce - _sit * rest.y * 0.16, 0)
	if kind in ["dog", "cat", "fox"]:
		body.rotation.x = -_sit * 0.55
		body.rotation.z = 0.03 * sin(a) * _move
	elif hop:
		body.rotation.x = -0.22 * sin(a) * _move
	elif kind in ["chicken", "duck", "goose", "penguin", "peacock", "pigeon"]:
		body.rotation = Vector3(_graze * (0.35 if kind != "penguin" else 0.1), 0, (0.10 if kind in ["duck", "goose"] else (0.16 if kind == "penguin" else 0.05)) * sin(a) * _move)
	else:
		body.rotation = Vector3(0, 0, 0.018 * sin(a) * _move)
	# breathing
	var breath := 1.0 + 0.012 * sin(_t * 2.0)
	body.scale = Vector3(breath, 1.0, 1.0)
	for leg: String in ["FL", "FR", "BL", "BR"]:
		var ph: float = {"FL": 0.0, "BR": 0.1, "FR": 0.5, "BL": 0.6}[leg]
		if hop:
			ph = 0.0 if leg.begins_with("F") else 0.45
		var swing: float = sin(a + ph * TAU) * g[1] * _move
		if _sit > 0.01 and kind in ["dog", "cat", "fox"]:
			swing += _sit * (0.55 if leg.begins_with("F") else -0.75)
		_set_rot("Leg" + leg, Vector3(swing, 0, 0))
	_set_rot("LegL", Vector3(sin(a) * g[1] * _move + (sin(_t * 7.0) * 0.5 if swim else 0.0), 0, 0))
	_set_rot("LegR", Vector3(-sin(a) * g[1] * _move - (sin(_t * 7.0) * 0.5 if swim else 0.0), 0, 0))
	if parts.has("Head"):
		var head: Node3D = parts["Head"]
		var peck := 0.0
		if kind in ["chicken", "duck", "bird", "goose", "peacock", "pigeon", "parrot", "flamingo"]:
			peck = maxf(sin(_t * 7.0), 0.0) * 0.45 * _graze
			head.position = _rest["Head"] + Vector3(0, 0, 0.018 * sin(a * 2.0) * _move)
		elif _graze > 0.1:
			peck = 0.05 * sin(_t * 8.0) * _graze
		head.rotation = Vector3(_graze * g[3] + peck - nod * 0.35 + _sit * 0.5 + 0.03 * sin(_t * 0.8), _turn * 0.9 + 0.22 * sin(_t * 0.37) * maxf(sin(_t * 0.13), 0.0), 0.12 * sin(_t * 0.5) * maxf(nod, 0.0))
	_blink -= delta
	if _blink < 0.0:
		_blink = randf_range(1.5, 6.0)
	var flick := sin(clampf(_blink, 0.0, 0.25) / 0.25 * PI)
	_set_rot("EarL", Vector3(0, 0, -0.30 * flick))
	_set_rot("EarR", Vector3(0, 0, 0.22 * flick))
	var wag := 1.0 if kind == "dog" else 0.35
	var quick := 11.0 if kind == "dog" and (nod > 0.0 or speed > 0.1) else 2.4
	_set_rot("Tail", Vector3(0.05 * sin(_t * 1.3), 0, 0) if kind in ["chicken", "duck", "squirrel", "goose", "peacock", "flamingo", "parrot", "pigeon", "falcon", "penguin"] else Vector3(0, 0.55 * wag * sin(_t * quick), 0.15 * sin(_t * 1.7)))
	if kind == "butterfly":
		var beat := 0.35 + 1.0 * absf(sin(_t * (9.0 if fly > 0.5 else 1.4)))
		_set_rot("WingL", Vector3(0, 0, beat))
		_set_rot("WingR", Vector3(0, 0, -beat))
	elif kind in Critters.FLYERS:
		var b := sin(_t * (26.0 if kind == "bird" else (11.0 if kind == "falcon" else 17.0))) * (0.9 if kind != "falcon" or fly > 1.5 else 0.35) if fly > 0.5 else 0.0
		var fold := 0.0 if fly > 0.5 else 1.0
		for s: String in ["L", "R"]:
			var k := 1.0 if s == "L" else -1.0
			_set_rot("Wing" + s, Vector3(0, k * -1.35 * fold, k * (b - 0.25 * fold)))
	else:
		var flap := maxf(nod, fly) * 0.6 * absf(sin(_t * 16.0))
		_set_rot("WingL", Vector3(0, 0, flap))
		_set_rot("WingR", Vector3(0, 0, -flap))
