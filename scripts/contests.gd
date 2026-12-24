class_name Contests
extends Node3D
## Contests for farm animals, played by the player: a course with commands, herding with the dog, flying through rings.

## discipline -> animals, icon, what one does, kind of play
const PLAYS := {
	"show": [[], "sparkles", "Jede Tierart darf vor die Jury: Schönheit, Pflege, Können und Haltung zählen", "course"],
	"agility": [["dog", "fox"], "dog", "Gib Kommandos: springen, kriechen, Slalom, Wippe", "course"],
	"herding": [["dog"], "fence", "Treib die Schafe mit dem Hund ins Gatter", "herd"],
	"parkour": [["cat", "redpanda", "fox"], "cat", "Klettern, balancieren, durch Reifen springen", "course"],
	"olympics": [["chicken", "goose", "duck", "peacock", "penguin", "flamingo"], "egg", "Hüpfen, flattern, Körner picken", "course"],
	"hop": [["rabbit", "kangaroo"], "rabbit", "Sprung um Sprung im richtigen Takt", "course"],
	"flight": [["falcon", "pigeon", "parrot"], "bird", "Fliege durch alle Ringe über dem Kristallsee", "fly"],
	"trail": [["goat", "alpaca", "donkey", "reindeer"], "mountain", "Über Hürden, Balken und Kisten wie im Gebirge", "course"],
	"rally": [["pig", "sheep", "cow", "capybara", "turtle"], "tractor", "Wippe, Tunnel, Leckerbissen: der große Hofspaß", "course"]}
## what stands on the course: model, key, command, size, length in m, how high the animal goes
const STATIONS := {
	"jump": ["jump", "space", "Hopp!", 0.8, 2.2, 0.75], "hoop": ["hoop", "space", "Durch den Reifen!", 0.75, 2.4, 0.95], "tunnel": ["tunnel", "down", "Kriechen!", 1.0, 3.0, 0.0], "seesaw": ["seesaw", "up", "Langsam!", 1.0, 3.2, 0.5],
	"slalom": ["slalom", "sides", "Slalom: A, D, A, D", 1.0, 5.0, 0.0], "plank": ["plank", "up", "Balance!", 0.8, 3.4, 0.45], "crate": ["crate", "space", "Hinauf!", 0.75, 2.4, 0.95], "bale": ["haybale", "space", "Flattern!", 0.6, 2.2, 0.9],
	"grain": ["flowerpot", "down", "Picken!", 0.8, 1.6, 0.0], "hedge": ["hedge", "space", "Hopp!", 0.55, 2.2, 0.75],
	"leap": ["", "space", "Kunststück!", 1.0, 2.0, 0.45], "proud": ["", "up", "Kopf hoch!", 1.0, 2.0, 0.0], "bow": ["", "down", "Verbeugen!", 1.0, 2.0, 0.0]}
const COURSE := {
	"agility": ["jump", "tunnel", "slalom", "hoop", "seesaw"], "parkour": ["crate", "plank", "hoop", "tunnel", "crate"],
	"olympics": ["bale", "grain", "slalom", "jump", "grain"], "hop": ["jump", "hedge", "jump", "jump", "hedge"],
	"trail": ["crate", "plank", "jump", "slalom", "hedge"], "rally": ["grain", "seesaw", "tunnel", "bale", "slalom"], "show": ["proud", "bow", "leap", "bow", "proud"]}
const KEYS := {"space": "Leertaste", "down": "S", "up": "W", "sides": "A / D"}
const NAMES: Array[String] = ["Pfeffer", "Zimt", "Blitz", "Rosalie", "Knöpfchen", "Kaktus", "Fräulein Flink", "Turbo", "Biene", "Schnecke", "Komet", "Möhrchen", "Wirbel", "Pommes", "Sternchen"]
const SEMI := Vector2(22.0, 9.5)

signal over

var world: World
var menus := RealmMenus.new()

var _mode := ""
var _kind := ""
var _tier := 0                   # 0 to 8, for the course itself
var _level := 0.0                # 0 to about 10, for the rivals
var _event := {}                 # a stop of a tour, see Circuit.event
var _mods := {}                  # what is special there
var _names: Array = []
var _hits := 0
var last := {}                   # the last result, for tests
var _hero: CritterVisual
var _data := {}
var _stage: Node3D
var _time := 0.0
var _faults := 0
var _perfect := 0
var _go := false
var _s := 0.0
var _v := 0.0
var _top := 6.0
var _stations: Array = []
var _next := 0
var _taps := 0
var _last_side := ""
var _table := PackedVector2Array()
var _length := 0.0
var _hop := 0.0
var _hop_high := 0.0
var _yaw := 0.0
var _pitch := 0.0
var _at := Vector3.ZERO
var _sheep: Array = []
var _rings: Array = []
var _mark: MeshInstance3D
var _bar: WasdPanel


func setup(w: World) -> void:
	world = w
	menus.world = w
	menus.life = w.life
	menus.realm = w.realm
	add_child(menus)


# --- the desk -----------------------------------------------------------------------

