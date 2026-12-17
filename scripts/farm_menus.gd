class_name FarmMenus
extends Menus
## Menus of the farm life: animals, shops, field, notes on the board, nature book, bag.

const SEASON_ICONS: Array[String] = ["flower", "sun", "leaf", "snowflake"]
var life: Life


# --- pieces -------------------------------------------------------------------

func critter_sex(d: Dictionary) -> String:
	var k: Dictionary = Critters.KINDS[d.kind]
	return k.young if not Game.critter_grown(d) else k[d.sex]


func critter_title(d: Dictionary) -> String:
	return "%s · %s" % [critter_sex(d), Critters.look_of(d.kind, d.genes).title]


func _icon(id: String, tint: Color, px := 28) -> TextureRect:
	var t := TextureRect.new()
	t.texture = WasdUi.icon(id, tint, px)
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	t.custom_minimum_size = Vector2(px + 6, px + 6)
	return t


func item_icon(id: String, px := 28) -> TextureRect:
	if id.begins_with("seed_"):
		return _icon("sprout", Critters.tint(id.substr(5)), px)
	return _icon(Critters.ITEMS[id][1], Critters.tint(id), px)


func item_name(id: String) -> String:
	return "Saat: " + Critters.item_name(id.substr(5)) if id.begins_with("seed_") else Critters.item_name(id)


func _scroll(col: Control, tall := 400.0) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_MAXIMIZE_FIRST
	s.custom_maximum_size.y = tall
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(col)
	return s


func _grid(columns: int, gap := 8) -> GridContainer:
	var g := GridContainer.new()
	g.columns = columns
	g.add_theme_constant_override("h_separation", gap)
	g.add_theme_constant_override("v_separation", gap)
	return g


func _gift_bar(look: Dictionary) -> HBoxContainer:
	var b := Widgets.Need.new("gift", "Ertragsgen", Color("58b5a5"))
	b.bar.value = look.gift
	return b


# --- one animal ---------------------------------------------------------------

func critter_card(c: Critter) -> void:
	var d := c.data
	var look := Critters.look_of(d.kind, d.genes)
	var kind: Dictionary = Critters.KINDS[d.kind]
	var body := _col(9)
	body.custom_minimum_size.x = 372
	body.add_child(_label(d.name, "HeaderMedium"))
	body.add_child(_label(critter_title(d), "MutedLabel"))
	body.add_child(_rarity(look))
	var need := {}
	for n: Array in [["food", "wheat", "Futter", Color("e2a23a")], ["mood", "face-grinning", "Laune", Color("e0785a")], ["trust", "handshake", "Vertrauen", Color("c8689a")]]:
		var b := Widgets.Need.new(n[1], n[2], n[3])
		b.bar.value = d[n[0]]
		need[n[0]] = b
		body.add_child(b)
	if kind.gives != "":
		body.add_child(_gift_bar(look))
	var refresh := func() -> void:
		for id: String in need:
			need[id].to(d[id])
	body.add_child(HSeparator.new())
	if Game.ready_to_give(d):
		var take := _button("%s einsammeln" % Critters.item_name(kind.gives), Critters.ITEMS[kind.gives][1], "accent", func() -> void:
			_close(card)
			life.collect(c))
		body.add_child(take)
	var g := _grid(2)
	body.add_child(g)
	var acts: Array = [["Füttern", "wheat", func() -> void:
			var no := Game.feed_critter(d)
			if no != "":
				WasdUi.toast(no, {"icon": "info"})
				return
			life.cared(c, "eat")
			refresh.call()],
		["Streicheln", "hand-heart", func() -> void:
			var no := Game.pet_critter(d)
			if no != "":
				WasdUi.toast(no, {"icon": "heart"})
				return
			life.cared(c, "pet")
			refresh.call()],
		["Züchten", "dna", func() -> void:
			_close(card)
			pairing(d, 0)],
		["Verkaufen", "coins", func() -> void:
			_close(card)
			_sell(d)],
		["Umbenennen", "pencil", func() -> void:
			_close(card)
			rename(d)],
		["Schließen", "", func() -> void: _close(card)]]
	for a: Array in acts:
		var b := _button(a[0], a[1], "quiet" if a[0] == "Schließen" else "", a[2])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if a[0] == "Züchten":
			b.disabled = not Game.critter_grown(d)
		g.add_child(b)
	if d.kind == "pigeon" and Game.critter_grown(d):
		var left := world.realm.post_left()
		var send := _button("Brief verschicken" if left > 0 else "Heute schon unterwegs", "mail", "accent", func() -> void:
			_close(card)
			world.realm.send_pigeon(c))
		send.disabled = left <= 0
		body.add_child(send)
	if d.kind == "falcon" and Game.critter_grown(d):
		var scout := _button("Auskundschaften" if Game.scout_day != Game.day else "Ruht sich heute aus", "binoculars", "accent", func() -> void:
			_close(card)
			world.realm.scout(c))
		scout.disabled = Game.scout_day == Game.day
		body.add_child(scout)
	if not Game.critter_grown(d):
		body.add_child(_label("Noch klein. In %d Tagen ausgewachsen." % (Game.YOUNG - Game.day + d.born), "MutedLabel"))
	if not d.preg.is_empty():
		body.add_child(_label("Nachwuchs unterwegs! In %d %s ist es so weit." % [d.preg.due - Game.day, "Nacht" if d.preg.due - Game.day == 1 else "Nächten"], "GoodLabel", 360))
	if d.dam != "":
		body.add_child(_label("Eltern: %s und %s" % [d.dam, d.sire], "MutedLabel"))
	card = _frame(body)
	world.menus.card = card
	_open(card, func() -> void: _close(card), 0.0, "right")
	world.side_stats(false)
	card.tree_exited.connect(world.side_stats.bind(true))


