class_name MenuArt
extends RefCounted
## What gives the menus their look beside the theme: painted pictures in place of line icons, sprigs at the corners of
## the wooden frames, the name of the game on the title, and lists that never push a menu off the screen.
##
## A picture comes from art/ui/<name>.png. Without a file, the icon stands white on a round coloured badge, so a new
## picture only has to be put into the folder. Names of our own: kind_<animal>, item_<good>, badge_<icon>.

const Frames := preload("res://addons/wasd_ui/ui_skin.gd")
const Icons := preload("res://addons/wasd_ui/ui_icons.gd")
const FOLDER := "res://art/ui/%s.png"
const INK := Color("5a3620")

## Signs of the interface itself: they stay plain lines.
const PLAIN: Array[String] = ["arrow-down", "arrow-left", "arrow-right", "arrow-up", "check", "x", "plus", "minus", "chevron-left", "chevron-right",
	"chevron-down", "chevron-up", "chevrons-up", "circle", "circle-dot", "undo-2", "rotate-cw", "move", "menu", "trending-up", "trending-down", "question-mark",
	"sliders-horizontal", "square", "diamond"]
## Goods and icons that another picture shows well.
const SAME := {"item_hay": "wheat", "item_carrot": "carrot", "item_apple": "apple", "item_jewel": "gem", "shopping-cart": "shopping-bag", "book": "book-open", "scroll-text": "map",
	"scroll": "map", "list": "notebook", "school": "building", "hand-coins": "coins", "badge-check": "award", "dog": "kind_dog", "cat": "kind_cat", "rabbit": "kind_rabbit",
	"piggy-bank": "kind_pig", "turtle": "kind_turtle", "bird": "kind_parrot"}
## The badge of an icon that comes without a colour of its own.
const COLORS := {"footprints": "a86f3f", "axe": "8f6a48", "pickaxe": "7f8ea0", "shovel": "a86f3f", "egg": "e0a45c", "fish": "4a9fd0", "bed": "6f7fc8", "door-open": "a86f3f",
	"sailboat": "4a9fd0", "ship": "4a9fd0", "message-circle": "4fa8a0", "hand": "e08a4a", "hand-grab": "e08a4a", "pencil": "e0a02c", "flower": "e07aa0", "flower-2": "e07aa0",
	"leaf": "6fae4a", "snowflake": "6fb4dc", "shell": "e8849a", "bone": "b89a70", "timer": "d8593f", "map-pin": "d8503c", "log-out": "a86f3f", "user-round": "5f93c0",
	"mail": "c98a4a", "binoculars": "7d6a9c", "search": "5f93c0", "baby": "6fb4dc", "package": "b8854c", "package-open": "b8854c", "box": "b8854c", "wind": "6fb4c8",
	"brain": "d07ab0", "heart-pulse": "e0607a", "gauge": "e0803c", "shield": "5f93c0", "mountain": "8a8f9c", "cake": "e08a7a", "milk": "6fa0d0", "feather": "8f86c8",
	"lamp": "e0a02c", "soup": "b8704a", "wrench": "7f8ea0", "anvil": "7f8ea0", "tree-deciduous": "5f9e4a", "trees": "5f9e4a", "plane": "5f93c0", "circle-check": "4f9e42",
	"circle-x": "d0483c", "list-checks": "5f9e4a", "list-todo": "4a9fb0", "eye": "5f93c0", "party-popper": "d86aa0", "megaphone": "e0803c", "tractor": "5f9e4a", "scale": "a07ac0"}

static var _pictures := {}
static var _sprig: Texture2D


## Once for the whole run; the title calls it again after each return.
static func setup() -> void:
	if WasdUi.painter.is_valid():
		return
	for id: String in Critters.KINDS.keys() + ["horse"]:
		WasdUi.own_icons["kind_" + id] = true
	for id: String in Critters.ITEMS:
		WasdUi.own_icons["item_" + id] = true
	for id: String in Icons.names():
		WasdUi.own_icons["badge_" + id] = true
		WasdUi.own_icons["line_" + id] = true
	WasdUi.painter = paint
	WasdUi._stage.child_entered_tree.connect(func(frame: Node) -> void:
		if "menu" in frame:
			dress.call_deferred(frame))


# --- pictures -------------------------------------------------------------------

