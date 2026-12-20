class_name RealmMenus
extends FarmMenus
## Menus of the wide world: gates, map, Hanna's seeds, the stud farm with its auctions, letters.

var realm: Realm


func letter(title: String, text: String) -> void:
	var box := PanelContainer.new()
	var body := _col(14)
	var done := Chosen.new()
	body.add_child(done)
	body.add_child(_label(title, "HeaderMedium"))
	body.add_child(_label(text, "", 480))
	body.add_child(_button("Schließen", "check", "accent", func() -> void: done.done.emit()))
	box.add_child(body)
	_open(box, func() -> void: done.done.emit())
	await done.done
	_close(box)


## What a region asks for before its gate opens.
func gate(id: String) -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	body.custom_minimum_size.x = 420
	body.add_child(_label(Land.AREAS[id].name if id != "island" else "Das alte Boot", "HeaderMedium"))
	body.add_child(_label({"sunny": "Das Tor klemmt. Mit etwas Holz und Farbe geht es wieder auf. Dahinter liegen Blumenfelder und wilde Pferde.",
		"lake": "Die Straße zum See ist zugewachsen. Das Dorf räumt sie frei, wenn du hilfst.", "silver": "Der Pass ist gesperrt. Gregor lässt nur Leute hinauf, die sich mit Tieren auskennen.",
		"frost": "Dahinter liegt ewiger Schnee. Eira braucht Geld für sichere Wege.", "arena": "Nur wer ein Rennen gewonnen hat, darf in die Königliche Arena.",
		"ranch": "Gräfin Leonore empfängt nur Züchter mit eigenen Fohlen.", "island": "Das Boot deines Großvaters leckt. Marlin repariert es, wenn du Holz und Geld bringst."}[id], "", 420))
	var ok := true
	for s: Array in Game.area_steps(id):
		var row := _row(8)
		row.add_child(_icon("circle-check" if s[1] else "circle", WasdUi.color("good") if s[1] else WasdUi.color("muted"), 22))
		row.add_child(_label(s[0]))
		body.add_child(row)
		ok = ok and s[1]
	var row := _row()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(_button("Später", "", "quiet", func() -> void: _close(box)))
	var go := _button("Reparieren" if id == "island" else "Öffnen", "lock-open", "accent", func() -> void:
		if Game.open_area(id):
			_close(box)
			realm.opened(id))
	go.disabled = not ok
	row.add_child(go)
	body.add_child(row)
	box.add_child(body)
	_open(box, func() -> void: _close(box))


# --- map ------------------------------------------------------------------------

func map() -> void:
	var box := PanelContainer.new()
	var body := _col(8)
	var head := _row(12)
	var title := _label("Karte", "HeaderMedium")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head.add_child(_label("Wähl einen offenen Ort, um dorthin zu reisen.", "MutedLabel"))
	body.add_child(head)
	var view := MapView.new()
	view.me = Vector2(world.player.position.x, world.player.position.z)
	view.go.connect(func(id: String) -> void:
		_close(box)
		realm.travel(id))
	var mid := CenterContainer.new()
	mid.add_child(view)
	body.add_child(mid)
	body.add_child(_button("Schließen", "", "quiet", func() -> void: _close(box)))
	box.add_child(body)
	Sfx.play("paper")
	_open(box, func() -> void: _close(box))


