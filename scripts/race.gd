class_name Race
extends Node3D
## One race: six horses on the oval, flat or over hurdles. The player rides every metre: pace, line, slipstream,
## take-off, final sprint.

signal finished(place: int, time: float)

const START := 60.0
const HURDLES: Array[float] = [28.0, 78.0, 194.0, 224.0, 254.0]      # on the straights, metres of the oval
const AIR := 0.66                                                  # seconds a leap takes
const EDGE := 5.4

class Runner:
	var name := ""
	var data: Dictionary
	var skill := {}
	var visual: HorseVisual
	var rider: Person
	var s := 0.0               # metres run along the middle line
	var d := 0.0               # metres outward of it
	var v := 0.0
	var side := 0.0            # speed across
	var wind := 100.0          # what the horse has left
	var spent := false
	var push := 1              # 0 easy, 1 steady, 2 fast, 3 sprint
	var draft := false
	var time := -1.0
	var you := false
	var lane := 0.0
	var think := 0.0
	var nerve := 0.0
	var form := 1.0
	var kick := false          # the hidden gene: a strong finish
	var boost := 0.0
	var next := 0              # the hurdle ahead
	var air := -1.0            # seconds since take-off
	var will := -1.0           # metres before the hurdle where a rival takes off

var laps := 2
var length := 2.0 * Land.LAP
var hurdles: Array = []            # [metres from the start, Node3D]
var clean := 0
var runners: Array[Runner] = []
var you: Runner
var clock := 0.0
var running := false
var over := false
var camera: Camera3D
var _cam_pos := Vector3.ZERO
var _dust: Array[CPUParticles3D] = []
var _ready_press := -1.0
var _wind_bar: WasdBar
var _place: WasdStat
var _lap: WasdStat
var _draft_chip: WasdStat
var _map: Control
var _count := 0.0
var _shown := 4


## event is one of Game.RACES; ivals keeps the same five through a cup: [[name, genes, seed, level offset], …]
func setup(h: Dictionary, event: Dictionary, cam: Camera3D, rivals: Array) -> void:
	camera = cam
	laps = event.laps
	length = laps * Land.LAP
	if event.get("hurdles", false):
		_hurdles()
	var skill: float = event.skill
	var colors: Array[Color] = [Color("5f8fae"), Color("f0c04a"), Color("7aa35a"), Color("9a6fb8"), Color("e8e2d4")]
	var post := randi_range(1, 4)
	var k := 0
	for i in 6:
		var r := Runner.new()
		if i == post:
			r.you = true
			you = r
			r.data = h
			r.name = h.name
			r.form = Game.form(h)
			r.kick = Genetics.has_sprint(h)
			for s in Genetics.STATS:
				r.skill[s] = h.cur[s] as float
		else:
			r.data = {"genes": rivals[k][1], "seed": rivals[k][2], "needs": {"clean": 100.0}}
			r.name = rivals[k][0]
			# one clear favourite, one outsider, the rest between them
			var level: float = skill + rivals[k][3]
			for s in Genetics.STATS:
				r.skill[s] = clampf(randfn(level, 4.0), 20.0, 98.0)
			r.form = 0.975
			r.nerve = randf()
		var horse := HorseVisual.new()
		add_child(horse)
		horse.show_horse(r.data)
		var cloth := Color("e8734f") if r.you else colors[k]
		horse.saddle(true, cloth)
		r.visual = horse
		if r.you:
			horse.hoof = func() -> void: Sfx.play("hoof_dirt", 1.0)
		var p := Person.new()
		horse.seat.add_child(p)
		p.position = Vector3(0, -p.seat_drop(), 0)
		p.pose = Person.Pose.RIDE
		p.dress({"shirt": cloth, "band": cloth, "vest": cloth.darkened(0.18), "pants": Color("efe9dc"), "wear": "helmet", "long": i % 2 == 0,
			"hair": [Color("6b4128"), Color("2c211d"), Color("c99a55")][i % 3]})
		r.rider = p
		r.s = 0.0
		r.d = -4.2 + i * 1.72
		r.lane = r.d
		if not r.you:
			k += 1
		var dust := CPUParticles3D.new()
		dust.amount = 14
		dust.lifetime = 0.8
		var puff := SphereMesh.new()
		puff.radius = 0.16
		puff.height = 0.3
		puff.radial_segments = 6
		puff.rings = 3
		var pm := HorseVisual._paint(Color(0.80, 0.63, 0.42, 0.45), 1.0)
		pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		puff.material = pm
		dust.mesh = puff
		dust.direction = Vector3(0, 1, -0.6)
		dust.spread = 35.0
		dust.initial_velocity_min = 0.8
		dust.initial_velocity_max = 2.0
		dust.gravity = Vector3(0, -1.2, 0)
		dust.scale_amount_min = 0.5
		dust.scale_amount_max = 1.3
		var curve := Curve.new()
		curve.add_point(Vector2(0, 0.4))
		curve.add_point(Vector2(0.4, 1.0))
		curve.add_point(Vector2(1, 0.0))
		dust.scale_amount_curve = curve
		dust.emitting = false
		dust.position = Vector3(0, 0.1, -0.8)
		dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		horse.add_child(dust)
		_dust.append(dust)
		runners.append(r)
	for r in runners:
		_stand(r, 0.0)
	_cam_pos = _cam_goal()
	camera.global_position = _cam_pos
	_hud()


