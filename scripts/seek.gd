class_name Seek
extends Node3D
## Finding things in the open: insects to catch, plants to pick, spots to dig, treasure maps to follow, places to see.
## Every zone gets new spots each morning; insects change with the hour.

const PER_ZONE := {"dig": 2, "plant": 3, "insect": 3}
const CRAWL: Array[String] = ["stag", "ladybug", "rosebug", "firebug", "alpbug", "snowflea", "glowbug"]
const FAR := 46.0

var world: World
var spots: Array = []            # {"what", "id", "zone", "home", "node", "key", "t", "gone"}

var _rest := 0.0
var _block := -1                 # three hours of the day, for the insects
var _busy := false


func setup(w: World) -> void:
	world = w
	w._person("theodora", Land.vil3(40.0, 11.0), 200, {"skin": Color("d79a72"), "shirt": Color("f5f2ea"), "vest": Color("2f6f7f"), "pants": Color("6a4a5a"), "hair": Color("8a8a92"), "band": Color("f0b93e"),
		"style": "Bun", "wear": "", "on": ["VestPart", "Skirt", "Glasses", "Scarf"], "size": 0.99})
	w._thing(w._people["theodora"], 3.2, "Museum von Wildbrook", func() -> void: w._hello("theodora", func() -> void: w.yard.menus.museum("", true)))
	# from the island one casts into the open lake
	w._thing(Vector3(Land.LAKE.x + 10.0, 0, Land.LAKE.y + 10.5), 2.6, "Angeln", w.life.fish)
	Game.day_passed.connect(refresh)


func zone_at(p: Vector3) -> String:
	return "wood" if Land.WOOD.has_point(Vector2(p.x, p.z)) else Land.area_at(p.x, p.z)


static func _rect(zone: String) -> Rect2:
	match zone:
		"valley": return Rect2(-68, -60, 128, 108)
		"village": return Rect2(Land.PLAZA - Vector2(26, 26), Vector2(52, 52))
		"wood": return Land.WOOD.grow(-3.0)
		"island": return Rect2(Land.LAKE - Vector2(14, 14), Vector2(28, 28))
	return (Land.AREAS[zone].rect as Rect2).grow(-7.0)


func _fits(zone: String, x: float, z: float) -> bool:
	if not Land.walkable(x, z) or Land.ground(x, z) < -0.05 or zone_at(Vector3(x, 0, z)) != zone:
		return false
	if zone == "island":
		var at := Vector3(x, 0, z)
		var to := Land.slide(at, at, 0.8)
		return Vector2(to.x - x, to.z - z).length() < 0.05
	return world.scenery._free_spot(x, z, 0.7)


# --- putting things out --------------------------------------------------------------------

func refresh() -> void:
	for s: Dictionary in spots:
		if is_instance_valid(s.node):
			s.node.queue_free()
	spots = []
	for k: String in Game.picked.keys():
		if k.begins_with("seek_") and Game.picked[k] != Game.day:
			Game.picked.erase(k)
	_block = int(world.look.hour / 3.0)
	for zone: String in Finds.ZONES:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([Game.day, zone])
		var box := _rect(zone)
		for what: String in PER_ZONE:
			for i in PER_ZONE[what] + Trade.stage("park") * int(what != "dig") + int(what == "dig" and Trade.stage("park") > 1):
				for tries in 40:
					var x := rng.randf_range(box.position.x, box.end.x)
					var z := rng.randf_range(box.position.y, box.end.y)
					if _fits(zone, x, z):
						spots.append({"what": what, "id": "", "zone": zone, "home": Vector3(x, Land.floor_at(x, z), z), "node": null, "key": "seek_%s_%s_%d" % [zone, what, i], "t": rng.randf() * 20.0, "gone": 0.0})
						break
	for s: Dictionary in spots:
		_fill(s)


## Decides what waits at a spot.
func _fill(s: Dictionary) -> void:
	if is_instance_valid(s.node):
		s.node.queue_free()
	s.node = null
	s.id = ""
	s.gone = 0.0
	if Game.picked.has(_key(s)):
		return
	if s.what == "dig":
		s.id = "dig"
		return
	var list := Finds.near(s.what, s.zone, world.look.hour)
	if not list.is_empty():
		s.id = Finds.draw(list)


