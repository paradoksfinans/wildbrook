class_name Menus
extends Node
## Every menu of the game. `world` does what the player chooses.

var world: World
var card: Control                 # the open care card
var _card_horse: Horse


# --- building blocks ----------------------------------------------------------

func _label(text: String, kind := "", wrap := 0.0) -> Label:
	var l := Label.new()
	l.text = text
	if kind != "":
		l.theme_type_variation = kind
	if kind == "HeaderMedium":
		# the green sign is as wide as its words
		l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	if wrap > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = wrap
	return l


func _col(gap := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v


func _row(gap := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	return h


func _button(text: String, icon: String, kind: String, act: Callable) -> Button:
	var b: Button = WasdUi.button(text, icon, kind)
	b.pressed.connect(act)
	return b


func _frame(body: Control) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_child(body)
	return p


## Escape in a menu of our own presses the button marked as its way back.
func _open(menu: Control, back: Callable, dim := 0.45, where := "center") -> void:
	var guard := Escape.new()
	guard.act = back
	menu.add_child(guard)
	world.menu_opened()
	WasdUi.open(menu, dim, where)


func _close(menu: Control) -> void:
	if is_instance_valid(menu):
		WasdUi.close(menu)
	world.menu_closed()


class Escape:
	extends Node
	var act: Callable

	func _input(e: InputEvent) -> void:
		if e.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			act.call()


func sex_name(h: Dictionary) -> String:
	if not Game.grown(h):
		return "Stutfohlen" if h.sex == "w" else "Hengstfohlen"
	return "Stute" if h.sex == "w" else "Hengst"


func subtitle(h: Dictionary) -> String:
	var look := Genetics.look_of(h.genes)
	return "%s · %s · Generation %d" % [look.title, sex_name(h), h.gen]


func _rarity(look: Dictionary) -> Label:
	var l := _label(Genetics.RARITY[look.rarity], "Caption")
	l.add_theme_color_override("font_color", Genetics.RARITY_COLOR[look.rarity])
	return l


func _talents(h: Dictionary, width := 170.0) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 6)
	for s in Genetics.STATS:
		g.add_child(_label(Genetics.STAT_NAMES[s]))
		var t := Widgets.Talent.new(width)
		t.now = h.cur[s]
		t.limit = Genetics.potential(h, s)
		g.add_child(t)
		g.add_child(_label("%d / %d" % [roundi(h.cur[s]), roundi(t.limit)], "MutedLabel"))
	return g


# --- caring for a horse -------------------------------------------------------

func care_card(horse: Horse) -> void:
	_card_horse = horse
	var h := horse.data
	var body := _col(9)
	body.custom_minimum_size.x = 372
	body.add_child(_label(h.name, "HeaderMedium"))
	body.add_child(_label(subtitle(h), "MutedLabel"))
	var need := {}
	for n: Array in [["food", "wheat", "Futter", Color("e2a23a")], ["water", "droplet", "Wasser", Color("4a9fd0")], ["clean", "sparkles", "Sauberkeit", Color("58b5a5")],
			["energy", "zap", "Energie", Color("8dbb48")], ["mood", "face-grinning", "Laune", Color("e0785a")], ["trust", "handshake", "Vertrauen", Color("c8689a")]]:
		var b := Widgets.Need.new(n[1], n[2], n[3])
		b.bar.value = h.trust if n[0] == "trust" else h.needs[n[0]]
		need[n[0]] = b
		body.add_child(b)
	var stock := {}
	var refresh := func() -> void:
		for id: String in need:
			need[id].to(h.trust if id == "trust" else h.needs[id])
		for id: String in stock:
			stock[id].text = "Heu (%d)" % Game.items.hay if id == "hay" else "Leckerli (%d)" % (Game.items.carrot + Game.items.apple)
	body.add_child(HSeparator.new())
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	body.add_child(g)
	for a: Array in [["hay", "Heu", "wheat"], ["treat", "Leckerli", "carrot"], ["water", "Wasser", "droplet"], ["brush", "Bürsten", "brush"], ["pet", "Streicheln", "hand-heart"]]:
		var b := _button(a[1], a[2], "", func() -> void:
			var no := Game.care(h, a[0])
			if no != "":
				WasdUi.toast(no, {"icon": "info"})
				return
			world.show_care(horse, a[0])
			refresh.call())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(b)
		if a[0] in ["hay", "treat"]:
			stock[a[0]] = b
	refresh.call()
	var more := _button("Werte", "dna", "", func() -> void:
		_close(card)
		sheet(h, func() -> void: world.talk_to_horse(horse)))
	more.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_child(more)
	var grown := Game.grown(h)
	if grown:
		var row := _row(8)
		var ride := _button("Reiten", "chevrons-up", "accent", func() -> void:
			_close(card)
			world.ride(horse))
		ride.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(ride)
		var drill := _button("Training", "dumbbell", "", func() -> void:
			_close(card)
			training(horse))
		drill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(drill)
		body.add_child(row)
	else:
		var left: int = Game.GROWN - Game.age(h)
		body.add_child(_label("Ausgewachsen in %d %s" % [left, "Tag" if left == 1 else "Tagen"], "MutedLabel"))
	if not h.preg.is_empty():
		body.add_child(_label("Tragend. Das Fohlen kommt in der nächsten Nacht.", "GoodLabel", 360))
	body.add_child(_button("Schließen", "", "quiet", func() -> void: _close(card)))
	card = _frame(body)
	_open(card, func() -> void: _close(card), 0.0, "right")
	world.side_stats(false)
	card.tree_exited.connect(world.side_stats.bind(true))


func sheet(h: Dictionary, back: Callable) -> void:
	var look := Genetics.look_of(h.genes)
	var box := PanelContainer.new()  # made first: lambdas copy it
	var body := _col(12)
	var cols := _row(26)
	body.add_child(cols)
	var left := _col(6)
	left.custom_minimum_size.x = 340
	left.add_child(_label(h.name, "HeaderLarge"))
	left.add_child(_label(subtitle(h), "MutedLabel"))
	if h.sire >= 0:
		left.add_child(_label("Blutlinie " + Game.bloodline, "Caption"))
	left.add_child(_rarity(look))
	var pic := Widgets.Portrait.new(Vector2(340, 236))
	left.add_child(pic)
	pic.show_horse(h)
	left.add_child(_label("%s: %s" % [h.character, Genetics.PERSONALITY[h.character]], "", 340))
	cols.add_child(left)
	var right := _col(8)
	right.add_child(_label("Zuchtwert %d · %s" % [Genetics.breeding_value(h), Genetics.kind_of(h)], "HeaderSmall"))
	right.add_child(_talents(h))
	right.add_child(_label("Kräftig: heute. Blass: mit Training möglich.", "MutedLabel"))
	var marks: Array = look.marks.duplicate()
	if Genetics.has_sprint(h): marks.append("Starker Endspurt")
	if not marks.is_empty():
		right.add_child(_label("Besonders: " + ", ".join(marks), "", 420))
	right.add_child(_label("Rennen %d · Siege %d" % [h.races, h.wins], "MutedLabel"))
	cols.add_child(right)
	var row := _row()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(_button("Stammbaum", "users-round", "", func() -> void:
		_close(box)
		tree(h, func() -> void: sheet(h, back))))
	row.add_child(_button("Zurück", "", "accent", func() -> void:
		_close(box)
		back.call()))
	body.add_child(row)
	box.add_child(body)
	_open(box, func() -> void:
		_close(box)
		back.call())


func tree(h: Dictionary, back: Callable) -> void:
	var box := PanelContainer.new()  # made first: lambdas copy it
	var body := _col(14)
	body.add_child(_label("Stammbaum von " + h.name, "HeaderMedium"))
	var t := Widgets.Tree3.new(h)
	t.custom_minimum_size.y = 330
	body.add_child(t)
	var f: float = h.get("inbred", 0.0)
	body.add_child(_label("Die Zahl hinter jedem Namen ist der Zuchtwert." if f <= 0.0 else "Die Eltern sind verwandt (%d %%). Das schwächt Robustheit und Nervenstärke." % roundi(f * 100.0), "MutedLabel"))
	var row := _row()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(_button("Zurück", "", "accent", func() -> void:
		_close(box)
		back.call()))
	body.add_child(row)
	box.add_child(body)
	_open(box, func() -> void:
		_close(box)
		back.call())


# --- training -----------------------------------------------------------------

func training(horse: Horse) -> void:
	var h := horse.data
	if h.needs.energy < 22.0:
		WasdUi.toast(h.name + " ist müde und braucht eine Pause.", {"icon": "zap", "tone": "warn"})
		return
	var box := PanelContainer.new()  # made first: lambdas copy it
	var body := _col(12)
	body.add_child(_label("Was trainiert ihr?", "HeaderMedium"))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 8)
	for s in Genetics.STATS:
		var gap: float = Genetics.potential(h, s) - h.cur[s]
		var b := _button("%s  %d / %d" % [Genetics.STAT_NAMES[s], roundi(h.cur[s]), roundi(Genetics.potential(h, s))], Genetics.STAT_ICONS[s], "", func() -> void:
			_close(box)
			_drill(horse, s))
		b.disabled = gap < 0.5
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.x = 285
		g.add_child(b)
	body.add_child(g)
	body.add_child(_button("Zurück", "", "quiet", func() -> void:
		_close(box)
		world.talk_to_horse(horse)))
	box.add_child(body)
	_open(box, func() -> void:
		_close(box)
		world.talk_to_horse(horse))


