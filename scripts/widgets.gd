class_name Widgets
extends RefCounted
## Small controls of the game's menus, drawn in the colours of the interface.


## A horse on a turntable, in a world of its own.
class Portrait:
	extends SubViewportContainer
	var visual: HorseVisual
	var _turn := -0.75
	var _cam: Camera3D
	var critter: CritterVisual
	var person: Person

	func _init(px := Vector2(340, 250)) -> void:
		custom_minimum_size = px
		stretch = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var vp := SubViewport.new()
		vp.own_world_3d = true
		vp.msaa_3d = Viewport.MSAA_4X
		vp.size = Vector2i(px)
		add_child(vp)
		var env := WorldEnvironment.new()
		env.environment = Environment.new()
		env.environment.background_mode = Environment.BG_COLOR
		env.environment.background_color = Color("b9d8de")
		env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.environment.ambient_light_color = Color("cfe0ee")
		env.environment.ambient_light_energy = 0.75
		env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		vp.add_child(env)
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-42, 38, 0)
		sun.light_color = Color("fff0d8")
		sun.light_energy = 1.1
		sun.shadow_enabled = true
		sun.directional_shadow_max_distance = 12.0
		vp.add_child(sun)
		_cam = Camera3D.new()
		_cam.fov = 27.0
		vp.add_child(_cam)
		var ground := MeshInstance3D.new()
		var disc := CylinderMesh.new()
		disc.top_radius = 1.75
		disc.bottom_radius = 1.9
		disc.height = 0.14
		disc.radial_segments = 40
		disc.material = HorseVisual._paint(Color("8fb65c"), 1.0)
		ground.mesh = disc
		ground.position.y = -0.07
		vp.add_child(ground)
		visual = HorseVisual.new()
		vp.add_child(visual)

	func show_horse(h: Dictionary) -> void:
		var grown := Game.grown(h)
		visual.show_horse(h, grown)
		var k := 1.0 if grown else 0.62
		var far := maxf(1.0, 1.42 * custom_minimum_size.y / custom_minimum_size.x)
		_cam.position = Vector3(0, 1.17, 0) * k + Vector3(0, 0.55, 6.0) * k * far
		_cam.basis = Basis.looking_at(Vector3(0, -0.56, -6.0))

	func show_person(clothes: Dictionary) -> void:
		visual.visible = false
		if person == null:
			person = Person.new()
			visual.get_parent().add_child(person)
		person.dress(clothes)
		var far := maxf(1.0, 1.42 * custom_minimum_size.y / custom_minimum_size.x * 0.62)
		_cam.position = Vector3(0, 1.15, 4.5 * far)
		_cam.basis = Basis.looking_at(Vector3(0, -0.22, -4.5 * far))

	## Any other animal, as large in the picture as a horse.
	func show_critter(kind: String, look: Dictionary, grown := true, pattern_seed := 1.0) -> void:
		visual.visible = false
		if critter == null:
			critter = CritterVisual.new()
			visual.get_parent().add_child(critter)
		critter.show_kind(kind, look, grown, pattern_seed)
		var tall: float = Critters.TALL.get(kind, 1.0) * look.get("size", 1.0) * (1.0 if grown else 0.56)
		var far := maxf(1.0, 1.42 * custom_minimum_size.y / custom_minimum_size.x)
		_cam.position = Vector3(0, tall * 0.75, tall * 3.1 * far)
		_cam.basis = Basis.looking_at(Vector3(0, -tall * 0.28, -tall * 3.1 * far))
		_cam.near = 0.02
		if kind in ["butterfly", "fish", "parrot"]:
			critter.position.y = tall * (0.45 if kind != "parrot" else 0.2)
			critter.rotation.x = 0.5 if kind == "butterfly" else 0.0

	func _process(delta: float) -> void:
		_turn += delta * 0.5
		if person != null:
			person.rotation.y = 0.5 * sin(_turn * 1.4)
		if critter != null:
			critter.rotation.y = 0.75 + 0.45 * sin(_turn)
		visual.rotation.y = -0.95 + 0.45 * sin(_turn)


