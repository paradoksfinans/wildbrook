class_name Realm
extends Node3D
## The outer regions in play: gates, map and quick travel, the boat, mining, shells, the people who live there,
## the grandfather's diary, pigeon post, scouting and the rare animals.

const MAP_KEY := KEY_M
const PAGES := {
	"wood": [-35.5, -118.0], "sunny": [-52.5, 118.0], "lake": [146.5, 85.0], "island": [122.5, 126.5],
	"silver": [84.0, -226.5], "frost": [-57.0, -224.0], "arena": [268.0, -84.0], "ranch": [244.5, -22.0]}
const DIARY := {
	"wood": "„Heute habe ich den alten Steinkreis gefunden. Nachts stand dort ein Pferd, hell wie der Mond. Ich habe niemandem davon erzählt. Wer es sieht, soll es selbst entdecken.“",
	"sunny": "„In den Sonnenfeldern ziehen wilde Pferde. Ich habe nie eines gefangen. Man muss warten, bis sie einen aussuchen.“",
	"lake": "„Marlin und ich haben das Boot gebaut. Es leckt an drei Stellen. Wir sind trotzdem hinausgefahren und haben gelacht, bis uns die Bäuche wehtaten.“",
	"island": "„Auf der Insel ist es immer warm. Hier habe ich deiner Großmutter das erste Mal gesagt, dass ich ein Gestüt gründen will. Sie sagte nur: Dann fang an.“",
	"silver": "„Das Erz aus den Bergen wurde zu Hufeisen, das Geld aus den Hufeisen zu Heu. So wächst ein Hof, Schritt für Schritt.“",
	"frost": "„Im Frosttal war mir so kalt, dass ich umkehren wollte. Da kam ein Rentier und ist einfach neben mir hergelaufen, bis zum Pass.“",
	"arena": "„Wir sind Letzte geworden. Morgenrot hat trotzdem den Kopf gehoben wie eine Königin. An diesem Tag habe ich verstanden, worum es geht.“",
	"ranch": "„Sie haben mir viel Geld für Morgenrot geboten. Ich habe nein gesagt. Eines Tages führt jemand aus meiner Familie den Hof weiter. Für dich habe ich das aufgeschrieben.“"}
const COMING := {
	"sunny": "Blumen bis zum Horizont", "lake": "Türkises Wasser und weißer Sand", "silver": "Hier glitzert der Fels", "frost": "Hier ist immer Winter",
	"arena": "Wo Champions gemacht werden", "ranch": "Das Zuhause der großen Züchter", "island": "Exotische Tiere unter Palmen", "village": "Alle kennen sich beim Namen", "valley": "Dein Zuhause"}

var world: World
var menus := RealmMenus.new()
var area := "valley"
var boat: Node3D

var _pages := {}
var _elders: Node3D              # the horses on the senior pasture
var _banner_wait := 0.0
var _rest := 0.0


func setup(w: World) -> void:
	world = w
	menus.world = w
	menus.life = w.life
	menus.realm = self
	add_child(menus)
	_people()
	for id: String in w.scenery.gates:
		var g: Array = Land.AREAS[id].gate
		w._thing(Vector3(g[0], 0, g[1]), 4.2, "%s: Tor öffnen" % Land.AREAS[id].name, menus.gate.bind(id), func() -> bool: return not Game.area_open(id))
	_ferry()
	for o: Array in w.scenery.ores:
		w._thing(o[0], 2.3, "Kristall abbauen" if o[2] == "crystal" else "Erz abbauen", _mine.bind(o), func() -> bool: return Game.picked.get(o[1], -9) < Game.day - 1)
	for s: Array in w.scenery.shells:
		w._thing(s[0], 1.7, "Muscheln sammeln", _shell.bind(s), func() -> bool: return _fresh(s))
	for id: String in PAGES:
		var at: Array = PAGES[id]
		var n := w.scenery.place("page", at[0], at[1], at[0] * 17.0)
		Land.add_circle(at[0], at[1], 0.3)
		_pages[id] = n
		w._thing(n, 2.2, "Eine alte Seite lesen", _read.bind(id), func() -> bool: return not Game.pages.has(id))
	_wildlife()
	_elders = Node3D.new()
	add_child(_elders)
	w._thing(Vector3(224.5, 0, 18.8), 3.2, "Seniorenweide besuchen", menus.senior)
	Game.horses_changed.connect(_stock)