func _drill(horse: Horse, stat: String) -> void:
	var h := horse.data
	var box := PanelContainer.new()  # made first: lambdas copy it
	var body := _col(10)
	body.add_child(_label(Genetics.STAT_NAMES[stat], "HeaderMedium"))
	body.add_child(_label("Tipp irgendwohin, wenn der Zeiger im grünen Feld steht." if Touch.on else "Drück Leertaste oder E, wenn der Zeiger im grünen Feld steht.", "MutedLabel"))
	var t := Widgets.Timing.new()
	t.zone = 0.17 + 0.10 * h.trust / 100.0
	t.tempo = 1.0 + 0.25 * h.cur[stat] / 100.0
	body.add_child(t)
	box.add_child(body)
	_open(box, func() -> void: pass, 0.15, "bottom")
	t.grab_focus.call_deferred()
	world.lunge(horse, true)
	var q: float = await t.done
	world.lunge(horse, false)
	_close(box)
	var gain := Game.train(h, stat, q)
	Game.tire(h, 20.0)
	h.needs.mood = minf(h.needs.mood + 4.0 * q, 100.0)
	h.trust = minf(h.trust + 1.5 * q, 100.0)
	Game.changed.emit()
	var word := "Starkes Training" if q > 0.85 else ("Gutes Training" if q > 0.55 else "Das üben wir noch")
	WasdUi.toast(("%s: %s +%.1f" % [word, Genetics.STAT_NAMES[stat], gain]).replace(".", ","), {"icon": Genetics.STAT_ICONS[stat], "tone": "good"})
	WasdUi.pop(("+%.1f" % gain).replace(".", ","), horse.global_position + Vector3(0, 2.6, 0), Color("ffd45e"), {"size": 1.4})
	Game.tick_goal("train")
	Game.save()


