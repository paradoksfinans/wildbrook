class_name Horse
extends Node3D
## One of the player's horses in the world: grazes and strolls in the paddock, comes to friends, carries its rider.

var data: Dictionary
var visual: HorseVisual
var ridden := false
var busy := 0.0              # seconds it stands still, as while being brushed
var velocity := 0.0
var mother: Horse
var herd: Array[Horse] = []
var player: Node3D
var range_ := Land.PADDOCK   # the meadow it lives on

var _goal := Vector3.ZERO
var _wait := 0.0
var _grazing := false
var _heading := 0.0


func setup(h: Dictionary, at: Vector3) -> void:
	data = h
	visual = HorseVisual.new()
	add_child(visual)
	visual.show_horse(h, Game.grown(h))
	position = at
	_heading = randf() * TAU
	rotation.y = _heading
	_wait = randf_range(1.0, 6.0)
	_grazing = randf() < 0.7
	visual.hoof = func() -> void:
		if ridden:
			var worn := Land.worn(global_position.x, global_position.z)
			Sfx.play("hoof_dirt" if worn.r + worn.g > 0.5 or Land.on_bridge(global_position.x, global_position.z) else "hoof_grass", -2.0)


func refresh() -> void:
	visual.show_horse(data, Game.grown(data))
	visual.saddle(ridden)


func in_paddock() -> bool:
	return range_.grow(1.0).has_point(Vector2(position.x, position.z))


func go_home() -> void:
	var r := range_.grow(-4.0)
	position = Vector3(randf_range(r.position.x, r.end.x), 0, randf_range(r.position.y, r.end.y))
	position.y = Land.ground(position.x, position.z)


var _play := 0.0             # seconds of a happy gallop left
var _buddy: Horse
var _greeted := 0.0
var _call := randf_range(20.0, 60.0)
var _visited := 0.0          # seconds before it comes to the player again
var _close := false          # it is on its way to the player or stands with them
var _with := 0.0             # seconds it has stood with the player


func _greeters() -> int:
	return herd.filter(func(o: Horse) -> bool: return o != self and is_instance_valid(o) and o._close).size()