## The picture of an icon, or null for the line drawing.
static func paint(name: String, tint: Color, px: int) -> Image:
	if name in PLAIN:
		return null
	if name.begins_with("line_"):
		return Icons.image(name.substr(5), tint, px, 2.6)
	if name.begins_with("badge_"):
		return badge(name.substr(6), tint, px)
	var pale := tint.a < 0.5 or tint.is_equal_approx(WasdUi.color("muted"))
	var made := _picture(name, px)
	if made == null and SAME.has(name):
		made = _picture(SAME[name], px)
	if made != null:
		return _faded(made) if pale else made
	if name.begins_with("item_"):
		var id := name.substr(5)
		return badge(Critters.ITEMS[id][1], Critters.tint(id), px)
	if name.begins_with("kind_"):
		return badge("paw-print", Color("e0803c"), px)
	if pale:
		return badge(name, Color("b3a48e"), px)
	return badge(name, Color(COLORS[name]) if COLORS.has(name) else (tint if tint.s > 0.35 and tint.v > 0.5 else Color("4f9e8c")), px)


static func _picture(name: String, px: int) -> Image:
	if not _pictures.has(name):
		var path := FOLDER % name
		var whole: Image = null
		if ResourceLoader.exists(path):
			whole = (load(path) as Texture2D).get_image()
			if whole != null:
				if whole.is_compressed():
					whole.decompress()
				whole.clear_mipmaps()
				whole.convert(Image.FORMAT_RGBA8)
		_pictures[name] = whole
	if _pictures[name] == null:
		return null
	var made: Image = _pictures[name].duplicate()
	var side := maxi(ceili(px * Frames.oversample), 4)
	made.resize(side, side, Image.INTERPOLATE_LANCZOS)
	return made


## What is not there yet, or not discovered: grey and half gone.
static func _faded(made: Image) -> Image:
	made.adjust_bcs(1.1, 0.75, 0.0)
	for y in made.get_height():
		for x in made.get_width():
			var c := made.get_pixel(x, y)
			if c.a > 0.0:
				made.set_pixel(x, y, Color(c, c.a * 0.5))
	return made


## A white icon on a round button of colour, with the same dark line as the painted pictures.
static func badge(name: String, color: Color, px: int) -> Image:
	var c := Color(color, 1.0)
	if c.get_luminance() > 0.62:
		c = c.darkened(0.16)
	var disc := "<circle cx='16' cy='16' r='14' %s/><circle cx='16' cy='15' r='12.4' %s/><path d='M7.5 11.5A10 10 0 0 1 24.5 11.5' fill='none' stroke='#ffffff' stroke-opacity='0.45' stroke-width='1.8' stroke-linecap='round'/><circle cx='16' cy='16' r='13.9' fill='none' %s stroke-width='2.2'/>" % [
		Frames.paint("fill", c.darkened(0.28)), Frames.paint("fill", c), Frames.paint("stroke", INK)]
	var made := Frames.image(disc, px, px, 32.0, 32.0)
	if made == null:
		return null
	made.convert(Image.FORMAT_RGBA8)
	var sign_ := Icons.image(name, Color.WHITE, maxi(roundi(px * 0.62), 4), 2.7, false, 0, 0.0)
	if sign_ != null:
		sign_.convert(Image.FORMAT_RGBA8)
		made.blend_rect(sign_, Rect2i(Vector2i.ZERO, sign_.get_size()), (made.get_size() - sign_.get_size()) / 2)
	return made


# --- menus ------------------------------------------------------------------------

## A menu that has just opened: leaves at its corners, and lists that leave room for the buttons under them.
static func dress(frame: Node) -> void:
	if not is_instance_valid(frame) or not is_instance_valid(frame.menu):
		return
	var menu: Control = frame.menu
	var box := menu as PanelContainer
	if box == null:
		for p: PanelContainer in menu.find_children("*", "PanelContainer", true, false):
			if p.theme_type_variation == &"":
				box = p
				break
	if box != null and not box.has_meta(&"sprigs"):
		box.set_meta(&"sprigs", true)
		box.draw.connect(_sprigs.bind(box))
		box.queue_redraw()
	for k in 3:
		_shorten(menu)
		await WasdUi.get_tree().process_frame
		if not is_instance_valid(menu) or not menu.is_inside_tree():
			return


static func _shorten(menu: Control) -> void:
	var over := menu.get_combined_minimum_size().y - (WasdUi._stage.size.y - 2.0 * WasdUi._stage.edge)
	if over <= 0.0:
		return
	var longest: ScrollContainer = null
	for s: ScrollContainer in menu.find_children("*", "ScrollContainer", true, false):
		if s.custom_maximum_size.y > 0.0 and (longest == null or s.get_combined_minimum_size().y > longest.get_combined_minimum_size().y):
			longest = s
	if longest == null:
		return
	var tall := maxf(longest.get_combined_minimum_size().y - over, 150.0)
	longest.custom_minimum_size.y = minf(longest.custom_minimum_size.y, tall)
	longest.custom_maximum_size.y = tall