# --- breeding -----------------------------------------------------------------

func stable_desk() -> void:
	var s: Dictionary = Game.STABLE[Game.stable]
	var p := WasdUi.panel("Stall")
	p.row("room", s.text, "%d / %d Plätze" % [Game.mine().size(), s.room])
	p.item("book", "Zuchtbuch", "", "dna")
	p.item("list", "Meine Tiere", "", "list")
	if Game.stable + 1 < Game.STABLE.size():
		var n: Dictionary = Game.STABLE[Game.stable + 1]
		var b: Button = p.item("grow", "Ausbauen: %d Plätze" % n.room, n.cost, "hammer")
		b.tooltip_text = n.text
		b.disabled = Game.coins < n.cost
	p.button("close", "Schließen", "quiet")
	p.back = "close"
	world.menu_opened()
	WasdUi.open(p)
	var id: String = await p.pressed
	WasdUi.close(p)
	world.menu_closed()
	match id:
		"book": breeding_book(0, 0)
		"list": world.yard.menus.herd()
		"grow":
			if Game.pay(Game.STABLE[Game.stable + 1].cost, "Ausbau"):
				Game.stable += 1
				Sfx.play("magic")
				WasdUi.banner("Stall ausgebaut", Game.STABLE[Game.stable].text)
				Game.save()