func rename(d: Dictionary) -> void:
	var box := PanelContainer.new()
	var body := _col(12)
	body.add_child(_label("Neuer Name", "HeaderMedium"))
	var edit := LineEdit.new()
	edit.text = d.name
	edit.max_length = 16
	edit.custom_minimum_size.x = 320
	body.add_child(edit)
	var ok := func() -> void:
		if edit.text.strip_edges() != "":
			d.name = edit.text.strip_edges()
		_close(box)
		Game.save()
	body.add_child(_button("So soll es heißen", "check", "accent", ok))
	box.add_child(body)
	_open(box, ok)
	edit.grab_focus.call_deferred()


func _sell(d: Dictionary) -> void:
	world.menu_opened()
	var yes: bool = await WasdUi.confirm("%s für %d Münzen an Greta abgeben? Dort geht es den Tieren gut." % [d.name, roundi(Game.critter_price(d) * 0.6)], "Abgeben", "Behalten")
	world.menu_closed()
	if yes:
		Game.sell_critter(d)
		Sfx.play("coins")
		Game.save()


## Two animals of a kind and what their young could look like.
func pairing(d: Dictionary, i: int) -> void:
	var mates: Array = Game.critters.values().filter(func(o: Dictionary) -> bool: return o.kind == d.kind and o.sex != d.sex and Game.critter_grown(o))
	if mates.is_empty():
		world.notice("%s braucht dafür Gesellschaft: %s fehlt noch. Greta im Dorf hilft weiter." % [d.name, "ein " + Critters.KINDS[d.kind].m if d.sex == "w" else "eine " + Critters.KINDS[d.kind].w], "Zuchtbuch")
		return
	i = posmod(i, mates.size())
	var mate: Dictionary = mates[i]
	var dam: Dictionary = d if d.sex == "w" else mate
	var sire: Dictionary = mate if d.sex == "w" else d
	var box := PanelContainer.new()
	var body := _col(12)
	body.add_child(_label("Nachwuchs planen", "HeaderMedium"))
	var pair := _row(16)
	for o: Dictionary in [dam, sire]:
		var v := _col(4)
		var pic := Widgets.Portrait.new(Vector2(270, 200))
		v.add_child(pic)
		pic.show_critter(o.kind, Critters.look_of(o.kind, o.genes), true, o.seed)
		v.add_child(_label(o.name, "HeaderSmall"))
		v.add_child(_label(critter_title(o), "MutedLabel"))
		if o == mate and mates.size() > 1:
			var r := _row(8)
			for step: int in [-1, 1]:
				r.add_child(_button("", "chevron-left" if step < 0 else "chevron-right", "", func() -> void:
					_close(box)
					pairing(d, i + step)))
			v.add_child(r)
		pair.add_child(v)
	body.add_child(pair)
	var odds: Array[String] = []
	for f: Array in Critters.forecast(d.kind, dam.genes, sire.genes):
		odds.append("%s %d %%" % f)
	body.add_child(_label("Farbe: " + ", ".join(odds), "", 556))
	var hidden: Array[String] = []
	for o: Dictionary in [dam, sire]:
		var a: int = maxi(o.genes.color[0], o.genes.color[1])
		if a != mini(o.genes.color[0], o.genes.color[1]):
			hidden.append("%s trägt verdeckt %s" % [o.name, Critters.KINDS[d.kind].colors[a][0]])
	if not hidden.is_empty():
		body.add_child(_label(". ".join(hidden) + ".", "GoodLabel", 556))
	body.add_child(_label(("Ein Junges nach %d %s." if Critters.KINDS[d.kind].litter == 1 else "Bis zu " + str(Critters.KINDS[d.kind].litter) + " Junge nach %d %s.") % [ Critters.KINDS[d.kind].carry, "Nacht" if Critters.KINDS[d.kind].carry == 1 else "Nächten"], "MutedLabel"))
	var why := Game.critter_can_breed(dam)
	if why != "":
		body.add_child(_label("%s %s." % [dam.name, why if why.contains("schon") or why.contains("aus") else "ist " + why], "WarnLabel"))
	elif not Game.room_for(d.kind):
		body.add_child(_label("Auf der Weide ist kein Platz mehr.", "WarnLabel"))
	var row := _row()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(_button("Zurück", "", "quiet", func() -> void: _close(box)))
	var cost := Game.critter_breed_cost(d.kind)
	var go := _button("Zusammenbringen · %d Münzen" % cost, "heart", "accent", func() -> void:
		if Game.breed_critters(sire, dam):
			_close(box)
			Sfx.play("magic", -4.0)
			Sfx.play(d.kind)
			WasdUi.toast("%s und %s mögen sich sehr." % [dam.name, sire.name], {"icon": "heart", "tone": "good"}))
	go.disabled = why != "" or not Game.room_for(d.kind) or Game.coins < cost
	row.add_child(go)
	body.add_child(row)
	box.add_child(body)
	_open(box, func() -> void: _close(box))