func _key(s: Dictionary) -> String:
	return s.key + (str(_block) if s.what == "insect" else "")


func _ball(root: Node3D, at: Vector3, size: Vector3, c: Color, glow := false) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 14
	m.rings = 7
	var mat := HorseVisual._paint(c, 0.7)
	if glow:
		mat.emission_enabled = true
		mat.emission = c
		mat.emission_energy_multiplier = 1.6
	m.material = mat
	var n := MeshInstance3D.new()
	n.mesh = m
	n.position = at
	n.scale = size
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(n)
	return n


func _show(s: Dictionary) -> void:
	var root := Node3D.new()
	add_child(root)
	root.position = s.home
	s.node = root
	var high := 0.7
	if s.what == "dig":
		_ball(root, Vector3(0, 0.02, 0), Vector3(1.15, 0.26, 1.0), Color("7a5236"))
		_ball(root, Vector3(0.18, 0.12, 0.1), Vector3(0.5, 0.24, 0.46), Color("96694a"))
		_ball(root, Vector3(-0.3, 0.1, -0.14), Vector3(0.26, 0.18, 0.24), Color("b08a66"))
		_ball(root, Vector3(0.36, 0.14, -0.26), Vector3(0.16, 0.12, 0.14), Color("efe4c8"))
	else:
		var f := Finds.info(s.id)
		var a := Color(f[5])
		var b := Color(f[6])
		if s.what == "plant":
			for k in 3:
				var off := Vector3(cos(k * 2.1), 0, sin(k * 2.1)) * 0.16
				var tall: float = 0.34 + 0.09 * k
				var stem := _ball(root, off + Vector3(0, tall * 0.5, 0), Vector3(0.045, tall, 0.045), Color("5f9a48"))
				stem.rotation.z = -off.x * 0.6
				_ball(root, off * 1.5 + Vector3(0, 0.08, 0), Vector3(0.22, 0.06, 0.12), Color("78b45a")).rotation.y = k
				for q in 5:
					_ball(root, off + Vector3(cos(q * TAU / 5.0) * 0.075, tall, sin(q * TAU / 5.0) * 0.075), Vector3(0.1, 0.07, 0.1), a, f[4] >= 3)
				_ball(root, off + Vector3(0, tall + 0.03, 0), Vector3(0.075, 0.07, 0.075), b)
		elif s.id in CRAWL:
			_ball(root, Vector3(0, 0.1, 0), Vector3(0.26, 0.19, 0.34), a, s.id == "glowbug")
			_ball(root, Vector3(0, 0.09, 0.19), Vector3(0.16, 0.14, 0.14), b)
			for side: float in [-1.0, 1.0]:
				_ball(root, Vector3(0.05 * side, 0.12, 0.25), Vector3(0.045, 0.045, 0.045), Color.WHITE)
				_ball(root, Vector3(0.07 * side, 0.18, 0.02), Vector3(0.07, 0.05, 0.07), b)
				for k in 3:
					_ball(root, Vector3(0.15 * side, 0.03, -0.1 + 0.1 * k), Vector3(0.12, 0.03, 0.03), Color("2a2428"))
			high = 0.5
		else:
			var v := CritterVisual.new()
			root.add_child(v)
			v.show_kind("butterfly", {"coat": a, "coat2": b, "size": 1.7}, true, 1.0)
			v.fly = 1.0
			v.name = "Fly"
			high = 0.0
	if high > 0.0:
		var star := Sprite3D.new()
		star.texture = WasdUi.icon("sparkles", Color("fff2b0"), 48, false, true)
		star.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		star.pixel_size = 0.009
		star.position.y = high
		star.name = "Star"
		root.add_child(star)


# --- every frame ---------------------------------------------------------------------------------