func horse_list(title: String, list: Array, pick: Callable, back: Callable, note := Callable(), word := "Ansehen") -> void:
	var box := PanelContainer.new()  # made first: lambdas copy it
	var body := _col(10)
	body.add_child(_label(title, "HeaderMedium"))
	var scroll := ScrollContainer.new()
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_MAXIMIZE_FIRST
	scroll.custom_maximum_size.y = 400
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var col := _col(8)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(col)
	for h: Dictionary in list:
		var row := _row(12)
		row.custom_minimum_size.x = 560
		row.add_child(Widgets.Swatch.new(Genetics.look_of(h.genes), 42))
		var words := _col(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label(h.name))
		words.add_child(_label(subtitle(h) if not note.is_valid() else note.call(h), "MutedLabel"))
		row.add_child(words)
		var b := _button(word, "", "", func() -> void:
			_close(box)
			pick.call(h))
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(b)
		col.add_child(row)
	body.add_child(scroll)
	body.add_child(_button("Zurück", "", "quiet", func() -> void:
		_close(box)
		back.call()))
	box.add_child(body)
	_open(box, func() -> void:
		_close(box)
		back.call())


func breeding_book(si: int, di: int) -> void:
	var sires: Array = []
	var dams: Array = []
	for h: Dictionary in Game.mine():
		if Game.grown(h):
			(dams if h.sex == "w" else sires).append(h)
	if sires.is_empty() or dams.is_empty():
		world.notice("Zum Züchten brauchst du eine ausgewachsene Stute und einen ausgewachsenen Hengst. Alma im Dorf verkauft Pferde.", "Zuchtbuch")
		return
	si = posmod(si, sires.size())
	di = posmod(di, dams.size())
	var sire: Dictionary = sires[si]
	var dam: Dictionary = dams[di]
	var kin := Genetics.kinship(sire.id, dam.id, Game.horses)
	var f := Genetics.forecast(sire, dam, kin)
	var box := PanelContainer.new()  # made first: lambdas copy it
	var body := _col(10)
	body.add_child(_label("Zuchtbuch", "HeaderMedium"))
	var cols := _row(24)
	body.add_child(cols)
	var pair := _col(6)
	for k in 2:
		var h: Dictionary = [sire, dam][k]
		var pic := Widgets.Portrait.new(Vector2(270, 152))
		pair.add_child(pic)
		pic.show_horse(h)
		var r := _row(8)
		var many: bool = [sires, dams][k].size() > 1
		var step := func(by: int) -> void:
			_close(box)
			breeding_book(si + (by if k == 0 else 0), di + (by if k == 1 else 0))
		var l := _button("", "chevron-left", "quiet", step.bind(-1))
		l.disabled = not many
		r.add_child(l)
		var w := _col(0)
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nm := _label(h.name)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		w.add_child(nm)
		var line := _row(6)
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		line.add_child(_label("%s · %d ·" % [sex_name(h), Genetics.breeding_value(h)], "MutedLabel"))
		line.add_child(_rarity(Genetics.look_of(h.genes)))
		w.add_child(line)
		r.add_child(w)
		var n := _button("", "chevron-right", "quiet", step.bind(1))
		n.disabled = not many
		r.add_child(n)
		pair.add_child(r)
	cols.add_child(pair)
	var right := _col(7)
	right.add_child(_label("So könnte das Fohlen werden", "HeaderSmall"))
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 4)
	for s in Genetics.STATS:
		g.add_child(_label(Genetics.STAT_NAMES[s]))
		var t := Widgets.Talent.new(190)
		t.low = f.low[s]
		t.high = f.high[s]
		g.add_child(t)
		g.add_child(_label("%d – %d" % [roundi(f.low[s]), roundi(f.high[s])], "MutedLabel"))
	right.add_child(g)
	var coats: Array[String] = []
	for c: Array in f.coats.slice(0, 3):
		coats.append("%s %d %%" % c)
	right.add_child(_label("Fell: " + ", ".join(coats), "", 430))
	var order := range(6).filter(func(r: int) -> bool: return f.rarity[r] > 0)
	order.sort_custom(func(a: int, b: int) -> bool: return f.rarity[a] > f.rarity[b])
	var tiers: Array[String] = []
	for r: int in order.slice(0, 3):
		tiers.append("%s %d %%" % [Genetics.RARITY[r], f.rarity[r]])
	right.add_child(_label("Seltenheit: " + ", ".join(tiers), "", 430))
	if kin > 0.0:
		right.add_child(_label("Verwandt zu %d %%. Robustheit und Nervenstärke leiden." % roundi(kin * 100.0), "WarnLabel", 430))
	var why := Game.can_breed(dam)
	if why != "":
		right.add_child(_label("%s ist %s." % [dam.name, why], "WarnLabel"))
	elif Game.room_left() <= 0:
		right.add_child(_label("Im Stall ist kein Platz mehr frei.", "WarnLabel"))
	cols.add_child(right)
	var row := _row()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(_button("Zurück", "", "quiet", func() -> void:
		_close(box)
		stable_desk()))
	var go := _button("Paaren · %d Münzen" % Game.BREED_COST, "heart", "accent", func() -> void:
		if Game.breed(sire, dam):
			_close(box)
			Sfx.play("neigh")
			Sfx.play("magic", -4.0)
			WasdUi.banner("%s und %s" % [sire.name, dam.name], "Das Fohlen kommt in der nächsten Nacht"))
	go.disabled = why != "" or Game.room_left() <= 0 or Game.coins < Game.BREED_COST
	row.add_child(go)
	body.add_child(row)
	box.add_child(body)
	_open(box, func() -> void:
		_close(box)
		stable_desk())