## Young ones of the night, all on one card.
func young(list: Array) -> void:
	var box := PanelContainer.new()
	var body := _col(12)
	body.add_child(_label("Nachwuchs auf der Weide!", "HeaderLarge"))
	var g := _grid(mini(list.size(), 4), 14)
	var edits: Array = []
	for d: Dictionary in list:
		var v := _col(4)
		var pic := Widgets.Portrait.new(Vector2(230, 180))
		v.add_child(pic)
		var look := Critters.look_of(d.kind, d.genes)
		pic.show_critter(d.kind, look, false, d.seed)
		v.add_child(_label(critter_title(d)))
		v.add_child(_rarity(look))
		var e := LineEdit.new()
		e.text = d.name
		e.max_length = 16
		v.add_child(e)
		edits.append([d, e])
		g.add_child(v)
	body.add_child(_scroll(g, 480))
	var ok := func() -> void:
		for e: Array in edits:
			if (e[1] as LineEdit).text.strip_edges() != "":
				e[0].name = (e[1] as LineEdit).text.strip_edges()
		_close(box)
		Game.save()
	body.add_child(_button("Willkommen!", "heart", "accent", ok))
	box.add_child(body)
	_open(box, ok)
	Sfx.play("magic")
	Sfx.play(list[0].kind, 0.0, 0.0)


# --- pasture ------------------------------------------------------------------

func pasture_desk() -> void:
	var now: Dictionary = Game.PASTURE[Game.pasture]
	var p := WasdUi.panel("Weide")
	p.row("room", "Tiere", "%d / %d Plätze" % [Game.pasture_used(), now.room])
	var hungry := 0
	var ready := 0
	for c: Dictionary in Game.critters.values():
		hungry += int(c.food < 75.0)
		ready += int(Game.ready_to_give(c))
	p.item("feed", "Alle hungrigen füttern", hungry, "wheat").disabled = hungry == 0
	p.item("take", "Alles einsammeln", ready, "egg").disabled = ready == 0
	p.item("list", "Meine Tiere", "", "list")
	if Game.pasture + 1 < Game.PASTURE.size():
		var n: Dictionary = Game.PASTURE[Game.pasture + 1]
		var b: Button = p.item("grow", "Ausbauen: %d Plätze, %d Holz" % [n.room, n.wood], n.cost, "hammer")
		b.disabled = Game.coins < n.cost or Game.count("wood") < n.wood
	p.button("close", "Schließen", "quiet")
	p.back = "close"
	world.menu_opened()
	WasdUi.open(p)
	var id: String = await p.pressed
	WasdUi.close(p)
	world.menu_closed()
	match id:
		"feed":
			var n := Game.feed_all()
			if n < hungry:
				WasdUi.toast("%d gefüttert. Für die anderen fehlt Futter: Heu, Körner oder Möhren." % n, {"icon": "info"})
			else:
				WasdUi.toast("Alle sind satt und zufrieden.", {"icon": "heart", "tone": "good"})
			if n > 0:
				Sfx.play("eat")
			life.refresh()
			Game.save()
		"take": life.collect_all()
		"list": critter_list()
		"grow":
			var n: Dictionary = Game.PASTURE[Game.pasture + 1]
			if Game.count("wood") >= n.wood and Game.pay(n.cost):
				Game.add_item("wood", -n.wood)
				Game.pasture += 1
				Sfx.play("build")
				WasdUi.banner("Weide ausgebaut", "Platz für %d Tiere" % n.room)
				Game.save()