## The senior horses graze at the stud farm.
func _stock() -> void:
	var want := menus.seniors()
	var herd: Array[Horse] = []
	for h: Horse in _elders.get_children():
		if want.has(h.data):
			herd.append(h)
			want.erase(h.data)
		else:
			h.queue_free()
	for d: Dictionary in want.slice(0, 10 - mini(herd.size(), 10)):
		var h := Horse.new()
		h.range_ = Regions.SHOW
		h.player = world.player
		_elders.add_child(h)
		h.setup(d, Vector3.ZERO)
		h.go_home()
		herd.append(h)
	for h in herd:
		h.herd = herd


## Puts gates, boat and pages as the saved game has them.
func refresh() -> void:
	for id: String in world.scenery.gates:
		if Game.area_open(id):
			_unbar(id, false)
	for id: String in _pages:
		(_pages[id] as Node3D).visible = not Game.pages.has(id)
	for o: Array in world.scenery.ores:
		(o[0] as Node3D).visible = Game.picked.get(o[1], -9) < Game.day - 1
	area = Land.area_at(world.player.position.x, world.player.position.z)
	_stock()


func _unbar(id: String, show: bool) -> void:
	var g: Array = world.scenery.gates[id]
	if g.is_empty():
		return
	Land.remove_box(g[1])
	var bar: Node3D = g[0]
	world.scenery.gates[id] = []
	if not show:
		bar.visible = false
		return
	var t := create_tween()
	t.tween_property(bar, "position:y", bar.position.y - 1.6, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(bar.hide)


func opened(id: String) -> void:
	if world.scenery.gates.has(id):
		_unbar(id, true)
	Sfx.play("build")
	Sfx.play("magic")
	WasdUi.banner(Land.AREAS[id].name, "Der Weg ist frei")


# --- people --------------------------------------------------------------------

func _people() -> void:
	var w := world
	w._person("hanna", Vector3(-25.4, 0, 104.6), 70, {"skin": Color("f0c4a2"), "shirt": Color("f6c945"), "vest": Color("e07a3f"), "pants": Color("5f8a4f"), "hair": Color("e0a85a"), "hat": Color("f3dc9a"), "band": Color("e0517f"), "style": "Braids", "wear": "hat", "on": ["Skirt", "Scarf"]})
	w._person("marlin", Vector3(97.5, 0, 73.0), 40, {"skin": Color("b97a52"), "shirt": Color("3fa7c9"), "vest": Color("f3f0e2"), "pants": Color("33567d"), "hair": Color("f0ece2"), "hat": Color("2f5f8f"), "band": Color("f6c945"), "style": "Short", "wear": "cap", "on": ["VestPart", "Beard", "Scarf"], "size": 1.04})
	w._person("gregor", Vector3(108.5, 0, -186.5), 10, {"skin": Color("d79a72"), "shirt": Color("c9604a"), "vest": Color("5a6b82"), "pants": Color("4b4a52"), "hair": Color("7a3f24"), "hat": Color("e8b02e"), "band": Color("8a5a36"), "style": "Short", "wear": "helmet", "on": ["VestPart", "Beard", "Moustache"], "size": 0.94})
	w._person("eira", Vector3(-8.0, 0, -200.6), 40, {"skin": Color("f6d3b5"), "shirt": Color("7fc4e8"), "vest": Color("f5f2ea"), "pants": Color("5068a8"), "hair": Color("f2e6c8"), "hat": Color("e0517f"), "band": Color("e0517f"), "style": "Long", "wear": "cap", "on": ["VestPart", "Scarf"], "size": 0.98})
	w._person("viktor", Vector3(209.5, 0, -77.5), -40, {"skin": Color("8a5a3e"), "shirt": Color("fbf6ea"), "vest": Color("8f3fa8"), "pants": Color("2f3542"), "hair": Color("1f1a1a"), "hat": Color("8f3fa8"), "band": Color("f0b93e"), "style": "Short", "wear": "hat", "on": ["VestPart", "Scarf", "Moustache"], "size": 1.05})
	w._person("leonore", Vector3(222.0, 0, -3.6), 20, {"skin": Color("efc3a0"), "shirt": Color("fbf6ea"), "vest": Color("2f8f7a"), "pants": Color("a33f5a"), "hair": Color("c9c4bf"), "hat": Color("a33f5a"), "band": Color("f0b93e"), "style": "Bun", "wear": "", "on": ["VestPart", "Skirt", "Glasses"], "size": 1.0})
	w._person("kaia", Vector3(114.4, 0, 119.6), 190, {"skin": Color("7c4c34"), "shirt": Color("ff8a5c"), "vest": Color("ffd24a"), "pants": Color("2fa89a"), "hair": Color("1f1714"), "hat": Color("f3dc9a"), "band": Color("ff5a8a"), "style": "Braids", "wear": "hat", "on": ["Skirt", "Scarf"]})
	w._person("ida", Vector3(34.0, 0, -16.2), -40, {"skin": Color("f3c6a3"), "shirt": Color("58b368"), "vest": Color("f6c945"), "pants": Color("4b5f9a"), "hair": Color("9a3f2c"), "hat": Color("e0517f"), "band": Color("58b368"), "style": "Bob", "wear": "cap", "on": ["VestPart", "Scarf"], "size": 0.95})
	w._thing(w._people["hanna"], 3.2, "Mit Hanna sprechen", func() -> void: _hello("hanna", "Hanna", ["Wilde Pferde trinken morgens am Bach. Geh langsam, sie hören alles.", "Bei Morgennebel soll ein schneeweißer Hengst über die Felder laufen.", "Meine Bienen fliegen bis zu deinem Hof. Stell dir doch auch einen Stock auf!"], "Saat und Honig", menus.seeds))
	w._thing(w._people["marlin"], 3.2, "Mit Marlin sprechen", func() -> void: _hello("marlin", "Marlin", ["Dein Großvater und ich haben das Boot dort gebaut. Ach, waren das Zeiten.", "Hier draußen beißen Forellen und Hechte besser als in jedem Teich.", "Im Sommer feiern wir am Wasser. Vergiss den Sonnenhut nicht!"], "", Callable()))
	w._thing(w._people["gregor"], 3.2, "Mit Gregor sprechen", func() -> void: _hello("gregor", "Gregor", ["Das Erz wächst nicht nach, sagt man. Nach zwei Tagen finde ich trotzdem immer neues.", "Bei Sonnenaufgang sitzt manchmal ein goldener Falke ganz oben auf dem Nordgrat.", "Mit einer Silberhacke aus der Werkstatt holst du doppelt so viel heraus."], "Falken ansehen", func() -> void: menus.greta("silver", "Gregors Falknerei")))
	w._thing(w._people["eira"], 3.2, "Mit Eira sprechen", func() -> void: _hello("eira", "Eira", ["Meine Pinguine fühlen sich auch an deinem Teich wohl. Hauptsache, es gibt Fisch.", "Abends streift ein Silberfuchs zwischen den Eisfelsen umher. Er mag Barsche.", "Kalt? Das ist doch nur frisch!"], "Tiere ansehen", func() -> void: menus.greta("frost", "Eiras Wintertiere")))
	w._thing(w._people["viktor"], 3.2, "Wettbewerbe der Arena", func() -> void: w._hello("viktor", world.contests.desk.bind(true)))
	w._thing(w._people["ida"], 3.0, "Tierwettbewerbe", func() -> void: w._hello("ida", world.contests.desk.bind(false)))
	w._thing(w._people["leonore"], 3.2, "Mit Gräfin Leonore sprechen", func() -> void: w._hello("leonore", menus.ranch))
	w._thing(w._people["kaia"], 3.2, "Mit Kaia sprechen", func() -> void: _hello("kaia", "Kaia", ["Willkommen auf der Paradiesinsel! Hier hat es noch nie geschneit.", "Schildkröten finden Perlen. Frag mich nicht, wie sie das machen.", "Capybaras machen alle ruhiger. Sogar mich."], "Tiere ansehen", func() -> void: menus.greta("island", "Kaias Inseltiere")))


func _hello(id: String, who: String, lines: Array, offer: String, act: Callable) -> void:
	var p: Person = world._people[id]
	p.wave = 1.0
	world._turn_to(p)
	world._focus = p
	world.menu_opened()
	var line: String = lines.pick_random()
	p.talking = clampf(line.length() * 0.045, 0.8, 4.0)
	world._talking = offer == ""
	var pick: int = await WasdUi.say(who, line, [offer, "Bis bald!"] if offer != "" else [])
	world._talking = false
	p.talking = 0.0
	if offer != "" and pick == 0:
		act.call()
	world.menu_closed()


# --- wild animals --------------------------------------------------------------

func _wildlife() -> void:
	var l := world.life
	for a: Array in [["wildhorse", -40, 126, 18, {}], ["wildhorse", -34, 130, 18, {"genes": {"E": [1, 0], "A": [1, 1], "C": [0, 0]}, "size": 0.95}], ["wildhorse", -46, 122, 18, {"genes": {"E": [0, 0], "C": [0, 0]}, "size": 0.9}], ["wildhorse", 26, 124, 16, {"genes": {"E": [1, 0], "C": [1, 0], "A": [1, 0]}}],
			["butterfly", -44, 78, 12, {"coat": Color("e85a9a")}], ["butterfly", 32, 78, 12, {"coat": Color("5aa8f0")}], ["butterfly", -50, 144, 10, {"coat": Color("ffcf3e")}], ["butterfly", -10, 98, 10, {"coat": Color("a66bf0")}], ["butterfly", 218, 14, 10, {"coat": Color("ff8fb0")}], ["hare", 10, 90, 12, {}],
			["wildgoose", 76, 92, 5, {}], ["wildgoose", 79, 95, 5, {"size": 0.92}], ["wildgoose", 158, 92, 5, {}], ["bird", 100, 66, 6, {}], ["frog", 92, 80, 2, {"coat": Color("58c27a")}],
			["flamingo", 109, 109, 4, {}], ["flamingo", 111, 106, 4, {"size": 0.92}], ["flamingo", 126, 110, 4, {"coat": Color("ff7f9a")}], ["parrot", 113, 126, 4, {}], ["parrot", 125, 120, 4, {"coat": Color("2f86e0"), "coat2": Color("ffd23c")}], ["turtle", 107, 112, 3, {}], ["turtle", 129, 124, 3, {}],
			["ibex", 124, -206, 9, {}], ["ibex", 72, -214, 9, {}], ["eagle", 150, -226, 3, {}], ["eagle", 60, -220, 3, {}],
			["penguin", -38, -196, 4, {}], ["penguin", -36, -193, 4, {"size": 0.9}], ["penguin", -14, -211, 4, {}], ["penguin", -12, -208, 3, {"size": 0.6}], ["reindeer", -44, -174, 11, {}], ["reindeer", -38, -170, 11, {"size": 0.88}], ["reindeer", 4, -230, 10, {}],
			["bird", 226, 12, 6, {}], ["bird", 206, -60, 6, {}], ["squirrel", 240, -24, 7, {}]]:
		l._wild(a[0], Vector3(a[1], Land.floor_at(a[1], a[2]), a[2]), a[3], a[4])
	for id: String in Critters.RARE:
		var at: Array = Critters.RARE[id].at
		l._wild(id, Vector3(at[0], Land.floor_at(at[0], at[1]), at[1]), 1.0 if id == "goldfalcon" else 12.0, {"size": 1.12} if id == "silverfox" else {})


func lure(a: Wild) -> void:
	var r: Dictionary = Critters.RARE[a.kind]
	var treat := ""
	for id: String in r.likes:
		if treat == "" and Game.count(id) > 0:
			treat = id
	var who: String = Critters.WILD[a.kind][0]
	if treat == "":
		world.notice("%s schnuppert neugierig, aber deine Hand ist leer. %s wären gut." % [who, Critters.item_name(r.likes[0])], "Zuchtbuch")
		return
	var times: int = Game.tame.get(a.kind, 0) + 1
	if times >= 3 and ((r.becomes == "horse" and Game.room_left() <= 0) or (r.becomes != "horse" and not Game.room_for(r.becomes))):
		world.notice("%s möchte mitkommen, aber auf deinem Hof ist kein Platz. Bau aus und komm wieder." % who, "Zuchtbuch")
		return
	Game.add_item(treat, -1)
	Game.tame[a.kind] = times
	Game.tame_day[a.kind] = Game.day
	world.player.face(a.position)
	Sfx.play("eat")
	Sfx.play("magic", -4.0)
	world.hearts_at(a.global_position, 4, 1.4)
	if times < 3:
		WasdUi.toast("%s hat %s genommen. Noch %d Mal an einem anderen Tag." % [who, Critters.item_name(treat), 3 - times], {"icon": "heart", "tone": "good", "seconds": 5.0})
		Game.save()
		return
	if r.becomes == "horse":
		var b := Genetics.roll_wild(76.0, 6.0)
		b.genes.merge(Wild.blood(a.kind).genes, true)
		var h := Game.make_horse(b, "m" if a.kind == "whitehorse" else "w", "me")
		h.name = "Nebelwind" if a.kind == "whitehorse" else "Farbtupfer"
		h.trust = 55.0
		h.seed = Wild.blood(a.kind).seed
		Game.horses_changed.emit()
		Sfx.play("neigh")
		WasdUi.banner(h.name, "%s zieht zu dir auf den Hof" % who)
	else:
		var g := Critters.roll(r.becomes, 70.0)
		g.color = [4, 4]
		var d := Game.make_critter(r.becomes, "w" if randf() < 0.5 else "m", g)
		d.name = {"blackcat": "Mitternacht", "silverfox": "Silber", "goldfalcon": "Sonnenstrahl", "rainrabbit": "Regenbogen"}[a.kind]
		d.trust = 60.0
		Game.critters[d.id] = d
		Game.learn_color(d)
		Game.critters_changed.emit()
		WasdUi.banner(d.name, "%s bleibt freiwillig bei dir" % who)
	Game.stat("tamed")
	Game.tick_goal("rare")
	Game.save()


# --- mining, shells, diary --------------------------------------------------------

func _mine(o: Array) -> void:
	Game.picked[o[1]] = Game.day
	var at := (o[0] as Node3D).position
	world.player.face(at)
	world.player.locked = true
	world.player.person.pose = Person.Pose.CARE
	for k in 3:
		Sfx.play("chop", -2.0, 0.1)
		WasdUi.pop("*", at + Vector3(randf_range(-0.4, 0.4), 1.0, 0), Color("bfe0ff") if o[2] == "crystal" else Color("ffc98a"))
		await get_tree().create_timer(0.45).timeout
	var n := randi_range(2, 4) if o[2] == "ore" else randi_range(1, 2)
	if Game.helpers.has("pick"):
		n *= 2
	Game.add_item(o[2], n)
	Game.stat("mined", n)
	if o[2] == "ore" and randf() < 0.15:
		Game.add_item("crystal", 1)
		WasdUi.toast("Im Erz steckte ein Kristall!", {"icon": "gem", "tone": "good"})
	var stone := world.seek.extra("mineral", 0.35)
	if stone != "":
		world.seek.got(stone)
	Sfx.play("good")
	WasdUi.pop("+%d %s" % [n, Critters.item_name(o[2])], at + Vector3(0, 1.6, 0), Color("fff0c0"), {"size": 1.2})
	var node: Node3D = o[0]
	var full := node.scale
	var t := create_tween()
	t.tween_property(node, "scale", full * 0.02, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void:
		node.visible = false
		node.scale = full)
	world.player.person.pose = Person.Pose.STAND
	world.player.locked = false
	Game.save()


func _fresh(s: Array) -> bool:
	var up: bool = Game.picked.get(s[1], -9) < Game.day - 1
	(s[0] as Node3D).visible = up
	return up


func _shell(s: Array) -> void:
	world._pick(s, "shell", 1)
	var rare := world.seek.extra("shell", 0.55)
	if rare != "":
		world.seek.got(rare)
	if randf() < 0.07:
		Game.add_item("pearl", 1)
		Sfx.play("magic")
		WasdUi.toast("In einer Muschel lag eine Perle!", {"icon": "sparkles", "tone": "good", "seconds": 4.0})


func _read(id: String) -> void:
	Game.pages[id] = Game.day
	Sfx.play("paper")
	(_pages[id] as Node3D).visible = false
	await menus.letter("Seite %d von 8" % Game.pages.size(), DIARY[id])
	Game.earn(120, "Entdeckungen")
	if Game.pages.size() >= 8:
		await menus.letter("Das ganze Tagebuch", "„Wenn du das liest, hast du alle Orte besucht, die ich geliebt habe. Der Hof gehört jetzt dir. Nicht, weil ich es so bestimmt habe, sondern weil du geblieben bist. Dein Großvater Johann“")
		Sfx.play("magic")
		WasdUi.banner("Großvaters Tagebuch", "Alle acht Seiten gefunden")
		Game.tick_goal("pages")
	Game.save()


# --- the boat ----------------------------------------------------------------------

func _ferry() -> void:
	var c := Land.LAKE
	var f := Regions.FERRY.normalized()
	boat = (load("res://models/boat.glb") as PackedScene).instantiate()
	add_child(boat)
	_moor(false)
	var shore := c + Regions.FERRY * 36.6
	var isle := c + Regions.FERRY * 18.0
	world._thing(Vector3(shore.x, 0, shore.y), 3.0, "", _row.bind(true))
	world._things[-1]["label"] = func() -> String: return "Zur Paradiesinsel rudern" if Game.area_open("island") else "Das alte Boot ansehen"
	world._thing(Vector3(isle.x, 0, isle.y), 3.0, "Zurück ans Ufer rudern", _row.bind(false))
	world._thing(Vector3(c.x + 0.75 * 37.5, 0, c.y - 0.66 * 37.5), 2.2, "Angeln", world.life.fish)
	var along := Vector2(-f.y, f.x)
	world._thing(Vector3(shore.x + along.x * 0.2 + f.x * 5.5, 0, shore.y + along.y * 0.2 + f.y * 5.5), 1.8, "Angeln", world.life.fish)


func _moor(at_island: bool) -> void:
	var f := Regions.FERRY.normalized()
	var side := Vector2(-f.y, f.x) * 1.75
	var p := Land.LAKE + (Regions.FERRY * (20.0 if at_island else 35.5)) + side
	boat.position = Vector3(p.x, Land.WATER + 0.02, p.y)
	boat.rotation.y = atan2(f.x, f.y)


func _row(to_island: bool) -> void:
	if not Game.area_open("island"):
		menus.gate("island")
		return
	world.menu_opened()
	await WasdUi.fade(Color("bfe8f2"), 0.6).finished
	Sfx.play("splash")
	put(Land.LAKE + Regions.FERRY * (13.5 if to_island else 43.0))
	_moor(to_island)
	await get_tree().create_timer(0.5).timeout
	Sfx.play("splash", -4.0)
	WasdUi.clear(0.7)
	world.menu_closed()


## Sets the player, with the horse if one is ridden, at a place.
func put(at: Vector2) -> void:
	var p := world.player
	var y := Land.floor_at(at.x, at.y)
	p.position = Vector3(at.x, y, at.y)
	p.velocity = 0.0
	if p.horse != null:
		p.horse.position = p.position
	world._aim = p.position + Vector3(0, 1.2, 0)
	world.camera.position = world._aim + Vector3(0, 60, 0)      # so that the camera jumps instead of flying


func travel(id: String) -> void:
	world.menu_opened()
	await WasdUi.fade(Color("f6ead2"), 0.45).finished
	put(Land.AREAS[id].spot)
	_moor(id == "island")
	world.look.hour = fmod(world.look.hour + 0.34, 24.0) if world.look.hour < 23.0 else world.look.hour
	await get_tree().create_timer(0.35).timeout
	WasdUi.clear(0.6)
	world.menu_closed()


# --- pigeon and falcon ----------------------------------------------------------------

func post_left() -> int:
	var most := 2 if Game.has_built("perch") else 1
	return most - (int(Game.post.get("n", 0)) if Game.post.get("day", -1) == Game.day else 0)


func send_pigeon(c: Critter) -> void:
	Game.post = {"day": Game.day, "n": (int(Game.post.get("n", 0)) if Game.post.get("day", -1) == Game.day else 0) + 1}
	Game.stat("post")
	c.away = 9.0
	Sfx.play("good")
	var from := c.global_position
	c.visual.fly = 2.0
	var t := create_tween()
	t.tween_property(c.visual, "position", Vector3(6, 14, -10), 3.0).set_ease(Tween.EASE_IN)
	t.tween_interval(3.0)
	t.tween_property(c.visual, "position", Vector3.ZERO, 2.5).set_ease(Tween.EASE_OUT)
	await t.finished
	if not is_instance_valid(c):
		return
	c.away = 0.0
	c.data.trust = minf(c.data.trust + 4.0, 100.0)
	var pay := roundi(randf_range(40, 90) * (1.0 + c.data.trust / 100.0))
	Game.earn(pay)
	var gift: String = ["seed_strawberry", "seed_pumpkin", "grain", "honey", "cloth", "crystal", "jam", "seed_corn", "shell", "down"].pick_random()
	Game.add_item(gift, 3 if gift.begins_with("seed_") or gift in ["grain", "shell"] else 1)
	WasdUi.toast("%s ist zurück: +%d Münzen und %s." % [c.data.name, pay, menus.item_name(gift)], {"icon": "mail", "tone": "good", "seconds": 5.0})
	WasdUi.pop("+%d" % pay, from + Vector3(0, 1.4, 0), Color("fff0c0"))
	Game.save()


func scout(c: Critter) -> void:
	Game.scout_day = Game.day
	c.away = 7.0
	c.visual.fly = 2.0
	Sfx.play("wind_ride", -10.0)
	var t := create_tween()
	t.tween_property(c.visual, "position", Vector3(-8, 18, -12), 2.4).set_ease(Tween.EASE_IN)
	t.tween_interval(2.2)
	t.tween_property(c.visual, "position", Vector3.ZERO, 2.2).set_ease(Tween.EASE_OUT)
	await t.finished
	if is_instance_valid(c):
		c.away = 0.0
	var out: Array[String] = []
	for id: String in Critters.RARE:
		if Critters.rare_out(id, world.look.hour):
			out.append("%s: %s" % [Critters.WILD[id][0], Land.AREAS[Land.area_at(Critters.RARE[id].at[0], Critters.RARE[id].at[1])].name])
	if out.is_empty():
		var left := Critters.RARE.keys().filter(func(k: String) -> bool: return Game.tame.get(k, 0) < 3)
		out.append("Gerade zeigt sich kein seltenes Tier." + (" Hinweis: " + Critters.WILD[left.pick_random()][1] if not left.is_empty() else ""))
	menus.letter("Der Falke hat gesehen", "\n".join(out))


# --- every frame ------------------------------------------------------------------------

func _unhandled_input(e: InputEvent) -> void:
	if world == null or world._mode != "play" or world.player.locked:
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == MAP_KEY:
		get_viewport().set_input_as_handled()
		menus.map()


func _process(delta: float) -> void:
	if world == null or world._mode != "play":
		return
	if boat.visible:
		boat.position.y = Land.WATER + 0.03 + 0.03 * sin(Time.get_ticks_msec() * 0.0014)
		boat.rotation.z = 0.03 * sin(Time.get_ticks_msec() * 0.0011)
	_banner_wait -= delta
	_rest -= delta
	if _rest > 0.0:
		return
	_rest = 0.3
	var close := area == "ranch"
	if _elders.visible != close:
		_elders.visible = close
		_elders.process_mode = Node.PROCESS_MODE_INHERIT if close else Node.PROCESS_MODE_DISABLED
	for o: Array in world.scenery.ores:
		if not (o[0] as Node3D).visible and Game.picked.get(o[1], -9) < Game.day - 1:
			(o[0] as Node3D).visible = true
	var p := world.player.position
	var now := Land.area_at(p.x, p.z)
	if now == area:
		return
	var cold := now == "frost" or area == "frost"
	area = now
	if cold:
		world.life.season_now(true)
	if _banner_wait <= 0.0 and COMING.has(now) and not (now in ["village", "valley"] and Game.day == 1):
		_banner_wait = 40.0 if now in ["village", "valley"] else 12.0
		WasdUi.banner(Land.AREAS[now].name if now != "valley" else "Wildbrook-Tal", COMING[now])
