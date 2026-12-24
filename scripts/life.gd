class_name Life
extends Node3D
## Everything that lives and grows beside the horses: farm animals, field, fishing, wood, wild animals,
## the old stones, weather and seasons.

var world: World
var menus := FarmMenus.new()
var critters: Array[Critter] = []
var wild: Array[Wild] = []
var weather: WasdWeather3D
var spirit: HorseVisual

var _crops: Array = []           # Node3D or null for each bed
var _soil: Array = []            # dark patch of a watered bed
var _tints := {"snow": 0.0, "autumn": 0.0, "spring": 0.0}
var _news: Array = []
var _fishing := false
var _float: MeshInstance3D
var _rain := 0.0
var _walks: Array = []           # people on their way: {"p", "path", "i", "wait"}
var _roofs: Array = []           # meshes that carry snow
var _own_roofs := {}             # the same for what the player built
var _cap: ShaderMaterial         # the snow on them, in winter


func setup(w: World) -> void:
	world = w
	menus.world = w
	menus.life = self
	add_child(menus)
	for i in 12:
		_crops.append(null)
		var s := MeshInstance3D.new()
		var m := BoxMesh.new()
		m.size = Vector3(2.7, 0.04, 0.95)
		m.material = HorseVisual._paint(Color("3f2a20"), 1.0)
		s.mesh = m
		s.position = world.scenery.beds[i] + Vector3(0, 0.245, 0)
		s.visible = false
		add_child(s)
		_soil.append(s)
	_things()
	_wildlife()
	weather = WasdWeather3D.new()
	weather.settle_seconds = 25.0
	add_child(weather)
	weather.lightning.connect(func(wait: float) -> void:
		await get_tree().create_timer(wait).timeout
		Sfx.play("thunder", -9.0))
	Game.critters_changed.connect(stock)
	Game.morning_news.connect(func(list: Array) -> void: _news.append_array(list))