## The foal's gifts come to light one after another; then it gets its name.
func birth(h: Dictionary) -> void:
	var look := Genetics.look_of(h.genes)
	var box := PanelContainer.new()  # made first: lambdas copy it
	var body := _col(10)
	var dam: Dictionary = Game.horses[h.dam]
	body.add_child(_label("Ein Fohlen ist da!", "HeaderLarge"))
	body.add_child(_label("%s und %s sind Eltern geworden." % [dam.name, Game.horses[h.sire].name], "MutedLabel"))
	var cols := _row(26)
	body.add_child(cols)
	var pic := Widgets.Portrait.new(Vector2(360, 300))
	cols.add_child(pic)
	pic.show_horse(h)
	var right := _col(8)
	right.custom_minimum_size.x = 440
	var head := _label("%s · %s" % [look.title, sex_name(h)], "HeaderSmall")
	right.add_child(head)
	right.add_child(_rarity(look))
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 4)
	right.add_child(g)
	var later: Array[Control] = []
	var best := {}
	for s in Genetics.STATS:
		var v := Genetics.potential(h, s)
		var above := v > maxf(Genetics.potential(dam, s), Genetics.potential(Game.horses[h.sire], s)) + 0.5
		var t := Widgets.Talent.new(180)
		t.low = 0.0
		t.high = v
		var n := _label(str(roundi(v)), "GoodLabel" if above else "")
		for c: Control in [_label(Genetics.STAT_NAMES[s]), t, n]:
			c.modulate.a = 0.0
			g.add_child(c)
			later.append(c)
		best[s] = above
	var extra := _label("", "", 430)
	right.add_child(extra)
	var row := _row()
	var edit := LineEdit.new()
	edit.text = h.name
	edit.max_length = 16
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(edit)
	var ok := _button("So soll es heißen", "", "accent", func() -> void: pass)
	row.add_child(ok)
	right.add_child(row)
	cols.add_child(right)
	box.add_child(body)
	_open(box, func() -> void: pass, 0.6)
	Sfx.play("foal")
	await get_tree().create_timer(0.8).timeout
	for i in 8:
		for k in 3:
			create_tween().tween_property(later[i * 3 + k], "modulate:a", 1.0, 0.3)
		Sfx.play("good", -6.0, 0.0)
		await get_tree().create_timer(0.22).timeout
	var marks: Array = look.marks.duplicate()
	if Genetics.has_sprint(h): marks.append("Starker Endspurt")
	if look.rarity >= 2 or not marks.is_empty():
		extra.text = "Seltenes Gen entdeckt: " + ", ".join(marks if not marks.is_empty() else [look.title])
		extra.theme_type_variation = "GoodLabel"
		Sfx.play("magic")
	else:
		extra.text = "Grüne Werte liegen über denen beider Eltern." if true in best.values() else ""
		extra.theme_type_variation = "MutedLabel"
	await ok.pressed
	var name_ := edit.text.strip_edges()
	if name_ != "":
		h.name = name_
	_close(box)
	Game.tick_goal("birth")
	Game.horses_changed.emit()
	Game.save()


