class_name Player
extends Node3D
## The player's person, on foot or on horseback.

signal dismounted(horse: Horse)

var person: Person
var horse: Horse
var locked := true
var velocity := 0.0
var camera_yaw := 0.0
var ridden_m := 0.0

var _heading := PI
var _tick := 0.0


func _ready() -> void:
	person = Person.new()
	add_child(person)
	person.dress({"skin": Color("e8b48c"), "shirt": Color("5a93ad"), "vest": Color("8a5a36"), "pants": Color("55607a"), "hair": Color("6b4128"),
		"hat": Color("e0ba70"), "band": Color("e8734f"), "style": "Long", "wear": "hat"})
	person.step = func() -> void: Sfx.play("step_grass", 0.0, 0.14)


func wear_outfit() -> void:
	person.dress(Game.clothes())


## Where the person looks, flat on the ground.
func facing() -> Vector3:
	return Vector3(sin(_heading), 0, cos(_heading))


func face(at: Vector3) -> void:
	_heading = atan2(at.x - position.x, at.z - position.z)


func mount(h: Horse) -> void:
	horse = h
	h.ridden = true
	h.visual.graze = 0.0
	h.visual.saddle(true)
	_heading = h.heading()
	position = h.position
	remove_child(person)
	h.visual.seat.add_child(person)
	person.position = Vector3(0, -person.seat_drop(), 0)
	person.rotation = Vector3.ZERO
	person.pose = Person.Pose.RIDE
	person.snap()
	velocity = 0.0
	ridden_m = 0.0


func dismount() -> void:
	if horse == null:
		return
	var h := horse
	horse = null
	h.ridden = false
	h.velocity = 0.0
	h.visual.speed = 0.0
	h.visual.effort = 0.0
	h.visual.saddle(false)
	h.visual.seat.remove_child(person)
	add_child(person)
	person.position = Vector3.ZERO
	person.rotation = Vector3.ZERO
	person.pose = Person.Pose.STAND
	person.snap()
	var left := Vector3(cos(h.heading()), 0, -sin(h.heading()))
	position = Land.slide(h.position, h.position + left * 1.25, 0.35)
	velocity = 0.0
	dismounted.emit(h)


func _process(delta: float) -> void:
	var input := Vector2.ZERO
	if not locked:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var fast := not locked and Input.is_action_pressed("sprint")
	var dir := Vector3(input.x, 0, input.y).rotated(Vector3.UP, camera_yaw)
	var strength := minf(input.length(), 1.0)
	if horse == null:
		var want := strength * (7.6 if fast else 4.6)
		velocity = move_toward(velocity, want, delta * 18.0)
		if strength > 0.1:
			_heading = lerp_angle(_heading, atan2(dir.x, dir.z), 1.0 - exp(-delta * 12.0))
		person.rotation.y = _heading
		if velocity > 0.05:
			var before := position
			position = Land.slide(position, position + Vector3(sin(_heading), 0, cos(_heading)) * velocity * delta, 0.35)
			person.speed = before.distance_to(position) / maxf(delta, 0.001)
		else:
			position.y = Land.floor_at(position.x, position.z)
			person.speed = 0.0
		return
	# riding: the horse turns in an arc, wider the faster it goes
	var tired: bool = horse.data.needs.energy < 8.0
	var top: float = (12.5 + 3.0 * horse.data.cur.speed / 100.0) if fast and not tired else 6.2
	var goal: float = strength * top
	velocity = move_toward(velocity, goal, delta * (4.2 if goal > velocity else 7.5))
	if strength > 0.1:
		var want_a := atan2(dir.x, dir.z)
		var off := angle_difference(_heading, want_a)
		var rate := lerpf(3.4, 1.9, clampf(velocity / 10.0, 0.0, 1.0))
		_heading = rotate_toward(_heading, want_a, rate * delta)
		horse.visual.turn = clampf(off, -0.7, 0.7)
		if absf(off) > 1.2:
			velocity = move_toward(velocity, minf(velocity, 2.5), delta * 8.0)
	else:
		horse.visual.turn = 0.0
	var old := horse.position
	var fwd := Vector3(sin(_heading), 0, cos(_heading))
	if velocity > 0.05:
		horse.position = Land.slide(old, old + fwd * velocity * delta, 0.8)
	else:
		horse.position.y = Land.floor_at(old.x, old.z)
	var moved := old.distance_to(horse.position)
	if velocity > 1.0 and moved < velocity * delta * 0.25:
		velocity *= 0.9
	horse.set_heading(_heading)
	# the body follows the slope
	var a := Land.floor_at(horse.position.x + fwd.x, horse.position.z + fwd.z)
	var b := Land.floor_at(horse.position.x - fwd.x, horse.position.z - fwd.z)
	horse.visual.rotation.x = lerpf(horse.visual.rotation.x, -atan2(a - b, 2.0) * 0.8, 1.0 - exp(-delta * 8.0))
	horse.visual.speed = velocity
	person.gallop = clampf((velocity - 6.0) / 6.0, 0.0, 1.0) * 0.75
	position = horse.position
	ridden_m += moved
	_tick += moved
	if _tick > 60.0:
		_tick = 0.0
		# every ride trains a little and deepens trust
		Game.train(horse.data, "stamina" if velocity < 7.0 else ["speed", "stamina", "accel"].pick_random(), 0.16)
		Game.tire(horse.data, 0.9 if velocity < 7.0 else 2.0)
		horse.data.trust = minf(horse.data.trust + 0.4, 100.0)
		horse.data.needs.mood = minf(horse.data.needs.mood + 1.0, 100.0)
		Game.changed.emit()