func _hud() -> void:
	_place = WasdUi.stat("trophy", "– / 6", "top_left")
	_place.large = true
	_lap = WasdUi.stat("flag", "Runde 1 / %d" % laps, "top_left")
	_wind_bar = WasdUi.bar("Puste", Color("e8734f"), "bottom")
	_wind_bar.icon = "heart-pulse"
	_wind_bar.length = 380.0
	_wind_bar.max_value = 100.0
	_wind_bar.value = 100.0
	_draft_chip = WasdUi.stat("wind", "Windschatten", "bottom")
	_draft_chip.tone = "info"
	_draft_chip.modulate.a = 0.0
	_map = TrackMap.new()
	(_map as TrackMap).race = self
	WasdUi.place(_map, "top_right")
	WasdUi.hints([["W", "Tempo"], ["Umschalt", "Sprint"], ["A D", "Linie"], ["Leertaste", "Springen"] if not hurdles.is_empty() else ["S", "Schonen"]])


func start() -> void:
	_count = 3.6
	_shown = 4


func _physics_process(delta: float) -> void:
	if over:
		return
	if not running:
		if _count > 0.0:
			_count -= delta
			var n := ceili(_count)
			if n < _shown and n <= 3 and n > 0:
				_shown = n
				WasdUi.banner(str(n), "", {"seconds": 0.6})
				Sfx.play("beep", 0.0, 0.0)
			if Input.is_action_just_pressed("move_forward"):
				_ready_press = _count
			if _count <= 0.0:
				running = true
				Sfx.play("go", 0.0, 0.0)
				# leaning in right before the start signal gives a better jump
				var jump := 0.0
				if _ready_press >= 0.0 and _ready_press < 0.45:
					jump = 1.0
				elif Input.is_action_pressed("move_forward"):
					jump = 0.35
				WasdUi.banner("Los!", "Starker Start!" if jump == 1.0 else "", {"seconds": 0.9})
				for r in runners:
					r.boost = (jump if r.you else randf_range(0.1, 0.8)) * (0.6 + 0.4 * r.skill.nerve / 100.0)
				for d in _dust:
					d.emitting = true
		for r in runners:
			_stand(r, delta)
		return
	clock += delta
	for r in runners:
		if r.you:
			_drive(r)
		else:
			_think(r, delta)
	for r in runners:
		_run(r, delta)
		if not hurdles.is_empty():
			_jumps(r, delta)
	_part_ways()
	for r in runners:
		_stand(r, delta)
		if r.time < 0.0 and r.s >= length:
			r.time = clock - (r.s - length) / maxf(r.v, 1.0)
			if r.you:
				_end()
	_show()


func _drive(r: Runner) -> void:
	r.push = 1
	if Input.is_action_pressed("move_back"): r.push = 0
	elif Input.is_action_pressed("sprint"): r.push = 3
	elif Input.is_action_pressed("move_forward"): r.push = 2
	r.side = Input.get_axis("move_left", "move_right")