func _process(delta: float) -> void:
	if world == null or world._mode != "play":
		return
	var p := world.player.position
	for s: Dictionary in spots:
		if s.node == null:
			continue
		s.t += delta
		var star := (s.node as Node3D).get_node_or_null("Star") as Node3D
		if star != null:
			star.scale = Vector3.ONE * (0.85 + 0.18 * sin(s.t * 3.0))
		if s.what != "insect":
			continue
		var n: Node3D = s.node
		var slow: float = 0.35 if s.id in CRAWL else 0.8
		var to: Vector3 = s.home + Vector3(sin(s.t * slow) * 1.3, 0, cos(s.t * slow * 0.7) * 1.3)
		if s.gone > 0.0:
			s.gone += delta
			to = n.position + (n.position - p).normalized() * 7.0 * delta
			to.y = n.position.y + 2.2 * delta
			if s.gone > 3.0:
				n.queue_free()
				s.node = null
				s.id = ""
				Game.picked[_key(s)] = Game.day
				continue
		elif not s.id in CRAWL:
			to.y += 0.85 + 0.25 * sin(s.t * 1.7)
		var move := to - n.position
		if Vector2(move.x, move.z).length() > 0.001:
			n.rotation.y = atan2(move.x, move.z)
		n.position = to
		if s.gone <= 0.0 and world.player.velocity > 5.4 and n.position.distance_to(p) < 5.0:
			s.gone = 0.01
	_rest -= delta
	if _rest > 0.0:
		return
	_rest = 0.3
	var now := int(world.look.hour / 3.0)
	if now != _block:
		_block = now
		for s: Dictionary in spots:
			if s.what != "dig" and (s.what == "insect" or s.id == "" or not s.id in Finds.near("plant", s.zone, world.look.hour)) and (s.home as Vector3).distance_to(p) > 14.0:
				_fill(s)
	for s: Dictionary in spots:
		var close: bool = s.id != "" and (s.home as Vector3).distance_to(p) < FAR
		if close and s.node == null:
			_show(s)
		elif not close and s.node != null and s.gone <= 0.0:
			s.node.queue_free()
			s.node = null
	for id: String in Finds.PLACES:
		if not Game.places.has(id) and Vector2(p.x, p.z).distance_to(Finds.PLACES[id][1]) < Finds.PLACES[id][2] and world._menus_open == 0:
			Game.places[id] = Game.day
			Game.earn(60, "Entdeckungen")
			Trade.praise(1)
			Sfx.play("magic", -6.0)
			WasdUi.toast("Ort entdeckt: %s (%d von %d) · +60 Münzen" % [Finds.PLACES[id][0], Game.places.size(), Finds.PLACES.size()], {"icon": "map-pin", "tone": "good", "seconds": 5.0})
			break


## What one can take here: [thing, distance]
func nearest(to: Vector3, best_d: float) -> Array:
	var best := {}
	if _busy or world.player.horse != null:
		return [best, best_d]
	for s: Dictionary in spots:
		if s.node == null or s.gone > 0.0:
			continue
		var d := Vector2(s.node.position.x - to.x, s.node.position.z - to.z).length()
		if d < (2.6 if s.what == "insect" else 1.9) and d < best_d:
			best_d = d
			match s.what:
				"dig": best = {"text": "Hier graben", "icon": "shovel", "act": _dig.bind(s)}
				"plant": best = {"text": "%s pflücken" % _name(s.id), "icon": "flower-2", "act": _pluck.bind(s)}
				"insect": best = {"text": "%s fangen" % _name(s.id), "icon": "bug", "act": _catch.bind(s)}
	for id: String in Game.maps:
		if not Game.maps[id]:
			var at: Vector2 = Finds.MAPS[id][1]
			var d := at.distance_to(Vector2(to.x, to.z))
			if d < 4.5 and d * 0.4 < best_d:
				best_d = d * 0.4
				best = {"text": "Hier passt die Schatzkarte: graben", "icon": "shovel", "act": _treasure.bind(id)}
	return [best, best_d]


func _name(id: String) -> String:
	return Finds.info(id)[0] if Game.finds.has(id) else {"insect": "Unbekanntes Insekt", "plant": "Unbekannte Pflanze"}.get(Finds.cat(id), "Etwas")


# --- taking ----------------------------------------------------------------------------------------------

func _done(s: Dictionary) -> void:
	Game.picked[_key(s)] = Game.day
	s.id = ""
	if s.node != null:
		s.node.queue_free()
		s.node = null