func critter_list() -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label("Meine Tiere", "HeaderMedium"))
	var col := _col(8)
	for d: Dictionary in Game.critters.values():
		var look := Critters.look_of(d.kind, d.genes)
		var row := _row(12)
		row.custom_minimum_size.x = 560
		row.add_child(_icon(Critters.KINDS[d.kind].icon, (look.coat as Color).darkened(0.12), 32))
		var words := _col(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label(d.name))
		words.add_child(_label("%s · satt zu %d %%" % [critter_title(d), roundi(d.food)], "MutedLabel"))
		row.add_child(words)
		row.add_child(_rarity(look))
		col.add_child(row)
	if Game.critters.is_empty():
		col.add_child(_label("Noch leer. Greta im Dorf verkauft Hühner, Schafe, Kühe und viele mehr.", "MutedLabel", 460))
	body.add_child(_scroll(col))
	body.add_child(_button("Zurück", "", "quiet", func() -> void: _close(box)))
	box.add_child(body)
	_open(box, func() -> void: _close(box))


# --- Greta, trader of animals ---------------------------------------------------

## `at` names the region of another dealer, who sells what lives there.
func greta(at := "", title := "Gretas Tierhandel") -> void:
	var box := PanelContainer.new()
	var body := _col(12)
	body.add_child(_label(title, "HeaderMedium"))
	body.add_child(_label("Freie Plätze auf der Weide: %d. Hunde, Katzen, Tauben, Falken und Papageien wohnen am Haus." % Game.pasture_room(), "MutedLabel"))
	var sold: Array = Critters.KINDS.keys().filter(func(x: String) -> bool: return Critters.KINDS[x].get("at", "") == at)
	var g := _grid(clampi(sold.size(), 1, 4), 10)
	for kind: String in sold:
		var k: Dictionary = Critters.KINDS[kind]
		var c := PanelContainer.new()
		c.theme_type_variation = "CardPanel"
		var v := _col(4)
		var pic := Widgets.Portrait.new(Vector2(176, 104))
		v.add_child(pic)
		pic.show_critter(kind, Critters.look_of(kind, Game.greta_offers(kind)[0].genes if not Game.greta_offers(kind).is_empty() else Critters.roll(kind)))
		v.add_child(_button("%s ab %d" % [k.name, roundi(k.price * 0.95 / 5.0) * 5], "", "", func() -> void:
			_close(box)
			greta_kind(kind, at, title)))
		c.add_child(v)
		g.add_child(c)
	body.add_child(_scroll(g, 470))
	body.add_child(_button("Auf Wiedersehen", "", "quiet", func() -> void: _close(box)))
	box.add_child(body)
	_open(box, func() -> void: _close(box))


func greta_kind(kind: String, at := "", title := "Gretas Tierhandel") -> void:
	var k: Dictionary = Critters.KINDS[kind]
	var box := PanelContainer.new()
	var body := _col(12)
	body.add_child(_label(k.name, "HeaderMedium"))
	body.add_child(_label(Critters.TELLS[kind], "", 560))
	var pair := _row(16)
	var list := Game.greta_offers(kind)
	for d: Dictionary in list:
		var look := Critters.look_of(kind, d.genes)
		var v := _col(5)
		var pic := Widgets.Portrait.new(Vector2(270, 200))
		v.add_child(pic)
		pic.show_critter(kind, look, true, d.seed)
		v.add_child(_label(d.name, "HeaderSmall"))
		v.add_child(_label(critter_title(d), "MutedLabel"))
		v.add_child(_rarity(look))
		if k.gives != "":
			v.add_child(_gift_bar(look))
		var cost := Game.critter_price(d)
		var b := _button("Kaufen · %d" % cost, "coins", "accent", func() -> void:
			if Game.buy_critter(d):
				_close(box)
				Sfx.play("coins")
				Sfx.play(kind)
				WasdUi.toast("%s ist schon auf dem Weg zu deinem Hof." % d.name, {"icon": "heart", "tone": "good"})
				Game.save()
				greta_kind(kind, at, title))
		b.disabled = Game.coins < cost or not Game.room_for(kind)
		v.add_child(b)
		pair.add_child(v)
	if list.is_empty():
		pair.add_child(_label("Gerade ausverkauft. In zwei Tagen kommen neue.", "MutedLabel"))
	body.add_child(pair)
	if not Game.room_for(kind):
		body.add_child(_label("Auf deinem Hof ist kein Platz mehr. Am Weidetor kannst du ausbauen.", "WarnLabel", 560))
	var back := func() -> void:
		_close(box)
		greta(at, title)
	body.add_child(_button("Zurück", "", "quiet", back))
	box.add_child(body)
	_open(box, back)