func _think(r: Runner, delta: float) -> void:
	r.think -= delta
	var left := maxf(length - r.s, 1.0)
	# how long the wind must last, against what is there
	var plan := r.wind / (left / 15.5)
	if left < 130.0:
		r.push = 3 if r.wind > 4.0 else 2
	elif plan > 3.0 + r.nerve * 1.6: r.push = 2
	else: r.push = 1
	if r.spent: r.push = 1
	if clock < 2.5: r.push = 3
	if r.think <= 0.0:
		r.think = randf_range(0.25, 0.6)
		r.lane = -4.4 + r.nerve * 2.2
		for o in runners:
			if o == r: continue
			var gap := o.s - r.s
			if gap > 0.5 and gap < 7.5 and absf(o.d - r.d) < 1.7 and o.v < r.v + 0.5:
				r.lane = o.d + (2.0 if o.d < 2.6 else -2.0)
				if r.draft and left > 220.0 and r.nerve > 0.4:
					r.lane = r.d           # sits in the slipstream for a while
				break
	r.side = clampf((r.lane - r.d) * 0.9, -1.0, 1.0)


func _run(r: Runner, delta: float) -> void:
	var top: float = (13.2 + 3.9 * r.skill.speed / 100.0) * r.form
	var left := length - r.s
	if r.kick and left < 170.0:
		top *= 1.035
	if r.data.get("character", "") == "Ehrgeizig":
		top *= 1.008
	r.draft = false
	var crowd := 0
	for o in runners:
		if o == r: continue
		var gap := o.s - r.s
		if gap > 2.0 and gap < 9.0 and absf(o.d - r.d) < 1.25:
			r.draft = true
		if absf(gap) < 4.0 and absf(o.d - r.d) < 3.0:
			crowd += 1
	var share: float = [0.76, 0.875, 0.945, 1.0][r.push]
	if r.spent:
		share = minf(share, 0.80)
	if r.draft:
		share += 0.012
	var stamina: float = 1.28 - 0.0062 * r.skill.stamina
	var drain: float = [-4.6, -1.6, 1.9, 7.6][r.push]
	if drain > 0.0:
		drain *= stamina * (0.55 if r.draft else 1.0)
		if crowd > 1 and r.data.get("character", "") != "Mutig":
			drain *= 1.15 - 0.0015 * r.skill.nerve
	else:
		drain *= 0.6 + 0.006 * r.skill.tough
	if r.time < 0.0:
		r.wind = clampf(r.wind - drain * delta, 0.0, 100.0)
	if r.wind <= 0.0 and not r.spent:
		r.spent = true
		if r.you:
			WasdUi.toast(r.name + " ist außer Puste. Lass es ruhiger angehen!", {"icon": "heart-pulse", "tone": "warn"})
	elif r.spent and r.wind > 14.0:
		r.spent = false
	var want := top * share
	if r.time >= 0.0:
		want = 6.0
	var accel: float = (2.6 + 3.4 * r.skill.accel / 100.0) * (1.0 + r.boost * maxf(1.0 - clock / 2.5, 0.0))
	r.v = move_toward(r.v, want, (accel if want > r.v else 3.0) * delta)
	# curves push outward; a supple horse holds its line
	var bend := Land.in_curve(START + r.s)
	var grip: float = 0.55 + 0.45 * r.skill.agility / 100.0
	var drift := 0.0
	if bend:
		drift = pow(r.v / 16.0, 2.0) * (1.5 - 1.2 * grip)
	r.d += (r.side * (2.2 + 1.5 * grip) + drift) * delta
	if absf(r.d) > EDGE:
		r.d = EDGE * signf(r.d)
		r.v = maxf(r.v - 2.2 * delta, 8.0 if r.v > 8.0 else r.v)
	var arc := Land.TRACK_R / (Land.TRACK_R + r.d) if bend else 1.0
	r.s += r.v * arc * delta