func _things() -> void:
	var w := world
	w._person("greta", Land.vil3(52.0, 6.6), -120, {"skin": Color("f0c4a2"), "shirt": Color("8fb86a"), "vest": Color("c4733f"), "pants": Color("4f6a7d"), "hair": Color("b5532e"),
		"hat": Color("d8b06a"), "band": Color("5f8f52"), "apron": Color("f3e3c3"), "style": "Braids", "wear": "hat", "on": ["Apron", "Scarf"], "size": 0.99})
	w._person("finn", Vector3(-58.6, 0, 2.6), 215, {"skin": Color("c98d68"), "shirt": Color("4f7fa0"), "vest": Color("d9a03f"), "pants": Color("5a5348"), "hair": Color("e6dfd2"),
		"hat": Color("5d7f52"), "band": Color("f0e2c2"), "style": "Short", "wear": "hat", "on": ["VestPart", "Beard"], "size": 1.02})
	w._thing(w._people["greta"], 3.2, "Gretas Tierhandel", func() -> void: w._hello("greta", menus.greta))
	w._thing(w._people["finn"], 3.0, "Mit Finn sprechen", func() -> void: _chat("finn", "Finn", ["Wirf die Angel vom Steg aus. Je besser du den Zeiger triffst, desto größer der Fisch.", "Nachts beißt manchmal ein Mondfisch. Im Weiher im Whisperwood öfter als hier!", "Hechte sind schlau. Für die musst du genau im dunkelgrünen Feld drücken."]))
	w._thing(w._people["v1"], 2.6, "Mit Lotte sprechen", func() -> void: _chat("v1", "Lotte", ["Auf dem Brett hängen unsere Wünsche. Bring vorbei, was du hast!", "Meine Großmutter sagte immer: Zwei ganz gewöhnliche Hühner können ein goldenes Küken bekommen.", "Im Frühling blühen hier die Bäume rosa. Hast du das gesehen?"]))
	w._thing(w._people["v2"], 2.6, "Mit Opa Karl sprechen", func() -> void: _chat("v2", "Karl", ["Im Whisperwood stehen alte Steine. Nachts leuchten sie, und jemand wartet dort.", "Nimm einen Apfel mit, wenn du nachts in den Wald gehst. Und viel Geduld.", "Rehe hören jeden schnellen Schritt. Geh langsam, dann bleiben sie stehen."]))
	w._thing(w._people["v3"], 2.4, "Mit Timmi sprechen", func() -> void: _chat("v3", "Timmi", ["Ich will alle Tiere im Naturbuch sehen! Da steht alles drin.", "Im Teich wohnen Frösche. Ich habe einen Moritz genannt.", "Der Igel kommt nur abends. Ich darf da leider nicht mehr raus."]))
	w._thing(Vector3(-43.6, 0, -6.6), 1.7, "Kleiderschrank", menus.wardrobe)
	_stroll("v1", [Vector2(44.5, 4.6), Vector2(36, 4), Vector2(33, -6), Vector2(45, -4.5), Vector2(50, 2)].map(_vil))
	_stroll("v2", [Vector2(38.6, -3.8), Vector2(22, 0.6), Vector2(8, 0.4), Vector2(-14, 0.8), Vector2(8, -0.4), Vector2(24, -0.6)].map(_vil))
	_stroll("v3", [Vector2(45.6, 4.0), Vector2(39, 8), Vector2(35, 1), Vector2(41, -6), Vector2(49, -2), Vector2(50, 6)].map(_vil))
	w._thing(Land.vil3(46.0, -5.4), 2.4, "Aufträge lesen", menus.board)
	w._thing(Vector3(-30.0, 0, -25.4), 2.0, "Weide verwalten", menus.pasture_desk)
	w._thing(Vector3(Land.POND.x, 0, Land.POND.y + 5.6), 1.7, "Angeln", fish, func() -> bool: return not _fishing)
	w._thing(Vector3(Land.POND2.x + 4.2, 0, Land.POND2.y + 0.6), 1.7, "Angeln", fish, func() -> bool: return not _fishing)
	for i in 12:
		w._things.append({"at": w.scenery.beds[i] + Vector3(0, 0, 0.0), "r": 1.9, "text": "", "label": _bed_text.bind(i), "act": _bed.bind(i), "when": func() -> bool: return _bed_text(i) != ""})
	for l: Array in w.scenery.logs:
		w._thing(l[0], 2.0, "Holz hacken", _chop.bind(l), func() -> bool: return Game.picked.get(l[1], -9) < Game.day - 1)
	for s: Array in w.scenery.shrooms:
		w._thing(s[0], 1.6, "Leuchtpilz pflücken" if s[2] == "glowshroom" else "Pilz pflücken", func() -> void: w._pick(s, s[2], 1), func() -> bool: return _shroom_up(s))
	w._thing(Vector3(Land.STONES.x, 0, Land.STONES.y), 3.4, "", func() -> void: _meet_spirit(), func() -> bool: return spirit != null and spirit.visible)
	w._things[-1]["label"] = func() -> String: return "Dem Mondpferd einen Leckerbissen reichen" if Game.spirit_day != Game.day else "Das Mondpferd ansehen"


func _vil(p: Vector2) -> Vector2:
	return Land.vil(p.x, p.y)


func _stroll(id: String, path: Array) -> void:
	_walks.append({"p": world._people[id], "path": path, "i": 0, "wait": randf_range(1.0, 6.0), "v": 0.0})


func _walk(delta: float) -> void:
	for w: Dictionary in _walks:
		var p: Person = w.p
		var near := world.player.position.distance_to(p.position)
		var want := 0.0
		w.wait -= delta
		if p.talking <= 0.0 and near > 2.9 and world._focus != p and w.wait < 0.0:
			var to: Vector2 = w.path[w.i]
			var off := to - Vector2(p.position.x, p.position.z)
			if off.length() < 0.5:
				w.i = (w.i + 1) % w.path.size()
				w.wait = randf_range(2.0, 11.0)
			else:
				p.rotation.y = rotate_toward(p.rotation.y, atan2(off.x, off.y), delta * 4.0)
				want = 1.9 if p.scale.x < 0.8 else 1.15
		w.v = move_toward(w.v, want, delta * 4.0)
		p.speed = w.v
		if w.v > 0.02:
			var f := Vector3(sin(p.rotation.y), 0, cos(p.rotation.y))
			var before := p.position
			p.position = Land.slide(before, before + f * w.v * delta, 0.3)
			if before.distance_to(p.position) < w.v * delta * 0.3:
				w.i = (w.i + 1) % w.path.size()


