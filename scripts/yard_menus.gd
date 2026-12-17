class_name YardMenus
extends HallMenus
## Menus of the farm the player builds: what can be built, workshops, farm shop, greenhouse.

var yard: Yard


# --- what can be built ---------------------------------------------------------------

const TABS := [["work", "Gebäude", "house"], ["animal", "Nützliches", "wrench"], ["deco", "Dekoration", "flower"]]


func catalog(tab: String) -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	var head := _row(10)
	var title := _label("Bauen", "HeaderMedium")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head.add_child(_icon("coins", Color("e0a02c"), 24))
	head.add_child(_label(str(Game.coins), "HeaderSmall"))
	head.add_child(_icon("tree-deciduous", Color("8a5f3f"), 24))
	head.add_child(_label(str(Game.count("wood")), "HeaderSmall"))
	body.add_child(head)
	var tabs := _row(8)
	for t: Array in TABS:
		var b := _button(t[1], t[2], "accent" if t[0] == tab else "", func() -> void:
			_close(box)
			catalog(t[0]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
	body.add_child(tabs)
	var g := _grid(4, 10)
	for id: String in Craft.BUILDS:
		var b: Array = Craft.BUILDS[id]
		if b[1] != tab:
			continue
		var c := PanelContainer.new()
		c.theme_type_variation = "CardPanel"
		var v := _col(3)
		v.custom_minimum_size.x = 196
		var pic := TextureRect.new()
		pic.custom_minimum_size = Vector2(196, 104)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		v.add_child(pic)
		Thumbs.fill(self, id, pic)
		v.add_child(_label(b[0], "HeaderSmall"))
		if b[6] != "":
			var t := _label(b[6], "MutedLabel", 196)
			t.size_flags_vertical = Control.SIZE_EXPAND_FILL
			v.add_child(t)
		var full: bool = Game.built_count(id) >= Yard.most(id)
		var go := _button("Steht schon" if full else ("%d" % b[2] + (" · %d Holz" % b[3] if b[3] > 0 else "")), "check" if full else "coins", "", func() -> void:
			_close(box)
			yard.begin(id))
		go.disabled = full or Game.coins < b[2] or Game.count("wood") < b[3]
		v.add_child(go)
		c.add_child(v)
		g.add_child(c)
	body.add_child(_scroll(g, 420))
	var row := _row(8)
	var edit := _button("Umstellen oder abbauen", "move", "", func() -> void:
		_close(box)
		yard.begin_pick())
	edit.disabled = Game.built.is_empty()
	row.add_child(edit)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(gap)
	var done := func() -> void:
		_close(box)
		if world._mode == "build":
			yard.leave()
	row.add_child(_button("Fertig", "check", "accent", done))
	body.add_child(row)
	box.add_child(body)
	_open(box, done)


## Small pictures of the buildings, made one after another and kept.
class Thumbs:
	static var _made := {}
	static var _wait: Array = []
	static var _busy := false

	static func fill(host: Node, id: String, pic: TextureRect) -> void:
		if _made.has(id):
			pic.texture = _made[id]
			return
		_wait.append([id, pic])
		if not _busy:
			_work(host)

	static func _work(host: Node) -> void:
		_busy = true
		var vp := SubViewport.new()
		vp.own_world_3d = true
		vp.transparent_bg = true
		vp.msaa_3d = Viewport.MSAA_4X
		vp.size = Vector2i(300, 160)
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		host.add_child(vp)
		var env := WorldEnvironment.new()
		env.environment = Environment.new()
		env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.environment.ambient_light_color = Color("dfe8f2")
		env.environment.ambient_light_energy = 0.8
		vp.add_child(env)
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-45, 35, 0)
		sun.light_energy = 1.0
		vp.add_child(sun)
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		vp.add_child(cam)
		while not _wait.is_empty():
			var job: Array = _wait.pop_front()
			if not _made.has(job[0]):
				var n := (load("res://models/%s.glb" % job[0]) as PackedScene).instantiate() as Node3D
				vp.add_child(n)
				var box := AABB()
				for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
					var b := m.global_transform * m.mesh.get_aabb()
					box = b if box.size == Vector3.ZERO else box.merge(b)
				n.rotation.y = -0.5
				var c := box.get_center()
				cam.size = maxf(box.size.y * 1.15 + maxf(box.size.x, box.size.z) * 0.35, maxf(box.size.x, box.size.z) * 0.78)
				cam.position = Vector3(0, c.y + 8.0, 20.0)
				cam.basis = Basis.looking_at(Vector3(0, -8.0, -20.0))
				for k in 3:
					await host.get_tree().process_frame
				await RenderingServer.frame_post_draw
				_made[job[0]] = ImageTexture.create_from_image(vp.get_texture().get_image())
				n.free()
			if is_instance_valid(job[1]):
				(job[1] as TextureRect).texture = _made[job[0]]
		vp.queue_free()
		_busy = false


# --- using a building ------------------------------------------------------------------

func use(id: String) -> void:
	match id:
		"farmshop": wares()
		"greenhouse": green()
		"lab": lab()
		"trophy": hall("champions")
		_: works(id)


func _hours(h: float) -> String:
	return "%d Min." % maxi(roundi(h * 60.0 / 10.0) * 10, 10) if h < 1.0 else ("1 Stunde" if roundi(h) == 1 else "%d Stunden" % roundi(h))


func works(id: String) -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	body.custom_minimum_size.x = 560
	body.add_child(_label(Craft.title(id), "HeaderMedium"))
	var again := func() -> void:
		_close(box)
		works(id)
	var job: Dictionary = Game.works.get(id, {})
	if not job.is_empty():
		var row := _row(12)
		row.add_child(item_icon(job.what, 34))
		var words := _col(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(_label("%d × %s" % [job.n, item_name(job.what)]))
		var left: float = job.ready - Game.now_hours()
		words.add_child(_label("Fertig!" if left <= 0.0 else "Fertig in %s. Über Nacht geht es schneller vorbei." % _hours(left), "GoodLabel" if left <= 0.0 else "MutedLabel"))
		row.add_child(words)
		if left <= 0.0:
			row.add_child(_button("Abholen", "check", "accent", func() -> void:
				Game.works.erase(id)
				Game.add_item(job.what, job.n)
				Game.stat("crafted", job.n)
				Game.stat("made_" + id)
				Game.tick_goal("craft")
				Sfx.play("magic", -4.0)
				WasdUi.toast("+%d %s" % [job.n, item_name(job.what)], {"icon": Critters.ITEMS[job.what][1], "tone": "good"})
				Game.save()
				again.call()))
		body.add_child(row)
	else:
		for r: Array in Craft.RECIPES.get(id, []):
			var c := PanelContainer.new()
			c.theme_type_variation = "CardPanel"
			var row := _row(10)
			c.add_child(row)
			row.add_child(item_icon(r[0], 34))
			var words := _col(-1)
			words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			words.add_child(_label("%s · Wert %d" % [item_name(r[0]), Critters.ITEMS[r[0]][2]]))
			var need: Array[String] = []
			for x: String in r[1]:
				need.append("%d %s (%d da)" % [r[1][x], item_name(x), Game.count(x)])
			words.add_child(_label(", ".join(need) + " · " + _hours(r[2]), "MutedLabel"))
			row.add_child(words)
			var top := 0
			while top < 10 and Craft.can(r[1], top + 1):
				top += 1
			for n: int in ([1, top] if top > 1 else [1]):
				var b := _button("1" if n == 1 else "Alle (%d)" % n, "", "accent" if n > 1 else "", func() -> void:
					if Craft.can(r[1], n):
						Craft.use(r[1], n)
						Game.works[id] = {"what": r[0], "n": n, "ready": Game.now_hours() + r[2] * (1.0 + 0.15 * (n - 1))}
						Sfx.play("build" if id == "workshop" else "pick")
						Game.save()
						again.call())
				b.disabled = top < 1
				row.add_child(b)
			body.add_child(c)
	if id == "workshop":
		body.add_child(HSeparator.new())
		body.add_child(_label("Helfer für deinen Hof", "HeaderSmall"))
		var col := _col(8)
		for h: String in Craft.HELPERS:
			var a: Array = Craft.HELPERS[h]
			var row := _row(10)
			row.add_child(_icon(a[2], Color("5a8fb0"), 30))
			var words := _col(-1)
			words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			words.add_child(_label(a[0]))
			words.add_child(_label(a[1], "MutedLabel", 300))
			row.add_child(words)
			if Game.helpers.has(h):
				row.add_child(_label("Im Einsatz", "GoodLabel"))
			else:
				var side := _col(2)
				var b := _button(str(a[3]), "coins", "", func() -> void:
					if Craft.can(a[4]) and Game.pay(a[3]):
						Craft.use(a[4])
						Game.helpers[h] = Game.day
						Sfx.play("build")
						WasdUi.banner(a[0], a[1])
						Game.save()
						again.call())
				b.disabled = Game.coins < a[3] or not Craft.can(a[4])
				side.add_child(b)
				side.add_child(_label(Craft.takes(a[4]), "Caption"))
				row.add_child(side)
			col.add_child(row)
		body.add_child(_scroll(col, 150))
	var bye := func() -> void: _close(box)
	body.add_child(_button("Schließen", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


const SHELF := 40


func wares() -> void:
	var box := PanelContainer.new()
	var body := _col(10)
	var sum := [0]
	body.add_child(_label("Hofladen", "HeaderMedium"))
	body.add_child(_label("Was im Regal liegt, verkauft sich jeden Morgen von selbst: bis zu zehn Sachen, ein Viertel teurer als bei Bruno.", "MutedLabel", 560))
	var fill := _label("")
	body.add_child(fill)
	var col := _col(6)
	col.custom_minimum_size.x = 560
	var updates: Array[Callable] = []
	var renew := func() -> void:
		sum[0] = 0
		for id: String in Game.wares:
			sum[0] += Game.wares[id]
		fill.text = "Im Regal: %d von %d" % [sum[0], SHELF]
		for u in updates:
			u.call()
	for id: String in Critters.ITEMS:
		if Game.count(id) <= 0 and Game.wares.get(id, 0) <= 0:
			continue
		var row := _line(id, "")
		var note := (row[1] as Label).get_parent().get_child(1) as Label
		var put := func(n: int) -> void:
			n = mini(n, mini(Game.count(id), SHELF - sum[0])) if n > 0 else maxi(n, -Game.wares.get(id, 0))
			if n != 0:
				Game.add_item(id, -n)
				Game.wares[id] = Game.wares.get(id, 0) + n
				if Game.wares[id] <= 0:
					Game.wares.erase(id)
				Sfx.play("pick")
			renew.call()
		var back := _button("", "minus", "quiet", put.bind(-1))
		var one := _button("", "plus", "", put.bind(1))
		var all := _button("Alle", "", "", put.bind(99))
		for b: Button in [back, one, all]:
			row[0].add_child(b)
		col.add_child(row[0])
		updates.append(func() -> void:
			row[1].text = "%s (%d)" % [item_name(id), Game.count(id)]
			note.text = "%d im Regal · %d Münzen das Stück" % [Game.wares.get(id, 0), roundi(Critters.ITEMS[id][2] * 1.25)]
			back.disabled = Game.wares.get(id, 0) <= 0
			one.disabled = Game.count(id) <= 0 or sum[0] >= SHELF
			all.disabled = one.disabled)
	renew.call()
	if updates.is_empty():
		col.add_child(_label("Noch hast du nichts, das du ins Regal legen könntest.", "MutedLabel"))
	body.add_child(_scroll(col, 390))
	var bye := func() -> void:
		_close(box)
		Game.save()
	body.add_child(_button("Schließen", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


func green() -> void:
	while Game.greens.size() < 6:
		Game.greens.append({"crop": "", "grown": 0.0})
	var box := PanelContainer.new()
	var body := _col(10)
	body.add_child(_label("Gewächshaus", "HeaderMedium"))
	body.add_child(_label("Hier wächst alles zu jeder Jahreszeit und gießt sich selbst.", "MutedLabel"))
	var again := func() -> void:
		_close(box)
		green()
	var g := _grid(3, 10)
	for i in 6:
		var p: Dictionary = Game.greens[i]
		var c := PanelContainer.new()
		c.theme_type_variation = "CardPanel"
		var v := _col(6)
		v.custom_minimum_size = Vector2(190, 120)
		c.add_child(v)
		if p.crop == "":
			v.add_child(_icon("sprout", WasdUi.color("muted"), 34))
			v.add_child(_label("Leeres Beet", "MutedLabel"))
			v.add_child(_button("Säen", "sprout", "", func() -> void:
				_close(box)
				_sow(i)))
		else:
			var days: float = Critters.CROPS[p.crop].days
			v.add_child(item_icon(p.crop, 34))
			v.add_child(_label(item_name(p.crop)))
			if p.grown >= days:
				v.add_child(_button("Ernten", "check", "accent", func() -> void:
					var got: Dictionary = Critters.CROPS[p.crop]
					var n: int = got.yield + int(randf() < 0.35)
					Game.add_item(p.crop, n)
					WasdUi.toast("+%d %s" % [n, item_name(p.crop)], {"icon": Critters.ITEMS[p.crop][1], "tone": "good"})
					Game.greens[i] = {"crop": p.crop, "grown": got.days - 2.0} if got.again else {"crop": "", "grown": 0.0}
					Sfx.play("pick")
					Game.save()
					again.call()))
			else:
				var t := ceili(days - p.grown)
				v.add_child(_label("Reif in %d %s" % [t, "Tag" if t == 1 else "Tagen"], "MutedLabel"))
		g.add_child(c)
	body.add_child(g)
	var bye := func() -> void: _close(box)
	body.add_child(_button("Schließen", "", "quiet", bye))
	box.add_child(body)
	_open(box, bye)


func _sow(i: int) -> void:
	var seeds: Array = Critters.CROPS.keys().filter(func(c: String) -> bool: return Game.count("seed_" + c) > 0)
	if seeds.is_empty():
		WasdUi.toast("Du hast keine Saat. Bruno und Hanna verkaufen welche.", {"icon": "sprout"})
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
		Game.add_item("seed_" + id, -1)
		Game.greens[i] = {"crop": id, "grown": 0.0}
		Game.tick_goal("plant")
		Sfx.play("dig")
		Game.save()
	green()