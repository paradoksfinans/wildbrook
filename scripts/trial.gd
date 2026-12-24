class_name Trial
## Sets up states for tests; only used with --test.


static func rich(w: World) -> void:
	Game.new_game()
	for b: Button in WasdUi.find_children("*", "Button", true, false):
		if b.text == "Neues Spiel":
			b.pressed.emit()
	await w.get_tree().create_timer(0.8).timeout
	for b: Button in WasdUi.find_children("*", "Button", true, false):
		if b.text == "Neu beginnen":
			b.pressed.emit()
	await w.get_tree().create_timer(0.6).timeout
	for b: Button in WasdUi.find_children("*", "Button", true, false):
		if b.text == "Bäuerin (weiblich)":
			b.pressed.emit()
	await w.get_tree().create_timer(2.0).timeout
	Game.choose_starter(Game.starters()[0], [])
	Game.tick_goal("start")
	Game.coins = 90000
	Game.items.wood = 400
	Game.league = 1
	Game.foals_born = 2
	for k: String in Critters.KINDS:
		var d := Game.make_critter(k, "w", Critters.roll(k))
		d.trust = 60.0
		Game.critters[d.id] = d
		Game.learn_color(d)
	Game.pasture = 3
	Game.critters_changed.emit()
	for i: String in ["bird", "frog", "deer", "fox"]:
		Game.nature[i] = 1
	for a: String in ["sunny", "lake", "silver", "frost", "arena", "ranch", "island"]:
		Game.open_area(a)
	w.player.locked = false
	w.look.hour = 11.0
	w._hud()
	w.realm.refresh()


## Plays a contest by itself so that a test can see its end. `skill` 1 hits everything, 0 nothing.
static func contest(w: World, d: String, skill := 1.0, event := {}) -> void:
	var c: Contests = w.contests
	Game.stats["seen_" + d] = 1
	for x: Dictionary in Game.critters.values():
		x.food = 90.0
	c.play(c._fit(d)[0], d, event)
	while w._mode != "race":
		await w.get_tree().process_frame
	var seen := -1
	while w._mode == "race":
		await w.get_tree().process_frame
		for b: Button in WasdUi.find_children("*", "Button", true, false):
			if b.text in ["Fertig", "Nächster Lauf"] and w.has_meta("finish"):
				b.pressed.emit()
		if not c._go:
			continue
		match c._mode:
			"course":
				if c._next < c._stations.size():
					var st: Dictionary = c._stations[c._next]
					var info: Array = Contests.STATIONS[st.id]
					var t: float = (st.s - info[4] * 0.5 - c._s) / maxf(c._v, 2.0)
					if info[1] == "sides":
						if t < 0.0:
							c._press("left" if c._last_side != "left" else "right")
					elif t < 0.08 and seen != c._next:
						seen = c._next
						if randf() < skill:
							c._press(info[1])
			"fly":
				if c._next < c._rings.size():
					var to: Vector3 = c._rings[c._next].p - c._at
					var turn := angle_difference(c._yaw, atan2(to.x, to.z))
					var up := atan2(to.y, Vector2(to.x, to.z).length()) / 0.62
					_axis("move_left", clampf(turn * 4.0, 0.0, 1.0))
					_axis("move_right", clampf(-turn * 4.0, 0.0, 1.0))
					_axis("move_forward", clampf(up, 0.0, 1.0))
					_axis("move_back", clampf(-up, 0.0, 1.0))
			"herd":
				# go behind the sheep that is furthest from the pen
				var dog := Vector2(c._at.x, c._at.z)
				var far := Vector2.ZERO
				var dist := -1.0
				for s: Dictionary in c._sheep:
					if not s["in"] and (s.p as Vector2).distance_to(Contests.GOAL) > dist:
						dist = (s.p as Vector2).distance_to(Contests.GOAL)
						far = s.p
				var away := (far - Contests.GOAL).normalized()
				var spot := far + away * 3.0
				var go := spot - dog
				if (dog - far).dot(away) < 0.5:
					var side := away.orthogonal()
					go = far + away * 4.5 + side * (5.5 if (dog - far).dot(side) > 0.0 else -5.5) - dog
				go = go.limit_length(1.0)
				_axis("move_left", maxf(-go.x, 0.0))
				_axis("move_right", maxf(go.x, 0.0))
				_axis("move_forward", maxf(-go.y, 0.0))
				_axis("move_back", maxf(go.y, 0.0))
	for a: String in ["move_left", "move_right", "move_forward", "move_back"]:
		Input.action_release(a)


static func _axis(a: String, v: float) -> void:
	if v > 0.05:
		Input.action_press(a, v)
	else:
		Input.action_release(a)


## Puts one of each building somewhere free on the farm.
static func build_all(w: World, kinds: Array) -> Array:
	var out: Array = []
	for id: String in Craft.BUILDS:
		if not Craft.BUILDS[id][1] in kinds or Game.built_count(id) > 0:
			continue
		var done := false
		for z in range(46, -54, -2):
			for x in range(-68, -10, 2):
				if not done and w.yard.block(id, Vector2(x, z), 0.0) == "":
					var d := {"id": id, "x": float(x), "z": float(z), "turn": 0.0}
					Game.built.append(d)
					w.yard._set_up(d)
					done = true
		if not done:
			out.append(id)
	return out


## Jumps to a day as if the nights before had passed.
static func to_day(w: World, day: int) -> void:
	while Game.day < day:
		Game.next_day(true)
	w.look.hour = 10.0
	w.life.season_now(true)


## A finger on the screen, for tests of the phone controls; places are in the 720 lines of the interface.
static func finger(i: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = at * (Engine.get_main_loop() as SceneTree).root.size.y / 720.0
	e.pressed = down
	Input.parse_input_event(e)


static func slide(i: int, at: Vector2, by: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = at * (Engine.get_main_loop() as SceneTree).root.size.y / 720.0
	e.relative = by
	Input.parse_input_event(e)


static func tap(at: Vector2) -> void:
	finger(0, at, true)
	finger(0, at, false)