## The land from above, with a pin for each place.
class MapView:
	extends Control
	signal go(id: String)
	const X := -80.0
	const Z := -258.0
	const W := 376.0
	const H := 446.0
	const SCALE := 1.2
	const SPOTS := {"valley": Vector2(-38, -8), "village": Vector2(40, 18), "sunny": Vector2(-14, 106), "lake": Vector2(118, 72), "island": Vector2(118, 119), "silver": Vector2(104, -195), "frost": Vector2(-21, -195), "arena": Vector2(233, -92), "ranch": Vector2(233, 6)}
	static var _picture: ImageTexture
	var me := Vector2.ZERO

	func _init() -> void:
		custom_minimum_size = Vector2(W, H) * SCALE
		if _picture == null:
			_picture = _paint()

	func at(p: Vector2) -> Vector2:
		return (p - Vector2(X, Z)) * SCALE

	func _ready() -> void:
		for id: String in Land.AREAS:
			var open := Game.area_open(id)
			var b: Button = WasdUi.button(("Mein Hof" if id == "valley" else Land.AREAS[id].name), "" if open else "lock", "" if open else "quiet")
			b.add_theme_font_size_override("font_size", 14)
			b.disabled = not open
			b.tooltip_text = "" if open else Land.AREAS[id].name + " ist noch verschlossen"
			b.pressed.connect(func() -> void: go.emit(id))
			add_child(b)
			b.reset_size()
			b.position = (at(SPOTS[id]) - b.size * 0.5).clamp(Vector2(4, 4), custom_minimum_size - b.size - Vector2(4, 4))

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_texture_rect(_picture, r, false)
		draw_rect(r, Color("8a6a48"), false, 3.0)
		for id: String in Land.AREAS:
			if not Game.area_open(id) and id != "island":
				var a: Rect2 = Land.AREAS[id].rect
				draw_rect(Rect2(at(a.position), a.size * SCALE), Color(0.93, 0.9, 0.82, 0.62))
		var m := at(me)
		draw_circle(m, 8.0, Color.WHITE, true, -1.0, true)
		draw_circle(m, 5.5, WasdUi.color("accent"), true, -1.0, true)

	static func _paint() -> ImageTexture:
		var img := Image.create(int(W / 2), int(H / 2), false, Image.FORMAT_RGB8)
		for j in img.get_height():
			for i in img.get_width():
				var x := X + i * 2.0 + 1.0
				var z := Z + j * 2.0 + 1.0
				var y := Land.ground(x, z)
				var c := Color("7cc24a")
				if z < -146.0 and x < 28.0: c = Color("eef6fb")
				elif z < -142.0 and x > 30.0: c = Color("a9aebb")
				elif z > 54.0 and x < 56.0: c = Color("c2cf4a")
				elif x > 178.0: c = Color("8fcf68")
				if Vector2(x, z).distance_to(Land.LAKE) < 47.5: c = Color("f3dfa4")
				if Land.WOOD.grow(3.0).has_point(Vector2(x, z)): c = Color("3f8f4a")
				if Land.outside(x, z) > 0.0: c = c.darkened(0.22)
				var worn := Land.worn(x, z)
				c = c.lerp(Color("e2bd84"), clampf(worn.r + worn.g, 0.0, 1.0) * 0.9)
				if y < Land.WATER: c = Color("4fc3dd")
				if Vector2(x, z).distance_to(Land.ICE) < Land.ICE_R: c = Color("a9def2")
				var slope := Land.ground(x + 2.0, z) - y + Land.ground(x, z + 2.0) - y
				img.set_pixel(i, j, c.lightened(clampf(-slope * 0.12, 0.0, 0.2)).darkened(clampf(slope * 0.12, 0.0, 0.25)))
		return ImageTexture.create_from_image(img)


# --- Hanna ------------------------------------------------------------------------

func seeds() -> void:
	var p := WasdUi.panel("Hannas Feldladen")
	var goods := [["seed_wheat", 5, 45], ["seed_sunflower", 3, 54], ["seed_strawberry", 3, 75], ["seed_pumpkin", 3, 105], ["honey", 1, 60], ["hay", 10, 50]]
	var fill := func() -> void:
		p.text("Du hast %d Münzen." % Game.coins, "purse")
		for g: Array in goods:
			p.item(g[0], "%s, %d Stück  (du hast %d)" % [item_name(g[0]), g[1], Game.count(g[0])], g[2], "sprout" if (g[0] as String).begins_with("seed_") else Critters.ITEMS[g[0]][1]).disabled = Game.coins < g[2]
	fill.call()
	p.button("close", "Auf Wiedersehen", "quiet")
	p.back = "close"
	world.menu_opened()
	WasdUi.open(p)
	while true:
		var id: String = await p.pressed
		if id == "close":
			break
		for g: Array in goods:
			if g[0] == id and Game.pay(g[2]):
				Game.add_item(id, g[1])
				Sfx.play("coins")
				WasdUi.toast("+%d %s, noch %d Münzen" % [g[1], item_name(id), Game.coins], {"icon": "coins"})
		fill.call()
	WasdUi.close(p)
	world.menu_closed()
	Game.save()


# --- the stud farm -----------------------------------------------------------------