func _chat(id: String, who: String, lines: Array) -> void:
	var p: Person = world._people[id]
	p.wave = 1.0
	world._turn_to(p)
	world._focus = p
	var said: Array = [lines.pick_random()]
	if Game.friends.get(who, 0) >= 3 and randf() < 0.5:
		said = ["Schön, dass du da bist! Mit dir ist Wildbrook wieder ein richtiges Dorf."]
	world.menu_opened()
	for l: String in said:
		p.talking = clampf(l.length() * 0.045, 0.8, 4.0)
		world._talking = true
		await WasdUi.say("Opa Karl" if who == "Karl" else who, l)
		world._talking = false
		p.talking = 0.0
	world.menu_closed()


# --- animals of the farm --------------------------------------------------------

func stock() -> void:
	for c in critters.duplicate():
		if not Game.critters.has(c.data.id) or not is_same(Game.critters[c.data.id], c.data):
			critters.erase(c)
			c.queue_free()
	for id: int in Game.critters:
		if not critters.any(func(c: Critter) -> bool: return is_same(c.data, Game.critters[id])):
			var c := Critter.new()
			c.player = world.player
			add_child(c)
			c.setup(Game.critters[id])
			critters.append(c)
	refresh()


func refresh() -> void:
	for c in critters:
		c.refresh()
	_field()


func nearest(to: Vector3, best_d: float) -> Array:
	var best := {}
	for c in critters:
		var d := c.position.distance_to(to)
		if c.visible and d < 2.1 and d < best_d:
			best_d = d
			var what: String = "%s: %s einsammeln" % [c.data.name, Critters.item_name(Critters.KINDS[c.data.kind].gives)] if Game.ready_to_give(c.data) else c.data.name
			best = {"text": what, "act": _use.bind(c)}
	if best.is_empty():
		for a in wild:
			var d := a.global_position.distance_to(to)
			if a.can_note() and d * 0.4 < best_d:
				best_d = d * 0.4
				best = {"text": "%s ins Naturbuch zeichnen" % Critters.WILD[a.kind][0], "act": _note.bind(a)}
	if best.is_empty():
		for a in wild:
			var d := a.global_position.distance_to(to)
			if d * 0.4 < best_d and a.can_lure():
				best_d = d * 0.4
				best = {"text": "%s etwas anbieten" % Critters.WILD[a.kind][0], "act": world.realm.lure.bind(a)}
	return [best, best_d]


func _use(c: Critter) -> void:
	if Game.ready_to_give(c.data):
		collect(c)
	else:
		talk(c)


func talk(c: Critter) -> void:
	world._focus = c
	world.player.face(c.position)
	c.busy = 9999.0
	c.visual.nod = 1.0
	Sfx.play(c.data.kind, -5.0)
	menus.critter_card(c)
	var card := menus.card
	await card.tree_exited
	if is_instance_valid(c):
		c.busy = 0.6
	world.player.person.pose = Person.Pose.RIDE if world.player.horse != null else Person.Pose.STAND


func cared(c: Critter, what: String) -> void:
	Sfx.play("eat" if what == "eat" else c.data.kind, -3.0)
	c.visual.nod = 1.0
	c.visual.graze = 1.0 if what == "eat" else 0.0
	world.player.person.pose = Person.Pose.CARE
	world.hearts_at(c.global_position, 3 if what == "pet" else 1, 0.5 + 0.7 / Critters.KINDS[c.data.kind].unit)
	await get_tree().create_timer(1.8).timeout
	if is_instance_valid(c):
		c.visual.graze = 0.0
	if world.player.horse == null:
		world.player.person.pose = Person.Pose.STAND


const TAKE_SOUND := {"egg": "pick", "duck_egg": "pick", "wool": "shears", "angora": "shears", "alpaca_wool": "shears", "milk": "milk", "goat_milk": "milk", "truffle": "dig"}


func collect(c: Critter) -> void:
	world.player.face(c.position)
	world.player.person.pose = Person.Pose.CARE
	c.busy = 1.2
	c.visual.nod = 1.0
	var got := Game.collect(c.data)
	Sfx.play(TAKE_SOUND.get(got[0], "pick"))
	if got[0] == "gold_egg":
		Sfx.play("magic")
		WasdUi.banner("Ein goldenes Ei!", "%s hat etwas ganz Besonderes gelegt" % c.data.name)
	WasdUi.pop("+%d" % got[1], c.global_position + Vector3(0, 1.5, 0), Color("fff0c0"))
	WasdUi.toast("+%d %s" % [got[1], Critters.item_name(got[0])], {"icon": Critters.ITEMS[got[0]][1]})
	c.refresh()
	await get_tree().create_timer(0.8).timeout
	if world.player.horse == null:
		world.player.person.pose = Person.Pose.STAND


