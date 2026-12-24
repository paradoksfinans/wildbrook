class_name Yard
extends Node3D
## The farm as the player builds it: placing, turning, moving and taking away buildings and decoration,
## and the workshops at work.

const EYE_FAR := 21.0

var world: World
var menus := OfficeMenus.new()
var placed: Array = []           # {"d": saved entry, "n": model, "box", "thing", "mark", "light"}

var _state := ""                 # "", "place", "pick"
var _id := ""
var _ghost: Node3D
var _turn := 0.0
var _moved := {}                 # entry that is being moved
var _ok := false
var _at := Vector2.ZERO
var _eye := Vector3.ZERO
var _tint: StandardMaterial3D
var _over := {}                  # what the mouse points at in "pick"
var _rest := 0.0
var _told := {}
var _look_up := 0
var _mouse := Vector2(640, 360)


func setup(w: World) -> void:
	world = w
	menus.world = w
	menus.life = w.life
	menus.realm = w.realm
	menus.yard = self
	add_child(menus)
	_tint = StandardMaterial3D.new()
	_tint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_tint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	w.look.night_changed.connect(func(on: bool) -> void:
		for p: Dictionary in placed:
			if p.light != null:
				p.light.visible = on)


## Sets up everything the saved game has on the farm.
func refresh() -> void:
	while not placed.is_empty():
		_take_down(placed[0])
	for d: Dictionary in Game.built:
		if Craft.BUILDS.has(d.id):
			_set_up(d)