func desk(royal: bool) -> void:
	var box := PanelContainer.new()
	var body := menus._col(9)
	body.add_child(menus._label("Wettbewerbe der Arena" if royal else "Tierwettbewerbe", "HeaderMedium"))
	body.add_child(menus._label("Podestplätze bringen Ligapunkte: 3, 2 und 1. " + ("Ab der Goldliga wird in der Königlichen Arena gespielt." if not royal else "Ab Platin warten die Touren durch das Land und die Welt."), "MutedLabel"))
	if wet():
		body.add_child(menus._label("Heute ist es nass: Der Boden ist rutschig und der Wind böig, dafür gibt es ein Viertel mehr Preisgeld.", "WarnLabel"))
	var g := menus._grid(2, 8)
	for d: String in PLAYS:
		var p: Array = PLAYS[d]
		var t := Game.tier(d)
		var fit := _fit(d)
		var c := PanelContainer.new()
		c.theme_type_variation = "CardPanel"
		var row := menus._row(10)
		row.custom_minimum_size.x = 452
		c.add_child(row)
		row.add_child(menus._icon(p[1], Game.METAL_COLOR[t], 34))
		var words := menus._col(-1)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(menus._label(Game.DISCIPLINES[d], "HeaderSmall"))
		words.add_child(menus._label(p[2], "MutedLabel", 260))
		var l := menus._label("%sliga · %s" % [Game.METALS[t], Circuit.points_text(d)], "Caption", 260)
		l.add_theme_color_override("font_color", Game.METAL_COLOR[t].darkened(0.25))
		words.add_child(l)
		row.add_child(words)
		var acts := menus._col(5)
		acts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var b := menus._button("Los", "play", "accent", func() -> void:
			menus._close(box)
			_choose(d, royal))
		if fit.is_empty():
			b.disabled = true
			b.text = "Tier fehlt"
			words.add_child(menus._label("Dafür brauchst du: " + " oder ".join((p[0] as Array).map(func(k: String) -> String: return Critters.KINDS[k].name)), "WarnLabel", 260))
		elif t >= 2 and not royal:
			b.disabled = true
			b.text = "In der Arena"
		acts.add_child(b)
		if t >= 3:
			acts.add_child(menus._button("Touren", "globe", "", func() -> void:
				menus._close(box)
				world.yard.menus.tours(d, "int" if Circuit.closed(d, "int") == "" else "nat", desk.bind(royal))))
		row.add_child(acts)
		g.add_child(c)
	body.add_child(menus._scroll(g, 480))
	body.add_child(menus._button("Später", "", "quiet", func() -> void: menus._close(box)))
	box.add_child(body)
	menus._open(box, func() -> void: menus._close(box))


## Grown animals that may take part, the most able first
func _fit(d: String) -> Array:
	var list: Array = Game.critters.values().filter(func(c: Dictionary) -> bool: return (PLAYS[d][0].is_empty() or c.kind in PLAYS[d][0]) and Game.critter_grown(c))
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Circuit.mean(a) + a.trust * 0.2 > Circuit.mean(b) + b.trust * 0.2)
	return list


