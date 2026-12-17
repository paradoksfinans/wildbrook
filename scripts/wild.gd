class_name Wild
extends Node3D
## A wild animal: lives in its place at its hours, flees from quick steps, can be noted in the nature book.

## hours awake, distance it flees at when you run / walk, speed when it flees
const WAYS := {
	"butterfly": {"from": 6.0, "to": 19.5, "run": 1.5, "walk": 0.5, "flee": 2.0, "stroll": 0.9, "see": 3.5},
	"bird": {"from": 5.5, "to": 20.0, "run": 6.0, "walk": 2.4, "flee": 7.0, "stroll": 0.35, "see": 5.0},
	"squirrel": {"from": 6.0, "to": 20.0, "run": 8.0, "walk": 2.8, "flee": 5.0, "stroll": 1.0, "see": 5.5},
	"hare": {"from": 16.5, "to": 10.0, "run": 11.0, "walk": 3.6, "flee": 8.0, "stroll": 0.9, "see": 6.5},
	"frog": {"from": 0.0, "to": 24.0, "run": 4.0, "walk": 1.2, "flee": 2.5, "stroll": 0.5, "see": 4.0},
	"hedgehog": {"from": 18.5, "to": 6.0, "run": 1.0, "walk": 0.0, "flee": 0.7, "stroll": 0.35, "see": 4.5},
	"deer": {"from": 4.0, "to": 23.0, "run": 15.0, "walk": 5.0, "flee": 9.0, "stroll": 0.9, "see": 9.5},
	"fox": {"from": 16.5, "to": 8.0, "run": 12.0, "walk": 4.2, "flee": 7.0, "stroll": 1.2, "see": 8.0},
	"owl": {"from": 19.0, "to": 5.5, "run": 0.0, "walk": 0.0, "flee": 0.0, "stroll": 0.0, "see": 7.0},
	"wildhorse": {"from": 4.0, "to": 23.0, "run": 12.0, "walk": 4.0, "flee": 10.0, "stroll": 1.3, "see": 10.0}, "wildgoose": {"from": 5.0, "to": 21.0, "run": 5.0, "walk": 2.0, "flee": 3.5, "stroll": 0.5, "see": 6.0},
	"flamingo": {"from": 5.0, "to": 22.0, "run": 4.0, "walk": 1.5, "flee": 3.0, "stroll": 0.5, "see": 7.0}, "parrot": {"from": 5.5, "to": 21.0, "run": 4.0, "walk": 1.6, "flee": 6.0, "stroll": 0.3, "see": 6.0},
	"turtle": {"from": 0.0, "to": 24.0, "run": 0.0, "walk": 0.0, "flee": 0.0, "stroll": 0.2, "see": 5.0}, "ibex": {"from": 4.5, "to": 22.0, "run": 10.0, "walk": 3.5, "flee": 7.0, "stroll": 0.8, "see": 8.5},
	"eagle": {"from": 5.5, "to": 20.0, "run": 9.0, "walk": 3.0, "flee": 8.0, "stroll": 0.0, "see": 8.5}, "penguin": {"from": 0.0, "to": 24.0, "run": 3.0, "walk": 0.8, "flee": 1.6, "stroll": 0.45, "see": 6.0},
	"reindeer": {"from": 0.0, "to": 24.0, "run": 10.0, "walk": 3.5, "flee": 8.0, "stroll": 0.9, "see": 9.0},
	"whitehorse": {"from": 0.0, "to": 24.0, "run": 13.0, "walk": 2.0, "flee": 10.5, "stroll": 1.0, "see": 8.0}, "pinto": {"from": 0.0, "to": 24.0, "run": 12.0, "walk": 2.0, "flee": 10.0, "stroll": 1.1, "see": 8.0},
	"blackcat": {"from": 0.0, "to": 24.0, "run": 9.0, "walk": 1.8, "flee": 7.0, "stroll": 0.7, "see": 6.0}, "silverfox": {"from": 0.0, "to": 24.0, "run": 11.0, "walk": 2.0, "flee": 7.5, "stroll": 1.0, "see": 7.0},
	"goldfalcon": {"from": 0.0, "to": 24.0, "run": 8.0, "walk": 1.5, "flee": 8.0, "stroll": 0.0, "see": 7.0}, "rainrabbit": {"from": 0.0, "to": 24.0, "run": 9.0, "walk": 1.8, "flee": 7.5, "stroll": 0.8, "see": 6.0}}

var kind := ""
var home := Vector3.ZERO
var reach := 6.0
var player: Player
var visual := CritterVisual.new()
var mount: HorseVisual           # wild horses wear this one instead
var awake := true

var _goal := Vector3.ZERO
var _wait := randf_range(0.0, 4.0)
var _scared := 0.0
var _heading := randf() * TAU
var _v := 0.0
var _air := 0.0
var _t := randf() * 20.0


static func look(id: String) -> Dictionary:
	var w: Array = Critters.WILD[id]
	return {"coat": Color(w[2]), "coat2": Color(w[3]), "size": {"butterfly": 1.7, "frog": 1.35, "bird": 1.25, "squirrel": 1.15}.get(id, 1.0), "antlers": true}


## A wild horse as the menus and the stable know it.
static func blood(id: String) -> Dictionary:
	var g := {}
	for k: String in Genetics.WILD:
		g[k] = [0, 0]
	g.merge({"whitehorse": {"E": [0, 0], "C": [1, 1], "S": [1, 1]}, "pinto": {"E": [0, 0], "F": [1, 1], "T": [1, 0], "L": [1, 0]}}.get(id, {"E": [0, 0], "C": [1, 0]}), true)
	return {"genes": g, "born": -20, "needs": {"clean": 100.0}, "seed": {"whitehorse": 3.2, "pinto": 8.4}.get(id, 5.3)}