## Three hurdles side by side at each place, with a green strip where a good take-off lies.
func _hurdles() -> void:
	for lap in laps:
		for at in HURDLES:
			var s := fposmod(at - START, Land.LAP) + lap * Land.LAP
			if s < 15.0 or s > length - 12.0:
				continue
			hurdles.append([s, null])
	hurdles.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for at in HURDLES:
		var root := Node3D.new()
		add_child(root)
		var p := Land.track_point(at, 0.0)
		root.position = p[0]
		root.rotation.y = atan2((p[1] as Vector3).x, (p[1] as Vector3).z)
		for k in 3:
			var n := (load("res://models/hurdle.glb") as PackedScene).instantiate() as Node3D
			root.add_child(n)
			n.position.x = (k - 1) * 4.2
			n.scale = Vector3(1.12, 0.82, 1.0)
		var strip := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(12.4, 3.2)
		var mat := HorseVisual._paint(Color(0.45, 0.85, 0.45, 0.38), 1.0)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		plane.material = mat
		strip.mesh = plane
		strip.position = Vector3(0, 0.05, -5.2)
		strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(strip)
		for h: Array in hurdles:
			if absf(fposmod(h[0] + START, Land.LAP) - at) < 0.5:
				h[1] = root


func leap(r: Runner) -> void:
	if r.air < 0.0 and running:
		r.air = 0.0
		if r.you:
			Sfx.play("jump", -2.0)


func _unhandled_input(e: InputEvent) -> void:
	if not hurdles.is_empty() and you != null and you.time < 0.0 and (e.is_action_pressed("ui_accept") or e.is_action_pressed("interact")):
		leap(you)


func _jumps(r: Runner, delta: float) -> void:
	if r.air >= 0.0:
		r.air += delta
		if r.air > AIR:
			r.air = -1.0
	if r.next >= hurdles.size():
		return
	var gap: float = hurdles[r.next][0] - r.s
	if not r.you:
		if r.will < 0.0:
			# a supple jumper takes off in time, a poor one too late
			r.will = r.v * AIR * 0.5 * (1.0 if randf() < 0.45 + r.skill.jump * 0.0058 else 0.12)
		if gap <= r.will:
			leap(r)
	if gap > 0.0:
		return
	r.next += 1
	r.will = -1.0
	var mid := r.air / AIR
	var room: float = 0.34 + 0.0014 * r.skill.jump          # how far from the perfect moment still clears
	if r.air >= 0.0 and absf(mid - 0.5) <= room:
		var best := absf(mid - 0.5) < 0.17
		r.v += 0.75 if best else 0.1
		if r.you:
			clean += 1
			if best:
				r.wind = minf(r.wind + 5.0, 100.0)
				Sfx.play("good", 0.0, 0.02)
				WasdUi.pop("Perfekt!", r.visual.position + Vector3(0, 3.4, 0), Color("ffe07a"), {"size": 1.4})
	else:
		r.v *= 0.68
		r.wind = maxf(r.wind - 7.0, 0.0)
		Sfx.play("rattle", 0.0 if r.you else -12.0)
		if r.you:
			WasdUi.pop("Gerissen", r.visual.position + Vector3(0, 3.2, 0), Color("ffffff"))


## Horses do not run through one another.
func _part_ways() -> void:
	for i in runners.size():
		for j in range(i + 1, runners.size()):
			var a := runners[i]
			var b := runners[j]
			var ds := b.s - a.s
			var dd := b.d - a.d
			if absf(ds) < 2.6 and absf(dd) < 1.15:
				var push := (1.15 - absf(dd)) * 0.5
				var way := signf(dd) if absf(dd) > 0.01 else 1.0
				if absf(ds) > 1.7:
					var back := a if ds > 0.0 else b
					var front := b if ds > 0.0 else a
					back.v = minf(back.v, front.v)
					push *= 0.25
				a.d = clampf(a.d - way * push * 0.5, -EDGE, EDGE)
				b.d = clampf(b.d + way * push * 0.5, -EDGE, EDGE)


func _stand(r: Runner, delta: float) -> void:
	var at := Land.track_point(START + r.s, r.d)
	var dir: Vector3 = at[1]
	var v := r.visual
	v.position = at[0]
	v.leap = r.air / AIR if r.air >= 0.0 else -1.0
	var lean := (1.0 if Land.in_curve(START + r.s) else 0.0) * clampf(r.v / 16.0, 0.0, 1.0)
	v.rotation.y = atan2(dir.x, dir.z) - r.side * 0.10 * clampf(r.v / 8.0, 0.0, 1.0)
	v.rotation.z = lerpf(v.rotation.z, -lean * 0.10, 1.0 - exp(-delta * 4.0))
	v.speed = r.v
	v.effort = move_toward(v.effort, 1.0 if r.push >= 2 and r.v > 9.0 else 0.0, delta * 1.5)
	r.rider.gallop = clampf(r.v / 13.0, 0.0, 1.0)