# --- the village --------------------------------------------------------------

func feed_shop() -> void:
	var p := WasdUi.panel("Brunos Futterladen")
	var fill := func() -> void:
		p.text("Du hast %d Münzen." % Game.coins, "purse")
		p.item("hay", "Heu, 5 Ballen", 30, "wheat").disabled = Game.coins < 30
		p.item("carrot", "Möhren, 3 Stück", 24, "carrot").disabled = Game.coins < 24
		p.item("sell_carrot", "Möhren verkaufen (%d)" % Game.items.carrot, "+%d" % (Game.items.carrot * 6), "coins").disabled = Game.items.carrot <= 0
		p.item("sell_apple", "Äpfel verkaufen (%d)" % Game.items.apple, "+%d" % (Game.items.apple * 8), "coins").disabled = Game.items.apple <= 0
	fill.call()
	p.button("close", "Auf Wiedersehen", "quiet")
	p.back = "close"
	world.menu_opened()
	WasdUi.open(p)
	while true:
		var id: String = await p.pressed
		match id:
			"hay":
				if Game.pay(30): Game.add_item("hay", 5)
			"carrot":
				if Game.pay(24): Game.add_item("carrot", 3)
			"sell_carrot":
				Game.earn(Game.items.carrot * 6)
				Game.add_item("carrot", -Game.items.carrot)
			"sell_apple":
				Game.earn(Game.items.apple * 8)
				Game.add_item("apple", -Game.items.apple)
			_: break
		Sfx.play("coins")
		fill.call()
	WasdUi.close(p)
	world.menu_closed()
	Game.save()


func breeder() -> void:
	var p := WasdUi.panel("Almas Gestüt")
	p.item("buy", "Pferde ansehen", "", "search")
	p.item("sell", "Ein Pferd verkaufen", "", "coins")
	p.button("close", "Auf Wiedersehen", "quiet")
	p.back = "close"
	world.menu_opened()
	WasdUi.open(p)
	var id: String = await p.pressed
	WasdUi.close(p)
	world.menu_closed()
	match id:
		"buy":
			horse_list("Zu verkaufen", Game.market(), _offer.bind(true), breeder, func(h: Dictionary) -> String:
				return "%s · %s · %d Münzen" % [Genetics.look_of(h.genes).title, sex_name(h), Game.price(h)])
		"sell":
			var list := Game.mine().filter(func(h: Dictionary) -> bool: return h.preg.is_empty())
			if list.size() < 2:
				world.notice("Dein letztes Pferd kaufe ich dir nicht ab. Das gehört zu dir!", "Alma")
				return
			horse_list("Welches Pferd verkaufst du?", list, _offer.bind(false), breeder, func(h: Dictionary) -> String:
				return "%s · %s · bringt %d Münzen" % [Genetics.look_of(h.genes).title, sex_name(h), roundi(Game.price(h) * 0.7)])