func _process(delta: float) -> void:
	if ridden:
		return
	busy = maxf(busy - delta, 0.0)
	_greeted = maxf(_greeted - delta, 0.0)
	visual.rear = 0.0
	var target_speed := 0.0
	var rest := 0.0
	if busy <= 0.0 and in_paddock():
		_wait -= delta
		_play = maxf(_play - delta, 0.0)
		var near: float = player.global_position.distance_to(global_position) if player != null and player.visible else INF
		var inside := player != null and range_.has_point(Vector2(player.position.x, player.position.z))
		var likes: bool = data.character == "Anhänglich" or data.trust > 45.0
		var night := Game.hour > 21.5 or Game.hour < 5.5
		if near > 20.0:
			_visited = 0.0
		_visited = maxf(_visited - delta, 0.0)
		var was_close := _close
		_close = false
		if not was_close:
			_with = 0.0
		if mother != null and is_instance_valid(mother) and mother.global_position.distance_to(global_position) > 4.5 and _play <= 0.0:
			_goal = mother.global_position
			_grazing = false
			target_speed = 2.2
		elif near < 13.0 and likes and not night and _visited <= 0.0 and (was_close or _greeters() < 2):
			# a friend is here: come over, at the fence too, say hello and then go back to grazing; two at a time
			_close = true
			_grazing = false
			_play = 0.0
			var r := range_.grow(-1.1)
			var at := player.global_position
			_goal = Vector3(clampf(at.x, r.position.x, r.end.x), 0, clampf(at.z, r.position.y, r.end.y))
			if not inside:
				# side by side along the fence, each with its own place
				var place := herd.find(self)
				var aside := ceilf(place * 0.5) * (2.3 if place % 2 == 1 else -2.3)
				if absf(at.z - _goal.z) > absf(at.x - _goal.x):
					_goal.x = clampf(_goal.x + aside, r.position.x, r.end.x)
				else:
					_goal.z = clampf(_goal.z + aside, r.position.y, r.end.y)
			var d := Vector2(_goal.x - position.x, _goal.z - position.z).length()
			if d > (2.5 if inside else 0.8):
				target_speed = 1.6 if d < 5.0 or data.trust < 70.0 else 3.6
			else:
				_face(at, delta)
				visual.nod = maxf(visual.nod, 0.25)
				if _greeted <= 0.0:
					_greeted = 45.0
					Sfx.play("snort" if randf() < 0.6 else "neigh", -6.0)
					visual.nod = 1.0
				_with += delta if inside else 0.0
				if _with > 6.0:
					# said hello: off to graze a few steps away, and leave room for caring for another
					_with = 0.0
					_close = false
					_visited = randf_range(70.0, 130.0)
					var r2 := range_.grow(-2.6)
					var away := Vector2(position.x - at.x, position.z - at.z).normalized() * randf_range(7.0, 11.0)
					_goal = Vector3(clampf(position.x + away.x, r2.position.x, r2.end.x), 0, clampf(position.z + away.y, r2.position.y, r2.end.y))
					_wait = 30.0
		elif night and near > 5.0:
			_grazing = false
			_wait = 2.0
			rest = 1.0 if fmod(float(data.id) * 0.37 + Game.hour * 0.4, 1.0) < 0.7 else 0.0
		elif _play > 0.0:
			# a round of galloping just for fun, along the fence
			var c := range_.get_center()
			var a := atan2(position.z - c.y, position.x - c.x) + 0.7
			_goal = Vector3(c.x + cos(a) * (range_.size.x * 0.5 - 5.0), 0, c.y + sin(a) * (range_.size.y * 0.5 - 4.5))
			target_speed = 8.2 if Game.grown(data) else 6.4
			if _play < 1.1:
				target_speed = 0.0
				visual.rear = 1.0 if _play > 0.2 else 0.0
		elif _buddy != null and is_instance_valid(_buddy):
			_goal = _buddy.position + Vector3(1.5, 0, 0.2)
			if Vector2(_goal.x - position.x, _goal.z - position.z).length() > 0.8 and _wait > 0.0:
				target_speed = 1.4
			else:
				# nose to nose for a while
				_face(_buddy.position, delta)
				visual.nod = 0.35
				_buddy = null
				_wait = randf_range(3.0, 7.0)
		elif _wait <= 0.0:
			var happy: float = data.needs.mood * 0.5 + data.needs.energy * 0.5
			if randf() < (0.16 if data.character == "Verspielt" or not Game.grown(data) else 0.07) and happy > 55.0:
				_play = randf_range(6.0, 11.0)
				_grazing = false
				for o: Node in get_parent().get_children():
					if o is Horse and o != self and not (o as Horse).ridden and randf() < 0.45:
						(o as Horse)._play = _play - randf_range(0.0, 1.5)
						(o as Horse)._grazing = false
			elif randf() < (0.35 if data.character == "Sozial" else 0.14):
				var others := get_parent().get_children().filter(func(o: Node) -> bool: return o is Horse and o != self and not (o as Horse).ridden and (o as Horse).in_paddock())
				_grazing = false
				if not others.is_empty():
					_buddy = others.pick_random()
					_wait = 20.0
			elif _grazing or randf() < 0.45:
				var r := range_.grow(-2.6)
				_goal = Vector3(randf_range(r.position.x, r.end.x), 0, randf_range(r.position.y, r.end.y))
				_grazing = false
				_wait = 30.0
			else:
				_grazing = true
				_wait = randf_range(5.0, 14.0)
		if not _grazing and _wait > 14.0 and _play <= 0.0 and _buddy == null and target_speed == 0.0 and rest == 0.0:
			if Vector2(_goal.x - position.x, _goal.z - position.z).length() < 1.2:
				_wait = randf_range(4.0, 12.0)
				_grazing = randf() < 0.75
			else:
				target_speed = 1.25
		if near < 22.0 and not night:
			_call -= delta
			if _call < 0.0:
				_call = randf_range(30.0, 80.0)
				Sfx.play(["snort", "snort", "neigh"].pick_random(), -12.0)
	visual.rest = rest
	velocity = move_toward(velocity, target_speed, delta * (4.5 if _play > 0.0 else 2.5))
	if velocity > 0.05:
		_face(_goal, delta)
		var fwd := Vector3(sin(_heading), 0, cos(_heading))
		var before := position
		position = Land.slide(position, position + fwd * velocity * delta, 0.7)
		if before.distance_to(position) < velocity * delta * 0.3:
			_wait = minf(_wait, 0.5)
	# horses keep a body's width from one another
	for o: Horse in herd:
		if o != self and is_instance_valid(o) and not o.ridden:
			var off := position - o.position
			off.y = 0.0
			var gap := off.length()
			if gap < 1.9 and gap > 0.01 and in_paddock():
				position = Land.slide(position, position + off / gap * (1.9 - gap) * minf(delta * 2.0, 0.5), 0.7)
	rotation.y = _heading
	visual.speed = velocity
	visual.graze = 1.0 if _grazing and busy <= 0.0 else (visual.graze if busy > 0.0 else 0.0)

func _face(at: Vector3, delta: float) -> void:
	var want := atan2(at.x - position.x, at.z - position.z)
	_heading = rotate_toward(_heading, want, delta * 2.0)
	visual.turn = clampf(angle_difference(_heading, want), -0.6, 0.6)


func set_heading(a: float) -> void:
	_heading = a
	rotation.y = a


func heading() -> float:
	return _heading