func collect_all() -> void:
	var sum := {}
	for c in critters:
		if Game.ready_to_give(c.data):
			var got := Game.collect(c.data)
			sum[got[0]] = sum.get(got[0], 0) + got[1]
			c.refresh()
	var words: Array[String] = []
	for id: String in sum:
		words.append("%d %s" % [sum[id], Critters.item_name(id)])
	Sfx.play("pick")
	WasdUi.toast(", ".join(words), {"icon": "shopping-bag", "tone": "good", "seconds": 4.0})
	Game.save()


## News of the night, one card after another.
func tell_news() -> void:
	var list := _news
	_news = []
	var small: Array = []
	for n: Dictionary in list:
		if n.has("young"):
			small.append(n.young)
		else:
			WasdUi.toast(n.text, {"icon": n.icon, "seconds": 6.0})
	if not small.is_empty():
		menus.young(small)


# --- field --------------------------------------------------------------------

func _bed_text(i: int) -> String:
	if Game.plots.size() <= i:
		return ""
	var p: Dictionary = Game.plots[i]
	if p.crop == "":
		return "Säen"
	var c: Dictionary = Critters.CROPS[p.crop]
	if p.grown >= c.days:
		return "%s ernten" % Critters.item_name(p.crop)
	if not p.wet and weather.get_rain() < 0.2:
		return "%s gießen" % Critters.item_name(p.crop)
	return ""


func _bed(i: int) -> void:
	var p: Dictionary = Game.plots[i]
	world.player.face(world.scenery.beds[i])
	if p.crop == "":
		menus.plant(i)
		return
	if p.grown >= Critters.CROPS[p.crop].days:
		var crop: String = p.crop
		var n := Game.harvest(i)
		_work("pick")
		WasdUi.pop("+%d" % n, world.scenery.beds[i] + Vector3(0, 1.5, 0), Color("fff0c0"), {"size": 1.3})
		WasdUi.toast("+%d %s" % [n, Critters.item_name(crop)], {"icon": Critters.ITEMS[crop][1], "tone": "good"})
	else:
		p.wet = true
		_work("watering")
		_drops(world.scenery.beds[i])
	_field()
	Game.save()


func sow(i: int, crop: String) -> void:
	if Game.plant(i, crop):
		_work("dig")
		_field()
		Game.save()


func _work(sound: String) -> void:
	Sfx.play(sound, -2.0)
	world.player.person.pose = Person.Pose.CARE
	await get_tree().create_timer(0.8).timeout
	if world.player.horse == null:
		world.player.person.pose = Person.Pose.STAND


func _drops(at: Vector3) -> void:
	var p := CPUParticles3D.new()
	p.amount = 40
	p.lifetime = 0.7
	p.one_shot = true
	p.explosiveness = 0.3
	p.mesh = world._puff(0.035, Color(0.6, 0.82, 0.95, 0.9))
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(1.2, 0.1, 0.4)
	p.direction = Vector3.DOWN
	p.spread = 12.0
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.2
	add_child(p)
	p.global_position = at + Vector3(0, 1.3, 0)
	await get_tree().create_timer(1.6).timeout
	p.queue_free()


func _field() -> void:
	for i in 12:
		var p: Dictionary = Game.plots[i]
		_soil[i].visible = p.wet
		var want := ""
		var size := 1.0
		if p.crop != "":
			var c: Dictionary = Critters.CROPS[p.crop]
			var t := clampf(p.grown / c.days, 0.0, 1.0)
			want = "sprout" if t < 0.34 else p.crop
			size = 0.8 + t if t < 0.34 else c.size * (0.45 + 0.55 * t)
		var key := "%s%.2f" % [want, size]
		if _crops[i] != null:
			if _crops[i].get_meta("key") == key:
				continue
			_crops[i].queue_free()
			_crops[i] = null
		if want == "":
			continue
		var root := Node3D.new()
		root.set_meta("key", key)
		add_child(root)
		root.position = world.scenery.beds[i] + Vector3(0, 0.24, 0)
		for k in 4:
			var n := (load("res://models/%s.glb" % want) as PackedScene).instantiate() as Node3D
			root.add_child(n)
			n.position = Vector3(-1.05 + 0.7 * k, 0, 0.12 * (1 if k % 2 else -1))
			n.rotation.y = k * 1.9 + i
			n.scale = Vector3.ONE * 0.01
			create_tween().tween_property(n, "scale", Vector3.ONE * size * (0.92 + 0.05 * k), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.06 * k)
		_crops[i] = root


