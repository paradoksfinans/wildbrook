class_name World
extends Node3D
## The valley in play: light, camera, people, what can be used, and the flow from title to race and back.

const DAY_MINUTES := 18.0

var look: WasdLook3D
var scenery: Scenery
var player: Player
var camera := Camera3D.new()
var menus := Menus.new()
var vivid := Vivid.new()
var life := Life.new()
var realm := Realm.new()
var contests := Contests.new()
var yard := Yard.new()
var fests := Fests.new()
var seek := Seek.new()
var horses: Array[Horse] = []
var race: Race

var _yaw := 0.0
var _pitch := 0.46
var _dist := 12.5
var _aim := Vector3.ZERO
var _drag := false
var _mode := "title"             # title, play, race
var _menus_open := 0
var _things: Array = []          # what E can use: {"at": Vector3 or Node3D, "r": m, "text": String, "act": Callable}
var _near := {}
var _last_hour := 8.0
var _talking := false
var _lunged: Horse
var _lunge_center := Vector3.ZERO
var _lunge_a := 0.0
var _focus: Node3D
var _people := {}

var _coins: WasdStat
var _clock: WasdStat
var _bag := {}
var _goals: WasdPanel


func _ready() -> void:
	MenuArt.setup()
	WasdUi.look = "farm"
	WasdUi.accent = Color("e0683f")
	WasdUi.sounds = true
	Land.build()
	look = WasdLook3D.new()
	look.look = "golden_hour"
	look.day_peak_azimuth = 205.0
	look.day_peak_elevation = 48.0
	look.day_looks = [[0.0, "night"], [5.3, "night"], [6.5, "golden_hour"], [9.6, "noon"], [15.0, "noon"], [17.6, "golden_hour"], [18.5, "sunset"], [19.4, "night"], [24.0, "night"]]
	look.fog_strength = 0.6
	look.sun_strength = 1.2
	look.ambient_strength = 0.8
	look.view_distance = 420.0
	look.quality = 1
	vivid.look = look
	vivid.world = self
	add_child(vivid)
	add_child(look)
	scenery = Scenery.new()
	add_child(scenery)
	scenery.build()
	camera.fov = 42.0
	camera.far = 700.0
	add_child(camera)
	camera.make_current()
	player = Player.new()
	add_child(player)
	player.position = Vector3(-36.5, 0, -4.5)
	add_child(menus)
	menus.world = self
	_cast()
	add_child(life)
	life.setup(self)
	add_child(realm)
	realm.setup(self)
	add_child(contests)
	contests.setup(self)
	add_child(yard)
	yard.setup(self)
	add_child(fests)
	fests.setup(self)
	add_child(seek)
	seek.setup(self)
	_smoke()
	_fireflies()
	look.night_changed.connect(scenery.night)
	look.hour = 9.0
	look.sun.directional_shadow_max_distance = 75.0
	look.sun.shadow_blur = 1.6
	Game.horses_changed.connect(_stock)
	Game.goal_changed.connect(_show_goal)
	Game.goal_done.connect(func(_t: String, _r: int) -> void:
		if Game.goal >= Game.GOALS.size():
			_finale())
	Game.goal_done.connect(func(text: String, reward: int) -> void:
		Sfx.play("magic", -3.0)
		WasdUi.toast("Geschafft! " + ("+%d Münzen" % reward if reward > 0 else ""), {"icon": "circle-check", "tone": "good", "seconds": 3.5}))
	Game.changed.connect(_show_numbers)
	_title()
	if OS.has_feature("web"):
		# the page keeps its loading picture until the valley stands
		await get_tree().process_frame
		await get_tree().process_frame
		JavaScriptBridge.eval("window.wildbrookReady && window.wildbrookReady()")


# --- title --------------------------------------------------------------------

func _title() -> void:
	_mode = "title"
	player.visible = false
	Sfx.music("farm")
	Sfx.bed("birds", 0.9)
	var items: Array = []
	if Game.has_save():
		items.append({"id": "load", "text": "Weiterspielen", "icon": "play", "kind": "accent"})
		items.append({"id": "new", "text": "Neues Spiel", "icon": "sprout"})
	else:
		items.append({"id": "new", "text": "Neues Spiel", "icon": "play", "kind": "accent"})
	items.append({"id": "options", "text": "Einstellungen", "icon": "settings"})
	items.append({"id": "about", "text": "Über das Spiel", "icon": "info"})
	items.append({"id": "quit", "text": "Beenden", "icon": "log-out"})
	var t: Variant = WasdUi.title_screen({"title": "Wildbrook", "subtitle": "Pflegen, züchten, entdecken", "items": items, "side": "left", "footer": "Version " + str(ProjectSettings.get_setting("application/config/version"))})
	# a light teal veil behind the words instead of a dark one: the valley stays bright
	for veil: TextureRect in (t as Node).find_children("*", "TextureRect", true, false):
		var fall := veil.texture as GradientTexture2D
		if fall != null and fall.gradient.get_color(0).a > 0.5:
			fall.gradient.set_color(0, Color(0.02, 0.24, 0.30, 0.58))
			fall.gradient.set_color(1, Color(0.05, 0.35, 0.40, 0.0))
	MenuArt.title(t)
	var id: String = await t.chosen
	if id == "about":
		await realm.menus.letter("Wildbrook", "Ein ruhiges Spiel über einen alten Hof und ein ganzes Tal voller Tiere.\n\nAlle Figuren, Tiere, Orte und Wettbewerbe sind für dieses Spiel erfunden und gebaut. Kein Tier leidet oder stirbt hier.\n\nGebaut mit der Godot Engine und WASD Engine. Klänge und Musik mit ElevenLabs.")
		_title()
		return
	if id == "new" and Game.has_save():
		if not await WasdUi.confirm("Ein neues Spiel ersetzt deinen Spielstand.", "Neu beginnen", "Zurück"):
			_title()
			return
	var sex := ""
	if id != "load" or not Game.has_save():
		sex = await _pick_hero()
		if sex == "":
			_title()
			return
	await WasdUi.fade(Color("f6ead2"), 0.5).finished
	if id == "load" and Game.load_game():
		_begin(false)
	else:
		Game.new_game()
		if sex != "":
			Game.outfit.sex = sex
			Game.outfit.style = "Short" if sex == "m" else "Long"
		_begin(true)
	WasdUi.clear(0.8)