func _set_up(d: Dictionary, pop := false) -> void:
	var b: Array = Craft.BUILDS[d.id]
	var n := world.scenery.place(d.id, d.x, d.z, d.turn)
	var e := {"d": d, "n": n, "box": [], "thing": {}, "mark": null, "light": null}
	if b[4] > 0.0:
		e.box = Land.add_box(d.x, d.z, b[4], b[5], deg_to_rad(d.turn))
	var blades := n.find_child("Blades", true, false) as Node3D
	if blades != null:
		world.scenery.mills.append(blades)
		e["blades"] = blades
	if d.id in ["lantern", "xmastree"]:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.78, 0.5)
		l.light_energy = 1.8
		l.omni_range = 7.5
		l.position = Vector3(0, 1.8, 0)
		l.visible = world.look.is_night()
		n.add_child(l)
		e.light = l
	if not d.id in ["tulips", "lavender", "sunflower", "flowerbed", "flowerpot", "palm", "minifountain"]:
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			world.life.add_roof(m)
	if b[1] == "work":
		var front := Vector3(d.x + sin(deg_to_rad(d.turn)) * b[5] * 0.5, 0, d.z + cos(deg_to_rad(d.turn)) * b[5] * 0.5)
		world._thing(front, 2.9, b[0], menus.use.bind(d.id))
		e.thing = world._things[-1]
		var s := Sprite3D.new()
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.pixel_size = 0.011
		s.no_depth_test = true
		s.visible = false
		add_child(s)
		s.position = Vector3(d.x, Land.ground(d.x, d.z) + 5.2, d.z)
		e.mark = s
	placed.append(e)
	if pop:
		var full := n.scale
		n.scale = full * 0.3
		create_tween().tween_property(n, "scale", full, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _take_down(e: Dictionary) -> void:
	if not e.box.is_empty():
		Land.remove_box(e.box)
	if not e.thing.is_empty():
		world._things.erase(e.thing)
	if e.mark != null:
		e.mark.queue_free()
	if e.has("blades"):
		world.scenery.mills.erase(e.blades)
	for m: MeshInstance3D in e.n.find_children("*", "MeshInstance3D", true, false):
		world.life.drop_roof(m)
	e.n.queue_free()
	for k in placed.size():
		if is_same(placed[k], e):
			placed.remove_at(k)
			break


# --- build mode ----------------------------------------------------------------------

func open() -> void:
	if world.player.horse != null:
		WasdUi.toast("Steig erst ab, dann kannst du bauen.", {"icon": "info"})
		return
	menus.catalog("work")


## How many of a kind may stand on the farm.
static func most(id: String) -> int:
	return {"beehive": 4, "jump": 3, "perch": 1}.get(id, 1 if Craft.BUILDS[id][1] == "work" else 40)


func begin(id: String, moved := {}) -> void:
	_id = id
	_moved = moved
	if _state == "":
		_enter()
	_state = "place"
	if _ghost != null:
		_ghost.queue_free()
	_ghost = (load("res://models/%s.glb" % id) as PackedScene).instantiate()
	add_child(_ghost)
	for m: MeshInstance3D in _ghost.find_children("*", "MeshInstance3D", true, false):
		m.material_overlay = _tint
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not moved.is_empty():
		_turn = moved.d.turn
		moved.n.visible = false
		if not moved.box.is_empty():
			Land.remove_box(moved.box)
	WasdUi.hints([["Maus", "Platz suchen"], ["Klick", "Aufstellen"], ["R", "Drehen"], ["WASD", "Umsehen"], ["Esc", "Zurück"]])


func begin_pick() -> void:
	if _state == "":
		_enter()
	_state = "pick"
	WasdUi.hints([["Klick", "Umstellen"], ["X", "Abbauen"], ["WASD", "Umsehen"], ["Esc", "Zurück"]])


func _enter() -> void:
	world._mode = "build"
	world.player.locked = true
	world.look.day_minutes = 0.0
	WasdUi.prompt()
	var y := Craft.YARD.grow(-8.0)
	_eye = Vector3(clampf(world.player.position.x, y.position.x, y.end.x), 0, clampf(world.player.position.z + 4.0, y.position.y, y.end.y))


func leave() -> void:
	_state = ""
	_drop_ghost()
	_hover({})
	world._mode = "play"
	world.player.locked = false
	world.look.day_minutes = World.DAY_MINUTES
	WasdUi.prompt()
	world._keys()
	world.camera.position = world.player.position + Vector3(0, 60, 0)
	Game.save()


func _drop_ghost() -> void:
	if _ghost != null:
		_ghost.queue_free()
		_ghost = null
	if not _moved.is_empty():
		_moved.n.visible = true
		if not _moved.box.is_empty():
			var b: Array = Craft.BUILDS[_moved.d.id]
			_moved.box = Land.add_box(_moved.d.x, _moved.d.z, b[4], b[5], deg_to_rad(_moved.d.turn))
		_moved = {}


## Is there room for it? Returns what is in the way, or nothing.
func block(id: String, at: Vector2, turn: float) -> String:
	var b: Array = Craft.BUILDS[id]
	var half := Vector2(maxf(b[4], 0.5), maxf(b[5], 0.5)) * 0.5
	var big := half.x > 1.6
	var steps := 5 if big else 3
	var a := deg_to_rad(turn)
	var low := 99.0
	var high := -99.0
	for i in steps:
		for j in steps:
			var q := Vector2(lerpf(-half.x, half.x, i / (steps - 1.0)), lerpf(-half.y, half.y, j / (steps - 1.0)))
			var p := at + Vector2(q.x * cos(a) + q.y * sin(a), -q.x * sin(a) + q.y * cos(a))
			if not Craft.YARD.has_point(p):
				return "Das liegt außerhalb deines Hofs."
			if p.distance_to(Land.POND) < Land.POND_R + 1.0 or absf(p.x - Land.brook_x(p.y)) < 4.6:
				return "Hier ist es zu nass."
			for r: Rect2 in [Land.PADDOCK.grow(0.3), Land.PASTURE.grow(0.3), Land.FIELD.grow(0.3)]:
				if r.has_point(p):
					return "Koppel, Weide und Feld bleiben frei."
			var y := Land.ground(p.x, p.y)
			low = minf(low, y)
			high = maxf(high, y)
			var cell := Vector2i(floori(p.x / Land.HASH), floori(p.y / Land.HASH))
			for c: Vector3 in Land._near_circles.get(cell, []):
				if p.distance_to(Vector2(c.x, c.y)) < c.z + 0.1:
					return "Hier steht schon etwas."
			for o: Array in Land._near_boxes.get(cell, []):
				var k: Vector2 = (o[0] as Transform2D) * p
				if absf(k.x) < o[1].x + 0.05 and absf(k.y) < o[1].y + 0.05:
					return "Hier steht schon etwas."
	if high - low > (0.8 if big else 0.6):
		return "Hier ist es zu steil."
	for e: Dictionary in placed:
		if not is_same(e, _moved) and at.distance_to(Vector2(e.d.x, e.d.z)) < 0.4:
			return "Hier steht schon etwas."
	if half.x > 0.3:
		for t: Dictionary in world._things:
			if not _moved.is_empty() and is_same(t, _moved.thing):
				continue
			var w: Vector3 = t.at if t.at is Vector3 else (t.at as Node3D).position
			if at.distance_to(Vector2(w.x, w.z)) < half.length() * 0.8 + 0.8:
				return "Hier muss der Weg frei bleiben."
	return ""


func _spot() -> Vector2:
	var cam := world.camera
	var m := _mouse
	var from := cam.project_ray_origin(m)
	var dir := cam.project_ray_normal(m)
	if dir.y > -0.05:
		return _at
	var y := 0.0
	var p := from
	for i in 5:
		p = from + dir * ((y - from.y) / dir.y)
		y = Land.ground(p.x, p.z)
	return Vector2(p.x, p.z)


func _confirm() -> void:
	if not _ok:
		Sfx.play("miss")
		return
	var b: Array = Craft.BUILDS[_id]
	if not _moved.is_empty():
		var d: Dictionary = _moved.d
		var old := _moved
		_moved = {}
		old.box = []
		_take_down(old)
		d.x = _at.x
		d.z = _at.y
		d.turn = _turn
		_set_up(d, true)
		Sfx.play("build")
		_drop_ghost()
		Game.save()
		begin_pick()
		return
	if Game.count("wood") < b[3] or not Game.pay(b[2], "Ausbau"):
		Sfx.play("miss")
		return
	Game.add_item("wood", -b[3])
	var d := {"id": _id, "x": _at.x, "z": _at.y, "turn": _turn}
	Game.built.append(d)
	_set_up(d, true)
	Sfx.play("build")
	WasdUi.pop(b[0], Vector3(_at.x, Land.ground(_at.x, _at.y) + 2.0, _at.y), Color("fff0c0"))
	Game.stat("built")
	Game.tick_goal("build")
	Game.save()
	if b[1] == "work" or Game.built_count(_id) >= most(_id) or Game.coins < b[2] or Game.count("wood") < b[3]:
		if b[1] == "work":
			WasdUi.toast(b[6], {"icon": "house", "tone": "good", "seconds": 6.0})
			leave()
		else:
			_drop_ghost()
			_state = "idle"
			menus.catalog(b[1])


func _remove(e: Dictionary) -> void:
	var b: Array = Craft.BUILDS[e.d.id]
	_hover({})
	var job: Dictionary = Game.works.get(e.d.id, {})
	if not job.is_empty():
		Game.add_item(job.what, job.n)        # what was in the making is not lost
		Game.works.erase(e.d.id)
	Game.earn(roundi(b[2] * 0.7), "Ausbau")
	Game.add_item("wood", b[3] / 2)
	for k in Game.built.size():
		if is_same(Game.built[k], e.d):
			Game.built.remove_at(k)
			break
	Sfx.play("chop")
	WasdUi.toast("%s abgebaut: +%d Münzen" % [b[0], roundi(b[2] * 0.7)], {"icon": "coins"})
	_take_down(e)
	Game.save()


func _hover(e: Dictionary) -> void:
	if not _over.is_empty() and is_instance_valid(_over.n):
		for m: MeshInstance3D in _over.n.find_children("*", "MeshInstance3D", true, false):
			m.material_overlay = world.life.cap_of(m)
	_over = e
	if not e.is_empty():
		_tint.albedo_color = Color(1.0, 0.85, 0.3, 0.4)
		for m: MeshInstance3D in e.n.find_children("*", "MeshInstance3D", true, false):
			m.material_overlay = _tint


func _input(e: InputEvent) -> void:
	if e is InputEventMouse and not Touch.on:
		_mouse = e.position
	if not _state in ["place", "pick"]:
		return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		var tab: String = Craft.BUILDS[_id][1] if _id != "" else "work"
		_drop_ghost()
		_hover({})
		_state = "idle"
		menus.catalog(tab)


func _unhandled_input(e: InputEvent) -> void:
	if world == null:
		return
	if _state == "" and world._mode == "play" and not world.player.locked and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_H:
		get_viewport().set_input_as_handled()
		open()
		return
	if not _state in ["place", "pick"]:
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not Touch.on:
		get_viewport().set_input_as_handled()
		tapped()
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_R and _state == "place":
			_turn = fmod(_turn + (15.0 if not e.shift_pressed else 345.0), 360.0)
			Sfx.play("pick", -8.0)
		elif e.keycode == KEY_X and _state == "pick" and not _over.is_empty():
			_remove(_over)


## A click, or the round button on a phone: puts the thing down, or picks up the one that is pointed at.
func tapped() -> void:
	if _state == "place":
		_confirm()
	elif _state == "pick" and not _over.is_empty():
		var o := _over
		_hover({})
		begin(o.d.id, o)


func _process(delta: float) -> void:
	if world == null:
		return
	if world._mode == "play":
		_rest -= delta
		if _rest < 0.0:
			_rest = 0.5
			_watch()
			_look_up += 1
			if _look_up % 6 == 0:
				Badges.check()
		return
	if _state == "":
		return
	if _state != "idle":
		var move := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		_eye += Vector3(move.x, 0, move.y) * delta * 16.0
		var y := Craft.YARD.grow(-3.0)
		_eye.x = clampf(_eye.x, y.position.x, y.end.x)
		_eye.z = clampf(_eye.z, y.position.y, y.end.y)
	var cam := world.camera
	cam.h_offset = 0.0
	cam.fov = 42.0
	var want := _eye + Vector3(0, EYE_FAR * 0.83, EYE_FAR * 0.56)
	cam.position = cam.position.lerp(want, 1.0 - exp(-delta * 7.0))
	cam.look_at(cam.position - Vector3(0, 0.83, 0.56))
	if _state == "place" and _ghost != null:
		_at = (_spot() * 4.0).round() / 4.0
		var no := block(_id, _at, _turn)
		_ok = no == ""
		_ghost.position = Vector3(_at.x, Land.ground(_at.x, _at.y) + 0.03, _at.y)
		_ghost.rotation.y = lerp_angle(_ghost.rotation.y, deg_to_rad(_turn), 1.0 - exp(-delta * 18.0))
		_tint.albedo_color = Color(0.35, 0.95, 0.4, 0.38) if _ok else Color(1.0, 0.3, 0.25, 0.45)
		WasdUi.prompt("" if not _ok or Touch.on else "Klick", no if not _ok else "%s hier aufstellen" % Craft.title(_id))
	elif _state == "pick":
		var p := _spot()
		var best := {}
		var best_d := 2.6
		for e: Dictionary in placed:
			var d: float = p.distance_to(Vector2(e.d.x, e.d.z)) - Craft.BUILDS[e.d.id][4] * 0.4
			if d < best_d:
				best_d = d
				best = e
		if not is_same(best, _over):
			_hover(best)
		WasdUi.prompt("" if best.is_empty() or Touch.on else "Klick", "Zeig auf etwas, das du gebaut hast" if best.is_empty() else Craft.title(best.d.id) + " umstellen")


# --- workshops ---------------------------------------------------------------------------

func ready(id: String) -> bool:
	return Game.works.has(id) and Game.works[id].ready <= Game.now_hours()


## Shows over each workshop what waits there.
func _watch() -> void:
	for e: Dictionary in placed:
		if e.mark == null:
			continue
		var up := ready(e.d.id)
		var icon := ""
		if up:
			icon = Critters.ITEMS[Game.works[e.d.id].what][1]
			if not _told.has(e.d.id):
				_told[e.d.id] = true
				WasdUi.toast("%s: %s fertig!" % [Craft.title(e.d.id), Critters.item_name(Game.works[e.d.id].what)], {"icon": icon, "tone": "good", "seconds": 5.0})
		else:
			_told.erase(e.d.id)
		if e.d.id == "greenhouse" and Game.greens.any(func(g: Dictionary) -> bool: return g.crop != "" and g.grown >= Critters.CROPS[g.crop].days):
			icon = "sprout"
		e.mark.visible = icon != "" and e.mark.position.distance_to(world.player.position) < 45.0
		if icon != "":
			if e.get("icon", "") != icon:
				e["icon"] = icon
				e.mark.texture = WasdUi.icon(icon, Color("ffcf4a"), 96, false, true)
			e.mark.position.y = Land.ground(e.d.x, e.d.z) + 5.2 + 0.12 * sin(Time.get_ticks_msec() * 0.003)