## One talent: what it is now, and how far the genes let it go.
class Talent:
	extends Control
	var now := 0.0
	var limit := 0.0
	var low := -1.0            # a forecast shows a span instead
	var high := -1.0

	func _init(width := 190.0) -> void:
		custom_minimum_size = Vector2(width, 16)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	func _draw() -> void:
		var r := size.y * 0.5
		draw_style_box(WasdUi.style("track"), Rect2(Vector2.ZERO, size))
		if low >= 0.0:
			_pill(low / 100.0, high / 100.0, WasdUi.color("accent"), r)
			return
		_pill(0.0, limit / 100.0, WasdUi.color("accent") * Color(1, 1, 1, 0.32), r)
		_pill(0.0, now / 100.0, WasdUi.color("accent"), r)

	func _pill(a: float, b: float, c: Color, r: float) -> void:
		var box := StyleBoxFlat.new()
		box.bg_color = c
		box.set_corner_radius_all(int(r - 2.0))
		box.anti_aliasing = true
		var full := size.x - 4.0
		var wide := maxf(full * (b - a), size.y - 4.0)
		draw_style_box(box, Rect2(2.0 + minf(full * a, full - wide), 2.0, wide, size.y - 4.0))


## A need as a soft bar that glides.
class Need:
	extends HBoxContainer
	var bar := ProgressBar.new()
	var _tint: Color

	func _init(icon: String, text: String, tint: Color) -> void:
		_tint = tint
		add_theme_constant_override("separation", 8)
		var pic := TextureRect.new()
		pic.texture = WasdUi.icon(icon, tint, 28)
		pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		add_child(pic)
		var l := Label.new()
		l.text = text
		l.custom_minimum_size.x = 104
		add_child(l)
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(150, 18)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.add_theme_stylebox_override("fill", WasdUi.style("fill", "normal", tint))
		add_child(bar)

	func to(v: float) -> void:
		if not is_inside_tree():
			bar.value = v
			return
		create_tween().tween_property(bar, "value", v, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## An animal's face on a disc in the two colours of its coat; the ring shows how rare it is.
class Swatch:
	extends Control
	var look: Dictionary
	var _face: Texture2D

	func _init(l: Dictionary, px := 34.0, kind := "horse") -> void:
		look = l
		custom_minimum_size = Vector2(px, px)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_face = WasdUi.icon("kind_" + kind, null, roundf(px * 0.74))

	func _draw() -> void:
		var r := minf(size.x, size.y) * 0.5
		var c := size * 0.5
		var dark: Color = look.get("mane", look.get("coat2", look.coat))
		draw_circle(c, r, MenuArt.INK, true, -1.0, true)
		draw_circle(c, r - 1.5, Genetics.RARITY_COLOR[look.rarity], true, -1.0, true)
		draw_circle(c, r - 4.5, look.coat, true, -1.0, true)
		if look.get("patches", false) or look.get("spots", false):
			for p: Vector2 in [Vector2(-0.55, -0.3), Vector2(0.6, 0.15), Vector2(0.3, -0.62), Vector2(-0.4, 0.55)]:
				draw_circle(c + p * (r - 6.0), r * (0.2 if look.get("patches", false) else 0.1), Color("f0e8d8"), true, -1.0, true)
		draw_arc(c, r - 6.5, PI * 0.1, PI * 0.9, 20, dark, 4.0, true)
		draw_texture_rect(_face, Rect2(c - Vector2(r, r) * 0.74, Vector2(r, r) * 1.48), false)

## A family member in the tree.
class Chip:
	extends PanelContainer

	func _init(h: Dictionary, main := false) -> void:
		theme_type_variation = "CardPanel"
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		custom_minimum_size.x = 214 if main else 188
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		add_child(row)
		var words := VBoxContainer.new()
		words.add_theme_constant_override("separation", 0)
		if h.is_empty():
			var q := Label.new()
			q.text = "Unbekannt"
			q.theme_type_variation = "MutedLabel"
			row.add_child(q)
			return
		var look := Genetics.look_of(h.genes)
		row.add_child(Swatch.new(look, 42.0 if main else 34.0))
		var n := Label.new()
		n.text = h.name
		words.add_child(n)
		var v := Label.new()
		v.text = ("Stute" if h.sex == "w" else "Hengst") + " · " + str(Genetics.breeding_value(h))
		v.theme_type_variation = "MutedLabel"
		words.add_child(v)
		row.add_child(words)


## Three generations side by side, with lines from child to parents.
class Tree3:
	extends HBoxContainer
	var _cols: Array[VBoxContainer] = []

	func _init(h: Dictionary) -> void:
		add_theme_constant_override("separation", 44)
		var rows: Array = [[h]]
		for k in 2:
			var up: Array = []
			for c: Dictionary in rows[k]:
				for side: String in ["sire", "dam"]:
					up.append(Game.horses.get(c.get(side, -1), {}) if not c.is_empty() else {})
			rows.append(up)
		for k in 3:
			var col := VBoxContainer.new()
			col.size_flags_vertical = Control.SIZE_EXPAND_FILL
			col.add_theme_constant_override("separation", 10)
			for m: Dictionary in rows[k]:
				var slot := CenterContainer.new()
				slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
				slot.add_child(Chip.new(m, k == 0))
				col.add_child(slot)
			add_child(col)
			_cols.append(col)
		sort_children.connect(queue_redraw)

	func _draw() -> void:
		for k in 2:
			for i in _cols[k].get_child_count():
				var a: Control = _cols[k].get_child(i).get_child(0)
				var from := a.global_position - global_position + Vector2(a.size.x, a.size.y * 0.5)
				for j in 2:
					var b: Control = _cols[k + 1].get_child(i * 2 + j).get_child(0)
					var to := b.global_position - global_position + Vector2(0, b.size.y * 0.5)
					var mid := (from.x + to.x) * 0.5
					draw_polyline(PackedVector2Array([from, Vector2(mid, from.y), Vector2(mid, to.y), to]), WasdUi.color("muted") * Color(1, 1, 1, 0.6), 2.0, true)


## The training game: stop the marker in the green field, three times.
class Timing:
	extends Control
	signal done(quality: float)
	var zone := 0.2
	var tempo := 1.0
	var hits: Array[float] = []
	var _t := 0.0
	var _center := 0.6
	var _pause := 0.4

	func _init() -> void:
		custom_minimum_size = Vector2(460, 92)
		focus_mode = Control.FOCUS_ALL
		_center = randf_range(0.3, 0.8)

	func _marker() -> float:
		return 0.5 - 0.5 * cos(_t * TAU * 0.42 * tempo)

	func _process(delta: float) -> void:
		if hits.size() >= 3:
			return
		if _pause > 0.0:
			_pause -= delta
			return
		_t += delta
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e.is_action_pressed("ui_accept") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			accept_event()
			press()

	func _input(e: InputEvent) -> void:
		if e is InputEventScreenTouch and e.pressed:
			press()

	func _unhandled_input(e: InputEvent) -> void:
		if e.is_action_pressed("interact"):
			get_viewport().set_input_as_handled()
			press()

	func press() -> void:
		if hits.size() >= 3 or _pause > 0.0:
			return
		var off := absf(_marker() - _center)
		var q := 1.0 if off < zone * 0.22 else (0.7 if off < zone * 0.5 else (0.25 if off < zone else 0.1))
		hits.append(q)
		Sfx.play("good" if q >= 0.7 else "miss", 2.0 if q == 1.0 else 0.0, 0.02)
		_pause = 0.45
		tempo *= 1.16
		queue_redraw()
		if hits.size() >= 3:
			await get_tree().create_timer(0.7).timeout
			done.emit((hits[0] + hits[1] + hits[2]) / 3.0)
		else:
			_center = randf_range(0.2, 0.85)

	func _draw() -> void:
		var w := size.x
		var bar := Rect2(0, 18, w, 34)
		_round(bar, WasdUi.color("text") * Color(1, 1, 1, 0.12), 17)
		_round(Rect2(w * (_center - zone * 0.5), 18, w * zone, 34), WasdUi.color("good") * Color(1, 1, 1, 0.55), 10)
		_round(Rect2(w * (_center - zone * 0.22), 18, w * zone * 0.44, 34), WasdUi.color("good"), 8)
		_round(Rect2(clampf(w * _marker() - 5.0, 0, w - 10), 10, 10, 50), WasdUi.color("accent"), 5)
		for i in 3:
			var c := Vector2(w * 0.5 + (i - 1) * 30.0, 78)
			draw_circle(c, 9, WasdUi.color("text") * Color(1, 1, 1, 0.14), true, -1.0, true)
			if i < hits.size():
				draw_circle(c, 9, WasdUi.color("good") if hits[i] >= 0.7 else WasdUi.color("warn"), true, -1.0, true)

	func _round(r: Rect2, c: Color, radius: int) -> void:
		var box := StyleBoxFlat.new()
		box.bg_color = c
		box.set_corner_radius_all(radius)
		draw_style_box(box, r)