static func _sprigs(box: Control) -> void:
	if box.size.x < 260.0:
		return
	var pic := sprig()
	var px := Vector2(78, 60)
	box.draw_texture_rect(pic, Rect2(Vector2(-11, -9), px), false)
	box.draw_set_transform(Vector2(box.size.x, box.size.y), PI, Vector2.ONE)
	box.draw_texture_rect(pic, Rect2(Vector2(-11, -9), px), false)
	box.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Leaves and two daisies, for the upper left corner of a frame.
static func sprig() -> Texture2D:
	if _sprig == null:
		var parts := PackedStringArray()
		for l: Array in [[30, 14, 8, 1.15, "6cab4c"], [48, 13, -6, 0.95, "85c25c"], [14, 28, 82, 1.1, "6cab4c"], [13, 44, 98, 0.85, "85c25c"], [28, 27, 42, 0.95, "5a9a40"]]:
			parts.append("<g transform='translate(%s %s) rotate(%s) scale(%s)'><path d='M-10 0C-5-9 7-9 13 0C7 9-5 9-10 0Z' fill='#%s' stroke='#5a3620' stroke-width='2.2' stroke-linejoin='round'/><path d='M-6 0H7' stroke='#3f7a30' stroke-width='1.4' stroke-linecap='round'/></g>" % l)
		for f: Array in [[16, 15, 1.0], [37, 21, 0.7]]:
			var petals := ""
			for k in 6:
				petals += "<ellipse cx='0' cy='-6.4' rx='3.6' ry='4.8' transform='rotate(%d)' fill='#fffaf0' stroke='#5a3620' stroke-width='1.8'/>" % (k * 60)
			parts.append("<g transform='translate(%s %s) scale(%s)'>%s<circle r='4' fill='#f7bd3a' stroke='#5a3620' stroke-width='1.8'/></g>" % [f[0], f[1], f[2], petals])
		_sprig = Frames.picture("".join(parts), 156, 120, 78.0, 60.0)
	return _sprig


# --- the title --------------------------------------------------------------------

## Puts the drawn name in place of the plain words of the title screen, and its line on a sign.
static func title(screen: WasdScreen) -> void:
	if screen._title == null:
		return
	screen._title.visible = false
	var logo := Logo.new(str(screen.options.title))
	screen._column.add_child(logo)
	screen._column.move_child(logo, screen._title.get_index())
	# The screen puts its own colours back when the window changes, so the sign is painted again after it.
	var again := _sign_line.bind(screen._subtitle)
	WasdUi.look_changed.connect(again)
	screen.tree_exiting.connect(func() -> void: WasdUi.look_changed.disconnect(again), CONNECT_ONE_SHOT)
	_sign_line(screen._subtitle)


static func _sign_line(line: Label) -> void:
	if line != null:
		line.theme_type_variation = &"HeaderMedium"
		line.autowrap_mode = TextServer.AUTOWRAP_OFF
		line.custom_minimum_size = Vector2.ZERO
		line.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		for part: StringName in [&"font_color", &"font_outline_color", &"font_shadow_color"]:
			line.remove_theme_color_override(part)
		for part: StringName in [&"outline_size", &"shadow_offset_y", &"shadow_outline_size"]:
			line.remove_theme_constant_override(part)
		line.add_theme_font_size_override(&"font_size", 22)


## The name in fat letters that dance a little, with a thick dark line and a golden foot.
class Logo:
	extends Control
	const TALL := 112
	var words := ""

	func _init(text: String) -> void:
		words = text
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ready() -> void:
		custom_minimum_size = Vector2(WasdUi.face("display").get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, TALL).x + 40.0, 138.0)

	func _draw() -> void:
		var font := WasdUi.face("display")
		for layer in 4:
			var x := 16.0
			for i in words.length():
				var c := words[i]
				var wide := font.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, TALL).x
				var turn := 0.055 * (1.0 if i % 2 == 0 else -1.0)
				draw_set_transform(Vector2(x + wide * 0.5, 104.0 + (4.0 if i % 2 == 0 else -4.0)), turn)
				var at := Vector2(-wide * 0.5, 0)
				match layer:
					0: draw_char_outline(font, at + Vector2(0, 9), c, TALL, 26, Color("33200f"))
					1: draw_char_outline(font, at, c, TALL, 26, MenuArt.INK)
					2: draw_char(font, at + Vector2(0, 4), c, TALL, Color("e79a2f"))
					3: draw_char(font, at, c, TALL, Color("fff1bf") if i % 2 == 0 else Color("ffe08a"))
				x += wide
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(MenuArt.sprig(), Rect2(-6, 4, 78, 60), false)