# --- wood, mushrooms ------------------------------------------------------------

func _shroom_up(s: Array) -> bool:
	var up: bool = Game.picked.get(s[1], -9) < Game.day - 1
	(s[0] as Node3D).visible = up
	return up


func _chop(l: Array) -> void:
	Game.picked[l[1]] = Game.day
	var at := (l[0] as Node3D).position
	# step up to the log, so that the blade reaches it
	var p := world.player
	var off := Vector3(p.position.x - at.x, 0, p.position.z - at.z)
	if off.length() > 1.05:
		var to := at + off.normalized() * 1.0
		to.y = Land.floor_at(to.x, to.z)
		create_tween().tween_property(p, "position", to, 0.2)
	world.player.face(at)
	world.player.locked = true
	world.player.person.hold_axe(true)
	world.player.person.pose = Person.Pose.CHOP
	for k in 3:
		# the blade meets the log at the bottom of each swing
		await get_tree().create_timer(0.3).timeout
		Sfx.play("chop", 0.0, 0.1)
		WasdUi.pop("*", at + Vector3(randf_range(-0.4, 0.4), 0.6, 0), Color("e8c58a"))
		await get_tree().create_timer(0.15).timeout
	await get_tree().create_timer(0.25).timeout
	world.player.person.hold_axe(false)
	var n := randi_range(4, 7)
	Game.add_item("wood", n)
	WasdUi.pop("+%d Holz" % n, at + Vector3(0, 1.4, 0), Color("fff0c0"), {"size": 1.2})
	world.player.person.pose = Person.Pose.STAND
	world.player.locked = false
	Game.save()


# --- fishing --------------------------------------------------------------------

func fish() -> void:
	if _fishing:
		return
	_fishing = true
	var player := world.player
	var here := Vector2(player.position.x, player.position.z)
	var lake := here.distance_to(Land.LAKE) < Land.LAKE_R + 10.0
	var deep := player.position.z < -60.0 or lake
	var mid := Land.POND2 if deep else Land.POND
	if lake:
		mid = here + (Land.LAKE - here).normalized() * 5.5
	player.locked = true
	player.face(Vector3(mid.x, 0, mid.y))
	player.person.pose = Person.Pose.CARE
	if _float == null:
		_float = MeshInstance3D.new()
		var m := SphereMesh.new()
		m.radius = 0.09
		m.height = 0.2
		m.material = HorseVisual._paint(Color("e8452f"), 0.5)
		_float.mesh = m
		add_child(_float)
	_float.visible = true
	_float.position = player.position + Vector3(0, 1.4, 0)
	var goal := Vector3(mid.x + randf_range(-0.8, 0.8), Land.WATER + 0.03, mid.y + randf_range(-0.8, 0.8))
	create_tween().tween_property(_float, "position", goal, 0.6).set_ease(Tween.EASE_IN)
	WasdUi.prompt()
	await get_tree().create_timer(0.6).timeout
	Sfx.play("splash", -8.0)
	WasdUi.hints([["", "Warte auf einen Biss …"]])
	await get_tree().create_timer(randf_range(1.6, 4.2)).timeout
	Sfx.play("splash", -2.0)
	_float.position.y -= 0.12
	Sfx.play("reel", -6.0)
	var q: float = await menus.reel()
	_float.visible = false
	player.person.pose = Person.Pose.STAND
	_fishing = false
	if q < 0.0:
		Sfx.play("splash")
		WasdUi.toast("Entwischt! Vielleicht beim nächsten Mal.", {"icon": "fish"})
		return
	var rare := world.seek.extra("fish", 0.45, q)
	if rare != "":
		Sfx.play("splash")
		Sfx.play("good")
		world.seek.got(rare)
		menus.caught(rare, 0, false)
		Game.stat("fished")
		Game.save()
		return
	var got := Game.catch_fish(q, deep)
	Sfx.play("splash")
	Sfx.play("good")
	if got[0] == "moonfish":
		Sfx.play("magic")
	menus.caught(got[0], got[1], got[2])
	Game.save()


# --- wild animals -----------------------------------------------------------------