func ranch() -> void:
	var p := WasdUi.panel("Großes Gestüt")
	p.item("auction", "Auktion besuchen", "", "megaphone")
	p.item("stud", "Deckhengste anbieten", "%d im Dienst" % Game.stud.size(), "hand-coins")
	p.item("senior", "Seniorenweide", "%d Pferde" % seniors().size(), "heart")
	p.item("birds", "Pfauen ansehen", "", "feather")
	p.button("close", "Auf Wiedersehen", "quiet")
	p.back = "close"
	world.menu_opened()
	WasdUi.open(p)
	var id: String = await p.pressed
	WasdUi.close(p)
	world.menu_closed()
	match id:
		"auction": auction()
		"stud": stud()
		"senior": senior()
		"birds": greta("ranch", "Pfauen des Gestüts")


func seniors() -> Array:
	return Game.horses.values().filter(func(h: Dictionary) -> bool: return h.owner == "senior")


## Horses that have done enough live here: no room in the stable, always well, always to visit.
func senior() -> void:
	var fit := Game.mine().filter(func(h: Dictionary) -> bool: return Game.grown(h) and h.preg.is_empty())
	if fit.size() < 2 and seniors().is_empty():
		world.notice("Auf der Seniorenweide leben Pferde, die genug geleistet haben. Dein einziges Pferd braucht dich aber noch.", "Leonore")
		return
	var all := seniors() + (fit if fit.size() > 1 else [])
	horse_list("Seniorenweide", all, func(h: Dictionary) -> void:
		if h.owner == "senior":
			h.owner = "me" if Game.room_left() > 0 else "senior"
			WasdUi.toast("%s kommt zurück in deinen Stall." % h.name if h.owner == "me" else "Dein Stall ist voll.", {"icon": "house"})
		else:
			h.owner = "senior"
			Game.stud.erase(h.id)
			Game.stat("senior")
			honor(h)
			WasdUi.banner(h.name, "genießt ab heute die Seniorenweide")
			Sfx.play("neigh")
		Game.horses_changed.emit()
		Game.save(), ranch, func(h: Dictionary) -> String:
			return "Lebt auf der Seniorenweide · %d Siege" % h.wins if h.owner == "senior" else "Dein Hof · %d Rennen, %d Siege · in den Ruhestand" % [h.races, h.wins], "Wechseln")


## Famous horses get a place in the hall of champions.
static func honor(h: Dictionary) -> void:
	if h.wins < 3 or Game.champions.any(func(c: Dictionary) -> bool: return c.id == h.id):
		return
	Game.champions.append({"id": h.id, "name": h.name, "day": Game.day, "genes": h.genes, "seed": h.seed, "note": "%d Siege in %d Rennen, Zuchtwert %d" % [h.wins, h.races, Genetics.breeding_value(h)]})


func stud() -> void:
	var boys := Game.mine().filter(func(h: Dictionary) -> bool: return h.sex == "m" and Game.grown(h) and Game.stud_fee(h) > 0)
	if boys.is_empty():
		world.notice("Für das Deckgeld brauchst du einen erwachsenen Hengst mit einem Zuchtwert über 55. Siege machen ihn noch begehrter.", "Leonore")
		return
	horse_list("Deckhengste", boys, func(h: Dictionary) -> void:
		if h.id in Game.stud:
			Game.stud.erase(h.id)
		elif Game.stud.size() < 3:
			Game.stud.append(h.id)
			Sfx.play("coins")
		else:
			WasdUi.toast("Drei Hengste im Dienst sind genug.", {"icon": "info"})
		Game.save()
		stud(), ranch, func(h: Dictionary) -> String:
			return "%s · %d Münzen am Tag" % ["Im Dienst" if h.id in Game.stud else "Frei", Game.stud_fee(h)], "Wechseln")


# --- auctions ------------------------------------------------------------------------

const BIDDERS := ["Baron Hubertus", "Lady Seraphine", "Herr Nottebohm", "Madame Olive", "Konsul Petersen"]


func _lots() -> Array:
	if Game.auction.is_empty() or Game.day - Game.auction.day >= 2:
		for l: Dictionary in Game.auction.get("lots", []):
			if Game.horses.has(l.id) and Game.horses[l.id].owner == "auction":
				Game.horses.erase(l.id)
		var lots: Array = []
		for q: float in [68.0, 75.0, 82.0]:
			var b := Genetics.roll_wild(q, 8.0)
			if q > 80.0:
				for g: String in ["C", "Z", "X", "R"]:
					if randf() < 0.4:
						b.genes[g] = [1, 1]
			var h := Game.make_horse(b, "w" if randf() < 0.5 else "m", "auction")
			lots.append({"id": h.id, "done": false})
		Game.auction = {"day": Game.day, "lots": lots}
	return Game.auction.lots.filter(func(l: Dictionary) -> bool: return not l.done and Game.horses.has(l.id))