func _pluck(s: Dictionary) -> void:
	_busy = true
	world.player.face(s.home)
	world.player.person.pose = Person.Pose.CARE
	Sfx.play("pick")
	var id: String = s.id
	_done(s)
	await get_tree().create_timer(0.5).timeout
	world.player.person.pose = Person.Pose.STAND
	got(id)
	_busy = false
	Game.save()


## Common insects sit still; for the rare ones the net needs the right moment.
func _catch(s: Dictionary) -> void:
	_busy = true
	world.player.face(s.node.position)
	var id: String = s.id
	var rare: int = Finds.info(id)[4]
	if rare > 0:
		var q: float = await world.yard.menus.swing(rare)
		if q <= 0.3:
			Sfx.play("miss")
			WasdUi.toast("Knapp vorbei! %s ist entwischt." % _name(id), {"icon": "bug"})
			s.gone = 0.01
			_busy = false
			return
	world.player.person.pose = Person.Pose.CARE
	Sfx.play("good")
	_done(s)
	got(id)
	await get_tree().create_timer(0.5).timeout
	world.player.person.pose = Person.Pose.STAND
	_busy = false
	Game.save()


func _shovel(at: Vector3) -> void:
	_busy = true
	world.player.face(at)
	world.player.locked = true
	world.player.person.pose = Person.Pose.CARE
	for k in 3:
		Sfx.play("dig", -1.0, 0.1)
		WasdUi.pop("*", at + Vector3(randf_range(-0.4, 0.4), 0.7, 0), Color("c89a6a"))
		await get_tree().create_timer(0.42).timeout
	world.player.person.pose = Person.Pose.STAND
	world.player.locked = false
	_busy = false


func _dig(s: Dictionary) -> void:
	await _shovel(s.home)
	_done(s)
	var r := randf()
	var maps: Array = Finds.MAPS.keys().filter(func(m: String) -> bool: return not Game.maps.has(m))
	if not maps.is_empty() and r < (0.22 if Game.maps.is_empty() else 0.12):
		var m: String = maps.pick_random()
		Game.maps[m] = false
		Sfx.play("paper")
		Sfx.play("magic", -4.0)
		world.realm.menus.letter("Eine Schatzkarte!", "„%s“\n\nDu findest die Karte im Hofbuch unter Sammlung. Am richtigen Ort kannst du graben." % Finds.MAPS[m][0])
	elif r > 0.9:
		var coins := randi_range(20, 90)
		Game.earn(coins, "Entdeckungen")
		Sfx.play("coins")
		WasdUi.toast("Ein alter Beutel mit %d Münzen!" % coins, {"icon": "coins", "tone": "good"})
	else:
		got(Finds.draw(Finds.near("fossil", s.zone, world.look.hour)))
	Game.save()


func _treasure(id: String) -> void:
	var at: Vector2 = Finds.MAPS[id][1]
	await _shovel(Vector3(at.x, Land.floor_at(at.x, at.y), at.y))
	Game.maps[id] = true
	var coins := 1500
	Game.earn(coins, "Entdeckungen")
	Sfx.play("cheer", -4.0)
	got(id)
	WasdUi.toast("In der Truhe lagen auch %d Münzen." % coins, {"icon": "coins", "tone": "good", "seconds": 5.0})
	Game.save()


## Shows what was found; new things get a banner.
func got(id: String) -> void:
	var f := Finds.info(id)
	if Finds.take(id):
		var coins: int = 20 * (1 + f[4])
		Game.earn(coins, "Entdeckungen")
		Sfx.play("magic", -4.0)
		WasdUi.banner(f[0], "Neu entdeckt · %s · +%d Münzen" % [Finds.RARE[f[4]], coins])
	else:
		WasdUi.toast("%s (%d im Beutel)" % [f[0], Finds.held(id)], {"icon": Finds.icon(id), "tone": "good"})


## A find on the side, while mining, fishing or picking shells. Returns its id or "".
func extra(category: String, chance: float, luck := 0.0) -> String:
	if randf() > chance:
		return ""
	return Finds.draw(Finds.near(category, zone_at(world.player.position), world.look.hour), luck)
