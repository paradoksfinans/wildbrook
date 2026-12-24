class_name Fests
extends Node3D
## The four festivals on the village square, always on the fourth day of a season.

const NAMES: Array[String] = ["Frühlingsfest", "Strandfest", "Erntefest", "Weihnachtsmarkt"]
const SAYS: Array[String] = ["Bunte Eier liegen im ganzen Dorf versteckt", "Musik, Lampions und Tanz bis in die Nacht", "Zeig der Jury, was dein Hof kann", "Lichter, Schnee und kleine Geschenke"]
const EGGS := [[33.4, -8.6], [51.8, -4.0], [47.5, 7.6], [34.2, 8.4], [57.6, 3.4], [28.6, 2.6], [43.0, -9.8], [39.0, 10.6]]
const GIFTS := [["v1", "Lotte", "Für mich? Du bist ein Schatz!"], ["v2", "Karl", "So warme Socken hatte ich lange nicht mehr."], ["v3", "Timmi", "Jaaa! Ein Holzpferd! Es heißt jetzt Moritz."], ["bruno", "Bruno", "Na so was. Da bekomme ich glatt feuchte Augen."], ["alma", "Alma", "Ein neues Halfter! Das passt wunderbar."], ["greta", "Greta", "Meine Hühner und ich danken dir von Herzen."]]

var world: World
var menus := YardMenus.new()
var on := false

var _stage: Node3D
var _eggs: Array = []
var _given := {}
var _busy := false               # the egg hunt or the gifts are under way
var _boxes: Array = []


func setup(w: World) -> void:
	world = w
	menus.world = w
	menus.life = w.life
	menus.realm = w.realm
	menus.yard = w.yard
	add_child(menus)
	for i in EGGS.size():
		var at := Land.vil3(EGGS[i][0], EGGS[i][1])
		w._things.push_front({"at": at, "r": 1.7, "text": "Ein buntes Ei!", "act": _egg.bind(i), "when": func() -> bool: return on and _eggs.size() > i and _eggs[i] != null})
	for g: Array in GIFTS:
		w._things.push_front({"at": w._people[g[0]], "r": 3.2, "text": "%s ein Geschenk geben" % g[1], "act": _gift.bind(g), "when": func() -> bool: return on and _busy and which() == 3 and not _given.has(g[0])})
	Game.day_passed.connect(refresh)


## Which festival belongs to the season of today.
static func which() -> int:
	return Game.season()


static func count() -> int:
	return (Game.day - 1) / Game.SEASON_DAYS


static func today() -> bool:
	return (Game.day - 1) % Game.SEASON_DAYS == 3


func done() -> bool:
	return Game.fest.has(count())


func refresh() -> void:
	on = today()
	_busy = false
	_given = {}
	_eggs = []
	for b: Array in _boxes:
		Land.remove_box(b)
	_boxes = []
	if _stage != null:
		_stage.queue_free()
		_stage = null
	var frieda: Person = world._people["frieda"]
	var at := Land.vil3(38.8, 3.4) if on else Vector3(-34.2, 0, -2.2)
	frieda.position = Vector3(at.x, Land.ground(at.x, at.z), at.z)
	frieda.rotation.y = deg_to_rad(200 if on else -50)
	if on:
		_decorate()


## x and z are spots of the village plan, drawn in by Land.vil(), unless raw.
func _prop(id: String, x: float, z: float, turn := 0.0, size := 1.0, solid := 0.0, raw := false) -> Node3D:
	if not raw:
		var v := Land.vil(x, z)
		x = v.x
		z = v.y
	var n := (load("res://models/%s.glb" % id) as PackedScene).instantiate() as Node3D
	_stage.add_child(n)
	n.position = Vector3(x, Land.ground(x, z), z)
	n.rotation.y = deg_to_rad(turn)
	n.scale = Vector3.ONE * size
	if solid > 0.0:
		_boxes.append(Land.add_box(x, z, solid, solid))
	return n