## Before a new game: who takes over the farm, a young man or a young woman. Returns "m", "w", or "" for back.
func _pick_hero() -> String:
	var p := WasdUi.panel("Wer übernimmt den Hof?")
	p.text("Such dir deine Spielfigur aus. Frisur und Kleidung kannst du später im Kleiderschrank ändern.")
	p.item("m", "Bauer (männlich)", "", "user-round")
	p.item("w", "Bäuerin (weiblich)", "", "user-round")
	p.button("back", "Zurück", "quiet")
	p.back = "back"
	WasdUi.open(p)
	var id: String = await p.pressed
	WasdUi.close(p)
	return "" if id == "back" else id


func _begin(fresh: bool) -> void:
	_mode = "play"
	player.visible = true
	player.locked = false
	look.hour = Game.hour
	look.day_minutes = DAY_MINUTES
	_last_hour = Game.hour
	player.wear_outfit()
	_stock()
	life.stock()
	realm.refresh()
	yard.refresh()
	fests.refresh()
	seek.refresh()
	life.season_now(true)
	_hud()
	_refresh_plants()
	_aim = player.position + Vector3(0, 1.2, 0)
	WasdUi.pause_on({"title": "Pause", "items": [{"id": "resume", "text": "Weiter", "icon": "play"}, {"id": "herd", "text": "Meine Tiere", "icon": "paw-print"},
		{"id": "office", "text": "Hofbuch", "icon": "notebook"}, {"id": "options", "text": "Einstellungen", "icon": "settings"},
		{"id": "menu", "text": "Speichern und zum Titel", "icon": "house"}]})
	if not WasdUi.pause_chosen.is_connected(_on_pause):
		WasdUi.pause_chosen.connect(_on_pause)
	if fresh:
		player.face(_people["frieda"].position)


func _on_pause(id: String) -> void:
	if id in ["herd", "office"] and _mode == "play" and not player.locked:
		yard.menus.call(id)
	if id == "menu":
		Game.hour = look.hour
		Game.save()
		get_tree().reload_current_scene()


# --- interface in play --------------------------------------------------------

func _hud() -> void:
	WasdUi.clear_hud()
	_goals = WasdUi.panel("Nächstes Ziel", "top_left")
	_goals.width = 310
	_coins = WasdUi.stat("coins", Game.coins)
	_coins.tone = Color("e0a02c")
	_clock = WasdUi.stat("sun", "")
	_clock.tone = Color("e0a02c")
	var row: Variant = WasdUi.row("top_right")
	_bag = {}
	for id: Array in [["hay", "wheat", Color("d9a520")], ["carrot", "carrot", Color("e87f2f")], ["apple", "apple", Color("d8402f")]]:
		var s: WasdStat = WasdUi.stat(id[1], Game.items[id[0]], row)
		s.tone = id[2]
		_bag[id[0]] = s
	_keys()
	_show_goal()
	_show_numbers()


## The numbers on the right make room for a card that opens there.
func side_stats(on: bool) -> void:
	for c: Control in [_coins, _clock] + _bag.values():
		if c != null and is_instance_valid(c):
			c.visible = on


func _keys() -> void:
	if player.horse != null:
		WasdUi.hints([["WASD", "Reiten"], ["Umschalt", "Galopp"], ["E", "Absteigen"], ["M", "Karte"]])
	else:
		WasdUi.hints([["WASD", "Gehen"], ["E", "Benutzen"], ["T", "Tiere"], ["J", "Hofbuch"], ["B", "Tasche"], ["N", "Naturbuch"], ["M", "Karte"], ["H", "Bauen"], ["Maus rechts", "Umsehen"]])


func _show_goal() -> void:
	if _goals == null or not is_instance_valid(_goals) or _mode != "play":
		return
	_goals.clear()
	if Game.goal >= Game.GOALS.size():
		_goals.text("Alle Ziele erreicht. Das Tal kennt deinen Namen!")
		return
	var g: Dictionary = Game.GOALS[Game.goal]
	_goals.text(g.text)
	if g.need > 1:
		_goals.row("n", "Fortschritt", "%d / %d" % [Game.goal_count, g.need])
	if g.reward > 0:
		_goals.row("r", "Belohnung", str(g.reward), "coins")


func _show_numbers() -> void:
	if _mode != "play" or _coins == null or not is_instance_valid(_coins):
		return
	_coins.value = Game.coins
	for id: String in _bag:
		_bag[id].value = Game.items[id]


func notice(text: String, who := "") -> void:
	if who != "" and not who in ["Zuchtbuch", "Mondpferd"]:
		_say(who, [text])
		return
	menu_opened()
	await WasdUi.alert(text, "Gut", who)
	menu_closed()


func _say(who: String, lines: Array) -> void:
	menu_opened()
	for l: String in lines:
		await _line(who, l)
	menu_closed()


## One spoken line; E reads on, like Space and Enter.
func _line(who: String, text: String) -> void:
	_talking = true
	var p: Person = _people.get(who.to_lower())
	if p != null:
		p.talking = clampf(text.length() * 0.045, 0.8, 4.0)
	await WasdUi.say(who, text)
	if p != null:
		p.talking = 0.0
	_talking = false


