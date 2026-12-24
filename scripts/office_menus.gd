class_name OfficeMenus
extends HerdMenus
## The farm book: market, deliveries, village projects, careers in contests, the collection and the accounts.

const PAGES := [["market", "Markt", "trending-up"], ["orders", "Lieferungen", "truck"], ["village", "Dorf", "building"], ["career", "Turniere", "trophy"], ["finds", "Sammlung", "bug"], ["books", "Bilanz", "chart-column"]]


func office(tab := "orders") -> void:
	var box := PanelContainer.new()
	var body := _col(9)
	body.custom_minimum_size.x = 980
	var head := _row(10)
	var title := _label("Hofbuch", "HeaderMedium")
	head.add_child(title)
	var l := Trade.level()
	var fame := _label("%s · Ansehen %d%s" % [Trade.rank(), l, " · noch %d bis zum nächsten" % (Trade.need(l + 1) - Game.fame) if l < Trade.TOP else ""], "MutedLabel")
	fame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(fame)
	head.add_child(_icon("coins", Color("e0a02c"), 24))
	head.add_child(_label(_thousand(Game.coins), "HeaderSmall"))
	body.add_child(head)
	var tabs := _row(6)
	for t: Array in PAGES:
		var b := _button(t[1], t[2], "accent" if t[0] == tab else "", func() -> void:
			_close(box)
			office(t[0]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
	body.add_child(tabs)
	match tab:
		"market": body.add_child(_market())
		"orders": body.add_child(_orders(box))
		"village": body.add_child(_village(box))
		"career": body.add_child(_career(box))
		"finds": body.add_child(_finds(box))
		"books": body.add_child(_books())
	var bye := func() -> void: _close(box)
	body.add_child(_button("Schließen", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


func _thousand(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "." + s.right(3) + out
		s = s.left(-3)
	return ("-" if n < 0 else "") + s + out


func _wide(text: String, kind := "", wrap := 0.0) -> Label:
	var l := _label(text, kind, wrap)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _paper(width := 0.0) -> Array:
	var c := PanelContainer.new()
	c.theme_type_variation = "CardPanel"
	var v := _col(6)
	v.custom_minimum_size.x = width
	c.add_child(v)
	return [c, v]


# --- market ---------------------------------------------------------------------------------

func _market() -> Control:
	var col := _col(8)
	col.add_child(_label("Wer viel vom Gleichen verkauft, drückt den Preis. Er erholt sich in ein paar Tagen. Lieferungen und Hofladen zahlen besser.", "MutedLabel", 960))
	var g := _grid(3, 8)
	var ids: Array = Critters.ITEMS.keys().filter(func(id: String) -> bool: return Game.stats.has("item_" + id) or Game.count(id) > 0)
	ids.sort_custom(func(a: String, b: String) -> bool: return Trade.factor(a) > Trade.factor(b))
	for id: String in ids:
		var f := Trade.factor(id)
		var p := _paper(304)
		var r := _row(8)
		p[1].add_child(r)
		r.add_child(item_icon(id, 28))
		var words := _col(-3)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label("%s (%d)" % [item_name(id), Game.count(id)]))
		words.add_child(_label(Trade.trend(id) if Trade.trend(id) != "" else "Üblicher Preis", "MutedLabel"))
		r.add_child(words)
		r.add_child(_icon("trending-up" if f > 1.02 else ("trending-down" if f < 0.98 else "minus"), Color("4fa85a") if f > 1.02 else (Color("d8593f") if f < 0.98 else WasdUi.color("muted")), 20))
		r.add_child(_label(str(Trade.value(id)), "HeaderSmall"))
		g.add_child(p[0])
	col.add_child(_scroll(g, 390))
	return col


# --- deliveries --------------------------------------------------------------------------------

func _orders(box: Control) -> Control:
	var col := _col(8)
	col.add_child(_label("Andere Städte bestellen bei dir und zahlen gut die Hälfte mehr als Bruno. Du kannst die Kisten nach und nach füllen.", "MutedLabel", 960))
	var g := _grid(3, 10)
	for o: Dictionary in Game.orders:
		var p := _paper(304)
		var v: VBoxContainer = p[1]
		v.add_child(_label(o.who, "HeaderSmall"))
		var left: int = o.until - Game.day
		v.add_child(_label("%s · %s" % [o.town, "abgeschickt" if o.done else ("heute noch" if left <= 0 else "noch %d %s" % [left + 1, "Tage"])], "MutedLabel"))
		for l: Dictionary in o.lines:
			var r := _row(8)
			r.add_child(item_icon(l.item, 26))
			r.add_child(_wide(item_name(l.item)))
			var full: bool = l.have >= l.n
			r.add_child(_label("%d / %d" % [l.have, l.n], "GoodLabel" if full else ""))
			if not full:
				r.add_child(_label("(%d da)" % Game.count(l.item), "Caption"))
			v.add_child(r)
		var pay := _row(6)
		pay.add_child(_icon("coins", Color("e0a02c"), 22))
		pay.add_child(_label(_thousand(o.reward)))
		pay.add_child(_icon("badge-check", Color("5f93c0"), 22))
		pay.add_child(_label("+%d Ansehen" % o.fame, "MutedLabel"))
		v.add_child(pay)
		var can: bool = o.lines.any(func(l: Dictionary) -> bool: return l.have < l.n and Game.count(l.item) > 0)
		if o.done:
			v.add_child(_label("Unterwegs. Danke!", "GoodLabel"))
		else:
			var all: bool = o.lines.all(func(l: Dictionary) -> bool: return l.have + Game.count(l.item) >= l.n)
			var b := _button("Abschicken" if all else "Kisten füllen", "truck" if all else "package-open", "accent" if all else "", func() -> void:
				_close(box)
				if Trade.load_up(o):
					Sfx.play("coins")
					Sfx.play("magic", -6.0)
					WasdUi.toast("Lieferung nach %s: +%d Münzen" % [o.town, o.reward], {"icon": "truck", "tone": "good", "seconds": 4.0})
				else:
					Sfx.play("pick")
				Game.save()
				office("orders"))
			b.disabled = not can
			v.add_child(b)
		g.add_child(p[0])
	col.add_child(_scroll(g, 400))
	return col


# --- village ---------------------------------------------------------------------------------------

func _village(box: Control) -> Control:
	var col := _col(8)
	col.add_child(_label("Mit dir wächst das ganze Dorf. Jede Stufe bringt dir für immer einen Vorteil und Ansehen.", "MutedLabel", 960))
	var g := _grid(2, 10)
	for id: String in Trade.PROJECTS:
		var pr: Dictionary = Trade.PROJECTS[id]
		var s := Trade.stage(id)
		var p := _paper(462)
		var v: VBoxContainer = p[1]
		var top := _row(8)
		top.add_child(_icon(pr.icon, WasdUi.color("accent") if s > 0 else WasdUi.color("muted"), 30))
		top.add_child(_wide(pr.name, "HeaderSmall"))
		for i in 3:
			top.add_child(_icon("star", Color("e0a02c") if i < s else Color(0.5, 0.45, 0.4, 0.25), 18))
		v.add_child(top)
		v.add_child(_label(pr.perk, "MutedLabel", 440))
		if s < 3:
			var r := _row(8)
			for good: String in pr.goods[s]:
				r.add_child(item_icon(good, 22))
				var enough: bool = Game.count(good) >= pr.goods[s][good]
				var l := _label("%d / %d" % [Game.count(good), pr.goods[s][good]], "GoodLabel" if enough else "MutedLabel")
				l.tooltip_text = item_name(good)
				r.add_child(l)
			r.add_child(_wide(""))
			var b := _button(_thousand(Trade.PRICE[s]), "coins", "accent", func() -> void:
				if Trade.build(id):
					_close(box)
					Sfx.play("build")
					WasdUi.banner(pr.name, "Stufe %d ist fertig" % Trade.stage(id))
					office("village"))
			b.disabled = not Trade.can_build(id)
			r.add_child(b)
			v.add_child(r)
		else:
			v.add_child(_label("Voll ausgebaut", "GoodLabel"))
		g.add_child(p[0])
	col.add_child(_scroll(g, 400))
	return col


# --- careers ---------------------------------------------------------------------------------------------

func _career(box: Control) -> Control:
	var col := _col(8)
	col.add_child(_label("Landestitel in %d, Weltmeistertitel in %d von %d Disziplinen · %d Tourpokale" % [Circuit.all_titles("nat"), Circuit.all_titles("int"), Game.DISCIPLINES.size(), Circuit.trophies()], "MutedLabel"))
	var g := _grid(2, 8)
	for d: String in Game.DISCIPLINES:
		var t := Game.tier(d)
		var p := _paper(462)
		var r := _row(10)
		p[1].add_child(r)
		r.add_child(_icon("flag" if d == "race" else Contests.PLAYS[d][1], Game.METAL_COLOR[t], 32))
		var words := _col(-2)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label(Game.DISCIPLINES[d]))
		words.add_child(_label("%sliga%s" % [Game.METALS[t], " · Punkte %d/%d" % [Game.rank.get(d, 0), Circuit.NEED[t]] if t < 6 else ""], "MutedLabel"))
		var line := "Tour: Land %d/8 · Welt %d/10" % [Circuit.podiums(d, "nat"), Circuit.podiums(d, "int")]
		if Circuit.titles(d, "int") > 0:
			line += " · %d× Weltmeister" % Circuit.titles(d, "int")
		elif Circuit.titles(d, "nat") > 0:
			line += " · %d× Landesmeister" % Circuit.titles(d, "nat")
		words.add_child(_label(line, "Caption"))
		r.add_child(words)
		var b := _button("Touren", "globe", "", func() -> void:
			_close(box)
			tours(d, "int" if Circuit.closed(d, "int") == "" else "nat", office.bind("career")))
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(b)
		g.add_child(p[0])
	col.add_child(_scroll(g, 420))
	return col


## The stations of a tour and its championship, for one discipline.
func tours(d: String, level: String, back: Callable) -> void:
	var box := PanelContainer.new()
	var body := _col(9)
	body.custom_minimum_size.x = 980
	var head := _row(8)
	head.add_child(_wide(Game.DISCIPLINES[d], "HeaderMedium"))
	for t: Array in [["nat", "Nationale Tour", "flag"], ["int", "Internationale Tour", "globe"]]:
		head.add_child(_button(t[1], t[2], "accent" if t[0] == level else "", func() -> void:
			_close(box)
			tours(d, t[0], back)))
	body.add_child(head)
	var shut := Circuit.closed(d, level)
	body.add_child(_label(("Noch geschlossen. " + shut + ".") if shut != "" else "Für das Finale brauchst du %d Podestplätze an verschiedenen Orten. Du hast %d. Jedes Tier reist einmal am Tag." % [Circuit.PODIUMS[level], Circuit.podiums(d, level)], "WarnLabel" if shut != "" else "MutedLabel"))
	var go := func(id: String) -> void:
		_close(box)
		_who(d, Circuit.event(d, level, id), tours.bind(d, level, back))
	var col := _col(8)
	var end := Circuit.event(d, level, "final")
	var note := Circuit.final_note(d, level)
	var fp := _paper()
	var fr := _row(12)
	fp[1].add_child(fr)
	fr.add_child(_icon("crown", Color("e0a02c") if Circuit.titles(d, level) > 0 else WasdUi.color("muted"), 38))
	var fw := _col(-2)
	fw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fw.add_child(_label(end.name, "HeaderSmall"))
	fw.add_child(_label("Drei Läufe nach Punkten, einmal je Jahreszeit · 1. Preis %s Münzen%s" % [_thousand(end.prize[0]), " · %d× gewonnen" % Circuit.titles(d, level) if Circuit.titles(d, level) > 0 else ""], "MutedLabel"))
	if note != "":
		fw.add_child(_label(note, "WarnLabel"))
	fr.add_child(fw)
	var fb := _button("Startgeld %s" % _thousand(end.fee), "crown", "accent", go.bind("final"))
	fb.disabled = shut != "" or note != "" or Game.coins < end.fee
	fb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fr.add_child(fb)
	col.add_child(fp[0])
	var g := _grid(2, 8)
	for id: String in Circuit.venues(level):
		var e := Circuit.event(d, level, id)
		var best := Circuit.best(d, id)
		var p := _paper(462)
		var r := _row(10)
		p[1].add_child(r)
		r.add_child(_icon("trophy" if best in [1, 2, 3] else "map-pin", [Color("e3a92e"), Color("9aa7b5"), Color("c98652")][best - 1] if best in [1, 2, 3] else WasdUi.color("muted"), 30))
		var words := _col(-2)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label("%s · %s" % [e.place, e.name]))
		var about := "1. Preis %s · Stärke %s" % [_thousand(e.prize[0]), ("%.1f" % e.strength).replace(".", ",")]
		words.add_child(_label(about + ("" if e.mods.is_empty() else " · " + Circuit.mods_text(e.mods)), "MutedLabel", 270))
		if best > 0:
			words.add_child(_label("Bisher bester Platz: %d" % best, "Caption"))
		r.add_child(words)
		var b := _button("Reise %s" % _thousand(e.fee), "plane" if level == "int" else "truck", "", go.bind(id))
		b.disabled = shut != "" or Game.coins < e.fee
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(b)
		g.add_child(p[0])
	col.add_child(g)
	body.add_child(_scroll(col, 440))
	var bye := func() -> void:
		_close(box)
		back.call()
	body.add_child(_button("Zurück", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


## Which animal travels? The strongest stand on top.
func _who(d: String, e: Dictionary, back: Callable) -> void:
	var list: Array = Game.mine().filter(func(h: Dictionary) -> bool: return Game.grown(h)) if d == "race" else world.contests._fit(d)
	if list.is_empty():
		world.notice("Dafür fehlt dir noch ein ausgewachsenes Tier.", "Ida")
		return
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _skill(a) > _skill(b))
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label("%s: Wer reist mit?" % e.place, "HeaderMedium"))
	body.add_child(_label("Empfohlen: Können ab %d. Das Startgeld beträgt %s Münzen." % [roundi(Circuit.rival_skill(e.strength) if d != "race" else race_skill(e.strength)), _thousand(e.fee)], "MutedLabel"))
	var col := _col(8)
	for a: Dictionary in list:
		var no := ""
		if Circuit.travelled(a):
			no = "Heute schon gereist"
		elif not a.preg.is_empty():
			no = "Erwartet Nachwuchs"
		elif d == "race" and a.needs.energy < (60.0 if e.runs > 1 else 30.0):
			no = "Zu müde"
		elif d != "race" and a.food < (60.0 if e.runs > 1 else 30.0):
			no = "Zu hungrig"
		var r := _row(12)
		r.custom_minimum_size.x = 620
		r.add_child(Widgets.Swatch.new(_look(a), 38) if _is_horse(a) else _icon(_kind_icon(a.kind), (_look(a).coat as Color).darkened(0.12), 30))
		var words := _col(-2)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label(a.name))
		words.add_child(_label("%s · Können %d · Vertrauen %d" % [_kind_name(_kind(a)), _skill(a), roundi(a.trust)] + ("" if no == "" else " · " + no), "MutedLabel"))
		r.add_child(words)
		var b := _button("Antreten", "", "accent", func() -> void:
			if not Game.pay(e.fee, "Turnierreisen"):
				return
			_close(box)
			a["tour_day"] = Game.day
			if d == "race":
				world.start_race(a, "tour", e)
			else:
				world.contests.play(a, d, e))
		b.disabled = no != "" or Game.coins < e.fee
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(b)
		col.add_child(r)
	body.add_child(_scroll(col))
	var bye := func() -> void:
		_close(box)
		back.call()
	body.add_child(_button("Zurück", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


## The strength of a tour in the numbers of the race track
static func race_skill(strength: float) -> float:
	return clampf(82.0 + (strength - 4.0) * 2.5, 60.0, 97.0)


# --- the collection ------------------------------------------------------------------------------------------

func _finds(box: Control) -> Control:
	var col := _col(8)
	var top := _row(8)
	top.add_child(_wide("%s · %d von %d Funden entdeckt, %d im Museum · %d von %d Orten" % [Finds.title(), Finds.known(), Finds.total(), Game.museum.size(), Game.places.size(), Finds.PLACES.size()], "MutedLabel"))
	for t: Array in [["Naturbuch", "book-open", nature_book], ["Orte und Karten", "map", _places]]:
		top.add_child(_button(t[0], t[1], "", func() -> void:
			_close(box)
			(t[2] as Callable).call()))
	col.add_child(top)
	var g := _grid(3, 8)
	for s: String in Finds.SETS:
		var set_: Dictionary = Finds.SETS[s]
		var have := Finds.set_have(s)
		var seen: int = set_.all.keys().filter(func(id: String) -> bool: return Game.finds.has(id)).size()
		var p := _paper(290)
		var r := _row(8)
		p[1].add_child(r)
		r.add_child(_icon(Finds.CATS[set_.cat][1], Color("e0a02c") if Game.sets.has(s) else (WasdUi.color("accent") if seen > 0 else WasdUi.color("muted")), 28))
		var words := _col(-2)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label(set_.name))
		words.add_child(_label("Entdeckt %d · Museum %d/%d" % [seen, have, set_.all.size()], "GoodLabel" if Game.sets.has(s) else "MutedLabel"))
		r.add_child(words)
		r.add_child(_button("", "chevron-right", "", func() -> void:
			_close(box)
			museum(s, false)))
		g.add_child(p[0])
	col.add_child(_scroll(g, 390))
	return col


## One set. At the museum itself one can hand things in.
func museum(s: String, there: bool) -> void:
	if s == "":
		_museum_hall()
		return
	var set_: Dictionary = Finds.SETS[s]
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label(set_.name, "HeaderMedium"))
	body.add_child(_label("Vollständig: %d Münzen und viel Ansehen%s" % [set_.coins, "" if there else ". Abgeben kannst du bei Professorin Theodora im Dorf."] if not Game.sets.has(s) else "Vollständig seit Tag %d" % Game.sets[s], "GoodLabel" if Game.sets.has(s) else "MutedLabel"))
	var g := _grid(2, 8)
	for id: String in set_.all:
		var f: Array = set_.all[id]
		var seen: bool = Game.finds.has(id)
		var p := _paper(430)
		var r := _row(10)
		p[1].add_child(r)
		r.add_child(_icon(Finds.icon(id) if seen else "question-mark", Color(f[5]).darkened(0.18) if seen else WasdUi.color("muted"), 34))
		var words := _col(-2)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label(f[0] if seen else "Unbekannt (%s)" % Finds.RARE[f[4]]))
		words.add_child(_label(Finds.hint(id), "MutedLabel", 250))
		if Game.museum.has(id):
			words.add_child(_label("Im Museum", "GoodLabel"))
		r.add_child(words)
		if there and Finds.held(id) > 0 and not Game.museum.has(id):
			var b := _button("Schenken · %d" % Finds.worth(id), "gift", "accent", func() -> void:
				_close(box)
				if Finds.donate(id):
					Sfx.play("magic", -4.0)
				Game.save()
				museum(s, there))
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			r.add_child(b)
		elif Finds.held(id) > 0:
			r.add_child(_label("%d im Beutel" % Finds.held(id), "Caption"))
		g.add_child(p[0])
	body.add_child(_scroll(g, 450))
	var bye := func() -> void:
		_close(box)
		if there:
			_museum_hall()
		else:
			office("finds")
	body.add_child(_button("Zurück", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


func _museum_hall() -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	body.custom_minimum_size.x = 940
	body.add_child(_label("Museum von Wildbrook", "HeaderMedium"))
	var gifts: Array = Game.finds.keys().filter(func(id: String) -> bool: return Finds.held(id) > 0 and not Game.museum.has(id))
	var spare := 0
	for id: String in Game.finds:
		spare += maxi(Finds.held(id) - int(not Game.museum.has(id)), 0)
	body.add_child(_label("„Alles, was du findest, erzählt eine Geschichte.“ %d von %d Stücken stehen in den Vitrinen." % [Game.museum.size(), Finds.total()], "MutedLabel"))
	var top := _row(8)
	var give := _button("%d neue Funde schenken" % gifts.size(), "gift", "accent", func() -> void:
		_close(box)
		var sum := Game.coins
		for id: String in gifts:
			Finds.donate(id)
		Sfx.play("magic")
		WasdUi.toast("Theodora strahlt. +%d Münzen" % (Game.coins - sum), {"icon": "landmark", "tone": "good", "seconds": 4.0})
		Game.save()
		_museum_hall())
	give.disabled = gifts.is_empty()
	top.add_child(give)
	var swap := _button("%d doppelte verkaufen" % spare, "hand-coins", "", func() -> void:
		_close(box)
		var sum := 0
		for id: String in Game.finds:
			sum += Finds.sell(id)
		Sfx.play("coins")
		WasdUi.toast("+%d Münzen für doppelte Funde" % sum, {"icon": "coins", "tone": "good"})
		Game.save()
		_museum_hall())
	swap.disabled = spare == 0
	top.add_child(swap)
	body.add_child(top)
	var g := _grid(3, 8)
	for s: String in Finds.SETS:
		var b := _button("%d/%d  %s" % [Finds.set_have(s), Finds.SETS[s].all.size(), Finds.SETS[s].name], Finds.CATS[Finds.SETS[s].cat][1], "accent" if Game.sets.has(s) else "", func() -> void:
			_close(box)
			museum(s, true))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.x = 304
		b.clip_text = true
		g.add_child(b)
	body.add_child(_scroll(g, 400))
	var bye := func() -> void: _close(box)
	body.add_child(_button("Auf Wiedersehen", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


func _places() -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label("Orte und Schatzkarten", "HeaderMedium"))
	var col := _col(8)
	col.custom_minimum_size.x = 880
	var any := false
	for id: String in Game.maps:
		any = true
		var p := _paper()
		p[1].add_child(_label("Gehoben: " + Finds.info(id)[0] if Game.maps[id] else "„%s“" % Finds.MAPS[id][0], "GoodLabel" if Game.maps[id] else "", 850))
		col.add_child(p[0])
	if not any:
		col.add_child(_label("Noch keine Schatzkarte. Manchmal steckt eine in der Erde, wo du gräbst.", "MutedLabel"))
	var g := _grid(3, 6)
	for id: String in Finds.PLACES:
		var r := _row(6)
		r.custom_minimum_size.x = 286
		var seen: bool = Game.places.has(id)
		var at: Vector2 = Finds.PLACES[id][1]
		r.add_child(_icon("map-pin", WasdUi.color("accent") if seen else WasdUi.color("muted"), 20))
		r.add_child(_label(Finds.PLACES[id][0] if seen else "Unentdeckt: " + Finds.ZONES[world.seek.zone_at(Vector3(at.x, 0, at.y))], "" if seen else "MutedLabel"))
		g.add_child(r)
	col.add_child(g)
	body.add_child(_scroll(col, 470))
	var bye := func() -> void:
		_close(box)
		office("finds")
	body.add_child(_button("Zurück", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


# --- the accounts ----------------------------------------------------------------------------------------------

func _books() -> Control:
	var col := _col(8)
	col.add_child(_label("Laufende Kosten: %d Münzen am Tag. Ein kleiner Hof zahlt nichts, und Schulden gibt es nie." % Trade.upkeep(), "MutedLabel", 960))
	var days: Array = Game.ledger.get("days", [])
	var now: Dictionary = Game.ledger.get("now", {})
	var week := now.duplicate()
	for d: Dictionary in days.slice(-6):
		for k: String in d.sums:
			week[k] = week.get(k, 0) + d.sums[k]
	var cols := _row(14)
	for t: Array in [["Heute", now], ["Letzte Tage zusammen", week]]:
		var p := _paper(468)
		var v: VBoxContainer = p[1]
		v.add_child(_label(t[0], "HeaderSmall"))
		var sums: Dictionary = t[1]
		var keys := sums.keys()
		keys.sort_custom(func(a: String, b: String) -> bool: return sums[a] > sums[b])
		var total := 0
		for k: String in keys:
			total += sums[k]
			var r := _row(8)
			r.add_child(_wide(k))
			r.add_child(_label(("+" if sums[k] > 0 else "") + _thousand(sums[k]), "GoodLabel" if sums[k] > 0 else "WarnLabel"))
			v.add_child(r)
		if keys.is_empty():
			v.add_child(_label("Noch nichts eingetragen.", "MutedLabel"))
		v.add_child(HSeparator.new())
		var e := _row(8)
		e.add_child(_wide("Unterm Strich", "HeaderSmall"))
		e.add_child(_label(("+" if total > 0 else "") + _thousand(total), "HeaderSmall"))
		v.add_child(e)
		cols.add_child(p[0])
	col.add_child(_scroll(cols, 390))
	return col