func _light(x: float, z: float, high: float, c := Color(1.0, 0.75, 0.45)) -> void:
	var v := Land.vil(x, z)
	x = v.x
	z = v.y
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = 1.7
	l.omni_range = 8.0
	_stage.add_child(l)
	l.position = Vector3(x, Land.ground(x, z) + high, z)


## A round paper lantern that shines by itself.
func _lantern(at: Vector3, c: Color) -> void:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.2
	s.height = 0.34
	s.radial_segments = 12
	s.rings = 6
	var mat := HorseVisual._paint(c, 0.7)
	mat.emission_enabled = true
	mat.emission = c
	mat.emission_energy_multiplier = 0.65
	s.material = mat
	m.mesh = s
	_stage.add_child(m)
	m.position = at


func _decorate() -> void:
	_stage = Node3D.new()
	add_child(_stage)
	var c := Land.PLAZA
	for a: Array in [[35.0, -6.0, 40], [49.0, -6.4, -35], [34.6, 8.8, -30], [49.6, 8.6, 30]]:
		_prop("bunting", a[0], a[1], a[2])
		for k in 5:
			var off := Vector2.RIGHT.rotated(-deg_to_rad(a[2])) * (k - 2) * 0.85
			var at := Land.vil(a[0], a[1]) + off
			_lantern(Vector3(at.x, Land.ground(at.x, at.y) + 1.72 + 0.14 * absf(k - 2), at.y), Color.from_hsv(fmod(0.02 + 0.17 * k + a[0] * 0.01, 1.0), 0.62, 1.0))
		_light(a[0], a[1], 2.0, Color(1.0, 0.65, 0.45))
	_prop("tent", 31.6, -2.6, 90, 0.82, 3.0)
	match which():
		0:
			_prop("maypole", 48.2, -0.6, 0, 1.0, 0.6)
			for k in 18:
				var a := k * TAU / 18.0
				_prop("tulips", c.x + cos(a) * 3.2, c.y + sin(a) * 3.2, k * 50.0, 1.0, 0.0, true)
			for p: Array in [[36.4, 6.8], [46.8, -5.6], [51.0, 5.0]]:
				_prop("flowerpot", p[0], p[1], 0, 1.2)
		1:
			_prop("maypole", 48.2, -0.6, 0, 1.0, 0.6)
			for p: Array in [[36.2, -5.2], [50.6, 4.6]]:
				_prop("palm", p[0], p[1], p[0] * 20.0, 0.8, 0.5)
			for p: Array in [[35.4, 6.0], [46.2, 7.2], [47.0, -6.0]]:
				_prop("parasol", p[0], p[1], 0)
			for p: Array in [[38.0, -6.2], [44.8, -6.4], [34.0, 2.8], [50.8, 0.4]]:
				_prop("flag", p[0], p[1], 0)
		2:
			for p: Array in [[35.6, -5.4], [36.6, -6.0], [36.0, -4.6], [46.6, -6.0], [47.4, -5.6], [51.0, 5.2], [50.2, 5.9], [35.2, 6.6], [34.4, 6.0]]:
				_prop("pumpkin", p[0], p[1], p[0] * 77.0, 1.3)
			for p: Array in [[47.6, -7.0], [51.6, 3.8], [34.0, 7.4]]:
				_prop("haybale", p[0], p[1], p[0] * 30.0, 1.0, 1.2)
			for p: Array in [[35.0, -6.2], [48.6, -6.2], [33.6, 6.6]]:
				_prop("corn", p[0], p[1], 0, 1.1)
			_prop("crate", 46.0, 7.0, 20, 1.0, 0.8)
			_prop("scarecrow", 51.8, 6.2, 210)
		3:
			_prop("xmastree", 48.4, -1.0, 0, 1.25, 2.0)
			_light(48.4, -1.0, 3.0)
			for p: Array in [[36.0, -5.2], [50.8, 5.0], [34.2, 6.4]]:
				_prop("snowman", p[0], p[1], p[0] * 40.0)
			for p: Array in [[46.8, 0.6], [47.2, -2.4], [50.0, 0.2], [49.8, -2.6], [46.4, -1.0]]:
				_prop("gift", p[0], p[1], p[0] * 90.0)
	# guests
	for k in 8:
		var p := Person.new()
		_stage.add_child(p)
		var a := k * TAU / 8.0 + 0.15
		var at := c + Vector2(cos(a), sin(a)) * (5.6 + 0.7 * (k % 2))
		p.position = Vector3(at.x, Land.ground(at.x, at.y), at.y)
		p.rotation.y = atan2(c.x - at.x, c.y - at.y)
		p.pose = Person.Pose.CHEER if k % 3 else Person.Pose.STAND
		var hue := Color.from_hsv(fmod(k * 0.137 + 0.02, 1.0), 0.6, 0.95)
		p.dress({"shirt": hue, "vest": hue.darkened(0.25), "band": Color.from_hsv(fmod(k * 0.137 + 0.5, 1.0), 0.6, 0.95), "pants": [Color("4b5568"), Color("6a4d86"), Color("4f7a5a")][k % 3], "wear": ["hat", "cap", "", ""][k % 4], "style": ["Short", "Long", "Bob", "Braids", "Bun"][k % 5],
			"on": [["Scarf"], ["VestPart"], ["Skirt", "Scarf"], []][k % 4], "hair": [Color("2c211d"), Color("6b4128"), Color("c99a55"), Color("c4562f")][k % 4], "skin": [Color("e8b48c"), Color("a56e4c"), Color("efc3a0"), Color("7c4c34")][(k * 3) % 4], "size": 0.9 + 0.03 * (k % 5)})
	_confetti(Vector3(c.x, 6.0, c.y), 60, false)