func _input(e: InputEvent) -> void:
	if _talking and e.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		for down: bool in [true, false]:
			var a := InputEventAction.new()
			a.action = "ui_accept"
			a.pressed = down
			Input.parse_input_event(a)


func menu_opened() -> void:
	_menus_open += 1
	if _menus_open == 1 and _mode == "play":
		WasdUi.hints([])
	player.locked = true
	WasdUi.prompt()


func menu_closed() -> void:
	_menus_open = maxi(_menus_open - 1, 0)
	if _menus_open == 0:
		_focus = null
		if _mode == "play":
			# the key that closed the menu must not open the next thing
			await get_tree().create_timer(0.15).timeout
			if _menus_open == 0 and _mode == "play":
				player.locked = false
				_keys()


# --- people -------------------------------------------------------------------

func _cast() -> void:
	_person("frieda", Vector3(-34.2, 0, -2.2), -50, {"skin": Color("eebf9f"), "shirt": Color("f3e6d4"), "vest": Color("7d5a9c"), "pants": Color("6a4d86"), "hair": Color("d9d4cf"),
		"band": Color("f0b93e"), "style": "Bun", "wear": "", "on": ["VestPart", "Scarf", "Skirt", "Glasses"], "size": 0.96})
	_person("bruno", Land.vil3(31.5, -9.4), 25, {"skin": Color("d79a72"), "shirt": Color("5d8f63"), "pants": Color("6b5138"), "hair": Color("3a2a22"),
		"hat": Color("7c5a3c"), "band": Color("c4523d"), "apron": Color("f5ead2"), "style": "Short", "wear": "cap", "on": ["Apron", "Moustache"], "size": 1.07})
	_person("alma", Land.vil3(57.2, -5.2), -60, {"skin": Color("9a6648"), "shirt": Color("e2795a"), "vest": Color("3f6f86"), "pants": Color("6d5138"), "hair": Color("2a1d1a"),
		"hat": Color("c08a4e"), "band": Color("f3e3c3"), "style": "Braids", "wear": "hat", "on": ["VestPart", "Scarf"]})
	_person("jonas", Vector3(30.5, 0, -17.0), -20, {"skin": Color("f3c6a3"), "shirt": Color("f3e9d4"), "vest": Color("c4523d"), "pants": Color("4b5568"), "hair": Color("c9773a"),
		"hat": Color("5a6b82"), "band": Color("3f6f86"), "style": "Short", "wear": "cap", "on": ["VestPart", "Scarf", "Beard"], "size": 1.03})
	_thing(_people["frieda"], 3.2, "Mit Frieda sprechen", _talk_frieda)
	_thing(_people["bruno"], 3.2, "Futterladen", func() -> void: _hello("bruno", life.menus.shop))
	_thing(_people["alma"], 3.2, "Almas Gestüt", func() -> void: _hello("alma", menus.breeder))
	_thing(_people["jonas"], 3.2, "Rennen reiten", func() -> void: _hello("jonas", menus.race_desk))
	_thing(Vector3(-40, 0, -7.4), 2.6, "Schlafen gehen", _sleep)
	_thing(Vector3(-20, 0, -9.4), 3.2, "Stall und Zuchtbuch", menus.stable_desk)
	for t: Array in scenery.apple_trees:
		_thing(t[0], 2.0, "Äpfel pflücken", _pick.bind(t, "apple", 3), func() -> bool: return _ripe(t[1]))
	for c: Array in scenery.carrots:
		_thing(c[0], 1.5, "Möhre ernten", _pick.bind(c, "carrot", 1), func() -> bool: return _ripe(c[1]))
	# villagers who just live here
	_person("v1", Land.vil3(44.5, 4.6), 200, {"shirt": Color("7fb3c4"), "pants": Color("d98a6a"), "skin": Color("f0c09a"), "hair": Color("c99a55"), "band": Color("f3e3c3"), "style": "Bob", "wear": "", "on": ["Skirt", "Scarf"], "size": 0.98})
	_person("v2", Land.vil3(38.6, -3.8), 130, {"shirt": Color("c98d3e"), "pants": Color("5d5348"), "skin": Color("b07a56"), "hair": Color("efe9e0"), "hat": Color("a9855a"), "band": Color("5d7f52"), "style": "Short", "wear": "hat", "on": ["Beard"], "size": 0.97})
	_person("v3", Land.vil3(45.6, 4.0), -60, {"shirt": Color("8fbf6a"), "pants": Color("4b5568"), "skin": Color("f3c6a3"), "hair": Color("8a4a2c"), "style": "Short", "wear": "", "on": [], "size": 0.74})

func _person(id: String, at: Vector3, turn: float, clothes: Dictionary) -> void:
	var p := Person.new()
	add_child(p)
	p.dress(clothes)
	p.look_to = player
	p.position = Vector3(at.x, Land.ground(at.x, at.z), at.z)
	p.rotation.y = deg_to_rad(turn)
	if not id in ["v1", "v2", "v3"]:
		Land.add_circle(at.x, at.z, 0.35)
	_people[id] = p


func _hello(id: String, then: Callable) -> void:
	var p: Person = _people[id]
	p.wave = 1.0
	_turn_to(p)
	_focus = p
	then.call()


func _turn_to(p: Person) -> void:
	var to := player.position - p.position
	create_tween().tween_property(p, "rotation:y", p.rotation.y + angle_difference(p.rotation.y, atan2(to.x, to.z)), 0.35)
	player.face(p.position)