func _wildlife() -> void:
	var list: Array = [
		["butterfly", -28, 2, 9, {}], ["butterfly", -56, 2, 8, {"coat": Color("6fa8dc")}], ["butterfly", 8, 12, 12, {"coat": Color("f3e27a")}], ["butterfly", 40, 10, 9, {"coat": Color("ee8fb0")}], ["butterfly", -34, -62, 10, {"coat": Color("b48ae0")}],
		["bird", -24, -4, 5, {}], ["bird", 18, 1, 6, {}], ["bird", 44, -9, 5, {}], ["bird", -33, -71, 5, {}], ["bird", 60, -14, 6, {}],
		["squirrel", -24, -83, 6, {}], ["squirrel", -41, -98, 7, {"coat": Color("7a4a34")}], ["squirrel", 26, 24, 6, {}],
		["hare", 4, 28, 12, {}], ["hare", -12, -50, 9, {}], ["hare", 62, 26, 12, {}],
		["frog", -55.5, -0.5, 1.6, {}], ["frog", -57, -12, 1.6, {"coat": Color("8fb845")}], ["frog", -52, -93, 1.8, {}],
		["hedgehog", -42, -11, 5, {}], ["hedgehog", 36, 10, 6, {}],
		["deer", -34, -92, 9, {}], ["deer", -31, -96, 9, {"antlers": false, "size": 0.9}], ["deer", -46, -108, 8, {}], ["deer", -28, -124, 8, {"antlers": false, "size": 0.88}],
		["fox", -20, -70, 10, {}], ["fox", -54, -120, 9, {}]]
	for a: Array in list:
		var at := Land.vil(a[1], a[2])
		_wild(a[0], Vector3(at.x, Land.floor_at(at.x, at.y), at.y), a[3], a[4])
	for i: int in [0, 1, 3]:
		_wild("owl", world.scenery.perches[i], 0.0, {})
	spirit = HorseVisual.new()
	add_child(spirit)
	var blood := {"genes": Genetics.roll_wild(60.0, 2.0).genes}
	blood.genes["M"] = [1, 1]
	blood["id"] = 7
	blood["needs"] = {"clean": 100.0}
	spirit.show_horse(blood, true)
	spirit.position = Vector3(Land.STONES.x, Land.ground(Land.STONES.x, Land.STONES.y), Land.STONES.y)
	spirit.visible = false
	var glow := OmniLight3D.new()
	glow.light_color = Color("9fc4ff")
	glow.light_energy = 2.2
	glow.omni_range = 9.0
	glow.position = Vector3(0, 2.4, 0)
	spirit.add_child(glow)


func _wild(id: String, at: Vector3, range_m: float, variant: Dictionary) -> void:
	var a := Wild.new()
	a.player = world.player
	add_child(a)
	a.setup(id, at, range_m, variant)
	wild.append(a)


func _note(a: Wild) -> void:
	world.player.face(a.position)
	if Game.see(a.kind):
		Sfx.play("paper")
		Sfx.play("magic", -6.0)
		WasdUi.banner(Critters.WILD[a.kind][0], "Neu im Naturbuch · +40 Münzen")
		Game.save()


func _meet_spirit() -> void:
	var fresh := Game.see("spirit")
	world.player.face(spirit.position)
	if Game.spirit_day == Game.day and not fresh:
		world.notice("Das Mondpferd sieht dich ruhig an. Komm in einer anderen Nacht wieder.", "Mondpferd")
		return
	var treat := "apple" if Game.count("apple") > 0 else ("carrot" if Game.count("carrot") > 0 else "")
	if treat == "":
		world.notice("Das Mondpferd schnuppert an deiner leeren Hand. Ein Apfel oder eine Möhre wäre gut.", "Mondpferd")
		return
	Game.add_item(treat, -1)
	Game.spirit_day = Game.day
	Game.spirit_visits += 1
	Sfx.play("eat")
	Sfx.play("magic")
	spirit.nod = 1.0
	world.hearts_at(spirit.position, 4, 2.0)
	if Game.spirit_visits < 3:
		world.notice(["Ganz vorsichtig nimmt das Mondpferd den Leckerbissen. Es kennt dich jetzt.", "Das Mondpferd legt seine Stirn an deine Schulter. Noch eine Nacht, und es vertraut dir."][Game.spirit_visits - 1], "Mondpferd")
		Game.save()
		return
	if Game.room_left() <= 0:
		Game.spirit_visits = 2
		world.notice("Das Mondpferd möchte mitkommen, aber dein Stall ist voll. Bau ihn aus und komm wieder.", "Mondpferd")
		return
	spirit.visible = false
	var h := Game.make_spirit()
	WasdUi.banner(h.name, "Das Mondpferd zieht zu dir auf den Hof")
	Sfx.play("neigh")