func _confetti(at: Vector3, n: int, once: bool) -> void:
	var p := CPUParticles3D.new()
	p.amount = n
	p.lifetime = 5.0
	p.one_shot = once
	p.explosiveness = 0.7 if once else 0.0
	var q := QuadMesh.new()
	q.size = Vector2(0.11, 0.11)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.material = m
	p.mesh = q
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(9, 0.5, 8)
	p.gravity = Vector3(0, -0.9, 0)
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.6
	p.angular_velocity_min = -220.0
	p.angular_velocity_max = 220.0
	p.particle_flag_rotate_y = true
	var g := Gradient.new()
	g.set_color(0, Color("ff5a7a"))
	g.set_color(1, Color("4fb0ff"))
	for k in 4:
		g.add_point(0.2 + 0.2 * k, [Color("ffc93e"), Color("5fd06a"), Color("b07af0"), Color("ff9a3c")][k])
	p.color_initial_ramp = g
	_stage.add_child(p)
	p.position = at


# --- what one does there ----------------------------------------------------------------

## Frieda opens the festival.
func talk() -> void:
	world.menu_opened()
	var w := which()
	var todo: String = ["Eier suchen", "Mittanzen", "Etwas vorzeigen", "Geschenke verteilen"][w]
	var line: String = ["Willkommen zum Frühlingsfest! Acht bunte Eier sind im Dorf versteckt. Findest du alle?", "Das Strandfest ist eröffnet! Tanz mit uns, die Musik spielt schon.", "Erntefest! Zeig der Jury das Beste von deinem Hof.", "Frohe Weihnachten! Magst du sechs Geschenke im Dorf verteilen?"][w]
	if done():
		line = "Was für ein schönes Fest! Auf dem Markt zahlen heute alle mehr als sonst."
	elif _busy:
		line = "Du bist ja schon mittendrin! Schau dich gut im Dorf um."
	var picks: Array = (["Zum Festmarkt", "Bis später!"] if done() or _busy else [todo, "Zum Festmarkt", "Bis später!"])
	var k: int = await WasdUi.say("Frieda", line, picks)
	world.menu_closed()
	match picks[k] if k >= 0 and k < picks.size() else "":
		"Zum Festmarkt": market()
		"Eier suchen": _hunt()
		"Mittanzen": _dance()
		"Etwas vorzeigen": _show()
		"Geschenke verteilen":
			_busy = true
			Sfx.play("magic", -4.0)
			WasdUi.toast("Bring Lotte, Karl, Timmi, Bruno, Alma und Greta je ein Geschenk.", {"icon": "gift", "seconds": 6.0})


