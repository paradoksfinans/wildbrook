class_name HerdMenus
extends YardMenus
## All animals in one place, horses and farm animals alike: filters, sorting, picking several at once,
## and a page for each animal with training.

const STATES := [["", "Alle"], ["ready", "Gibt etwas"], ["hungry", "Hungrig"], ["drill", "Kann trainieren"], ["breed", "Zuchtbereit"], ["carry", "Erwartet Nachwuchs"], ["young", "Jungtiere"], ["star", "Favoriten"]]
const SORTS := [["name", "Name"], ["kind", "Tierart"], ["skill", "Können"], ["rare", "Seltenheit"], ["value", "Wert"], ["trust", "Vertrauen"], ["age", "Alter"], ["wins", "Siege"]]
const START := {"kind": "", "sex": "", "state": "", "rare": 0, "sort": "kind", "down": false}

var _want := START.duplicate()
var _choosing := false
var _chosen := {}


# --- one language for both sorts of animals --------------------------------------------------

func _is_horse(d: Dictionary) -> bool:
	return d.has("needs")


func _kind(d: Dictionary) -> String:
	return "horse" if _is_horse(d) else d.kind


func _kind_name(k: String) -> String:
	return "Pferd" if k == "horse" else Critters.KINDS[k].name


func _kind_icon(k: String) -> String:
	return "paw-print" if k == "horse" else Critters.KINDS[k].icon


func _look(d: Dictionary) -> Dictionary:
	return Genetics.look_of(d.genes) if _is_horse(d) else Critters.look_of(d.kind, d.genes)


func _food(d: Dictionary) -> float:
	return d.needs.food if _is_horse(d) else d.food


func _is_grown(d: Dictionary) -> bool:
	return Game.grown(d) if _is_horse(d) else Game.critter_grown(d)


func _skill(d: Dictionary) -> int:
	if not _is_horse(d):
		return roundi(Circuit.mean(d))
	var sum := 0.0
	for s in Genetics.STATS:
		sum += d.cur[s]
	return roundi(sum / Genetics.STATS.size())


func _worth(d: Dictionary) -> int:
	return Game.price(d) if _is_horse(d) else Game.critter_price(d)


func _title(d: Dictionary) -> String:
	return "%s · %s" % [sex_name(d), _look(d).title] if _is_horse(d) else critter_title(d)


func _drillable(d: Dictionary) -> bool:
	return _is_grown(d) and (d.needs.energy >= 22.0 if _is_horse(d) else Circuit.lessons_left(d) > 0 and Circuit.mean(d) < Circuit.limit(d) - 0.5)


func _in_state(d: Dictionary, state: String) -> bool:
	match state:
		"ready": return not _is_horse(d) and Game.ready_to_give(d)
		"hungry": return _food(d) < 60.0
		"drill": return _drillable(d)
		"breed": return _is_grown(d) and (Game.can_breed(d) if _is_horse(d) else Game.critter_can_breed(d)) == ""
		"carry": return not d.preg.is_empty()
		"young": return not _is_grown(d)
		"star": return Game.stars.has(d.id)
	return true


func _all() -> Array:
	return Game.mine() + Game.critters.values()


func _key_of(d: Dictionary) -> Variant:
	match _want.sort:
		"kind": return _kind_name(_kind(d)) + d.name
		"skill": return _skill(d)
		"rare": return _look(d).rarity
		"value": return _worth(d)
		"trust": return d.trust
		"age": return Game.day - d.born
		"wins": return d.get("wins", 0)
	return d.name


func _picked_list() -> Array:
	var list := _all().filter(func(d: Dictionary) -> bool:
		return (_want.kind == "" or _kind(d) == _want.kind) and (_want.sex == "" or d.sex == _want.sex) and _look(d).rarity >= _want.rare and _in_state(d, _want.state))
	var words: bool = _want.sort in ["name", "kind"]
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var x: Variant = _key_of(a)
		var y: Variant = _key_of(b)
		if x == y:
			return a.id < b.id
		# numbers start with the highest, words with A
		return (x < y if words else x > y) != _want.down)
	return list


# --- the overview --------------------------------------------------------------------------------

