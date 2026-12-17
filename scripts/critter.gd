class_name Critter
extends Node3D
## One of the player's animals in the world. Grazes in the pasture, swims in the pond, or keeps the player company.

var data: Dictionary
var visual := CritterVisual.new()
var player: Player
var busy := 0.0
var away := 0.0              # seconds it is on an errand in the air

var _goal := Vector3.ZERO
var _wait := randf_range(0.5, 5.0)
var _mode := "rest"           # rest, graze, walk
var _heading := randf() * TAU
var _v := 0.0
var _call := randf_range(8.0, 40.0)
var _bubble: Sprite3D


func setup(d: Dictionary) -> void:
	data = d
	add_child(visual)
	refresh()
	position = _spot()
	position.y = _height()
	rotation.y = _heading


func refresh() -> void:
	visual.show_kind(data.kind, Critters.look_of(data.kind, data.genes), Game.critter_grown(data), data.seed)
	_show_bubble()


func home() -> String:
	return Critters.KINDS[data.kind].home


func _spot() -> Vector3:
	match home():
		"pond":
			var a := randf() * TAU
			var r := sqrt(randf()) * (Land.POND_R + 1.5)
			return Vector3(Land.POND.x + cos(a) * r, 0, Land.POND.y + sin(a) * r)
		"yard":
			return Vector3(randf_range(-42.0, -27.0), 0, randf_range(-5.5, 4.5))
	var p := Land.PASTURE.grow(-1.6)
	return Vector3(randf_range(p.position.x, p.end.x), 0, randf_range(p.position.y, p.end.y))


func _height() -> float:
	var y := Land.floor_at(position.x, position.z)
	if home() == "pond":
		visual.swim = y < Land.WATER - 0.08
		return maxf(y, Land.WATER - 0.085)
	return y


func _process(delta: float) -> void:
	if away > 0.0:
		away -= delta
		if away <= 0.0:
			visual.fly = 0.0
		return
	if visual.fly > 0.0 and data.kind != "parrot":
		visual.fly = 0.0
	busy = maxf(busy - delta, 0.0)
	_wait -= delta
	var want := 0.0
	var base: float = Critters.KINDS[data.kind].speed * (1.0 if Game.critter_grown(data) else 1.35)
	var near := INF
	if player != null and player.visible:
		near = player.global_position.distance_to(global_position)
	if busy > 0.0:
		visual.turn = 0.0
	elif data.kind == "dog" and near < 40.0 and near > 2.6 and player.horse == null and data.trust > 15.0:
		# the dog stays at your side
		_mode = "walk"
		_goal = player.global_position
		want = clampf((near - 1.8) * 1.3, 0.6, 6.2)
	elif data.trust > 55.0 and near < 6.0 and near > 1.8 and home() != "pond" and player.horse == null:
		_mode = "walk"
		_goal = player.global_position
		want = base * 1.3
	elif near < 2.6 and home() != "pond":
		_mode = "rest"
		_look(player.global_position, delta)
		_wait = maxf(_wait, 0.6)
	elif _mode == "walk":
		if Vector2(_goal.x - position.x, _goal.z - position.z).length() < 0.35 or _wait < 0.0:
			_settle()
		else:
			want = base
	elif _wait < 0.0:
		_mode = "walk"
		_goal = _spot()
		if data.kind == "cat":
			_goal = Vector3(randf_range(-43.0, -33.0), 0, randf_range(-7.5, 2.0))
		# short ways look more natural than long marches
		var way := _goal - position
		way.y = 0.0
		if way.length() > 7.0:
			_goal = position + way.normalized() * 7.0
		_wait = 14.0
	_v = move_toward(_v, want, delta * 6.0)
	if _v > 0.04:
		_look(_goal, delta)
		var to := position + Vector3(sin(_heading), 0, cos(_heading)) * _v * delta
		var before := position
		if home() == "pond":
			position = to
			if Vector2(to.x, to.z).distance_to(Land.POND) > Land.POND_R + 2.2:
				position = before
				_mode = "rest"
				_wait = 0.1
		else:
			position = Land.slide(position, to, 0.22 * Critters.KINDS[data.kind].get("wide", 1.0) + (0.25 if data.kind in ["cow", "donkey", "alpaca", "sheep", "pig"] else 0.0))
			if home() == "pasture":
				var r := Land.PASTURE.grow(-0.7)
				position.x = clampf(position.x, r.position.x, r.end.x)
				position.z = clampf(position.z, r.position.y, r.end.y)
			if before.distance_to(position) < _v * delta * 0.3:
				_wait = minf(_wait, 0.4)
	position.y = lerpf(position.y, _height(), 1.0 - exp(-delta * 14.0))
	rotation.y = _heading
	visual.speed = _v
	visual.graze = 1.0 if _mode == "graze" and busy <= 0.0 else (visual.graze if busy > 0.0 else 0.0)
	visual.sit = 1.0 if _mode == "rest" and data.kind in ["dog", "cat", "fox", "redpanda"] and _v < 0.05 else 0.0
	if near < 14.0:
		_call -= delta
		if _call < 0.0:
			_call = randf_range(14.0, 46.0)
			Sfx.play(data.kind, -14.0 + 8.0 * (1.0 - near / 14.0), 0.09)
			visual.nod = 0.6


func _settle() -> void:
	_mode = "graze" if data.kind not in ["dog", "cat", "falcon"] and not visual.swim and randf() < 0.7 else "rest"
	_wait = randf_range(3.0, 11.0)


func _look(at: Vector3, delta: float) -> void:
	var want := atan2(at.x - position.x, at.z - position.z)
	var off := angle_difference(_heading, want)
	_heading = rotate_toward(_heading, want, delta * (3.2 if _v > 0.05 or absf(off) > 0.9 else 0.0))
	visual.turn = clampf(off, -0.7, 0.7)


## A small picture over the head when something can be collected.
func _show_bubble() -> void:
	var ready := Game.ready_to_give(data)
	if _bubble == null:
		if not ready:
			return
		_bubble = Sprite3D.new()
		_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_bubble.pixel_size = 0.0062
		_bubble.no_depth_test = false
		_bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_bubble)
	_bubble.visible = ready
	if ready:
		var item: String = Critters.KINDS[data.kind].gives
		_bubble.texture = WasdUi.icon(Critters.ITEMS[item][1], Critters.tint(item), 56, false, true)
		var tall: float = Critters.TALL.get(data.kind, 1.1) + 0.12
		_bubble.position.y = tall + 0.18