func _talk_frieda() -> void:
	var p: Person = _people["frieda"]
	p.wave = 1.0
	_turn_to(p)
	_focus = p
	if fests.on:
		fests.talk()
		return
	if Game.goal > 0:
		var tips := ["Je mehr ein Pferd dir vertraut, desto leichter fällt das Training.", "Im Windschatten spart dein Pferd Kraft. Häng dich an und zieh erst am Ende vorbei!",
			"Manche Gene schlummern. Zwei Füchse können ein Fohlen mit heller Mähne bekommen.", "Im Rennen gilt: ruhig beginnen, innen laufen, im letzten Bogen Druck machen."]
		_say("Frieda", [tips.pick_random()])
		return
	menu_opened()
	await _line("Frieda", "Willkommen in Wildbrook! Ich bin Frieda, die Bürgermeisterin.")
	await _line("Frieda", "Dieser Hof gehörte deinem Großvater. Ein bisschen Farbe, ein bisschen Geduld, und hier wiehert es wieder.")
	await _line("Frieda", "Drei Pferde suchen ein Zuhause. Eins davon darfst du gleich mitnehmen.")
	var list := Game.starters()
	var h := await menus.starter(list)
	Game.choose_starter(h, list)
	Sfx.play("neigh")
	WasdUi.banner(h.name, "Dein erstes Pferd wartet auf der Koppel")
	menu_closed()
	Game.tick_goal("start")
	Game.save()


# --- things one can use -------------------------------------------------------

func _thing(at: Variant, r: float, text: String, act: Callable, when := Callable()) -> void:
	_things.append({"at": at, "r": r, "text": text, "act": act, "when": when})


func _ripe(id: String) -> bool:
	return Game.picked.get(id, -9) < Game.day


func _pick(what: Array, id: String, n: int) -> void:
	Game.picked[what[1]] = Game.day
	player.face((what[0] as Node3D).position)
	player.person.pose = Person.Pose.CARE
	Sfx.play("pick")
	Game.add_item(id, n)
	WasdUi.pop("+%d" % n, (what[0] as Node3D).global_position + Vector3(0, 1.8, 0), Color("fff0c0"))
	_refresh_plants()
	Game.tick_goal("pick", n)
	await get_tree().create_timer(0.55).timeout
	if player.horse == null:
		player.person.pose = Person.Pose.STAND


func _refresh_plants() -> void:
	for t: Array in scenery.apple_trees:
		(t[0].find_child("Fruits", true, false) as Node3D).visible = _ripe(t[1])
	for c: Array in scenery.carrots:
		(c[0] as Node3D).visible = _ripe(c[1])


func _find_near() -> Dictionary:
	if player.locked or _mode != "play":
		return {}
	if player.horse != null:
		return {"text": "Absteigen", "act": player.dismount}
	var best := {}
	var best_d := 99.0
	# of several horses around, the one the player faces is meant, even a little farther away
	var ahead := player.facing()
	for h in horses:
		var d := h.position.distance_to(player.position)
		var to := h.position - player.position
		to.y = 0.0
		var aim := d * (1.0 + 0.7 * (1.0 - ahead.dot(to.normalized()))) if to.length() > 0.3 else d
		if d < 2.9 * maxf(h.visual.size, 0.7) and aim < best_d:
			best_d = aim
			best = {"text": h.data.name, "act": talk_to_horse.bind(h), "icon": "hand-heart"}
	for t: Dictionary in _things:
		var at: Vector3 = t.at if t.at is Vector3 else (t.at as Node3D).position
		var d := Vector2(at.x - player.position.x, at.z - player.position.z).length()
		if d < t.r and d < best_d and (not t.when.is_valid() or t.when.call()):
			best_d = d
			best = t
	if best.has("label"):
		best = {"text": (best.label as Callable).call(), "act": best.act}
	var found := seek.nearest(player.position, best_d)
	if not found[0].is_empty():
		best = found[0]
		best_d = found[1]
	var alive := life.nearest(player.position, best_d)
	return alive[0] if not alive[0].is_empty() else best


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_RIGHT:
			_drag = e.pressed
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
			_dist = maxf(_dist - 1.0, 6.0)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_dist = minf(_dist + 1.0, 24.0)
	elif e is InputEventMouseMotion and _drag:
		_yaw -= e.relative.x * 0.006
		_pitch = clampf(_pitch + e.relative.y * 0.004, 0.16, 1.15)
	elif e.is_action_pressed("interact") and not _near.is_empty() and not player.locked:
		get_viewport().set_input_as_handled()
		(_near.act as Callable).call()
	elif e is InputEventKey and e.pressed and not e.echo and _mode == "play" and not player.locked:
		if e.keycode == KEY_B:
			get_viewport().set_input_as_handled()
			life.menus.bag()
		elif e.keycode == KEY_N:
			get_viewport().set_input_as_handled()
			life.menus.nature_book()
		elif e.keycode in [KEY_T, KEY_J]:
			get_viewport().set_input_as_handled()
			if e.keycode == KEY_T:
				yard.menus.herd()
			else:
				yard.menus.office()


# --- horses on the farm -------------------------------------------------------

## Makes the paddock hold exactly the player's horses.
func _stock() -> void:
	var have := {}
	for h in horses.duplicate():
		if h.data.owner != "me":
			if player.horse == h:
				player.dismount()
			horses.erase(h)
			h.queue_free()
		else:
			have[h.data.id] = h
	for d: Dictionary in Game.mine():
		if not have.has(d.id):
			var h := Horse.new()
			add_child(h)
			h.setup(d, Vector3.ZERO)
			h.go_home()
			h.player = player
			horses.append(h)
			have[d.id] = h
	for h in horses:
		h.herd = horses
		h.refresh()
		h.mother = have.get(h.data.dam) if not Game.grown(h.data) else null


func talk_to_horse(h: Horse) -> void:
	_focus = h
	player.face(h.position)
	h.busy = 9999.0
	h.visual.nod = 1.0
	h.visual.graze = 0.0
	if randf() < 0.5:
		Sfx.play("snort", -3.0)
	menus.care_card(h)
	await menus.card.tree_exited
	h.busy = 0.6
	h.visual.graze = 0.0
	player.person.pose = Person.Pose.RIDE if player.horse != null else Person.Pose.STAND