func _finish(coins: int, text: String) -> void:
	Game.fest[count()] = Game.day
	_busy = false
	Game.earn(coins)
	Sfx.play("cheer")
	Sfx.play("magic")
	_confetti(world.player.position + Vector3(0, 5, 0), 140, true)
	WasdUi.banner(NAMES[which()], "%s +%d Münzen" % [text, coins])
	Game.tick_goal("fest")
	Game.save()


func _hunt() -> void:
	_busy = true
	_eggs = []
	for i in EGGS.size():
		var e := _prop("egg", EGGS[i][0], EGGS[i][1], i * 40.0, 2.6)
		var c := Color.from_hsv(i / 8.0, 0.62, 1.0)
		for m: MeshInstance3D in e.find_children("*", "MeshInstance3D", true, false):
			m.material_override = HorseVisual._paint(c, 0.45)
		_eggs.append(e)
	WasdUi.toast("Acht Eier liegen im Dorf. Viel Spaß beim Suchen!", {"icon": "egg", "seconds": 5.0})


func _egg(i: int) -> void:
	var e: Node3D = _eggs[i]
	_eggs[i] = null
	world.player.face(e.position)
	Sfx.play("pick")
	var t := create_tween()
	t.tween_property(e, "position:y", e.position.y + 1.4, 0.3)
	t.parallel().tween_property(e, "scale", Vector3.ONE * 0.1, 0.4)
	t.tween_callback(e.queue_free)
	var left := _eggs.filter(func(x: Variant) -> bool: return x != null).size()
	Game.earn(30)
	if left == 0:
		Game.add_item("gold_egg", 1)
		_finish(500, "Alle Eier gefunden! Dazu ein goldenes Ei.")
	else:
		WasdUi.pop("Noch %d" % left, world.player.position + Vector3(0, 2.2, 0), Color("fff0c0"))


func _gift(g: Array) -> void:
	_given[g[0]] = true
	Game.friends[g[1]] = Game.friends.get(g[1], 0) + 1
	var p: Person = world._people[g[0]]
	p.wave = 1.0
	Sfx.play("paper")
	world.hearts_at(p.global_position, 4, 1.8)
	await world._say(g[1], [g[2]])
	if _given.size() == GIFTS.size():
		Game.add_item("jewel", 1)
		_finish(700, "Alle freuen sich! Für dich liegt ein Schmuckstück unter dem Baum.")


func _dance() -> void:
	world.menu_opened()
	var box := PanelContainer.new()
	var body := menus._col(8)
	body.add_child(menus._label("Tanz mit!", "HeaderMedium"))
	body.add_child(menus._label("Tipp auf die Spur, wenn der Pfeil die Linie trifft." if Touch.on else "Drück W, A, S oder D, wenn der Pfeil die Linie trifft.", "MutedLabel"))
	var d := Dance.new()
	body.add_child(d)
	box.add_child(body)
	WasdUi.open(box, 0.0, "right")
	world.player.person.pose = Person.Pose.CHEER
	var part: float = await d.done
	world.player.person.pose = Person.Pose.STAND
	WasdUi.close(box)
	world.menu_closed()
	_finish(roundi((150 + 650 * part) / 10.0) * 10, ["Schön, dass du dabei warst!", "Gut getanzt!", "Das ganze Dorf hat mitgeklatscht!"][clampi(int(part * 3.0), 0, 2)])


