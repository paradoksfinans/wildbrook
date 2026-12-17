class_name HallMenus
extends RealmMenus
## Gene lab, hall of champions, records, achievements and the book of colours.

## gene -> name, what it does, and whether one copy is enough to see it
const GENES := {
	"E": ["Schwarz", "Dunkles Fell statt Fuchsrot", true], "A": ["Braun", "Macht aus Rappen Braune", true], "C": ["Creme", "Einmal Palomino oder Falbe, zweimal Cremello", true], "Z": ["Silber", "Silberne Mähne bei dunklen Pferden", true],
	"T": ["Schecke", "Große weiße Flächen", true], "L": ["Tiger", "Tupfen im Fell", true], "R": ["Stichelhaar", "Weiße Haare im ganzen Fell", true], "F": ["Helle Mähne", "Nur bei Füchsen, braucht zwei", false],
	"G": ["Goldauge", "Goldene Augen, braucht zwei", false], "S": ["Statur", "Stattliche Größe, braucht zwei", false], "P": ["Endspurt", "Mehr Kraft auf der Zielgeraden, braucht zwei", false], "X": ["Sternenfell", "Funkelnde Sterne, braucht zwei", false], "M": ["Mondlicht", "Das Erbe des Mondpferds, braucht zwei", false]}


# --- gene lab -------------------------------------------------------------------------

func lab() -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label("Genlabor", "HeaderMedium"))
	body.add_child(_label("Eine Analyse zeigt alle Gene eines Pferdes, auch die verborgenen. Sie kostet 120 Münzen und gilt für immer.", "MutedLabel", 580))
	var row := _row(8)
	for g: Array in [["best", "Stärkstes Paar", "zap"], ["rare", "Seltenstes Paar", "sparkles"]]:
		row.add_child(_button(g[1], g[2], "", func() -> void:
			_close(box)
			suggest(g[0])))
	body.add_child(row)
	var col := _col(8)
	for h: Dictionary in Game.mine():
		var r := _row(12)
		r.custom_minimum_size.x = 580
		r.add_child(Widgets.Swatch.new(Genetics.look_of(h.genes), 42))
		var words := _col(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label(h.name))
		words.add_child(_label(subtitle(h), "MutedLabel"))
		r.add_child(words)
		var known: bool = Game.tested.has(h.id)
		var b := _button("Ansehen" if known else "Analyse · 120", "dna", "" if known else "accent", func() -> void:
			if not Game.tested.has(h.id):
				if not Game.pay(120):
					return
				Game.tested[h.id] = Game.day
				Sfx.play("magic")
				Game.tick_goal("lab")
				Game.save()
			_close(box)
			report(h))
		b.disabled = not known and Game.coins < 120
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(b)
		col.add_child(r)
	body.add_child(_scroll(col, 360))
	var bye := func() -> void: _close(box)
	body.add_child(_button("Schließen", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


func report(h: Dictionary) -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label("Genanalyse von " + h.name, "HeaderMedium"))
	var cols := _row(24)
	var left := _col(3)
	left.add_child(_label("Aussehen und Anlagen", "HeaderSmall"))
	for g: String in GENES:
		var pair: Array = h.genes.get(g, [0, 0])
		var n: int = pair[0] + pair[1]
		var r := _row(6)
		for k in 2:
			var dot := _icon("circle" if pair[k] == 0 else "circle-dot", WasdUi.color("muted") if pair[k] == 0 else WasdUi.color("accent"), 18)
			r.add_child(dot)
		var name_ := _label(GENES[g][0])
		name_.custom_minimum_size.x = 104
		r.add_child(name_)
		var hidden: bool = n == 1 and not GENES[g][2] or (g == "F" and n > 0 and pair != [1, 1]) or (g in ["A", "Z"] and n > 0 and h.genes.E[0] + h.genes.E[1] == 0)
		r.add_child(_label("nicht vorhanden" if n == 0 else ("schlummert verdeckt" if hidden else ("reinerbig" if n == 2 else "sichtbar")), "GoodLabel" if hidden else "MutedLabel"))
		r.tooltip_text = GENES[g][1]
		left.add_child(r)
	cols.add_child(left)
	var right := _col(5)
	right.add_child(_label("Das gibt %s weiter" % h.name, "HeaderSmall"))
	for s in Genetics.STATS:
		var r := _row(8)
		var nm := _label(Genetics.STAT_NAMES[s])
		nm.custom_minimum_size.x = 138
		r.add_child(nm)
		var q: Array = h.q[s]
		r.add_child(_label("%d oder %d" % [roundi(q[0]), roundi(q[1])], "GoodLabel" if maxf(q[0], q[1]) >= 80.0 else "MutedLabel"))
		right.add_child(r)
	right.add_child(_label("Jedes Fohlen erbt von jedem Elternteil zufällig einen der beiden Werte.", "MutedLabel", 290))
	cols.add_child(right)
	body.add_child(cols)
	var back := func() -> void:
		_close(box)
		lab()
	body.add_child(_button("Zurück", "", "accent", back))
	box.add_child(body)
	_open(box, back)


## The three best pairs of the stable for a goal.
func suggest(goal: String) -> void:
	var sires := Game.mine().filter(func(h: Dictionary) -> bool: return Game.grown(h) and h.sex == "m")
	var dams := Game.mine().filter(func(h: Dictionary) -> bool: return Game.grown(h) and h.sex == "w")
	if sires.is_empty() or dams.is_empty():
		world.notice("Für einen Vorschlag braucht das Labor mindestens eine Stute und einen Hengst in deinem Stall.", "Zuchtbuch")
		return
	var all: Array = []
	for i in mini(sires.size(), 12):
		for j in mini(dams.size(), 12):
			var kin := Genetics.kinship(sires[i].id, dams[j].id, Game.horses)
			var worth := 0.0
			var rare := 0.0
			for k in 24:
				var f := Genetics.cross(sires[i], dams[j])
				f["inbred"] = kin
				worth += Genetics.breeding_value(f) / 24.0
				rare += Genetics.look_of(f.genes).points / 24.0
			all.append([worth - kin * 30.0 if goal == "best" else rare - kin * 4.0, i, j, worth, rare, kin])
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label("Vorschläge des Labors", "HeaderMedium"))
	for a: Array in all.slice(0, 3):
		var c := PanelContainer.new()
		c.theme_type_variation = "CardPanel"
		var r := _row(12)
		r.custom_minimum_size.x = 560
		c.add_child(r)
		r.add_child(Widgets.Swatch.new(Genetics.look_of(sires[a[1]].genes), 40))
		r.add_child(Widgets.Swatch.new(Genetics.look_of(dams[a[2]].genes), 40))
		var words := _col(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label("%s und %s" % [sires[a[1]].name, dams[a[2]].name]))
		words.add_child(_label("Zuchtwert um %d · Seltenheit %s%s" % [roundi(a[3]), ("%.1f" % a[4]).replace(".", ","), " · verwandt" if a[5] > 0.0 else ""], "WarnLabel" if a[5] > 0.0 else "MutedLabel"))
		r.add_child(words)
		r.add_child(_button("Zuchtbuch", "heart", "accent", func() -> void:
			_close(box)
			breeding_book(a[1], a[2])))
		body.add_child(c)
	var back := func() -> void:
		_close(box)
		lab()
	body.add_child(_button("Zurück", "", "quiet", back))
	box.add_child(body)
	_open(box, back)