func place_of(r: Runner) -> int:
	var p := 1
	for o in runners:
		if o == r:
			continue
		if o.time >= 0.0 and (r.time < 0.0 or o.time < r.time):
			p += 1
		elif o.time < 0.0 and r.time < 0.0 and o.s > r.s:
			p += 1
	return p


func _show() -> void:
	_place.value = "%d. / 6" % place_of(you)
	var lap := mini(int(you.s / Land.LAP) + 1, laps)
	_lap.value = "Runde %d / %d" % [lap, laps]
	_wind_bar.value = you.wind
	_draft_chip.modulate.a = move_toward(_draft_chip.modulate.a, 1.0 if you.draft else 0.0, 0.08)
	_map.queue_redraw()
	Sfx.bed("wind_ride", clampf((you.v - 6.0) / 12.0, 0.0, 1.0) * 0.8)
	var line: Vector3 = Land.track_point(START, 0.0)[0]
	Sfx.bed("crowd", clampf(1.0 - you.visual.position.distance_to(line) / 90.0, 0.05, 1.0))


func _end() -> void:
	var p := place_of(you)
	Sfx.play("cheer", 2.0 if p <= 3 else -8.0)
	await get_tree().create_timer(2.6).timeout
	over = true
	for r in runners:
		r.visual.speed = 0.0
	for d in _dust:
		d.emitting = false
	Sfx.bed("wind_ride", 0.0)
	Sfx.bed("crowd", 0.0)
	finished.emit(p, you.time)


func standings() -> Array:
	var list := runners.duplicate()
	list.sort_custom(func(a: Runner, b: Runner) -> bool: return place_of(a) < place_of(b))
	return list


func _cam_goal() -> Vector3:
	var at := Land.track_point(START + you.s - 7.4, you.d * 0.75)
	return (at[0] as Vector3) + Vector3(0, 3.7, 0)


func _process(delta: float) -> void:
	if you == null or camera == null:
		return
	var goal := _cam_goal()
	if you.time >= 0.0:
		# swings to the side to see the finish
		var at := Land.track_point(START + you.s + 5.0, you.d - 6.0)
		goal = (at[0] as Vector3) + Vector3(0, 3.7, 0)   # above the riders who run past
	_cam_pos = _cam_pos.lerp(goal, 1.0 - exp(-delta * (7.0 if you.time < 0.0 else 2.4)))
	camera.global_position = _cam_pos
	var ahead: Vector3 = Land.track_point(START + you.s + (6.0 if you.time < 0.0 else 0.0), you.d * 0.85)[0]
	camera.look_at(ahead + Vector3(0, 1.2, 0))
	camera.fov = lerpf(camera.fov, 52.0 + clampf(you.v - 10.0, 0.0, 8.0) * 1.7, 1.0 - exp(-delta * 3.0))


class TrackMap:
	extends Control
	var race: Race

	func _init() -> void:
		custom_minimum_size = Vector2(190, 92)

	func _to_map(s: float, d: float) -> Vector2:
		var p: Vector3 = Land.track_point(s, d)[0]
		return size * 0.5 + Vector2(p.x - Land.TRACK.x, p.z - Land.TRACK.y) * (size.x / 182.0)

	func _draw() -> void:
		draw_style_box(WasdUi.style("plate"), Rect2(Vector2.ZERO, size))
		var pts := PackedVector2Array()
		for i in 61:
			pts.append(_to_map(i * Land.LAP / 60.0, 0.0))
		draw_polyline(pts, Color("c79a62"), 8.0, true)
		draw_line(_to_map(Race.START, -12.0), _to_map(Race.START, 12.0), Color("33302e"), 2.0, true)
		if race == null:
			return
		for r in race.runners:
			if not r.you:
				draw_circle(_to_map(Race.START + r.s, r.d), 3.6, Color("5b6470"), true, -1.0, true)
		draw_circle(_to_map(Race.START + race.you.s, race.you.d), 6.5, Color.WHITE, true, -1.0, true)
		draw_circle(_to_map(Race.START + race.you.s, race.you.d), 5.0, WasdUi.color("accent"), true, -1.0, true)