func setup(id: String, at: Vector3, range_m: float, variant := {}) -> void:
	kind = id
	home = at
	reach = range_m
	position = at
	add_child(visual)
	var l := look(id)
	l.merge(variant, true)
	if Critters.model(id) == "horse":
		mount = HorseVisual.new()
		add_child(mount)
		var b := blood(id)
		if variant.has("genes"):
			b.genes.merge(variant.genes, true)
		mount.show_horse(b)
		if variant.has("size"):
			mount.scale *= variant.size
		visual.visible = false
	else:
		visual.show_kind(id, l, true, randf() * 50.0)
	_goal = at


func awake_at(hour: float) -> bool:
	var w: Dictionary = WAYS[kind]
	return hour >= w.from and hour <= w.to if w.from < w.to else hour >= w.from or hour <= w.to


var _sleep := 0.0


func _process(delta: float) -> void:
	_sleep -= delta
	if not visible and _sleep > 0.0:
		return
	_sleep = randf_range(0.2, 0.4)
	var near := player.global_position.distance_to(global_position) if player != null else INF
	visible = awake and near < (75.0 if mount != null else (60.0 if kind in ["deer", "fox", "reindeer", "ibex", "flamingo", "silverfox"] else 38.0))
	if not visible:
		if awake and near > 70.0:
			position = home
		return
	var w: Dictionary = WAYS[kind]
	_t += delta
	_wait -= delta
	_scared = maxf(_scared - delta, 0.0)
	var fear: float = w.run if player.velocity > 3.7 else (w.walk if player.velocity > 0.3 else 0.0)
	if player.visible and near < fear and _scared <= 0.0:
		_scared = randf_range(2.0, 3.6)
		var away := position - player.global_position
		away.y = 0.0
		_goal = position + away.normalized().rotated(Vector3.UP, randf_range(-0.5, 0.5)) * 16.0
		if Vector2(_goal.x - home.x, _goal.z - home.z).length() > reach * 2.2:
			_goal = home + (home - position).normalized() * 3.0 + away.normalized() * 6.0
	var want := 0.0
	if _scared > 0.0:
		want = w.flee
	elif _wait < 0.0:
		if Vector2(_goal.x - position.x, _goal.z - position.z).length() < 0.4 or _wait < -9.0:
			_wait = randf_range(0.4, 2.0) if kind == "butterfly" else randf_range(2.5, 9.0)
			var a := randf() * TAU
			_goal = home + Vector3(cos(a), 0, sin(a)) * sqrt(randf()) * reach
		else:
			want = w.stroll
	_v = move_toward(_v, want, delta * (14.0 if _scared > 0.0 else 3.0))
	if _v > 0.03:
		_heading = rotate_toward(_heading, atan2(_goal.x - position.x, _goal.z - position.z), delta * (7.0 if _scared > 0.0 else 3.0))
		var to := position + Vector3(sin(_heading), 0, cos(_heading)) * _v * delta
		if kind in ["butterfly", "bird", "parrot", "eagle", "goldfalcon"]:
			position = Vector3(to.x, position.y, to.z)
		else:
			position = Land.slide(position, to, 0.25)
	var y := Land.floor_at(position.x, position.z)
	var fly := 0.0
	if kind == "butterfly":
		fly = 1.0 if _v > 0.1 else 0.0
		_air = lerpf(_air, (0.9 + 0.35 * sin(_t * 1.9)) if fly > 0.0 else 0.42, 1.0 - exp(-delta * 2.0))
		y = maxf(y, Land.WATER) + _air + 0.05 * sin(_t * 8.0) * fly
	elif kind in ["bird", "parrot", "eagle", "goldfalcon"]:
		fly = 1.0 if _scared > 0.0 else 0.0
		_air = lerpf(_air, 3.6 if fly > 0.0 else 0.0, 1.0 - exp(-delta * (1.6 if fly > 0.0 else 2.6)))
		y += _air
		fly = 1.0 if _air > 0.15 else 0.0
	elif kind == "owl":
		y = home.y
		var off := angle_difference(_heading, atan2(player.position.x - position.x, player.position.z - position.z))
		visual.turn = clampf(off, -1.5, 1.5) if near < 14.0 else 0.0
	position.y = lerpf(position.y, y, 1.0 - exp(-delta * 14.0)) if kind != "owl" else y
	rotation.y = _heading
	visual.fly = fly
	visual.speed = _v
	visual.graze = 1.0 if _v < 0.05 and kind in ["deer", "hare", "bird", "hedgehog", "squirrel", "wildhorse", "wildgoose", "flamingo", "ibex", "reindeer", "whitehorse", "pinto", "rainrabbit"] and near > fear + 2.0 and int(_t * 0.2) % 3 > 0 else 0.0
	if _v < 0.05 and near < 9.0 and kind != "owl":
		visual.turn = clampf(angle_difference(_heading, atan2(player.position.x - position.x, player.position.z - position.z)), -0.7, 0.7)
	elif kind != "owl":
		visual.turn = 0.0
	if mount != null:
		mount.speed = _v
		mount.graze = visual.graze
		mount.turn = visual.turn


## A rare animal close enough to be offered something.
func can_lure() -> bool:
	return visible and Critters.RARE.has(kind) and Game.nature.has(kind) and Game.tame.get(kind, 0) < 3 and Game.tame_day.get(kind, -1) != Game.day and _scared <= 0.0 and player.global_position.distance_to(global_position) < 5.0


func can_note() -> bool:
	return visible and not Game.nature.has(kind) and _scared <= 0.0 and player.global_position.distance_to(global_position) < WAYS[kind].see