# --- weather and seasons ------------------------------------------------------------

func season_now(fast := false) -> void:
	var s := Game.season()
	var w := Game.weather
	if world.realm.area == "frost" and w != "storm":
		w = "snow"
	weather.fade_to(w, 1.0 if fast else 12.0)
	_tints = {"spring": 1.0 if s == 0 else 0.0, "autumn": 1.0 if s == 2 else 0.0, "snow": (1.0 if Game.weather == "snow" else 0.93) if s == 3 else 0.0}
	# snow lies on the houses too, as a second skin that is only there in winter
	if _roofs.is_empty():
		for n: Node in world.scenery.get_children():
			if n.scene_file_path.get_file().get_basename() in ["farmhouse", "stable", "cottage0", "cottage1", "cottage2", "cottage3", "mill", "well", "coop", "shed", "doghouse", "stall", "stand", "woodgate", "board", "fountain", "bench", "log", "standstone", "cabin", "manor", "royalgate", "pavilion", "gate", "tent", "statue", "cave", "minifountain"]:
				if (n as Node3D).position.z < -148.0 and (n as Node3D).position.x < 28.0:
					# in the Frost Valley it never melts
					var always := ShaderMaterial.new()
					always.shader = preload("res://shaders/snowcap.gdshader")
					for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
						m.material_overlay = always
					continue
				_roofs.append_array(n.find_children("*", "MeshInstance3D", true, false))
	var cap: ShaderMaterial = null
	_cap = null
	if _tints.snow > 0.0:
		cap = ShaderMaterial.new()
		cap.shader = preload("res://shaders/snowcap.gdshader")
		_cap = cap
	for m: MeshInstance3D in _roofs:
		m.material_overlay = cap
	for m: MeshInstance3D in _own_roofs:
		m.material_overlay = cap
	for k: String in _tints:
		RenderingServer.global_shader_parameter_set(k, _tints[k])


func _process(_delta: float) -> void:
	if world == null or world._mode != "play":
		return
	_walk(_delta)
	var hour := world.look.hour
	var p := world.player.position
	for a in wild:
		a.awake = a.awake_at(hour) and (weather.get_rain() < 0.3 or not a.kind in ["butterfly", "bird"]) and not (Game.season() == 3 and a.kind in ["butterfly", "frog", "hedgehog"]) and (not Critters.RARE.has(a.kind) or Critters.rare_out(a.kind, hour))
	for c in critters:
		c.visible = c.position.distance_to(p) < (60.0 if Critters.KINDS[c.data.kind].unit < 2.0 else 40.0)
	var night := hour > 20.5 or hour < 4.5
	spirit.visible = night and Game.spirit_visits < 3 and p.distance_to(spirit.position) < 60.0
	if spirit.visible:
		var to := p - spirit.position
		spirit.rotation.y = rotate_toward(spirit.rotation.y, atan2(to.x, to.z), _delta * 0.8)
		spirit.speed = 0.0
	if Land.WOOD.has_point(Vector2(p.x, p.z)):
		if not Game.nature.has("woods"):
			Game.nature["woods"] = Game.day
			WasdUi.banner("Whisperwood", "Hier flüstern die Bäume")
			Game.tick_goal("wood")
	var deep := 1.0 - clampf(Land.WOOD.get_center().distance_to(Vector2(p.x, p.z)) / 34.0 - 0.6, 0.0, 1.0)
	var wild_land := world.realm.area in ["silver", "frost"]
	Sfx.music("fest" if world.fests.near() else ("beach" if world.realm.area in ["lake", "island"] else "forest") if deep > 0.75 or wild_land or world.realm.area in ["lake", "island"] else ("farm" if not (hour > 21.0 or hour < 5.0) else "night"))
	Sfx.bed("forest", deep * 0.8)
	Sfx.bed("rain", weather.get_rain() * 0.8)


## Buildings of the player carry snow too.
func add_roof(m: MeshInstance3D) -> void:
	_own_roofs[m] = true
	m.material_overlay = _cap


func drop_roof(m: MeshInstance3D) -> void:
	_own_roofs.erase(m)


func cap_of(m: MeshInstance3D) -> Material:
	return _cap if _own_roofs.has(m) else null