# --- hall, records, achievements, colours -------------------------------------------------

func hall(tab: String) -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	body.custom_minimum_size.x = 820
	body.add_child(_label("Trophäenhalle" if Game.has_built("trophy") else "Dein Buch", "HeaderMedium"))
	var tabs := _row(8)
	for t: Array in [["champions", "Champions", "crown"], ["records", "Rekorde", "trophy"], ["badges", "Erfolge", "award"], ["colors", "Farben-Lexikon", "layers"]]:
		var b := _button(t[1], t[2], "accent" if t[0] == tab else "", func() -> void:
			_close(box)
			hall(t[0]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
	body.add_child(tabs)
	match tab:
		"champions": body.add_child(_champions())
		"records": body.add_child(_records())
		"badges": body.add_child(_badges())
		"colors": body.add_child(_colors())
	var bye := func() -> void: _close(box)
	body.add_child(_button("Schließen", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


func _champions() -> Control:
	var col := _col(10)
	var line := _row(8)
	line.add_child(_label("Name deiner Blutlinie"))
	var edit := LineEdit.new()
	edit.text = Game.bloodline
	edit.max_length = 18
	edit.custom_minimum_size.x = 240
	edit.text_changed.connect(func(t: String) -> void:
		if t.strip_edges() != "":
			Game.bloodline = t.strip_edges())
	line.add_child(edit)
	col.add_child(line)
	if Game.champions.is_empty():
		col.add_child(_label("Noch ist die Wand leer. Hierher kommt, wer drei Wettbewerbe gewinnt, und jedes Pferd, das mit drei Siegen auf die Seniorenweide wechselt.", "MutedLabel", 700))
		return col
	var g := _grid(4, 10)
	for c: Dictionary in Game.champions.slice(-12):
		var p := PanelContainer.new()
		p.theme_type_variation = "CardPanel"
		var v := _col(3)
		p.add_child(v)
		var pic := Widgets.Portrait.new(Vector2(180, 124))
		v.add_child(pic)
		if c.has("kind"):
			pic.show_critter(c.kind, Critters.look_of(c.kind, c.genes), true, c.seed)
		else:
			pic.show_horse({"genes": c.genes, "seed": c.seed, "born": -99, "needs": {"clean": 100.0}})
		v.add_child(_label(c.name, "HeaderSmall"))
		v.add_child(_label(c.note, "MutedLabel", 180))
		g.add_child(p)
	col.add_child(_scroll(g, 330))
	return col


func _records() -> Control:
	var col := _col(6)
	var add := func(icon: String, title: String, value: String) -> void:
		var r := _row(10)
		r.custom_minimum_size.x = 760
		r.add_child(_icon(icon, Color("e0a02c"), 26))
		var l := _label(title)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(l)
		r.add_child(_label(value, "HeaderSmall"))
		col.add_child(r)
	if Game.lead.has("value"):
		add.call("dna", "Höchster Zuchtwert eines eigenen Fohlens", "%s · %d" % [Game.lead.value.name, Game.lead.value.n])
	if Game.lead.has("gen"):
		add.call("users-round", "Längste Blutlinie", "%s · Generation %d" % [Game.lead.gen.name, Game.lead.gen.n])
	add.call("heart", "Geborene Fohlen", str(Game.foals_born))
	add.call("medal", "Medaillen", "%d Gold · %d Silber · %d Bronze" % [Game.medals.Gold, Game.medals.Silber, Game.medals.Bronze])
	for d: String in Game.DISCIPLINES:
		var best := ""
		if Game.bests.has(d):
			best = " · " + ("%.1f s" % Game.bests[d]).replace(".", ",")
		add.call("trophy", Game.DISCIPLINES[d], "%sliga%s" % [Game.METALS[Game.tier(d)], best])
	for id: String in Game.records:
		add.call("timer", Game.race(id).name, ("%.1f s" % Game.records[id]).replace(".", ","))
	for f: String in Game.fish_book:
		add.call("fish", "Größter Fang: " + Critters.item_name(f), "%d cm" % Game.fish_book[f])
	return _scroll(col, 390)


func _badges() -> Control:
	var g := _grid(2, 8)
	for id: String in Badges.LIST:
		var b: Array = Badges.LIST[id]
		var has: bool = Game.badges.has(id)
		var p := PanelContainer.new()
		p.theme_type_variation = "CardPanel"
		var r := _row(10)
		r.custom_minimum_size.x = 376
		p.add_child(r)
		r.add_child(_icon(b[2], Color("e0902c") if has else WasdUi.color("muted"), 30))
		var words := _col(-1)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label(b[0]))
		words.add_child(_label(b[1], "MutedLabel", 270))
		r.add_child(words)
		r.add_child(_label("Geschafft" if has else "%d / %d" % [mini(Badges.now(id), Badges.need(id)), Badges.need(id)], "GoodLabel" if has else "Caption"))
		g.add_child(p)
	var col := _col(6)
	col.add_child(_label("%d von %d Erfolgen" % [Game.badges.size(), Badges.LIST.size()], "MutedLabel"))
	col.add_child(_scroll(g, 370))
	return col


func _colors() -> Control:
	var g := _grid(3, 8)
	var known := 0
	var all := 0
	for kind: String in Critters.KINDS:
		var k: Dictionary = Critters.KINDS[kind]
		var have: Dictionary = Game.colors.get(kind, {})
		var p := PanelContainer.new()
		p.theme_type_variation = "CardPanel"
		var v := _col(4)
		v.custom_minimum_size.x = 246
		p.add_child(v)
		v.add_child(_label(k.name, "HeaderSmall"))
		var r := _row(6)
		for i in k.colors.size():
			all += 1
			known += int(have.has(i))
			var dot := Dot.new(Color(k.colors[i][1]) if have.has(i) else Color(0.5, 0.5, 0.5, 0.18))
			dot.disabled = true
			dot.focus_mode = Control.FOCUS_NONE
			dot.tooltip_text = k.colors[i][0] if have.has(i) else "Noch nicht entdeckt"
			r.add_child(dot)
		v.add_child(r)
		g.add_child(p)
	var col := _col(6)
	col.add_child(_label("%d von %d Farben entdeckt. Seltene Farben entstehen, wenn beide Eltern sie verdeckt tragen." % [known, all], "MutedLabel"))
	col.add_child(_scroll(g, 370))
	return col