func _offer(h: Dictionary, buying: bool) -> void:
	var look := Genetics.look_of(h.genes)
	var box := PanelContainer.new()  # made first: lambdas copy it
	var body := _col(10)
	var cols := _row(24)
	body.add_child(cols)
	var left := _col(6)
	left.add_child(_label(h.name, "HeaderLarge"))
	left.add_child(_label("%s · %s" % [look.title, sex_name(h)], "MutedLabel"))
	left.add_child(_rarity(look))
	var pic := Widgets.Portrait.new(Vector2(330, 240))
	left.add_child(pic)
	pic.show_horse(h)
	cols.add_child(left)
	var right := _col(8)
	right.add_child(_label("Zuchtwert %d · %s" % [Genetics.breeding_value(h), Genetics.kind_of(h)], "HeaderSmall"))
	right.add_child(_talents(h))
	right.add_child(_label("%s: %s" % [h.character, Genetics.PERSONALITY[h.character]], "MutedLabel", 400))
	cols.add_child(right)
	var row := _row()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(_button("Zurück", "", "quiet", func() -> void:
		_close(box)
		breeder()))
	if buying:
		var cost := Game.price(h)
		if Game.room_left() <= 0:
			body.add_child(_label("Dein Stall ist voll.", "WarnLabel"))
		elif Game.coins < cost:
			body.add_child(_label("Dir fehlen %d Münzen." % (cost - Game.coins), "WarnLabel"))
		var b := _button("Kaufen · %d Münzen" % cost, "coins", "accent", func() -> void:
			if Game.buy(h):
				_close(box)
				Sfx.play("coins")
				Sfx.play("neigh")
				WasdUi.banner(h.name + " gehört jetzt zu dir", "Das Pferd wartet auf deiner Koppel")
				Game.save())
		b.disabled = Game.coins < cost or Game.room_left() <= 0
		row.add_child(b)
	else:
		row.add_child(_button("Verkaufen · %d Münzen" % roundi(Game.price(h) * 0.7), "coins", "accent", func() -> void:
			_close(box)
			Game.sell(h)
			Sfx.play("coins")
			WasdUi.toast(h.name + " hat ein neues Zuhause.", {"icon": "heart"})
			Game.save()))
	body.add_child(row)
	box.add_child(body)
	_open(box, func() -> void:
		_close(box)
		breeder())


# --- races --------------------------------------------------------------------