## Arrows fall toward a line; the closer the press, the better.
class Dance:
	extends Control
	signal done(part: float)
	const KEYS := {KEY_A: 0, KEY_LEFT: 0, KEY_S: 1, KEY_DOWN: 1, KEY_W: 2, KEY_UP: 2, KEY_D: 3, KEY_RIGHT: 3}
	const ICONS: Array[String] = ["arrow-left", "arrow-down", "arrow-up", "arrow-right"]
	const TONES: Array[Color] = [Color("ff6b8a"), Color("4fb0ff"), Color("ffc23e"), Color("5fcf6a")]
	const BEAT := 0.62
	var _notes: Array = []
	var _t := -1.6
	var _sum := 0.0
	var _flash := [0.0, 0.0, 0.0, 0.0]
	var _over := false
	var _pics: Array = []

	func _init() -> void:
		custom_minimum_size = Vector2(320, 380)
		for i in 26:
			_notes.append({"at": i * BEAT * (1.0 if i < 14 else 0.86) + (0.0 if i < 14 else 14 * BEAT * 0.14), "lane": randi() % 4, "hit": -1.0})
		for i in 4:
			_pics.append(WasdUi.icon(ICONS[i], Color.WHITE, 34))

	func _process(delta: float) -> void:
		_t += delta
		for k in 4:
			_flash[k] = maxf(_flash[k] - delta * 4.0, 0.0)
		for n: Dictionary in _notes:
			if n.hit < 0.0 and _t > n.at + 0.3:
				n.hit = 0.0
		queue_redraw()
		if not _over and _t > _notes[-1].at + 0.8:
			_over = true
			done.emit(_sum / _notes.size())

	func _input(e: InputEvent) -> void:
		var lane := -1
		if e is InputEventScreenTouch and e.pressed and get_global_rect().grow(20).has_point(e.position):
			lane = clampi(int((e.position.x - global_position.x) / size.x * 4.0), 0, 3)
		elif e is InputEventKey and e.pressed and not e.echo:
			lane = KEYS.get(e.physical_keycode if e.physical_keycode != 0 else e.keycode, -1)
		if lane < 0:
			return
		get_viewport().set_input_as_handled()
		_flash[lane] = 1.0
		for n: Dictionary in _notes:
			if n.hit < 0.0 and n.lane == lane and absf(_t - n.at) < 0.26:
				n.hit = 1.0 if absf(_t - n.at) < 0.1 else 0.65
				_sum += n.hit
				Sfx.play("good", 0.0 if n.hit == 1.0 else -5.0, 0.0)
				return
		Sfx.play("miss", -8.0)

	func _draw() -> void:
		var w := size.x / 4.0
		var line := size.y - 56.0
		for k in 4:
			draw_rect(Rect2(k * w + 4, 0, w - 8, size.y), Color(TONES[k], 0.10 + 0.25 * _flash[k]), true)
			draw_circle(Vector2((k + 0.5) * w, line), 27.0, Color(TONES[k], 0.35 + 0.4 * _flash[k]), true, -1.0, true)
		for n: Dictionary in _notes:
			var y: float = line - (n.at - _t) * 190.0
			if y < -30.0 or y > size.y + 20.0 or n.hit > 0.0:
				continue
			var c := Vector2((n.lane + 0.5) * w, y)
			draw_circle(c, 24.0, Color(TONES[n.lane], 1.0 if n.hit < 0.0 else 0.25), true, -1.0, true)
			draw_texture(_pics[n.lane], c - _pics[n.lane].get_size() * 0.5)