func _choose(d: String, royal: bool) -> void:
	var fit := _fit(d)
	if fit.size() == 1:
		_check(fit[0], d)
		return
	var box := PanelContainer.new()
	var body := menus._col(10)
	body.add_child(menus._label("Wer tritt an?", "HeaderMedium"))
	var col := menus._col(8)
	for c: Dictionary in fit:
		var row := menus._row(12)
		row.custom_minimum_size.x = 520
		row.add_child(menus._icon(Critters.KINDS[c.kind].icon, (Critters.look_of(c.kind, c.genes).coat as Color).darkened(0.1), 32))
		var words := menus._col(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(menus._label(c.name))
		words.add_child(menus._label("%s · Können %d · Vertrauen %d · satt zu %d %%" % [Critters.KINDS[c.kind].name, roundi(Circuit.mean(c)), roundi(c.trust), roundi(c.food)], "MutedLabel"))
		row.add_child(words)
		row.add_child(menus._button("Antreten", "", "accent", func() -> void:
			menus._close(box)
			_check(c, d)))
		col.add_child(row)
	body.add_child(menus._scroll(col))
	var back := func() -> void:
		menus._close(box)
		desk(royal)
	body.add_child(menus._button("Zurück", "", "quiet", back))
	box.add_child(body)
	menus._open(box, back)


func _check(c: Dictionary, d: String) -> void:
	if c.food < 30.0:
		world.notice("%s hat Hunger. Füttere dein Tier und komm dann wieder." % c.name, "Ida")
		return
	play(c, d)


# --- one contest from fade to fade ---------------------------------------------------------

func play(c: Dictionary, d: String, event := {}) -> void:
	_data = c
	_kind = d
	_event = event
	_level = event.get("strength", float(Game.tier(d)))
	_tier = clampi(int(_level), 0, 8)
	_mods = (event.get("mods", {}) as Dictionary).duplicate()
	if event.is_empty() and wet():
		_mods["wet"] = true
	_mode = PLAYS[d][3]
	_names = NAMES.duplicate()
	_names.shuffle()
	if not Game.stats.has("seen_" + d):
		Game.stat("seen_" + d)
		await world._say("Ida", {
			"course": ["Dein Tier läuft von selbst. Du gibst die Kommandos!", "Drück den angezeigten Knopf, wenn der Kreis am Boden grün leuchtet. Wer trifft, bleibt schnell."],
			"herd": [("Du steuerst den Hund mit dem Kreis links." if Touch.on else "Du steuerst den Hund mit WASD.") + " Schafe laufen von ihm weg.", "Lauf hinter sie und schieb die Herde ins Gatter mit den Fahnen. " + ("Mit Rennen wird der Hund schneller." if Touch.on else "Mit Umschalt rennt der Hund.")],
			"fly": ["Lenk mit dem Kreis links: hoch, runter, nach links und rechts." if Touch.on else "Lenk mit A und D, steig mit W und sinke mit S.", "Flieg durch jeden Ring. Jeder Ring gibt Schwung, jeder verpasste kostet Zeit."]}[_mode] if d != "show" else
			["Bei der Tierschau zählt nicht das Tempo. Die Jury schaut auf Schönheit, Pflege, Vertrauen und Können.", "Führ dein Tier im Kreis und gib die Kommandos genau dann, wenn der Kreis am Boden grün leuchtet."])
	world._mode = "race"
	world.player.locked = true
	WasdUi.prompt()
	await WasdUi.fade(Color("f6ead2"), 0.5).finished
	if world.player.horse != null:
		world.player.dismount()
	var hour := world.look.hour
	world.look.day_minutes = 0.0
	world.look.hour = _mods.get("hour", clampf(hour, 9.0, 16.0))
	world.player.visible = false
	world.life.visible = false
	world.seek.visible = false
	for h in world.horses:
		h.visible = false
	var runs: int = event.get("runs", 1)
	var table := {}                      # over several runs: name -> points
	var rows: Array = []
	var final := 0.0
	var place := 1
	var kicker: String = "%s · %sliga" % [Game.DISCIPLINES[d], Game.METALS[Game.tier(d)]] if event.is_empty() else "%s · %s" % [event.name, Game.DISCIPLINES[d]]
	for k in runs:
		await _run(c, d, "" if runs == 1 else "Lauf %d von %d" % [k + 1, runs])
		rows = _rival_times()
		final = _result()
		rows.append(["", final])
		rows.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
		for i in rows.size():
			if rows[i][0] == "":
				place = i + 1
			table[rows[i][0]] = table.get(rows[i][0], 0) + Game.POINTS[i]
		if runs > 1:
			var order := table.keys()
			order.sort_custom(func(a: String, b: String) -> bool: return table[a] > table[b] or (table[a] == table[b] and a < b))
			place = order.find("") + 1
			if k < runs - 1:
				var lines: Array = []
				for n: String in order:
					lines.append(["%d. %s" % [order.find(n) + 1, c.name if n == "" else n], "%d Punkte" % table[n]])
				var mid: Variant = WasdUi.results_screen({"title": "Zwischenstand", "kicker": kicker, "subtitle": "Nach %d von %d Läufen" % [k + 1, runs], "stars": 0, "stats": lines, "items": [{"id": "go", "text": "Nächster Lauf", "icon": "play"}], "back": "go"})
				await mid.chosen
				await WasdUi.fade(Color("f6ead2"), 0.3).finished
				set_process(false)
				_stage.queue_free()
	var prize: int = 15
	if place <= 3:
		prize = event.prize[place - 1] if not event.is_empty() else Trade.prize([160, 90, 50][place - 1] * (1.0 + Game.tier(d) * 0.9) * (1.25 if wet() else 1.0))
	Game.earn(prize, "Preisgelder")
	var stats: Array = []
	if runs > 1:
		var order := table.keys()
		order.sort_custom(func(a: String, b: String) -> bool: return table[a] > table[b] or (table[a] == table[b] and a < b))
		for i in 4:
			stats.append(["%d. %s" % [i + 1, c.name if order[i] == "" else order[i]], "%d Punkte" % table[order[i]]])
	else:
		for i in rows.size():
			if i < 3 or rows[i][0] == "":
				stats.append(["%d. %s" % [i + 1, c.name if rows[i][0] == "" else rows[i][0]], score_text(d, rows[i][1])])
		stats.append(["Fehler", _faults])
	stats.append(["Preisgeld", prize])
	Game.bests[d] = minf(final, Game.bests.get(d, 9999.0))
	var word: String = "%s hatte sichtlich Spaß." % c.name
	if event.is_empty():
		var s := Circuit.score(d, place)
		if s.up:
			word = "Aufstieg in die %sliga!" % Game.METALS[Game.tier(d)]
		elif s.need > 0:
			stats.append(["Ligapunkte", "%d / %d" % [s.have, s.need]])
	else:
		var said := Circuit.record(d, event, place)
		word = said if said != "" else word
	if place <= 3:
		Game.medals[["Gold", "Silber", "Bronze"][place - 1]] += 1
		Sfx.play("cheer")
	if place == 1:
		c["wins"] = c.get("wins", 0) + 1
		Game.stat("contest_wins")
		Sfx.play("magic")
		if c.gen > 1 and (not event.is_empty() or Game.tier(d) >= 2):
			Game.tick_goal("dynasty")
		if d == "show":
			Game.tick_goal("cup")
		if c.wins == 3 or event.get("id", "") == "final":
			Game.champions.append({"id": c.id, "name": c.name, "day": Game.day, "kind": c.kind, "genes": c.genes, "seed": c.seed, "note": "%s, %s" % [Game.DISCIPLINES[d], "drei Siege" if event.get("id", "") != "final" else event.name]})
	last = {"place": place, "mine": final, "rows": rows, "faults": _faults, "perfect": _perfect}
	Game.stat("contests")
	if Game.tried() >= 3:
		Game.tick_goal("hurdle")
	c.food = maxf(c.food - 20.0 * runs, 10.0)
	c.mood = minf(c.mood + 8.0, 100.0)
	c.trust = minf(c.trust + 4.0, 100.0)
	WasdUi.clear_hud()
	var r: Variant = WasdUi.results_screen({"title": ["Sieg!", "Zweiter Platz", "Dritter Platz", "Vierter Platz", "Fünfter Platz", "Sechster Platz"][place - 1], "kicker": kicker,
		"subtitle": word, "stars": maxi(4 - place, 0), "stats": stats, "items": [{"id": "home", "text": "Fertig", "icon": "house"}], "back": "home"})
	await r.chosen
	await WasdUi.fade(Color("f6ead2"), 0.4).finished
	set_process(false)
	_stage.queue_free()
	_stage = null
	Sfx.bed("crowd", 0.0)
	Sfx.bed("wind_ride", 0.0)
	Sfx.music("farm")
	world.camera.fov = 42.0
	world.look.hour = minf(maxf(hour, 8.0) + (0.7 if event.is_empty() else 3.0), 23.5)
	world.look.day_minutes = World.DAY_MINUTES
	world._last_hour = world.look.hour
	for h in world.horses:
		h.visible = true
	world.player.visible = true
	world.life.visible = true
	world.seek.visible = true
	world._mode = "play"
	world.player.locked = false
	world._menus_open = 0
	world._hud()
	world.life.refresh()
	WasdUi.clear(0.6)
	Game.tick_goal("contest")
	Game.save()


## Sets the stage, counts down and waits for the end of one run.
func _run(c: Dictionary, d: String, note: String) -> void:
	WasdUi.clear_hud()
	_stage = Node3D.new()
	add_child(_stage)
	_hero = CritterVisual.new()
	_stage.add_child(_hero)
	_hero.show_kind(c.kind, Critters.look_of(c.kind, c.genes), true, c.seed)
	_time = 0.0
	_faults = 0
	_perfect = 0
	_hits = 0
	_go = false
	match _mode:
		"course": _set_course()
		"herd": _set_herd()
		"fly": _set_flight()
	_show_bar()
	Sfx.music("race")
	if _mode != "fly":
		Sfx.bed("crowd", 0.5)
	set_process(true)
	_step(0.0)
	WasdUi.clear(0.5)
	for n: String in ["3", "2", "1"]:
		WasdUi.banner(n, Game.DISCIPLINES[d] if note == "" else note, {"seconds": 0.6})
		Sfx.play("miss", -4.0)
		await get_tree().create_timer(0.75).timeout
	Sfx.play("good")
	_go = true
	await over
	_go = false


## Lower is better: seconds with those for faults, or for the show what is missing to 200 points.
func _result() -> float:
	if _kind != "show":
		return _time + _faults * _cost()
	var look := Critters.look_of(_data.kind, _data.genes)
	var grace: float = 45.0 * (_perfect + (_hits - _perfect) * 0.6) / maxf(_stations.size(), 1.0)
	return 200.0 - (look.rarity * 4.0 + look.gift * 0.12 + _data.mood * 0.08 + _data.trust * 0.12 + Circuit.mean(_data) * 0.35 + grace)


static func score_text(d: String, v: float) -> String:
	return "%d Punkte" % roundi(200.0 - v) if d == "show" else ("%.1f s" % v).replace(".", ",")


func _skill(id: String) -> float:
	return Circuit.skills(_data)[id]


func _ready() -> void:
	set_process(false)


## Seconds one fault is worth.
func _cost() -> float:
	return {"course": 1.5, "herd": 14.0, "fly": 3.0}[_mode] * (1.5 if _mods.has("heat") else 1.0) * (1.0 - 0.0035 * _skill("focus"))


func _rival_times() -> Array:
	var level := _level
	var out: Array = []
	if _kind == "show":
		for k in 5:
			out.append([_names[k], 200.0 - minf(44.0 + 7.0 * level - [0.0, 4.0, 8.0, 13.0, 19.0][k] + randf_range(-2.0, 2.0), 129.0)])
		return out
	var able := Circuit.rival_skill(level)
	var par: float = {"course": _length / maxf(_speed_for(45.0, able) * 0.97, 1.0), "herd": (28.0 - 1.2 * mini(_tier, 6) + 2.0 * _sheep.size() - 10.0) * (1.0 - 0.0042 * able), "fly": _rings.size() * 22.0 / (12.4 + 0.05 * able)}[_mode]
	var loose: float = {"course": maxf(9.5 - 1.0 * level, 1.3), "herd": maxf(42.0 - 4.2 * level, 5.0), "fly": maxf(15.0 - 1.45 * level, 1.6)}[_mode]
	for k in 5:
		out.append([_names[k], par + loose * ([0.28, 0.5, 0.72, 0.95, 1.25][k] + randf_range(-0.08, 0.08))])
	return out


func _show_bar() -> void:
	_bar = WasdUi.panel(Game.DISCIPLINES[_kind], "top_left")
	_bar.width = 240
	_bar.row("time", "Zeit", "0,0 s", "timer")
	_bar.row("left", {"course": "Station", "herd": "Im Gatter", "fly": "Ringe"}[_mode], "", "flag")
	_bar.row("fault", "Fehler", "0", "circle-x")
	if _mode == "herd":
		WasdUi.hints([["WASD", "Hund lenken"], ["Umschalt", "Rennen"]])
	elif _mode == "fly":
		WasdUi.hints([["A D", "Lenken"], ["W S", "Steigen und sinken"]])
	else:
		WasdUi.hints([["Leertaste", "Springen"], ["S", "Ducken"], ["W", "Balance"], ["A D", "Slalom"]])


func _process(delta: float) -> void:
	if _stage == null:
		return
	delta = minf(delta, 0.05)
	if _go:
		_time += delta
	_step(delta)
	if is_instance_valid(_bar) and _go:
		_bar.row("time", "Zeit", ("%.1f s" % _time).replace(".", ","), "timer")
		_bar.row("fault", "Fehler", str(_faults), "circle-x")


func _step(delta: float) -> void:
	match _mode:
		"course": _run_course(delta)
		"herd": _run_herd(delta)
		"fly": _run_flight(delta)


func _prop(id: String, at: Vector3, turn: float, size := 1.0) -> Node3D:
	var n := (load("res://models/%s.glb" % id) as PackedScene).instantiate() as Node3D
	_stage.add_child(n)
	n.position = at
	n.rotation.y = turn
	n.scale = Vector3.ONE * size
	return n


func _crowd() -> void:
	for i in 12:
		var p := Person.new()
		_stage.add_child(p)
		var x := 216.5 + i * 1.0 + (14.0 if i > 5 else 0.0)
		p.position = Vector3(x, Land.ground(x, -115) + 0.94 + 0.5 * (i % 3), -114.3 - 1.1 * (i % 3))
		p.pose = Person.Pose.CHEER
		var c := Color.from_hsv(fmod(i * 0.13, 1.0), 0.62, 0.92) if _event.is_empty() else Color(_event.tones[i % 2])
		p.dress({"shirt": c, "vest": c.darkened(0.25), "band": c, "wear": ["hat", "cap", "", ""].pick_random(), "style": ["Short", "Long", "Bob", "Braids", "Bun"].pick_random(), "on": [["Scarf"], ["VestPart"], ["Skirt"], []].pick_random(),
			"hair": [Color("2c211d"), Color("6b4128"), Color("c99a55"), Color("c4562f")].pick_random(), "skin": [Color("e8b48c"), Color("a56e4c"), Color("efc3a0"), Color("7c4c34")].pick_random()})


# --- course with commands ---------------------------------------------------------------------

func _speed_for(trust: float, able: float) -> float:
	return 5.6 + 0.3 * _tier + trust * 0.011 + able * 0.016 if _kind != "show" else 5.4


func _oval(s: float) -> Array:
	var f := fposmod(s / _length, 1.0) * 256.0
	var i := int(f)
	var p := _table[i].lerp(_table[(i + 1) % 256], f - i)
	var q := (_table[(i + 1) % 256] - _table[i]).normalized()
	return [Vector3(p.x, Land.ground(p.x, p.y), p.y), atan2(q.x, q.y)]


func _set_course() -> void:
	# an oval with points at even distances
	var raw := PackedVector2Array()
	for i in 1025:
		var a := i * TAU / 1024.0
		raw.append(Land.RING + Vector2(cos(a) * SEMI.x, sin(a) * SEMI.y))
	_length = 0.0
	var sums := PackedFloat32Array([0.0])
	for i in 1024:
		_length += raw[i].distance_to(raw[i + 1])
		sums.append(_length)
	_table = PackedVector2Array()
	var k := 0
	for i in 256:
		while sums[k + 1] < _length * i / 256.0:
			k += 1
		_table.append(raw[k].lerp(raw[k + 1], inverse_lerp(sums[k], sums[k + 1], _length * i / 256.0)))
	_crowd()
	_stations = []
	var kinds: Array = COURSE[_kind]
	var n := mini(9 + _tier, 13) + int(_mods.has("long"))
	var gap := (_length - 8.0) / n
	for i in n:
		var id: String = kinds[i % kinds.size()] if i < kinds.size() else kinds.pick_random()
		var s := 8.0 + gap * (i + 0.35)
		var at := _oval(s)
		var st: Array = STATIONS[id]
		var turn: float = at[1]
		_stations.append({"s": s, "id": id, "done": false})
		if st[0] == "":
			continue
		_prop(st[0], at[0], turn + (PI * 0.5 if id in ["slalom", "plank", "seesaw", "tunnel"] and _long_x(st[0]) else 0.0), st[3])
	_mark = MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.62
	ring.outer_radius = 0.8
	ring.rings = 24
	ring.ring_segments = 6
	ring.material = HorseVisual._paint(Color.WHITE, 0.6)
	_mark.mesh = ring
	_stage.add_child(_mark)
	var start := _oval(0.0)
	var side := Vector3(cos(start[1]), 0, -sin(start[1]))
	for q: float in [-1.8, 1.8]:
		_prop("flag", start[0] + side * q, start[1])
	_s = -3.0
	_v = 0.0
	_next = 0
	_hop = 0.0
	_top = _speed_for(_data.trust, _skill("tempo"))
	var a := _oval(_s)
	world.camera.position = a[0] + Vector3(-sin(a[1]) * 6.0, 4.0, -cos(a[1]) * 6.0)


## True for props whose long side runs along x.
func _long_x(id: String) -> bool:
	var n := (load("res://models/%s.glb" % id) as PackedScene).instantiate()
	var box := AABB()
	for m: Node in [n] + n.find_children("*", "MeshInstance3D", true, false):
		if m is MeshInstance3D:
			box = box.merge((m as MeshInstance3D).mesh.get_aabb())
	n.free()
	return box.size.x > box.size.z


func _window() -> float:
	return 0.38 - 0.024 * _tier + 0.0011 * _skill("skill") - (0.03 if _mods.has("wet") else 0.0) - (0.02 if _mods.has("wind") else 0.0)


## Rain and snow make every contest a little harder, and the prize a quarter bigger.
static func wet() -> bool:
	return Game.weather in ["drizzle", "rain", "storm", "snow"]


func _run_course(delta: float) -> void:
	_v = move_toward(_v, _top if _go else 0.0, delta * (3.4 if _v < _top else 1.2))
	_s += _v * delta
	var at := _oval(_s)
	_hop = maxf(_hop - delta * 1.75, 0.0)
	var lift := sin(_hop * PI) * _hop_high
	var sway := 0.0
	if _next < _stations.size():
		var st: Dictionary = _stations[_next]
		var info: Array = STATIONS[st.id]
		var front: float = st.s - info[4] * 0.5 - _s
		var t := front / maxf(_v, 2.0)
		var point := _oval(st.s - info[4] * 0.5)
		_mark.visible = _go and t < 2.2
		_mark.position = point[0] + Vector3(0, 0.06, 0)
		var hot: bool = absf(t) < _window() if info[1] != "sides" else (t < _window() and _s < st.s + info[4] * 0.5)
		(_mark.mesh as TorusMesh).material.albedo_color = Color("4fd05a") if hot else Color("fff6e0")
		_mark.scale = Vector3.ONE * clampf(1.0 + t * 0.55, 1.0, 2.2)
		if _go:
			WasdUi.prompt(Touch.WORDS[info[1]] if Touch.on else KEYS[info[1]], info[2].replace(": A, D, A, D", ": links, rechts, links, rechts") if Touch.on else info[2])
		if info[1] == "sides":
			if absf(_s - st.s) < info[4] * 0.5:
				sway = sin((_s - st.s) / info[4] * TAU * 1.5) * 0.45
			if _s > st.s + info[4] * 0.5:
				_judge(_taps >= 4, _taps >= 5)
		elif t < -_window():
			_judge(false, false)
	else:
		_mark.visible = false
		WasdUi.prompt()
		if _s >= _length and _go:
			_hero.speed = 0.0
			over.emit()
	var side := Vector3(cos(at[1]), 0, -sin(at[1]))
	_hero.position = at[0] + Vector3(0, lift, 0) + side * sway
	_hero.rotation = Vector3(-cos(_hop * PI) * 0.35 * float(_hop > 0.01), at[1] + sway * 0.4, 0)
	_hero.speed = _v
	_hero.fly = 1.0 if _hop > 0.0 and _data.kind in ["chicken", "goose", "duck", "peacock"] else 0.0
	_hero.graze = 0.0
	var back := Vector3(-sin(at[1]), 0, -cos(at[1]))
	var want: Vector3 = at[0] + back * 5.4 + Vector3(0, 3.1, 0) - side * 1.6
	world.camera.position = world.camera.position.lerp(want, 1.0 - exp(-delta * 5.0))
	world.camera.look_at(_hero.position * Vector3(1, 0, 1) + Vector3(0, at[0].y + 0.6, 0) - back * 3.0)
	if is_instance_valid(_bar):
		_bar.row("left", "Station", "%d / %d" % [mini(_next + 1, _stations.size()), _stations.size()], "flag")


func _judge(ok: bool, perfect: bool) -> void:
	var at := _hero.position + Vector3(0, 1.3, 0)
	if ok:
		_hits += 1
		_v = minf(_v + (1.4 if perfect else 0.3), _top + 1.6)
		_perfect += int(perfect)
		Sfx.play("good", 1.0 if perfect else -2.0, 0.02)
		WasdUi.pop("Perfekt!" if perfect else "Gut!", at, Color("8fe07a") if perfect else Color("fff0c0"), {"size": 1.2 if perfect else 1.0})
	else:
		_faults += 1
		_v = maxf(_v * (0.42 + 0.0028 * _skill("focus")), 1.6)
		Sfx.play("miss")
		WasdUi.pop("Fehler", at, Color("ff9a8a"))
	_next += 1
	_taps = 0
	_last_side = ""


func _press(key: String) -> void:
	if not _go or _next >= _stations.size():
		return
	var st: Dictionary = _stations[_next]
	var info: Array = STATIONS[st.id]
	var t: float = (st.s - info[4] * 0.5 - _s) / maxf(_v, 2.0)
	if info[1] == "sides":
		if key in ["left", "right"] and key != _last_side and t < _window():
			_last_side = key
			_taps += 1
			Sfx.play("step_grass", 0.0, 0.1)
		return
	if t > 1.1:
		return
	if key == info[1] and absf(t) <= _window():
		if info[5] > 0.0:
			_hop = 1.0
			_hop_high = info[5]
		elif st.id in ["grain", "bow"]:
			_hero.nod = 1.0
		_judge(true, absf(t) < _window() * 0.45)
	elif key in ["space", "up", "down"]:
		_judge(false, false)


func _unhandled_input(e: InputEvent) -> void:
	if _mode != "course" or _stage == null or not _go or not e is InputEventKey or not e.pressed or e.echo:
		return
	var key: String = {KEY_SPACE: "space", KEY_S: "down", KEY_DOWN: "down", KEY_W: "up", KEY_UP: "up", KEY_A: "left", KEY_LEFT: "left", KEY_D: "right", KEY_RIGHT: "right"}.get(e.physical_keycode if e.physical_keycode != 0 else e.keycode, "")
	if key != "":
		get_viewport().set_input_as_handled()
		_press(key)


# --- herding -----------------------------------------------------------------------------------

const GOAL := Vector2(19.0, 0.0)
const GOAL_HALF := Vector2(4.6, 4.2)


func _set_herd() -> void:
	_crowd()
	var c := Land.RING
	for p: Array in [[14.4, -4.2, 0], [17.4, -4.2, 0], [20.4, -4.2, 0], [23.0, -2.8, 90], [23.0, 0.2, 90], [23.0, 3.0, 90], [14.4, 4.2, 0], [17.4, 4.2, 0], [20.4, 4.2, 0]]:
		var x: float = c.x + p[0] + (1.0 if p[2] == 0 else 0.6)
		_prop("pen", Vector3(x, Land.ground(x, c.y + p[1]), c.y + p[1]), deg_to_rad(p[2]))
	for z: float in [-4.2, 4.2]:
		_prop("flag", Vector3(c.x + 13.6, Land.ground(c.x + 13.6, c.y + z), c.y + z), 0.0)
	_sheep = []
	for i in 5 + mini(_tier, 6) + int(_mods.has("long")):
		var v := CritterVisual.new()
		_stage.add_child(v)
		var genes := Critters.roll("sheep")
		v.show_kind("sheep", Critters.look_of("sheep", genes), true, i * 3.3)
		var a := i * 2.4
		_sheep.append({"v": v, "p": Vector2(-12.0 + cos(a) * 1.1 * sqrt(i + 1.0), sin(a) * 1.4 * sqrt(i + 1.0)), "vel": Vector2.ZERO, "h": randf() * TAU, "in": false})
	_at = Vector3(-21.0, 0, 0)
	_yaw = PI * 0.5
	_v = 0.0


func _inside(p: Vector2) -> bool:
	return absf(p.x - GOAL.x) < GOAL_HALF.x - 0.6 and absf(p.y) < GOAL_HALF.y - 0.3


func _run_herd(delta: float) -> void:
	var c := Land.RING
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if _go else Vector2.ZERO
	var top: float = (8.4 if Input.is_action_pressed("sprint") else 5.4) + _data.trust * 0.008 + _skill("tempo") * 0.014
	_v = move_toward(_v, input.length() * top, delta * 16.0)
	if input.length() > 0.1:
		_yaw = lerp_angle(_yaw, atan2(input.x, input.y), 1.0 - exp(-delta * 10.0))
	var dog := Vector2(_at.x, _at.z) + Vector2(sin(_yaw), cos(_yaw)) * _v * delta
	dog = _keep(dog, 0.9)
	_at = Vector3(dog.x, 0, dog.y)
	_hero.position = Vector3(c.x + dog.x, Land.ground(c.x + dog.x, c.y + dog.y), c.y + dog.y)
	_hero.rotation.y = _yaw
	_hero.speed = _v
	var mid := Vector2.ZERO
	for s: Dictionary in _sheep:
		mid += s.p
	mid /= maxf(_sheep.size(), 1.0)
	var inside := 0
	for s: Dictionary in _sheep:
		var p: Vector2 = s.p
		var want := Vector2.ZERO
		var off := p - dog
		var near := off.length()
		if s["in"]:
			# in the pen they stay together and graze
			want = (GOAL + (p - GOAL).limit_length(2.6) - p) * 0.6
		else:
			if near < 6.5:
				want += off.normalized() * (6.5 - near) * (1.15 + 0.05 * _tier)
			want += (mid - p).limit_length(3.0) * (0.35 + 0.004 * _skill("skill") if near < 9.0 else 0.06)
		for o: Dictionary in _sheep:
			if o != s:
				var gap: Vector2 = p - o.p
				if gap.length() < 1.25 and gap.length() > 0.01:
					want += gap.normalized() * (1.25 - gap.length()) * 4.0
		s.vel = (s.vel as Vector2).lerp(want.limit_length(5.2), 1.0 - exp(-delta * 4.0))
		p = _keep(p + s.vel * delta, 0.7)
		s.p = p
		if not s["in"] and _inside(p):
			s["in"] = true
			Sfx.play("sheep", -6.0)
			WasdUi.pop("Drin!", Vector3(c.x + p.x, 1.8, c.y + p.y), Color("8fe07a"))
		inside += int(s["in"])
		var sp: float = (s.vel as Vector2).length()
		if sp > 0.25:
			s.h = rotate_toward(s.h, atan2(s.vel.x, s.vel.y), delta * 7.0)
		var v: CritterVisual = s.v
		v.position = Vector3(c.x + p.x, Land.ground(c.x + p.x, c.y + p.y), c.y + p.y)
		v.rotation.y = s.h
		v.speed = sp if sp > 0.2 else 0.0
		v.graze = 1.0 if sp < 0.2 else 0.0
	world.camera.position = Vector3(c.x + dog.x * 0.55 + mid.x * 0.2, 13.0, c.y + 14.5 + mid.y * 0.3)
	world.camera.look_at(Vector3(c.x + dog.x * 0.55 + mid.x * 0.25, 0, c.y - 0.5 + mid.y * 0.3))
	if is_instance_valid(_bar):
		_bar.row("left", "Im Gatter", "%d / %d" % [inside, _sheep.size()], "flag")
	if _go and (inside == _sheep.size() or _time > 120.0):
		_faults = _sheep.size() - inside
		over.emit()


## Keeps a body inside the ring and out of the fences of the pen.
func _keep(p: Vector2, r: float) -> Vector2:
	var q := p / Vector2(29.0 - r, 15.0 - r)
	if q.length() > 1.0:
		p = q.normalized() * Vector2(29.0 - r, 15.0 - r)
	if p.x > 13.8 and p.x < 24.0:
		for z: float in [-4.2, 4.2]:
			if absf(p.y - z) < 0.45:
				p.y = z + 0.45 * (1.0 if p.y > z else -1.0)
		if absf(p.y) < 4.2 and p.x > 23.0:
			p.x = 23.0
	return p


# --- flying -------------------------------------------------------------------------------------

func _set_flight() -> void:
	var c := Land.LAKE
	_rings = []
	var n := 12 + mini(_tier, 6) + 2 * int(_mods.has("long"))
	for i in n:
		var a := -1.9 + i * (TAU * 1.05 / 12.0)
		var r := 30.0 + 7.0 * sin(i * 1.7 + _tier)
		var p := Vector3(c.x + cos(a) * r, 6.0 + 3.0 * sin(i * 1.25 + 0.6 * _tier), c.y + sin(a) * r)
		_rings.append({"p": p, "state": 0})
	for i in n:
		var from: Vector3 = _rings[i - 1].p if i > 0 else (_rings[0].p as Vector3) * 2.0 - (_rings[1].p as Vector3)
		var to: Vector3 = _rings[i + 1].p if i < n - 1 else _rings[i].p
		var d := (to - from).normalized()
		var size := 2.7 - 0.12 * _tier
		var h := _prop("hoop", _rings[i].p, atan2(d.x, d.z), size)
		_rings[i]["n"] = h
		_rings[i]["d"] = d
		_rings[i]["r"] = size
	var d0: Vector3 = ((_rings[0].p as Vector3) - ((_rings[1].p as Vector3) - (_rings[0].p as Vector3)) * 0.9)
	_at = d0
	var to0: Vector3 = _rings[0].p - _at
	_yaw = atan2(to0.x, to0.z)
	_pitch = 0.0
	_v = 11.0
	_next = 0
	_hero.fly = 2.0
	world.camera.position = _at - Vector3(sin(_yaw), -0.25, cos(_yaw)) * 6.0


func _run_flight(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if _go else Vector2.ZERO
	_yaw -= input.x * delta * 1.75
	if (_mods.has("wet") or _mods.has("wind")) and _go:
		_yaw += 0.1 * sin(_time * 1.3) * delta      # gusts
	_pitch = lerpf(_pitch, -input.y * 0.62, 1.0 - exp(-delta * 4.5))
	if _go:
		_v = move_toward(_v, 11.0 + _data.trust * 0.012 + 0.2 * _tier + 0.02 * _skill("tempo"), delta * 1.4)
		_at += Vector3(sin(_yaw) * cos(_pitch), sin(_pitch), cos(_yaw) * cos(_pitch)) * _v * delta
		_at.y = clampf(_at.y, Land.WATER + 1.0, 17.0)
	_hero.position = _at
	_hero.rotation = Vector3(-_pitch * 0.8, _yaw, 0)
	_hero.rotation.z = lerpf(_hero.rotation.z, input.x * 0.5, 0.4)
	_hero.fly = 2.0
	var fwd := Vector3(sin(_yaw), 0, cos(_yaw))
	world.camera.position = world.camera.position.lerp(_at - fwd * 5.2 + Vector3(0, 1.7, 0), 1.0 - exp(-delta * 7.0))
	world.camera.look_at(_at + fwd * 5.0 + Vector3(0, 0.3, 0))
	Sfx.bed("wind_ride", 0.4 if _go else 0.0)
	if not _go or _next >= _rings.size():
		return
	var ring: Dictionary = _rings[_next]
	(ring.n as Node3D).scale = Vector3.ONE * ring.r * (1.0 + 0.05 * sin(_time * 7.0))
	var off: Vector3 = _at - ring.p
	var along := off.dot(ring.d)
	if along > 0.0 or off.length() > 70.0:
		var miss := (off - (ring.d as Vector3) * along).length()
		if miss < ring.r * (1.02 + 0.0018 * _skill("skill")):
			_v = minf(_v + 1.8, 16.5)
			Sfx.play("good", 0.0, 0.03)
			WasdUi.pop("Durch!", ring.p + Vector3(0, 1.0, 0), Color("8fe07a"))
		else:
			_faults += 1
			Sfx.play("miss")
			WasdUi.pop("Verpasst", ring.p, Color("ff9a8a"))
		(ring.n as Node3D).visible = false
		_next += 1
		if _next >= _rings.size():
			over.emit()
	elif is_instance_valid(_bar):
		_bar.row("left", "Ringe", "%d / %d" % [_next, _rings.size()], "flag")
		var side := angle_difference(_yaw, atan2(ring.p.x - _at.x, ring.p.z - _at.z))
		WasdUi.prompt("A" if side > 0.18 else ("D" if side < -0.18 else ("W" if ring.p.y > _at.y + 1.6 else ("S" if ring.p.y < _at.y - 1.6 else ""))), "Nächster Ring")