func race_desk() -> void:
	var picked := [""]
	var chosen := Chosen.new()
	var box := PanelContainer.new()  # made first: lambdas copy it
	var body := _col(10)
	body.add_child(_label("Rennbahn Wildbrook", "HeaderMedium"))
	body.add_child(_label("%sliga · %s · Podestplätze in Rennen deiner Liga bringen Punkte." % [Game.METALS[Game.league], Circuit.points_text("race")], "MutedLabel"))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	g.columns = 2
	body.add_child(_scrolled(g, 470))
	for e: Dictionary in Game.RACES:
		var open: bool = e.open <= Game.league and (e.id != "cup" or Game.cup_open())
		var c := PanelContainer.new()
		c.theme_type_variation = "CardPanel"
		var row := _row(12)
		row.custom_minimum_size.x = 430
		c.add_child(row)
		var pic := TextureRect.new()
		pic.texture = WasdUi.icon(e.icon if open else "lock", WasdUi.color("accent") if open else WasdUi.color("muted"), 34)
		pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		row.add_child(pic)
		var words := _col(-1)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label(e.name, "HeaderSmall"))
		var note: String = e.note
		if e.id == "cup" and not Game.cup_open():
			note = "Der nächste Pokal kommt mit der neuen Jahreszeit."
		elif not open:
			note = "Erst: Aufstieg in die %sliga" % Game.METALS[e.open]
		words.add_child(_label(note, "MutedLabel", 250))
		if Game.records.has(e.id):
			words.add_child(_label(("Bestzeit %.1f s" % Game.records[e.id]).replace(".", ","), "MutedLabel"))
		row.add_child(words)
		var b := _button(str(e.prize[0]), "coins", "accent" if e.id == "cup" and open else "", func() -> void:
			picked[0] = e.id
			chosen.done.emit())
		b.disabled = not open
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.custom_minimum_size.x = 92
		row.add_child(b)
		g.add_child(c)
	if Game.league >= 3:
		body.add_child(_button("Nationale und internationale Touren", "globe", "", func() -> void:
			picked[0] = "tours"
			chosen.done.emit()))
	body.add_child(_button("Später", "", "quiet", func() -> void: chosen.done.emit()))
	body.add_child(chosen)
	box.add_child(body)
	_open(box, func() -> void: chosen.done.emit())
	await chosen.done
	_close(box)
	var id: String = picked[0]
	if id == "":
		return
	if id == "tours":
		world.yard.menus.tours("race", "int" if Circuit.closed("race", "int") == "" else "nat", race_desk)
		return
	var fit := Game.mine().filter(func(h: Dictionary) -> bool: return Game.grown(h))
	if fit.is_empty():
		world.notice("Du brauchst ein ausgewachsenes Pferd.", "Jonas")
		return
	var start := func(h: Dictionary) -> void:
		if h.needs.energy < (50.0 if id == "cup" else 30.0):
			world.notice("%s ist zu müde für ein Rennen. Schlaf eine Nacht, dann ist das Pferd wieder frisch." % h.name, "Jonas")
		elif not h.preg.is_empty():
			world.notice("%s ist tragend und läuft jetzt keine Rennen." % h.name, "Jonas")
		else:
			world.start_race(h, id)
	if fit.size() == 1:
		start.call(fit[0])
	else:
		horse_list("Wer läuft?", fit, start, race_desk, func(h: Dictionary) -> String:
			return "Tempo %d · Ausdauer %d · Sprung %d · Energie %d" % [roundi(h.cur.speed), roundi(h.cur.stamina), roundi(h.cur.jump), roundi(h.needs.energy)])


## The first choice of the game: three horses side by side.
func starter(list: Array) -> Dictionary:
	var box := PanelContainer.new()  # made first: lambdas copy it
	var body := _col(14)
	body.add_child(_label("Wer soll dein erstes Pferd sein?", "HeaderLarge"))
	var cols := _row(16)
	body.add_child(cols)
	var picked := [{}]
	var chosen := Chosen.new()
	body.add_child(chosen)
	for h: Dictionary in list:
		var c := PanelContainer.new()
		c.theme_type_variation = "CardPanel"
		var v := _col(6)
		c.add_child(v)
		var pic := Widgets.Portrait.new(Vector2(300, 210))
		v.add_child(pic)
		pic.show_horse(h)
		v.add_child(_label(h.name, "HeaderSmall"))
		v.add_child(_label("%s · %s" % [Genetics.look_of(h.genes).title, sex_name(h)], "MutedLabel"))
		var pitch := _label(h.pitch, "", 300)
		pitch.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v.add_child(pitch)
		v.add_child(_label("Wesen: " + h.character, "MutedLabel"))
		var b := _button(h.name + " nehmen", "", "", func() -> void:
			picked[0] = h
			chosen.done.emit())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(b)
		cols.add_child(c)
	box.add_child(body)
	_open(box, func() -> void: pass, 0.5)
	await chosen.done
	_close(box)
	return picked[0]


func _scrolled(inside: Control, tall: float) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_MAXIMIZE_FIRST
	s.custom_maximum_size.y = tall
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(inside)
	return s


class Chosen:
	extends Node
	signal done