func auction() -> void:
	var lots := _lots()
	var list: Array = lots.map(func(l: Dictionary) -> Dictionary: return Game.horses[l.id])
	if list.is_empty():
		world.notice("Heute ist alles versteigert. In zwei Tagen kommen neue Pferde unter den Hammer.", "Leonore")
		return
	horse_list("Auktion · drei Pferde unter dem Hammer", list, func(h: Dictionary) -> void: _bid(h), ranch, func(h: Dictionary) -> String:
		return "%s · %s · Zuchtwert %d · ab %d Münzen" % [Genetics.look_of(h.genes).title, sex_name(h), Genetics.breeding_value(h), roundi(Game.price(h) * 0.5 / 50.0) * 50])


## Bidding against guests: each has a limit of their own.
func _bid(h: Dictionary) -> void:
	var worth := Game.price(h)
	var price := roundi(worth * 0.5 / 50.0) * 50
	var step := maxi(roundi(worth * 0.06 / 10.0) * 10, 20)
	var guests := {}
	for k in 3:
		guests[BIDDERS[(h.id + k) % BIDDERS.size()]] = worth * randf_range(0.6, 1.15)
	var leader := [""]
	var bid := [price]
	var over := [false]
	var box := PanelContainer.new()
	var body := _col(10)
	var cols := _row(24)
	var pic := Widgets.Portrait.new(Vector2(330, 240))
	cols.add_child(pic)
	pic.show_horse(h)
	var right := _col(8)
	right.add_child(_label(h.name, "HeaderLarge"))
	right.add_child(_label(subtitle(h), "MutedLabel"))
	right.add_child(_rarity(Genetics.look_of(h.genes)))
	right.add_child(_talents(h, 130.0))
	cols.add_child(right)
	body.add_child(cols)
	var now := _label("", "HeaderMedium")
	var say := _label("Die Auktionatorin hebt den Hammer. Wer bietet?", "", 560)
	body.add_child(now)
	body.add_child(say)
	var row := _row()
	row.alignment = BoxContainer.ALIGNMENT_END
	var out := _button("Aussteigen", "", "quiet", func() -> void: pass)
	var go := _button("", "hand", "accent", func() -> void: pass)
	row.add_child(out)
	row.add_child(go)
	body.add_child(row)
	var show := func() -> void:
		now.text = "Gebot: %d Münzen%s" % [bid[0], " · " + leader[0] if leader[0] != "" else ""]
		go.text = "%d bieten" % (bid[0] + step)
		go.disabled = over[0] or leader[0] == "Du" or Game.coins < bid[0] + step or Game.room_left() <= 0
	show.call()
	if Game.room_left() <= 0:
		say.text = "Dein Stall ist voll. Bau ihn aus, bevor du mitbietest."
	var leave := func() -> void:
		over[0] = true
		_close(box)
	out.pressed.connect(leave)
	go.pressed.connect(func() -> void:
		bid[0] += step
		leader[0] = "Du"
		say.text = "Du bietest %d Münzen." % bid[0]
		Sfx.play("coins", -8.0)
		show.call()
		await get_tree().create_timer(randf_range(0.8, 1.6)).timeout
		if over[0]:
			return
		var rival := ""
		for g: String in guests:
			if guests[g] >= bid[0] + step and rival == "":
				rival = g
		if rival != "":
			bid[0] += step
			leader[0] = rival
			say.text = "%s hebt die Hand: %d Münzen!" % [rival, bid[0]]
			guests[rival] -= randf_range(0.0, worth * 0.04)
			Sfx.play("paper", -6.0)
			show.call()
			return
		for w: String in ["Zum Ersten …", "Zum Zweiten …"]:
			say.text = w
			Sfx.play("miss", -4.0)
			await get_tree().create_timer(0.7).timeout
			if over[0]:
				return
		over[0] = true
		if not Game.pay(bid[0]):
			_close(box)
			return
		h.owner = "me"
		for l: Dictionary in Game.auction.lots:
			if l.id == h.id:
				l.done = true
		Game.stat("auctions")
		_close(box)
		Sfx.play("cheer")
		Sfx.play("neigh")
		WasdUi.banner("Verkauft an dich!", "%s für %d Münzen" % [h.name, bid[0]])
		Game.horses_changed.emit()
		Game.save())
	box.add_child(body)
	_open(box, leave)