## The jury looks at one thing from the farm.
func _show() -> void:
	var fit: Array = Critters.ITEMS.keys().filter(func(id: String) -> bool: return Game.count(id) > 0 and not id in ["hay", "wood", "ore"])
	if fit.is_empty():
		world.notice("Bring etwas mit, das dein Hof hergibt: Gemüse, Käse, Kuchen oder Wolle.", "Frieda")
		return
	fit.sort_custom(func(a: String, b: String) -> bool: return Critters.ITEMS[a][2] > Critters.ITEMS[b][2])
	var box := PanelContainer.new()
	var body := menus._col(10)
	body.add_child(menus._label("Was zeigst du der Jury?", "HeaderMedium"))
	body.add_child(menus._label("Selbst Gemachtes kommt besonders gut an.", "MutedLabel"))
	var col := menus._col(6)
	for id: String in fit:
		var row: Array = menus._line(id, "Wert %d Münzen" % Critters.ITEMS[id][2])
		(row[0] as Control).custom_minimum_size.x = 460
		row[0].add_child(menus._button("Vorzeigen", "", "accent", func() -> void:
			menus._close(box)
			_judge(id)))
		col.add_child(row[0])
	body.add_child(menus._scroll(col, 360))
	body.add_child(menus._button("Später", "", "quiet", func() -> void: menus._close(box)))
	box.add_child(body)
	menus._open(box, func() -> void: menus._close(box))


func _judge(id: String) -> void:
	Game.add_item(id, -1)
	var made := Craft.RECIPES.values().any(func(l: Array) -> bool: return l.any(func(r: Array) -> bool: return r[0] == id))
	var points := clampf(sqrt(Critters.ITEMS[id][2]) * 4.6 + (14.0 if made else 0.0) + randf_range(-4.0, 6.0), 20.0, 100.0)
	var rivals := [["Bruno", randf_range(52, 74)], ["Alma", randf_range(44, 68)], ["Greta", randf_range(38, 62)], ["Hanna", randf_range(60, 84)]]
	rivals.append(["Du", points])
	rivals.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	var place := 0
	var stats: Array = []
	for i in rivals.size():
		stats.append(["%d. %s" % [i + 1, rivals[i][0]], "%d Punkte" % roundi(rivals[i][1])])
		if rivals[i][0] == "Du":
			place = i
	await world._say("Frieda", ["Die Jury probiert, schaut, flüstert und schreibt …"])
	world.menu_opened()
	var r: Variant = WasdUi.results_screen({"title": ["Der erste Preis!", "Zweiter Platz", "Dritter Platz", "Vierter Platz", "Fünfter Platz"][place], "kicker": "Erntefest · " + Critters.item_name(id), "stars": maxi(3 - place, 0), "stats": stats, "items": [{"id": "ok", "text": "Danke!", "icon": "check"}], "back": "ok"})
	await r.chosen
	world.menu_closed()
	_finish([1000, 600, 400, 200, 150][place], "Was für eine Ernte!")


## Everybody pays 40 percent more today.
func market() -> void:
	var box := PanelContainer.new()
	var body := menus._col(10)
	body.add_child(menus._label("Festmarkt", "HeaderMedium"))
	body.add_child(menus._label("Heute zahlen alle vierzig Prozent mehr als Bruno.", "MutedLabel"))
	var col := menus._col(6)
	col.custom_minimum_size.x = 500
	for id: String in Critters.ITEMS:
		if Game.count(id) <= 0:
			continue
		var pay := roundi(Critters.ITEMS[id][2] * 1.4 * minf(Trade.factor(id) + 0.2, 1.2))
		var row: Array = menus._line(id, "%d Stück · je %d Münzen" % [Game.count(id), pay])
		var b: Button = menus._button("Alle verkaufen", "coins", "", func() -> void: pass)
		b.pressed.connect(func() -> void:
			var n := Game.count(id)
			Game.add_item(id, -n)
			Game.earn(n * pay, "Feste")
			Sfx.play("coins")
			b.disabled = true)
		row[0].add_child(b)
		col.add_child(row[0])
	if col.get_child_count() == 0:
		col.add_child(menus._label("Deine Tasche ist leer.", "MutedLabel"))
	body.add_child(menus._scroll(col, 380))
	var bye := func() -> void:
		menus._close(box)
		Game.save()
	body.add_child(menus._button("Schließen", "", "quiet", bye))
	box.add_child(body)
	menus._open(box, bye)


## Is the player close enough to hear the music?
func near() -> bool:
	return on and Vector2(world.player.position.x, world.player.position.z).distance_to(Land.PLAZA) < 30.0