func herd(at := 0) -> void:
	var box := PanelContainer.new()
	var body := _col(8)
	body.custom_minimum_size.x = 980
	var again := func(top := 0) -> void:
		_close(box)
		herd(top)
	var list := _picked_list()
	var head := _row(8)
	var title := _label("Meine Tiere", "HeaderMedium")
	head.add_child(title)
	var n := _label("%d von %d · Weide %d/%d · Stall %d/%d" % [list.size(), _all().size(), Game.pasture_used(), Game.PASTURE[Game.pasture].room, Game.mine().size(), Game.STABLE[Game.stable].room], "MutedLabel")
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(n)
	head.add_child(_button("Auswählen" if not _choosing else "Auswahl beenden", "list-checks", "accent" if _choosing else "", func() -> void:
		_choosing = not _choosing
		_chosen = {}
		again.call()))
	body.add_child(head)

	# the filters, each a button that opens its list
	var bar := _row(6)
	var kind_text: String = "Alle Arten" if _want.kind == "" else _kind_name(_want.kind)
	bar.add_child(_filter(kind_text, _want.kind != "", "paw-print", func() -> void:
		_close(box)
		_pick_kind()))
	bar.add_child(_filter(_name_in(STATES, _want.state) if _want.state != "" else "Zustand", _want.state != "", "list-todo", func() -> void:
		_close(box)
		_pick_one("Zustand", STATES, "state")))
	bar.add_child(_filter({"": "Geschlecht", "w": "Weiblich", "m": "Männlich"}[_want.sex], _want.sex != "", "users-round", func() -> void:
		_want.sex = {"": "w", "w": "m", "m": ""}[_want.sex]
		again.call()))
	bar.add_child(_filter("Seltenheit" if _want.rare == 0 else "ab " + Genetics.RARITY[_want.rare], _want.rare > 0, "sparkles", func() -> void:
		_want.rare = (_want.rare + 1) % Genetics.RARITY.size()
		again.call()))
	bar.add_child(_filter("Nach " + _name_in(SORTS, _want.sort), false, "sliders-horizontal", func() -> void:
		_close(box)
		_pick_one("Sortieren nach", SORTS, "sort")))
	bar.add_child(_button("", "arrow-up" if _want.down else "arrow-down", "", func() -> void:
		_want.down = not _want.down
		again.call()))
	if _want != START:
		bar.add_child(_button("", "x", "quiet", func() -> void:
			_want = START.duplicate()
			again.call()))
	body.add_child(bar)

	var g := _grid(2, 8)
	var act_bar := _row(8)
	var count := _label("", "HeaderSmall")
	var tell := func() -> void: count.text = "%d gewählt" % _chosen.size()
	for d: Dictionary in list:
		g.add_child(_card(d, box, tell))
	var scroll := _scroll(g, 420.0 if _choosing else 470.0)
	scroll.custom_minimum_size.y = 300
	if list.is_empty():
		g.columns = 1
		g.add_child(_label("Kein Tier passt zu diesen Filtern.", "MutedLabel"))
	body.add_child(scroll)
	if at > 0:
		# go on where the list stood before
		(func() -> void:
			await get_tree().process_frame
			await get_tree().process_frame
			if is_instance_valid(scroll):
				scroll.scroll_vertical = at).call_deferred()
	box.set_meta("scroll", scroll)
	if _choosing:
		tell.call()
		count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		act_bar.add_child(count)
		act_bar.add_child(_button("Alle", "", "", func() -> void:
			var full := _chosen.size() == list.size()
			_chosen = {}
			if not full:
				for d: Dictionary in list:
					_chosen[d.id] = d
			again.call(scroll.scroll_vertical)))
		for a: Array in [["Füttern", "wheat", _feed_many], ["Einsammeln", "shopping-bag", _take_many], ["Favorit", "star", _star_many], ["Abgeben", "coins", _sell_many]]:
			act_bar.add_child(_button(a[0], a[1], "", func() -> void:
				if _chosen.is_empty():
					WasdUi.toast("Tipp zuerst Tiere an.", {"icon": "info"})
					return
				_close(box)
				await (a[2] as Callable).call()
				herd()))
		body.add_child(act_bar)
	var bye := func() -> void:
		_choosing = false
		_chosen = {}
		_close(box)
		Game.save()
	body.add_child(_button("Schließen", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


func _filter(text: String, on: bool, icon: String, act: Callable) -> Button:
	var b := _button(text, icon, "accent" if on else "", act)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


func _name_in(list: Array, id: String) -> String:
	for a: Array in list:
		if a[0] == id:
			return a[1]
	return ""


func _card(d: Dictionary, box: Control, tell: Callable) -> Control:
	var look := _look(d)
	var c := PanelContainer.new()
	c.theme_type_variation = "CardPanel"
	var row := _row(10)
	row.custom_minimum_size.x = 460
	c.add_child(row)
	if _is_horse(d):
		row.add_child(Widgets.Swatch.new(look, 38))
	else:
		row.add_child(_icon(_kind_icon(d.kind), (look.coat as Color).darkened(0.14), 32))
	var words := _col(-2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var top := _row(5)
	top.add_child(_label(d.name))
	if Game.stars.has(d.id):
		top.add_child(_icon("star", Color("e0a02c"), 16))
	for s: Array in [["ready", "shopping-bag", Color("4fa85a")], ["hungry", "wheat", Color("d8693f")], ["carry", "heart", Color("e0607a")], ["young", "baby", Color("5f93c0")]]:
		if _in_state(d, s[0]):
			top.add_child(_icon(s[1], s[2], 16))
	words.add_child(top)
	var sub := _label("%s: %s" % [_kind_name(_kind(d)), _title(d)], "MutedLabel")
	sub.clip_text = true
	sub.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	words.add_child(sub)
	var line := _row(8)
	line.add_child(_rarity(look))
	line.add_child(_label("Können %d · Vertrauen %d%s" % [_skill(d), roundi(d.trust), " · Siege %d" % d.wins if d.get("wins", 0) > 0 else ""], "Caption"))
	words.add_child(line)
	row.add_child(words)
	var b: Button
	if _choosing:
		b = _button("", "check" if _chosen.has(d.id) else "plus", "accent" if _chosen.has(d.id) else "", func() -> void: pass)
		# the lambda copies b, so it must exist first
		b.pressed.connect(func() -> void:
			if _chosen.has(d.id):
				_chosen.erase(d.id)
			else:
				_chosen[d.id] = d
			b.icon = WasdUi.icon("check" if _chosen.has(d.id) else "plus", WasdUi.color("accent"), 24)
			tell.call())
	else:
		b = _button("", "chevron-right", "", func() -> void:
			var at: int = (box.get_meta("scroll") as ScrollContainer).scroll_vertical
			_close(box)
			_page(d, herd.bind(at)))
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(b)
	return c


func _page(d: Dictionary, back: Callable) -> void:
	if _is_horse(d):
		sheet(d, back)
	else:
		critter_sheet(d, back)


## Every kind the player has, with how many there are.
func _pick_kind() -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label("Welche Tierart?", "HeaderMedium"))
	var many := {}
	for d: Dictionary in _all():
		many[_kind(d)] = many.get(_kind(d), 0) + 1
	var kinds := many.keys()
	kinds.sort_custom(func(a: String, b: String) -> bool: return _kind_name(a) < _kind_name(b))
	var go := func(k: String) -> void:
		_want.kind = k
		_close(box)
		herd()
	var g := _grid(4, 8)
	for k: String in [""] + kinds:
		var b := _button("Alle Arten (%d)" % _all().size() if k == "" else "%s (%d)" % [_kind_name(k), many[k]], "paw-print" if k == "" else _kind_icon(k), "accent" if k == _want.kind else "", go.bind(k))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.x = 214
		g.add_child(b)
	body.add_child(_scroll(g, 470))
	var back := func() -> void: go.call(_want.kind)
	body.add_child(_button("Zurück", "", "quiet", back))
	box.add_child(body)
	_open(box, back)


func _pick_one(title: String, list: Array, what: String) -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label(title, "HeaderMedium"))
	var go := func(k: String) -> void:
		_want[what] = k
		_close(box)
		herd()
	var g := _grid(2, 8)
	for a: Array in list:
		var text: String = a[1]
		if what == "state" and a[0] != "":
			text += " (%d)" % _all().filter(func(d: Dictionary) -> bool: return _in_state(d, a[0])).size()
		var b := _button(text, "", "accent" if a[0] == _want[what] else "", go.bind(a[0]))
		b.custom_minimum_size.x = 260
		g.add_child(b)
	body.add_child(g)
	var back := func() -> void: go.call(_want[what])
	body.add_child(_button("Zurück", "", "quiet", back))
	box.add_child(body)
	_open(box, back)


# --- several animals at once -----------------------------------------------------------------------

func _feed_many() -> void:
	var fed := 0
	var no := ""
	for d: Dictionary in _chosen.values():
		var said := Game.care(d, "hay") if _is_horse(d) else Game.feed_critter(d)
		if said == "":
			fed += 1
		elif not said.contains("satt"):
			no = said
	if fed > 0:
		Sfx.play("eat")
	life.refresh()
	WasdUi.toast("%d Tiere gefüttert. %s" % [fed, no], {"icon": "wheat", "tone": "good" if no == "" else "", "seconds": 4.0})


func _take_many() -> void:
	var sum := {}
	for d: Dictionary in _chosen.values():
		if _in_state(d, "ready"):
			var got := Game.collect(d)
			sum[got[0]] = sum.get(got[0], 0) + got[1]
	life.refresh()
	var words: Array[String] = []
	for id: String in sum:
		words.append("%d %s" % [sum[id], Critters.item_name(id)])
	if words.is_empty():
		WasdUi.toast("Von diesen Tieren gibt gerade keines etwas.", {"icon": "info"})
	else:
		Sfx.play("pick")
		WasdUi.toast(", ".join(words), {"icon": "shopping-bag", "tone": "good", "seconds": 4.0})


func _star_many() -> void:
	var on := _chosen.values().any(func(d: Dictionary) -> bool: return not Game.stars.has(d.id))
	for d: Dictionary in _chosen.values():
		if on:
			Game.stars[d.id] = true
		else:
			Game.stars.erase(d.id)


func _sell_many() -> void:
	# favourites, mothers to be and the last horse stay
	var list := _chosen.values().filter(func(d: Dictionary) -> bool: return not Game.stars.has(d.id) and d.preg.is_empty())
	var left := Game.mine().size()
	var out: Array = []
	var sum := 0
	for d: Dictionary in list:
		if _is_horse(d):
			if left <= 1:
				continue
			left -= 1
		out.append(d)
		sum += roundi(_worth(d) * (0.7 if _is_horse(d) else 0.6))
	if out.is_empty():
		WasdUi.toast("Favoriten, werdende Mütter und dein letztes Pferd bleiben bei dir.", {"icon": "heart"})
		return
	world.menu_opened()
	var yes: bool = await WasdUi.confirm("%d Tiere für zusammen %d Münzen in gute Hände abgeben? %s" % [out.size(), sum, "" if out.size() == _chosen.size() else "Favoriten, werdende Mütter und dein letztes Pferd bleiben hier."], "Abgeben", "Behalten")
	world.menu_closed()
	if not yes:
		return
	for d: Dictionary in out:
		if _is_horse(d):
			Game.sell(d)
		else:
			Game.sell_critter(d)
	_chosen = {}
	Sfx.play("coins")
	Game.save()


# --- one farm animal ------------------------------------------------------------------------------------

func critter_sheet(d: Dictionary, back: Callable) -> void:
	var look := Critters.look_of(d.kind, d.genes)
	var kind: Dictionary = Critters.KINDS[d.kind]
	var grown := Game.critter_grown(d)
	var box := PanelContainer.new()
	var body := _col(10)
	var again := func() -> void:
		_close(box)
		critter_sheet(d, back)
	var cols := _row(24)
	body.add_child(cols)
	var left := _col(5)
	left.custom_minimum_size.x = 330
	left.add_child(_label(d.name, "HeaderLarge"))
	left.add_child(_label("%s: %s · Generation %d" % [kind.name, critter_title(d), d.gen], "MutedLabel", 330))
	left.add_child(_rarity(look))
	var pic := Widgets.Portrait.new(Vector2(330, 214))
	left.add_child(pic)
	pic.show_critter(d.kind, look, grown, d.seed)
	left.add_child(_label(Critters.TELLS[d.kind], "MutedLabel", 330))
	cols.add_child(left)
	var right := _col(6)
	right.custom_minimum_size.x = 430
	for n: Array in [["food", "wheat", "Futter", Color("e2a23a")], ["mood", "face-grinning", "Laune", Color("e0785a")], ["trust", "handshake", "Vertrauen", Color("c8689a")]]:
		var b := Widgets.Need.new(n[1], n[2], n[3])
		b.bar.value = d[n[0]]
		right.add_child(b)
	if kind.gives != "":
		right.add_child(_gift_bar(look))
	right.add_child(HSeparator.new())
	var most := Circuit.limit(d)
	var lessons := Circuit.lessons_left(d)
	right.add_child(_label("Können · mit Training bis %d" % roundi(most), "HeaderSmall"))
	var skills := Circuit.skills(d)
	for s: String in Circuit.SKILLS:
		var info: Array = Circuit.SKILLS[s]
		var r := _row(8)
		r.add_child(_icon(info[1], WasdUi.color("accent"), 22))
		var name_ := _label(info[0])
		name_.custom_minimum_size.x = 78
		name_.tooltip_text = info[2]
		r.add_child(name_)
		var t := Widgets.Talent.new(150)
		t.now = skills[s]
		t.limit = most
		r.add_child(t)
		var v := _label(str(roundi(skills[s])), "MutedLabel")
		v.custom_minimum_size.x = 34
		r.add_child(v)
		var go := _button("Üben", "dumbbell", "", func() -> void:
			_close(box)
			await _drill_critter(d, s)
			critter_sheet(d, back))
		go.disabled = not grown or lessons <= 0 or skills[s] >= most - 0.5 or d.food < 20.0
		r.add_child(go)
		right.add_child(r)
	right.add_child(_label("Noch klein. Training geht ab dem zweiten Tag." if not grown else ("Zu hungrig zum Üben." if d.food < 20.0 else ("Heute noch %d von %d Übungen." % [lessons, Circuit.DRILLS] if lessons > 0 else "Für heute genug geübt. Morgen geht es weiter.")), "MutedLabel"))
	var notes: Array[String] = []
	if d.get("wins", 0) > 0:
		notes.append("Siege: %d" % d.wins)
	if d.dam != "":
		notes.append("Eltern: %s und %s" % [d.dam, d.sire])
	if not d.preg.is_empty():
		notes.append("Nachwuchs in %d Nächten" % maxi(d.preg.due - Game.day, 1))
	notes.append("Wert %d Münzen" % Game.critter_price(d))
	right.add_child(_label(" · ".join(notes), "MutedLabel", 430))
	cols.add_child(right)
	var acts := _row(8)
	if Game.ready_to_give(d):
		acts.add_child(_button("Einsammeln", Critters.ITEMS[kind.gives][1], "accent", func() -> void:
			var got := Game.collect(d)
			Sfx.play("pick")
			WasdUi.toast("+%d %s" % [got[1], Critters.item_name(got[0])], {"icon": Critters.ITEMS[got[0]][1], "tone": "good"})
			life.refresh()
			again.call()))
	acts.add_child(_button("Füttern", "wheat", "", func() -> void:
		var no := Game.feed_critter(d)
		if no != "":
			WasdUi.toast(no, {"icon": "info"})
			return
		Sfx.play("eat")
		again.call()))
	acts.add_child(_button("Favorit", "star", "accent" if Game.stars.has(d.id) else "", func() -> void:
		if Game.stars.has(d.id):
			Game.stars.erase(d.id)
		else:
			Game.stars[d.id] = true
		again.call()))
	var mate := _button("Züchten", "dna", "", func() -> void:
		_close(box)
		pairing(d, 0))
	mate.disabled = not grown
	acts.add_child(mate)
	acts.add_child(_button("Name", "pencil", "", func() -> void:
		_close(box)
		rename(d)))
	acts.add_child(_button("Abgeben", "coins", "", func() -> void:
		_close(box)
		await _sell(d)
		back.call()))
	var bye := func() -> void:
		_close(box)
		back.call()
	var z := _button("Zurück", "", "quiet", bye)
	acts.add_child(z)
	body.add_child(acts)
	box.add_child(body)
	_open(box, bye)


func _drill_critter(d: Dictionary, what: String) -> void:
	var q := await _timing(Circuit.SKILLS[what][0], 0.16 + 0.10 * d.trust / 100.0, 1.0 + 0.35 * Circuit.skills(d)[what] / 100.0)
	var gain := Circuit.train(d, what, q)
	Sfx.play(d.kind, -5.0)
	WasdUi.toast(("%s: %s +%.1f" % ["Starkes Training" if q > 0.85 else ("Gutes Training" if q > 0.55 else "Das üben wir noch"), Circuit.SKILLS[what][0], gain]).replace(".", ","), {"icon": Circuit.SKILLS[what][1], "tone": "good"})
	Game.save()


## The moving pointer; returns 0 to 1.
func _timing(title: String, zone: float, tempo: float) -> float:
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label(title, "HeaderMedium"))
	body.add_child(_label("Tipp irgendwohin, wenn der Zeiger im grünen Feld steht." if Touch.on else "Drück Leertaste oder E, wenn der Zeiger im grünen Feld steht.", "MutedLabel"))
	var t := Widgets.Timing.new()
	t.zone = zone
	t.tempo = tempo
	body.add_child(t)
	box.add_child(body)
	_open(box, func() -> void: pass, 0.1, "bottom")
	t.grab_focus.call_deferred()
	var q: float = await t.done
	_close(box)
	return q


## The net for a rare insect
func swing(rare: int) -> float:
	return await _timing("Dreimal den richtigen Moment treffen", 0.26 - 0.045 * rare, 1.0 + 0.22 * rare)