# --- Bruno's shop, now for everything the farm makes ------------------------------

func shop(selling := false) -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	var head := _row(10)
	var title := _label("Brunos Laden", "HeaderMedium")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head.add_child(_icon("coins", Color("e0a02c"), 24))
	var purse := _label(str(Game.coins), "HeaderSmall")
	head.add_child(purse)
	body.add_child(head)
	var tabs := _row(8)
	for t: Array in [[false, "Einkaufen", "shopping-cart"], [true, "Verkaufen", "hand-coins"]]:
		var b := _button(t[1], t[2], "accent" if t[0] == selling else "", func() -> void:
			_close(box)
			shop(t[0]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
	body.add_child(tabs)
	var col := _col(6)
	col.custom_minimum_size.x = 540
	var updates: Array[Callable] = []
	var renew := func() -> void:
		purse.text = str(Game.coins)
		for u in updates:
			u.call()
	if selling:
		var any := false
		for id: String in Critters.ITEMS:
			if Game.count(id) <= 0:
				continue
			any = true
			var price: int = Critters.ITEMS[id][2]
			var row := _line(id, "Stück %d Münzen" % price)
			var one := _button("1", "", "", func() -> void:
				if Game.count(id) > 0:
					Game.add_item(id, -1)
					Game.earn(price)
					Sfx.play("coins")
				renew.call())
			var all := _button("Alle", "", "", func() -> void:
				var n := Game.count(id)
				if n > 0:
					Game.add_item(id, -n)
					Game.earn(price * n)
					Sfx.play("coins")
				renew.call())
			row[0].add_child(one)
			row[0].add_child(all)
			col.add_child(row[0])
			updates.append(func() -> void:
				row[1].text = "%s (%d)" % [item_name(id), Game.count(id)]
				one.disabled = Game.count(id) <= 0
				all.disabled = Game.count(id) <= 0)
		if not any:
			col.add_child(_label("Deine Tasche ist leer. Ernte, Eier, Milch, Wolle, Fische und Pilze kaufe ich gern.", "MutedLabel", 480))
	else:
		var goods: Array = [["hay", 5, 30], ["grain", 6, 18], ["carrot", 3, 24]]
		for c: String in Critters.CROPS:
			goods.append(["seed_" + c, 1, Critters.CROPS[c].seed])
		for a: Array in goods:
			var id: String = a[0]
			var seed_ := id.begins_with("seed_")
			var row := _line(id, "Reif in %d Tagen, jeden Tag gießen" % roundi(Critters.CROPS[id.substr(5)].days) if seed_ else "%d Stück" % a[1])
			var b := _button("%d" % a[2], "coins", "", func() -> void:
				if Game.pay(a[2]):
					Game.add_item(id, a[1])
					Sfx.play("coins")
				renew.call())
			b.custom_minimum_size.x = 96
			row[0].add_child(b)
			col.add_child(row[0])
			updates.append(func() -> void:
				row[1].text = "%s (%d)" % [item_name(id), Game.count(id)]
				b.disabled = Game.coins < a[2])
	renew.call()
	body.add_child(_scroll(col, 420))
	var bye := func() -> void:
		_close(box)
		Game.save()
	body.add_child(_button("Auf Wiedersehen", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


## A row with picture, name and note; buttons go behind: [row, name label]
func _line(id: String, note: String) -> Array:
	var row := _row(10)
	row.add_child(item_icon(id))
	var words := _col(-2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var n := _label(item_name(id))
	words.add_child(n)
	words.add_child(_label(note, "MutedLabel"))
	row.add_child(words)
	return [row, n]


# --- field --------------------------------------------------------------------

func plant(i: int) -> void:
	var seeds: Array = Critters.CROPS.keys().filter(func(c: String) -> bool: return Game.count("seed_" + c) > 0)
	if seeds.is_empty():
		WasdUi.toast("Du hast keine Saat. Bruno im Dorf verkauft sieben Sorten.", {"icon": "sprout"})
		return
	if seeds.size() == 1:
		life.sow(i, seeds[0])
		return
	var p := WasdUi.panel("Was säst du?")
	for c: String in seeds:
		p.item(c, Critters.item_name(c), "%d Saat" % Game.count("seed_" + c), Critters.ITEMS[c][1])
	p.button("close", "Nichts", "quiet")
	p.back = "close"
	world.menu_opened()
	WasdUi.open(p)
	var id: String = await p.pressed
	WasdUi.close(p)
	world.menu_closed()
	if id != "close":
		life.sow(i, id)


# --- the board ----------------------------------------------------------------

func board() -> void:
	var box := PanelContainer.new()
	var body := _col(12)
	body.add_child(_label("Aufträge aus dem Dorf", "HeaderMedium"))
	var notes := _row(14)
	for q: Dictionary in Game.quests:
		var c := PanelContainer.new()
		c.theme_type_variation = "CardPanel"
		var v := _col(8)
		v.custom_minimum_size = Vector2(236, 236)
		c.add_child(v)
		v.add_child(_label(q.who, "HeaderSmall"))
		var hearts := _row(1)
		for k in 5:
			hearts.add_child(_icon("heart", Color("ee6a72") if Game.friends.get(q.who, 0) > k else Color(0.5, 0.45, 0.4, 0.28), 15))
		v.add_child(hearts)
		var t := _label(q.text, "", 230)
		t.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v.add_child(t)
		var r := _row(8)
		r.add_child(item_icon(q.item))
		r.add_child(_label("%d / %d" % [mini(Game.count(q.item), q.n), q.n]))
		r.add_child(_icon("coins", Color("e0a02c"), 22))
		r.add_child(_label(str(q.reward)))
		v.add_child(r)
		if q.done:
			v.add_child(_label("Erledigt. Danke!", "GoodLabel"))
		else:
			var b := _button("Abgeben", "handshake", "accent", func() -> void:
				if Game.fill_quest(q):
					_close(box)
					Sfx.play("coins")
					Sfx.play("magic", -6.0)
					WasdUi.toast("%s freut sich sehr. +%d Münzen" % [q.who, q.reward], {"icon": "heart", "tone": "good"})
					board())
			b.disabled = Game.count(q.item) < q.n
			v.add_child(b)
		notes.add_child(c)
	body.add_child(notes)
	body.add_child(_label("Jeden Morgen hängen neue Zettel am Brett.", "MutedLabel"))
	body.add_child(_button("Schließen", "", "quiet", func() -> void: _close(box)))
	box.add_child(body)
	Sfx.play("paper")
	_open(box, func() -> void: _close(box))


# --- bag and nature book --------------------------------------------------------

func bag() -> void:
	var box := PanelContainer.new()
	var body := _col(12)
	body.add_child(_label("Tasche", "HeaderMedium"))
	var g := _grid(4, 10)
	var empty := true
	for id: String in Critters.ITEMS.keys() + Critters.CROPS.keys().map(func(c: String) -> String: return "seed_" + c):
		if Game.count(id) <= 0:
			continue
		empty = false
		var c := PanelContainer.new()
		c.theme_type_variation = "CardPanel"
		var r := _row(8)
		r.custom_minimum_size.x = 186
		r.add_child(item_icon(id, 30))
		var v := _col(-2)
		v.add_child(_label(item_name(id)))
		v.add_child(_label("%d Stück" % Game.count(id), "MutedLabel"))
		r.add_child(v)
		c.add_child(r)
		g.add_child(c)
	if empty:
		g.columns = 1
		g.add_child(_label("Noch leer.", "MutedLabel"))
	body.add_child(_scroll(g, 420))
	body.add_child(_button("Schließen", "", "quiet", func() -> void: _close(box)))
	box.add_child(body)
	_open(box, func() -> void: _close(box))


func nature_book() -> void:
	var box := PanelContainer.new()
	var body := _col(12)
	var seen := Critters.WILD.keys().filter(func(k: String) -> bool: return Game.nature.has(k)).size()
	body.add_child(_label("Naturbuch · %d von %d Tieren" % [seen, Critters.WILD.size()], "HeaderMedium"))
	var more := _row(8)
	for t: Array in [["badges", "Erfolge", "award"], ["records", "Rekorde", "trophy"], ["colors", "Farben-Lexikon", "layers"]]:
		more.add_child(_button(t[1], t[2], "", func() -> void:
			_close(box)
			world.yard.menus.hall(t[0])))
	body.add_child(more)
	var g := _grid(5, 10)
	for id: String in Critters.WILD:
		var w: Array = Critters.WILD[id]
		var c := PanelContainer.new()
		c.theme_type_variation = "CardPanel"
		var v := _col(3)
		v.custom_minimum_size = Vector2(178, 196)
		c.add_child(v)
		if Game.nature.has(id) and id != "spirit":
			var pic := Widgets.Portrait.new(Vector2(178, 104))
			v.add_child(pic)
			if Critters.model(id) == "horse":
				pic.show_horse(Wild.blood(id))
			else:
				pic.show_critter(id, Wild.look(id))
		else:
			var i := _icon("ghost" if id == "spirit" else "question-mark", WasdUi.color("accent") if Game.nature.has(id) else WasdUi.color("muted"), 54)
			i.custom_minimum_size = Vector2(178, 104)
			v.add_child(i)
		v.add_child(_label(w[0] if Game.nature.has(id) else "Unbekannt", "HeaderSmall"))
		v.add_child(_label(w[1] if not Game.nature.has(id) else "Entdeckt an Tag %d" % Game.nature[id], "MutedLabel", 178))
		g.add_child(c)
	body.add_child(_scroll(g, 390))
	var fish: Array[String] = []
	for f: String in Critters.FISH:
		if Game.fish_book.has(f):
			fish.append("%s %d cm" % [Critters.item_name(f), Game.fish_book[f]])
	body.add_child(_label("Größter Fang: " + (", ".join(fish) if not fish.is_empty() else "noch nichts an der Angel"), "MutedLabel", 900))
	body.add_child(_button("Schließen", "", "quiet", func() -> void: _close(box)))
	box.add_child(body)
	Sfx.play("paper")
	_open(box, func() -> void: _close(box))


# --- fishing ------------------------------------------------------------------

## Waiting for a bite, then the reeling game. Returns the quality, or -1 when it got away.
func reel() -> float:
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label("Ein Biss!", "HeaderMedium"))
	body.add_child(_label("Tipp irgendwohin, wenn der Zeiger im grünen Feld steht." if Touch.on else "Drück Leertaste oder E, wenn der Zeiger im grünen Feld steht.", "MutedLabel"))
	var t := Widgets.Timing.new()
	t.zone = 0.24
	t.tempo = 1.15
	body.add_child(t)
	box.add_child(body)
	_open(box, func() -> void: pass, 0.0, "bottom")
	t.grab_focus.call_deferred()
	var q: float = await t.done
	_close(box)
	return q if q > 0.3 else -1.0


func caught(fish: String, cm: int, record: bool) -> void:
	var box := PanelContainer.new()
	var body := _col(8)
	body.add_child(_label("Gefangen!", "HeaderMedium"))
	var pic := Widgets.Portrait.new(Vector2(340, 190))
	body.add_child(pic)
	pic.show_critter("fish", {"coat": Color(Critters.FISH[fish][3]), "coat2": Color(Critters.FISH[fish][4]), "size": 1.0})
	body.add_child(_label("%s, %d cm" % [{"perch": "Barsch", "trout": "Forelle", "carp": "Karpfen", "pike": "Hecht", "moonfish": "Mondfisch"}[fish], cm], "HeaderSmall"))
	if record:
		body.add_child(_label("Dein neuer Rekord!", "GoodLabel"))
	var row := _row(8)
	row.add_child(_button("Noch einmal", "fish", "accent", func() -> void:
		_close(box)
		life.fish()))
	row.add_child(_button("Fertig", "", "", func() -> void: _close(box)))
	body.add_child(row)
	box.add_child(body)
	_open(box, func() -> void: _close(box), 0.15)


# --- wardrobe ------------------------------------------------------------------

const STYLES := [["Short", "Kurz"], ["Bob", "Bob"], ["Long", "Zopf"], ["Braids", "Zöpfe"], ["Bun", "Dutt"]]
const WEARS := [["hat", "Strohhut"], ["cap", "Kappe"], ["helmet", "Reithelm"], ["", "Nichts"]]
const EXTRAS := [["VestPart", "Weste"], ["Scarf", "Halstuch"], ["Skirt", "Rock"], ["Apron", "Schürze"], ["Glasses", "Brille"], ["Beard", "Bart"], ["Moustache", "Schnurrbart"]]
const TONES := {
	"skin": ["Haut", ["f6d3b5", "e8b48c", "d79a72", "b07a56", "8a5a3e", "64402e"]], "hair": ["Haare", ["2c211d", "6b4128", "a8673a", "d9a75c", "c4562f", "d9d4cf", "7a5ca0", "e08aa8"]],
	"shirt": ["Hemd", ["5a93ad", "7aa35a", "e2795a", "f0c04a", "f3e6d4", "9a6fb8", "d97a9a", "4b5568"]], "vest": ["Weste", ["8a5a36", "3f6f86", "7d5a9c", "c4523d", "5d7f52", "e0b04a", "3a3a44"]],
	"pants": ["Hose und Rock", ["55607a", "6b5138", "4f7a5a", "a3564a", "d9c7a3", "6a4d86", "2f3542"]], "hat": ["Hut", ["e0ba70", "7c5a3c", "c4523d", "5a6b82", "5d7f52", "f3e6d4", "3a3a44"]], "band": ["Tuch und Band", ["e8734f", "f0b93e", "3f6f86", "7aa35a", "d97a9a", "f3e6d4", "9a6fb8"]]}


func wardrobe() -> void:
	var box := PanelContainer.new()
	var body := _col(12)
	body.add_child(_label("Kleiderschrank", "HeaderMedium"))
	var cols := _row(22)
	body.add_child(cols)
	var pic := Widgets.Portrait.new(Vector2(300, 470))
	cols.add_child(pic)
	pic.show_person(Game.clothes())
	var right := _col(10)
	cols.add_child(right)
	var show := func() -> void: pic.show_person(Game.clothes())
	for a: Array in [["style", "Frisur", STYLES], ["wear", "Auf dem Kopf", WEARS]]:
		var line := _row(6)
		var l := _label(a[1], "MutedLabel")
		l.custom_minimum_size.x = 118
		line.add_child(l)
		var all: Array[Button] = []
		for o: Array in a[2]:
			var b := _button(o[1], "", "", func() -> void: pass)
			b.toggle_mode = true
			b.button_pressed = Game.outfit[a[0]] == o[0]
			all.append(b)
			b.pressed.connect(func() -> void:
				for x in all:
					x.set_pressed_no_signal(x == b)
				Game.outfit[a[0]] = o[0]
				show.call())
			line.add_child(b)
		right.add_child(line)
	var extra := _row(6)
	var le := _label("Dazu", "MutedLabel")
	le.custom_minimum_size.x = 118
	extra.add_child(le)
	var g := _grid(4, 6)
	extra.add_child(g)
	for o: Array in EXTRAS:
		var b := _button(o[1], "", "", func() -> void: pass)
		b.toggle_mode = true
		b.button_pressed = o[0] in Game.outfit.on
		b.pressed.connect(func() -> void:
			if b.button_pressed:
				if not o[0] in Game.outfit.on:
					Game.outfit.on.append(o[0])
			else:
				Game.outfit.on.erase(o[0])
			show.call())
		g.add_child(b)
	right.add_child(extra)
	for id: String in TONES:
		var line := _row(8)
		var l := _label(TONES[id][0], "MutedLabel")
		l.custom_minimum_size.x = 118
		line.add_child(l)
		var dots: Array[Dot] = []
		for c: String in TONES[id][1]:
			var dot := Dot.new(Color(c))
			dot.on = Color(Game.outfit[id]).is_equal_approx(Color(c))
			dots.append(dot)
			dot.pressed.connect(func() -> void:
				Game.outfit[id] = c
				for x in dots:
					x.on = x == dot
					x.queue_redraw()
				Sfx.play("pick", -10.0)
				show.call())
			line.add_child(dot)
		right.add_child(line)
	var ok := func() -> void:
		_close(box)
		world.player.wear_outfit()
		Game.save()
	body.add_child(_button("Fertig", "check", "accent", ok))
	box.add_child(body)
	_open(box, ok)


## A colour to pick.
class Dot:
	extends BaseButton
	var tone: Color
	var on := false

	func _init(c: Color) -> void:
		tone = c
		custom_minimum_size = Vector2(30, 30)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _draw() -> void:
		var c := size * 0.5
		if on or has_focus():
			draw_circle(c, 15.0, WasdUi.color("accent"), true, -1.0, true)
			draw_circle(c, 12.5, Color.WHITE, true, -1.0, true)
		draw_circle(c, 10.5 if on else 12.5, tone, true, -1.0, true)