func show_care(h: Horse, what: String) -> void:
	Sfx.play({"hay": "eat", "treat": "eat", "water": "drink", "brush": "brush", "pet": "snort"}[what])
	h.visual.graze = 1.0 if what in ["hay", "water"] else 0.0
	if what in ["brush", "pet"]:
		player.person.pose = Person.Pose.CARE
		h.visual.set_dirt(clampf((55.0 - h.data.needs.clean) / 60.0, 0.0, 0.8))
	_hearts(h, {"hay": 1, "water": 1, "treat": 3, "brush": 2, "pet": 4}[what])
	await get_tree().create_timer(2.0).timeout
	if is_instance_valid(h):
		h.visual.graze = 0.0
	if player.horse == null:
		player.person.pose = Person.Pose.STAND


func _hearts(h: Horse, n: int) -> void:
	hearts_at(h.global_position, n, 2.1 * h.visual.size)


func hearts_at(at: Vector3, n: int, high: float) -> void:
	for i in n:
		var s := Sprite3D.new()
		s.texture = WasdUi.icon("heart", Color("ee6a72"), 48, false, true)
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.pixel_size = 0.0065
		add_child(s)
		s.global_position = at + Vector3(randf_range(-0.5, 0.5), high, randf_range(-0.5, 0.5))
		s.scale = Vector3.ONE * 0.2
		var t := create_tween().set_parallel()
		t.tween_property(s, "position", s.position + Vector3(randf_range(-0.3, 0.3), 1.5, 0), 1.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		t.tween_property(s, "scale", Vector3.ONE, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		t.tween_property(s, "modulate:a", 0.0, 0.6).set_delay(1.3)
		t.chain().tween_callback(s.queue_free)
		await get_tree().create_timer(0.16).timeout


func ride(h: Horse) -> void:
	h.busy = 0.0
	player.mount(h)
	Sfx.play("snort")
	_keys()
	if not player.dismounted.is_connected(_on_dismount):
		player.dismounted.connect(_on_dismount)


func _on_dismount(_h: Horse) -> void:
	_keys()
	Game.save()


## Training at the long rein: the horse trots a circle around its owner.
func lunge(h: Horse, on: bool) -> void:
	if on:
		_lunged = h
		h.busy = 9999.0
		_lunge_center = player.position
		_lunge_a = atan2(h.position.x - _lunge_center.x, h.position.z - _lunge_center.z)
		_focus = player
	else:
		_lunged = null
		h.busy = 1.0
		h.visual.speed = 0.0
		if not h.in_paddock():
			h.go_home()


func _lunge_step(delta: float) -> void:
	var h := _lunged
	_lunge_a += delta * 1.05
	var at := _lunge_center + Vector3(sin(_lunge_a), 0, cos(_lunge_a)) * 3.8
	at.y = Land.ground(at.x, at.z)
	h.position = h.position.lerp(at, 1.0 - exp(-delta * 4.0))
	h.set_heading(_lunge_a + PI * 0.5)
	h.velocity = 0.0
	h.visual.speed = 4.0
	player.face(h.position)


# --- night and morning --------------------------------------------------------

func _sleep() -> void:
	menu_opened()
	var yes: bool = await WasdUi.confirm("Bis zum nächsten Morgen schlafen?", "Schlafen", "Noch nicht")
	if not yes:
		menu_closed()
		return
	await WasdUi.fade(Color("1d2440"), 0.9).finished
	if player.horse != null:
		player.dismount()
	Game.pass_hours(maxf(31.0 - look.hour, 6.0) if look.hour > 6.0 else 6.0, true)
	var born := Game.next_day(true)
	look.hour = 7.0
	_last_hour = 7.0
	look.day_minutes = DAY_MINUTES
	for h in horses:
		if not h.in_paddock():
			h.go_home()
		h.refresh()
	_refresh_plants()
	_stock()
	_show_numbers()
	WasdUi.clear(1.2)
	life.season_now(true)
	WasdUi.banner("Tag %d · %s" % [Game.day, Game.SEASONS[Game.season()]], ("Heute ist %s auf dem Dorfplatz!" % Fests.NAMES[Game.season()]) if Fests.today() else {"clear": "Die Sonne lacht", "cloudy": "Ein paar Wolken ziehen vorbei", "drizzle": "Leichter Regen gießt das Feld", "rain": "Regen! Heute gießt der Himmel", "storm": "Ein Gewitter zieht auf", "snow": "Es schneit!", "fog": "Nebel liegt im Tal"}.get(Game.weather, "Guten Morgen!"))
	await get_tree().create_timer(1.0).timeout
	menu_closed()
	for f: Dictionary in born:
		await menus.birth(f)
		_stock()
	life.tell_news()


## All goals are done: a word of thanks, a look back, and play goes on.
func _finale() -> void:
	await get_tree().create_timer(3.5).timeout
	while _mode != "play" or _menus_open > 0:
		await get_tree().create_timer(0.5).timeout
	await _say("Frieda", ["Weißt du noch, wie still dieser Hof war, als du kamst?", "Heute kennt jedes Kind in Wildbrook deine Tiere mit Namen.", "Dein Großvater hätte jetzt den Hut gezogen. Ich tue es für ihn."])
	menu_opened()
	Sfx.music("fest")
	Sfx.play("cheer")
	var r: Variant = WasdUi.results_screen({"title": "Wildbrook lebt!", "kicker": "Alle Ziele erreicht", "subtitle": "Danke fürs Spielen. Dein Hof, deine Tiere und alle Wettbewerbe bleiben offen.", "stars": 3,
		"stats": [["Tage auf dem Hof", Game.day], ["Weltmeistertitel", Circuit.all_titles("int")], ["Funde", "%d von %d" % [Finds.known(), Finds.total()]], ["Erfolge", "%d von %d" % [Game.badges.size(), Badges.LIST.size()]]],
		"items": [{"id": "home", "text": "Weiterspielen", "icon": "house"}], "back": "home"})
	await r.chosen
	menu_closed()
	_hud()


func _tick_time() -> void:
	var now := look.hour
	var dt := now - _last_hour
	if dt < -12.0:
		dt += 24.0
		# midnight passed while awake
		var born := Game.next_day(false)
		_refresh_plants()
		for f: Dictionary in born:
			menus.birth(f)
		life.season_now()
		life.tell_news()
	if dt > 0.0:
		Game.pass_hours(dt)
	_last_hour = now
	Game.hour = now
	if is_instance_valid(_clock):
		var text := "Tag %d · %02d:%02d" % [Game.day, int(now), int(fmod(now, 1.0) * 6.0) * 10]
		if str(_clock.value) != text:
			_clock.value = text
			_clock.icon = "moon" if look.is_night() else "sun"


# --- the race -----------------------------------------------------------------

## One race, or the three races of the cup with a table between them.
func start_race(h: Dictionary, id: String, tour := {}) -> void:
	var event := Game.race(id)
	if not tour.is_empty():
		event = {"id": id, "name": tour.name, "laps": 3 if tour.mods.has("long") else 2, "skill": OfficeMenus.race_skill(tour.strength), "prize": tour.prize, "open": -1, "hurdles": tour.id != "final" and hash(tour.id) % 2 == 0}
	if h.races == 0:
		await _say("Jonas", ["Teil dir die Puste ein! Schieb den Kreis links nach oben, dann reitest du flott. Lass ihn los, und dein Pferd erholt sich.", "Lenk in den Kurven nach links, also nach innen. Das ist der kürzere Weg.", "Den Sprint rechts hebst du dir für die letzte Gerade auf. Viel Glück!"] if Touch.on else
			["Teil dir die Puste ein! Mit W reitest du flott, ohne Taste erholt sich dein Pferd.", "Lenk in den Kurven mit A nach innen. Das ist der kürzere Weg.", "Den Sprint mit Umschalt hebst du dir für die letzte Gerade auf. Viel Glück!"])
	if event.get("hurdles", false) or id == "cup":
		await _say("Jonas", [("Bei den Hürden tippst du auf Springen. Tipp," if Touch.on else "Bei den Hürden springst du mit der Leertaste. Drück,") + " wenn dein Pferd den grünen Streifen erreicht."])
	_mode = "race"
	player.locked = true
	WasdUi.prompt()
	await WasdUi.fade(Color("f6ead2"), 0.5).finished
	if player.horse != null:
		player.dismount()
	var hour := look.hour
	look.day_minutes = 0.0
	look.hour = tour.get("mods", {}).get("hour", clampf(hour, 9.0, 16.0))
	player.visible = false
	life.visible = false
	seek.visible = false
	for x in horses:
		x.visible = false
	var fans := _fans()
	var field := Game.rivals()
	var place := 6
	if id == "cup" or tour.get("id", "") == "final":
		place = await _cup(h, field, tour)
	else:
		place = await _one_race(h, event, field, "Zum Hof")
		var prize: int = event.prize[place - 1] if place <= 3 else 25
		Game.earn(prize, "Preisgelder")
		Game.tire(h, 20.0 + 8.0 * event.laps)
		if place <= 3:
			Game.medals[["Gold", "Silber", "Bronze"][place - 1]] += 1
	h.trust = minf(h.trust + 3.0, 100.0)
	await WasdUi.fade(Color("f6ead2"), 0.4).finished
	for f in fans:
		f.queue_free()
	Sfx.bed("wind_ride", 0.0)
	Sfx.bed("crowd", 0.0)
	Sfx.music("farm")
	camera.fov = 42.0
	look.hour = minf(maxf(hour, 8.0) + 1.0, 23.5)
	look.day_minutes = DAY_MINUTES
	_last_hour = look.hour
	for x in horses:
		x.visible = true
	player.visible = true
	life.visible = true
	seek.visible = true
	player.position = Vector3(-33.0, 0, 3.0)
	_aim = player.position
	_mode = "play"
	player.locked = false
	_menus_open = 0
	_hud()
	WasdUi.clear(0.7)
	if not tour.is_empty():
		var said := Circuit.record("race", tour, place)
		if said != "":
			WasdUi.banner(said, tour.name)
	elif event.open == Game.league and id != "cup":
		var s := Circuit.score("race", place)
		if s.up:
			WasdUi.banner("%sliga" % Game.METALS[Game.league], "Neue Rennen warten bei Jonas")
		elif s.need > 0 and s.got > 0:
			WasdUi.toast("+%d Ligapunkte: %d von %d" % [s.got, s.have, s.need], {"icon": "trophy", "tone": "good", "seconds": 4.0})
	if place == 1 and id == "legend":
		Game.stat("legend")
	if place <= 3:
		Game.tick_goal("race")
	if Game.tried() >= 3:
		Game.tick_goal("hurdle")
	if place == 1 and id == "cup":
		Game.tick_goal("cup")
	if place == 1 and (event.open >= 2 or not tour.is_empty()) and h.gen > 1:
		Game.tick_goal("dynasty")
	Game.save()


func _fans() -> Array[Person]:
	var fans: Array[Person] = []
	for i in 8:
		var p := Person.new()
		add_child(p)
		p.position = Vector3(103.0 + i * 1.5 + randf() * 0.4, Land.ground(106, -56) + 0.94 + 0.5 * (i % 3), -55.2 + 1.1 * (i % 3))
		p.rotation.y = PI
		p.pose = Person.Pose.CHEER
		var c := Color.from_hsv(randf(), 0.45, 0.8)
		p.dress({"shirt": c, "vest": c.darkened(0.2), "band": c, "wear": ["hat", "cap", "", ""].pick_random(), "style": ["Short", "Long", "Bob", "Braids", "Bun"].pick_random(), "on": [["Scarf"], ["VestPart"], ["Skirt"], []].pick_random(), "hair": [Color("2c211d"), Color("6b4128"), Color("c99a55")].pick_random(),
			"skin": [Color("e8b48c"), Color("a56e4c"), Color("efc3a0")].pick_random()})
		fans.append(p)
	return fans


## Runs one race from the start line to its results; returns the player's place.
func _one_race(h: Dictionary, event: Dictionary, field: Array, go_on: String, points := {}) -> int:
	WasdUi.clear_hud()
	race = Race.new()
	add_child(race)
	race.setup(h, event, camera, field)
	Sfx.music("race")
	WasdUi.clear(0.6)
	race.start()
	var done: Array = await race.finished
	var place: int = done[0]
	h.races += 1
	h.wins += int(place == 1)
	for s: String in ["speed", "stamina", "accel", "nerve"] + (["jump", "jump"] if event.get("hurdles", false) else []):
		Game.train(h, s, 0.5)
	var stats: Array = []
	var list := race.standings()
	for i in 6:
		points[list[i].name] = points.get(list[i].name, 0) + Game.POINTS[i]
		if i < 3:
			stats.append(["%d. Platz" % (i + 1), list[i].name])
	var best: float = Game.records.get(event.id, 9999.0)
	stats.append(["Neue Bestzeit" if done[1] < best else "Zeit", ("%.1f s" % done[1]).replace(".", ",")])
	if event.id != "tour":
		Game.records[event.id] = minf(best, done[1])
	if not race.hurdles.is_empty():
		stats.append(["Saubere Sprünge", "%d / %d" % [race.clean, race.hurdles.size()]])
	if go_on == "Zum Hof":
		stats.append(["Preisgeld", event.prize[place - 1] if place <= 3 else 25])
	WasdUi.clear_hud()
	var r: Variant = WasdUi.results_screen({"title": ["Sieg!", "Zweiter Platz", "Dritter Platz", "Vierter Platz", "Fünfter Platz", "Sechster Platz"][place - 1], "kicker": event.name,
		"subtitle": h.name + (" hat alle hinter sich gelassen." if place == 1 else (" steht auf dem Treppchen." if place <= 3 else " gibt nicht auf. Beim nächsten Mal!")),
		"stars": maxi(4 - place, 0), "stats": stats, "items": [{"id": "home", "text": go_on, "icon": "house" if go_on == "Zum Hof" else "chevron-right"}], "back": "home"})
	await r.chosen
	if go_on != "Zum Hof":
		await WasdUi.fade(Color("f6ead2"), 0.4).finished
	race.queue_free()
	race = null
	return place


## Three races for points; returns the place in the table.
func _cup(h: Dictionary, field: Array, tour := {}) -> int:
	var title: String = tour.get("name", "Wildbrook-Pokal")
	var prizes: Array = tour.get("prize", Game.race("cup").prize)
	var points := {}
	var table: Array = []
	if tour.is_empty():
		Game.cup_season = (Game.day - 1) / Game.SEASON_DAYS
	for k in 3:
		var event := Game.race(Game.CUP[k]).duplicate()
		event.name = "%s · Lauf %d von 3" % [title, k + 1]
		event.skill = minf(50.0 + 12.0 * Game.league, 90.0) + 3.0 * k
		if not tour.is_empty():
			event.id = "tour"
			event.skill = OfficeMenus.race_skill(tour.strength)
		await _one_race(h, event, field, "Zur Tabelle", points)
		Game.tire(h, 9.0)
		table = points.keys()
		table.sort_custom(func(a: String, b: String) -> bool: return points[a] > points[b])
		var stats: Array = []
		for i in 6:
			stats.append(["%d. %s" % [i + 1, table[i]], "%d Punkte" % points[table[i]]])
		var at: int = table.find(h.name)
		var last := k == 2
		if last:
			stats.append(["Preisgeld", prizes[at] if at < 3 else 100])
		WasdUi.clear(0.3)
		var r: Variant = WasdUi.results_screen({"title": "Tabelle" if not last else ("Pokalsieg!" if at == 0 else "Platz %d" % (at + 1)), "kicker": title, "subtitle": "Nach %d von 3 Läufen" % (k + 1) if not last else "%s nimmt den Applaus entgegen." % h.name,
			"stars": maxi(3 - at, 0) if last else 0, "stats": stats, "items": [{"id": "go", "text": "Zum Hof" if last else "Nächster Lauf", "icon": "house" if last else "play"}], "back": "go"})
		await r.chosen
		if not last:
			await WasdUi.fade(Color("f6ead2"), 0.3).finished
	var place: int = table.find(h.name) + 1
	Game.earn(prizes[place - 1] if place <= 3 else 100, "Preisgelder")
	Game.tire(h, 14.0)
	if place <= 3:
		Game.medals[["Gold", "Silber", "Bronze"][place - 1]] += 1
	if place == 1:
		Game.cups += int(tour.is_empty())
		Sfx.play("cheer")
		Sfx.play("magic")
	return place

# --- every frame --------------------------------------------------------------

func _process(delta: float) -> void:
	WasdUi._dim.modulate.a = 0.15 if _mode == "title" else 1.0
	if _mode in ["race", "build"]:
		return
	if _mode == "title":
		var t := Time.get_ticks_msec() / 1000.0
		var a := 0.55 + 0.22 * sin(t * 0.07)
		camera.position = Vector3(-31, 0, -2) + Vector3(sin(a) * 25.0, 8.0, cos(a) * 25.0)
		camera.look_at(Vector3(-33, 2.6, -7))
		camera.h_offset = -3.2
		return
	camera.h_offset = 0.0
	_tick_time()
	if _lunged != null:
		_lunge_step(delta)
	if not player.locked:
		var stick := Input.get_vector("ui_page_up", "ui_page_down", "ui_home", "ui_end")
		_yaw -= stick.x * delta
	player.camera_yaw = _yaw
	_near = _find_near()
	if _near.is_empty():
		WasdUi.prompt()
	else:
		WasdUi.prompt("" if Touch.on else "E", _near.text)
	_place_camera(delta)
	scenery.grass_material.set_shader_parameter("walker", player.position if player.horse == null else Vector3(0, 0, 999))
	scenery.grass_material.set_shader_parameter("horse", player.position if player.horse != null else Vector3(0, 0, 999))
	_keep_smooth(delta)
	var night := look.is_night()
	Sfx.bed("birds", 0.0 if night else 0.9)
	Sfx.bed("crickets", 0.9 if night else 0.0)
	var brook := absf(player.position.x - Land.brook_x(player.position.z))
	Sfx.bed("brook", clampf(1.0 - brook / 22.0, 0.0, 1.0) * 0.9)
	Sfx.bed("wind_ride", clampf((player.velocity - 6.0) / 8.0, 0.0, 1.0) * 0.6 if player.horse != null else 0.0)


var _slow := 0.0

## Draws the valley a little coarser on a slow machine and finer again when there is room.
func _keep_smooth(delta: float) -> void:
	_slow += delta
	if _slow < 1.5:
		return
	_slow = 0.0
	var fps := Engine.get_frames_per_second()
	var vp := get_viewport()
	var most: float = Touch.finest()
	var least := 0.6 * most
	if fps < 42.0 and vp.scaling_3d_scale > least + 0.01:
		if RenderingServer.get_current_rendering_method() != "gl_compatibility":
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
		vp.scaling_3d_scale = maxf(vp.scaling_3d_scale - 0.08, least)
	elif fps > 57.0 and vp.scaling_3d_scale < most:
		vp.scaling_3d_scale = minf(vp.scaling_3d_scale + 0.03, most)


func _place_camera(delta: float) -> void:
	var dist := _dist
	var pitch := _pitch
	var at := player.position + Vector3(0, 1.2, 0)
	var shift := 0.0
	if player.horse != null:
		at.y += 0.7
		dist += player.velocity * 0.22
		pitch *= 0.82
	if _focus != null and is_instance_valid(_focus):
		at = (_focus.global_position + player.position) * 0.5 + Vector3(0, 1.2, 0)
		dist = 8.2 if _lunged == null else 13.0
		pitch = 0.36
		shift = 1.5 if menus.card != null and is_instance_valid(menus.card) and menus.card.is_inside_tree() else 0.0
	_aim = _aim.lerp(at, 1.0 - exp(-delta * 7.0))
	var want := _aim + Vector3(sin(_yaw) * cos(pitch), sin(pitch), cos(_yaw) * cos(pitch)) * dist
	want.y = maxf(want.y, Land.ground(want.x, want.z) + 1.0)
	camera.position = camera.position.lerp(want, 1.0 - exp(-delta * 8.0)) if camera.position.distance_to(want) < 40.0 else want
	camera.look_at(_aim + camera.global_basis.x * 0.0)
	camera.h_offset = lerpf(camera.h_offset, shift, 1.0)
	camera.fov = lerpf(camera.fov, 42.0 + (clampf(player.velocity - 7.5, 0.0, 7.5) * 1.1 if player.horse != null else 0.0), 1.0 - exp(-delta * 4.0))


# --- small life ---------------------------------------------------------------

func _puff(size: float, color: Color) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = size
	m.height = size * 1.8
	m.radial_segments = 8
	m.rings = 4
	var mat := HorseVisual._paint(color, 1.0)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material = mat
	return m


func _smoke() -> void:
	for at in scenery.smoke_spots():
		var p := CPUParticles3D.new()
		p.amount = 9
		p.lifetime = 4.5
		p.preprocess = 4.0
		p.mesh = _puff(0.30, Color(0.96, 0.95, 0.93, 0.5))
		p.direction = Vector3(0.25, 1, 0.1)
		p.spread = 8.0
		p.gravity = Vector3(0.12, 0.05, 0)
		p.initial_velocity_min = 0.5
		p.initial_velocity_max = 0.8
		var c := Curve.new()
		c.add_point(Vector2(0, 0.3))
		c.add_point(Vector2(0.5, 1.0))
		c.add_point(Vector2(1, 0.0))
		p.scale_amount_curve = c
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(p)
		p.global_position = at


func _fireflies() -> void:
	var p := CPUParticles3D.new()
	p.amount = 46
	p.lifetime = 7.0
	p.preprocess = 7.0
	var m := SphereMesh.new()
	m.radius = 0.035
	m.height = 0.07
	m.radial_segments = 6
	m.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.6, 1.5, 0.6)
	m.material = mat
	p.mesh = m
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(34, 1.0, 22)
	p.gravity = Vector3.ZERO
	p.direction = Vector3(1, 0.4, 0)
	p.spread = 180.0
	p.initial_velocity_min = 0.15
	p.initial_velocity_max = 0.5
	var c := Curve.new()
	c.add_point(Vector2(0, 0))
	c.add_point(Vector2(0.3, 1))
	c.add_point(Vector2(0.5, 0.2))
	c.add_point(Vector2(0.75, 1))
	c.add_point(Vector2(1, 0))
	p.scale_amount_curve = c
	p.position = Vector3(-32, 1.4, 12)
	p.visible = false
	add_child(p)
	look.night_changed.connect(func(on: bool) -> void: p.visible = on)
