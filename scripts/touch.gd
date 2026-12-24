extends CanvasLayer
## Play by fingers: a stick under the left thumb, buttons under the right one, and a drag anywhere else looks around.
## It sends the same actions and keys a keyboard does, so every game part works without knowing about it.

const MINE := 77                 # device number of the keys sent from here
const STICK_R := 92.0
const WORDS := {"space": "Springen", "down": "Ducken", "up": "Balance", "sides": "Links / Rechts"}

var on := false
var _pad := Control.new()
var _turn_me := ColorRect.new()
var _buttons: Array = []         # {"id", "icon", "at", "r", "text", "lit"}
var _fingers := {}               # finger -> {"what": "stick", "look", "spot" or a button id}
var _stick_at := Vector2.ZERO
var _stick := Vector2.ZERO
var _fast := false
var _pinch := 0.0
var _scene := ""                 # which set of buttons is up
var _icons := {}
var _scroll := {}                # a list of a menu that a finger pulls: finger, box, from, moved, speed


func _ready() -> void:
	layer = 4
	process_mode = Node.PROCESS_MODE_ALWAYS
	_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.draw.connect(_draw_pad)
	add_child(_pad)
	var top := CanvasLayer.new()
	top.layer = 120
	add_child(top)
	_turn_me.color = Color("2f7d6b")
	_turn_me.set_anchors_preset(Control.PRESET_FULL_RECT)
	_turn_me.visible = false
	var words := Label.new()
	words.text = "Dreh dein Handy quer,\ndann geht es los."
	words.set_anchors_preset(Control.PRESET_FULL_RECT)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.add_theme_font_size_override("font_size", 92)
	words.add_theme_color_override("font_color", Color.WHITE)
	_turn_me.add_child(words)
	top.add_child(_turn_me)
	if phone() or "--touch" in OS.get_cmdline_user_args():
		on = true
	if phone():
		# a phone has many small pixels and little memory: draw the valley coarser, the words stay sharp
		var vp := get_viewport()
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.scaling_3d_scale = finest()
		RenderingServer.directional_shadow_atlas_set_size(2048, true)


func phone() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_ios") or OS.has_feature("web_android")


## The finest the valley may be drawn here: about 700 lines on a phone, everything on a computer.
func finest() -> float:
	if not phone():
		return 1.0
	return clampf(700.0 / maxf(mini(get_window().size.x, get_window().size.y), 1.0), 0.45, 1.0)


# --- which buttons --------------------------------------------------------------

func _world() -> World:
	return get_tree().current_scene as World


func _which() -> String:
	var w := _world()
	if not on or w == null or not w.is_node_ready() or get_tree().paused:
		return ""
	if w._mode == "build":
		return w.yard._state if w.yard._state in ["place", "pick"] else ""
	if not WasdUi._stage.menus().is_empty():
		return ""
	if w._mode == "race":
		if w.contests._stage != null:
			return w.contests._mode if w.contests._go or w.contests._mode == "course" else ""
		return "race" if w.race != null and is_instance_valid(w.race) and not w.race.over else ""
	if w._mode == "play" and not w.player.locked:
		return "play"
	return ""


func _set_buttons(w: World) -> void:
	_buttons.clear()
	var s := _pad.size
	var right := Vector2(s.x, s.y)
	match _scene:
		"play":
			_button("sprint", "chevrons-up", right + Vector2(-230, -92), 50, "Galopp" if w.player.horse != null else "Rennen", _fast)
			if not w._near.is_empty():
				_button("interact", act_icon(w._near), right + Vector2(-104, -130), 68, "", true)
			var y := 222.0
			for b: Array in [["pause", "pause"], ["map", "map"], ["bag", "backpack"], ["animals", "paw-print"], ["office", "notebook"], ["build", "hammer"]]:
				_button(b[0], b[1], Vector2(s.x - 46, y), 25, "")
				y += 54.0
		"place":
			_button("put", "check", right + Vector2(-104, -130), 68, "Aufstellen", w.yard._ok)
			_button("turn", "rotate-cw", right + Vector2(-244, -100), 50, "Drehen")
			_button("back", "undo-2", Vector2(s.x - 104, 270), 40, "Fertig")
		"pick":
			var any: bool = not w.yard._over.is_empty()
			if any:
				_button("put", "move", right + Vector2(-104, -130), 62, "Umstellen", true)
				_button("remove", "x", right + Vector2(-244, -100), 50, "Abbauen")
			_button("back", "undo-2", Vector2(s.x - 104, 270), 40, "Fertig")
		"race":
			_button("sprint", "zap", right + Vector2(-104, -130), 68, "Sprint", true)
			if not w.race.hurdles.is_empty():
				_button("interact", "arrow-up", right + Vector2(-256, -104), 60, "Springen")
		"herd":
			_button("sprint", "chevrons-up", right + Vector2(-104, -130), 64, "Rennen", _fast)
		"course":
			var c := w.contests
			var want: String = c.STATIONS[c._stations[c._next].id][1] if c._next < c._stations.size() else ""
			_button("left", "arrow-left", Vector2(96, s.y - 120), 60, "", want == "sides")
			_button("right", "arrow-right", Vector2(240, s.y - 120), 60, "", want == "sides")
			_button("up", "wind", right + Vector2(-110, -290), 54, WORDS.up, want == "up")
			_button("down", "arrow-down", right + Vector2(-262, -104), 54, WORDS.down, want == "down")
			_button("space", "arrow-up", right + Vector2(-108, -126), 68, WORDS.space, want == "space")


## Words of a prompt and the picture its button shows, the first that fits.
const ACTS := [["Absteigen", "footprints"], ["gießen", "droplets"], ["Säen", "sprout"], ["Möhre", "carrot"], ["Äpfel", "apple"],
	["ernten", "wheat"], ["Holz", "axe"], ["abbauen", "pickaxe"], ["Angeln", "fish"], ["ilz pflücken", "sprout"], ["Muscheln", "shell"],
	["einsammeln", "hand-grab"], ["Naturbuch", "pencil"], ["anbieten", "apple"], ["Ei!", "egg"], ["Geschenk", "gift"],
	["Schlafen", "bed"], ["Zuchtbuch", "book-open"], ["Tor öffnen", "door-open"], ["rudern", "sailboat"], ["lesen", "scroll-text"],
	["Weide", "fence"], ["Rennen", "flag"], ["ettbewerb", "trophy"], ["Laden", "store"], ["handel", "store"], ["Gestüt", "store"],
	["Museum", "landmark"], ["Kleiderschrank", "user-round"], ["sprechen", "message-circle"]]


## The picture of the action button: a watering can's drops for watering, an axe for wood, a heart for a horse …
func act_icon(near: Dictionary) -> String:
	if near.has("icon"):
		return near.icon
	var words: String = near.get("text", "")
	for a: Array in ACTS:
		if words.contains(a[0]):
			return a[1]
	return "hand"


func _button(id: String, icon: String, at: Vector2, r: float, text: String, lit := false) -> void:
	_buttons.append({"id": id, "icon": icon, "at": at, "r": r, "text": text, "lit": lit})


func _has_stick() -> bool:
	return _scene in ["play", "place", "pick", "race", "herd", "fly"]


func _process(delta: float) -> void:
	_glide(delta)
	var size := get_window().size
	_turn_me.visible = on and size.y > size.x
	var now := "" if _turn_me.visible else _which()
	if now != _scene:
		_let_go()
		_scene = now
		_pad.visible = now != ""
		if now in ["place", "pick"]:
			_world().yard._mouse = _pad.size * Vector2(0.5, 0.45)
	if on and WasdUi._hints != null and is_instance_valid(WasdUi._hints):
		WasdUi._hints.visible = false
	if now != "":
		_set_buttons(_world())
		_pad.queue_redraw()


# --- fingers ----------------------------------------------------------------------

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if not on:
			on = true
		if _turn_me.visible:
			get_viewport().set_input_as_handled()
			return
		if e.pressed:
			if _scene == "" and not _scroll.has("finger"):
				_scroll = {}
				_grab_list(e.index, e.position)
			_down(e.index, e.position)
		else:
			if _scroll.get("finger", -1) == e.index:
				_scroll.up = true
			_up(e.index)
	elif e is InputEventScreenDrag:
		if _scroll.get("finger", -1) == e.index:
			_drag_list(e)
		_move(e)
	elif (e is InputEventMouseMotion or e is InputEventMouseButton) and e.device == InputEvent.DEVICE_ID_EMULATION and _scroll.has("finger"):
		# the mouse made from the finger: while it pulls a list, it neither drags the list a second time nor presses
		# the button it started on
		if e is InputEventMouseMotion:
			e.relative = Vector2.ZERO
			e.screen_relative = Vector2.ZERO
		if _scroll.moved:
			e.position = Vector2(-9999, -9999)
			e.global_position = e.position
	elif e is InputEventKey and e.pressed and e.device != MINE and on and not phone():
		on = false
		_let_go()
		var w := _world()
		if w != null and w._mode == "play" and not w.player.locked:
			w._keys()


func _down(finger: int, at: Vector2) -> void:
	if _scene == "":
		return
	var hit := {}
	var best := 99.0
	for b: Dictionary in _buttons:
		var d: float = at.distance_to(b.at) - b.r
		if d < 14.0 and d < best:
			best = d
			hit = b
	var prompt: Control = WasdUi._prompt
	if hit.is_empty() and _scene == "play" and prompt != null and prompt.visible and prompt.get_global_rect().grow(10).has_point(at):
		hit = {"id": "interact"}
	if not hit.is_empty():
		_fingers[finger] = {"what": hit.id}
		get_viewport().set_input_as_handled()
		_tap(hit.id)
		return
	if _has_stick() and at.x < _pad.size.x * 0.42 and at.y > _pad.size.y * 0.3 and not _holds("stick"):
		_fingers[finger] = {"what": "stick"}
		_stick_at = Vector2(maxf(at.x, STICK_R + 10.0), minf(at.y, _pad.size.y - STICK_R - 10.0))
		_steer(at)
	elif _scene in ["place", "pick"]:
		_fingers[finger] = {"what": "spot"}
		_point(at)
	else:
		_fingers[finger] = {"what": "look", "at": at}
		_pinch = 0.0


func _up(finger: int) -> void:
	var f: Dictionary = _fingers.get(finger, {})
	_fingers.erase(finger)
	if f.is_empty():
		return
	if f.what == "stick":
		_steer(_stick_at)
		_set_fast(false)
	elif f.what == "sprint" and _scene == "race":
		Input.action_release("sprint")
	_pinch = 0.0


func _move(e: InputEventScreenDrag) -> void:
	var f: Dictionary = _fingers.get(e.index, {})
	if f.is_empty():
		return
	if f.what == "stick":
		_steer(e.position)
	elif f.what == "spot":
		_point(e.position)
	elif f.what == "look":
		f.at = e.position
		var w := _world()
		if _scene != "play" or w == null:
			return
		var looking: Array = _fingers.values().filter(func(x: Dictionary) -> bool: return x.what == "look")
		if looking.size() >= 2:
			var wide: float = looking[0].at.distance_to(looking[1].at)
			if _pinch > 0.0:
				w._dist = clampf(w._dist * _pinch / maxf(wide, 1.0), 6.0, 24.0)
			_pinch = wide
		else:
			w._yaw -= e.relative.x * 0.006
			w._pitch = clampf(w._pitch + e.relative.y * 0.004, 0.16, 1.15)


## A finger on a list of a menu that is longer than its window: the list follows the finger, as on a phone.
func _grab_list(finger: int, at: Vector2) -> void:
	var box := _list_at(get_tree().root, at, null)
	if box != null:
		_scroll = {"finger": finger, "box": box, "from": at, "moved": false, "speed": 0.0}


func _list_at(n: Node, at: Vector2, best: ScrollContainer) -> ScrollContainer:
	if n is Node3D or (n is CanvasItem and not (n as CanvasItem).visible):
		return best
	var s := n as ScrollContainer
	if s != null and s.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		var bar := s.get_v_scroll_bar()
		var xf := s.get_global_transform_with_canvas()
		if bar.max_value - bar.page > 1.0 and Rect2(xf.origin, s.size * xf.get_scale()).has_point(at):
			best = s
	for c: Node in n.get_children():
		best = _list_at(c, at, best)
	return best


func _drag_list(e: InputEventScreenDrag) -> void:
	var box: Variant = _scroll.box
	if not is_instance_valid(box):
		_scroll.clear()
		return
	if not _scroll.moved:
		var off: Vector2 = e.position - _scroll.from
		if absf(off.y) < 14.0 or absf(off.y) < absf(off.x):
			return
		_scroll.moved = true
	var k: float = (box as ScrollContainer).get_global_transform_with_canvas().get_scale().y
	var by := -e.relative.y / maxf(k, 0.01)
	box.scroll_vertical += roundi(by)
	_scroll.speed = lerpf(_scroll.speed, by / maxf(get_process_delta_time(), 0.008), 0.5)


## After the finger leaves, the list glides on and slows down.
func _glide(delta: float) -> void:
	if _scroll.is_empty():
		return
	if _scroll.has("up"):
		_scroll.erase("up")
		_scroll.erase("finger")
		if not _scroll.moved:
			_scroll.speed = 0.0
	if _scroll.has("finger"):
		return
	var box: Variant = _scroll.box
	_scroll.speed *= exp(-delta * 4.0)
	if not is_instance_valid(box) or not box.is_visible_in_tree() or absf(_scroll.speed) < 20.0:
		_scroll.clear()
		return
	box.scroll_vertical += roundi(_scroll.speed * delta)


func _holds(what: String) -> bool:
	for f: Dictionary in _fingers.values():
		if f.what == what:
			return true
	return false


## In build mode the thing stands a little above the finger, so that the finger does not hide it.
func _point(at: Vector2) -> void:
	_world().yard._mouse = at - Vector2(0, 50 if _scene == "place" else 0)


func _steer(at: Vector2) -> void:
	_stick = ((at - _stick_at) / STICK_R).limit_length(1.0)
	var v := _stick if _stick.length() > 0.16 else Vector2.ZERO
	_hold("move_left", -v.x)
	_hold("move_right", v.x)
	_hold("move_forward", -v.y)
	_hold("move_back", v.y)


func _hold(action: String, strength: float) -> void:
	if strength > 0.01:
		Input.action_press(action, strength)
	elif Input.is_action_pressed(action):
		Input.action_release(action)


func _set_fast(to: bool) -> void:
	_fast = to
	_hold("sprint", 1.0 if to else 0.0)


func _let_go() -> void:
	_fingers.clear()
	if _stick != Vector2.ZERO:
		_steer(_stick_at)
	_stick = Vector2.ZERO
	_set_fast(false)


func _tap(id: String) -> void:
	var w := _world()
	match id:
		"sprint":
			if _scene == "race":
				Input.action_press("sprint")
			else:
				_set_fast(not _fast)
		"interact": _key(KEY_E)
		"pause", "back": _action("ui_cancel")
		"map": _key(KEY_M)
		"bag": _key(KEY_B)
		"book": _key(KEY_N)
		"animals": _key(KEY_T)
		"office": _key(KEY_J)
		"build": _key(KEY_H)
		"turn": _key(KEY_R)
		"remove": _key(KEY_X)
		"put": w.yard.tapped()
		_: _key({"space": KEY_SPACE, "up": KEY_W, "down": KEY_S, "left": KEY_A, "right": KEY_D}[id])


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.device = MINE
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		Input.parse_input_event(e)


func _action(id: String) -> void:
	for down: bool in [true, false]:
		var e := InputEventAction.new()
		e.action = id
		e.pressed = down
		Input.parse_input_event(e)


# --- drawing ------------------------------------------------------------------------

func _draw_pad() -> void:
	if _has_stick():
		var at := _stick_at if _holds("stick") else Vector2(140, _pad.size.y - 140)
		var firm := 1.0 if _holds("stick") else 0.6
		# a wooden ring with a cream knob
		_pad.draw_circle(at, STICK_R, Color(0.28, 0.17, 0.08, 0.32 * firm), true, -1.0, true)
		_pad.draw_arc(at, STICK_R, 0, TAU, 64, Color(MenuArt.INK, 0.9 * firm), 12.0, true)
		_pad.draw_arc(at, STICK_R, 0, TAU, 64, Color(Color("cf9150"), firm), 7.0, true)
		var knob := at + _stick * STICK_R * 0.62
		_pad.draw_circle(knob + Vector2(0, 3), 41, Color(Color("40240f"), 0.8 * firm), true, -1.0, true)
		_pad.draw_circle(knob, 41, Color(MenuArt.INK, firm), true, -1.0, true)
		_pad.draw_circle(knob, 38, Color(Color("fff3d2"), firm), true, -1.0, true)
		_pad.draw_arc(knob, 30, PI * 1.15, PI * 1.85, 20, Color(1, 1, 1, 0.9 * firm), 4.0, true)
	var font: Font = WasdUi.face()
	for b: Dictionary in _buttons:
		var held := _holds(b.id)
		var r: float = b.r * (0.93 if held else 1.0)
		var back := Color("f08a54") if b.lit else Color("fff3d2")
		_pad.draw_circle(b.at + Vector2(0, 4), b.r, Color("40240f"), true, -1.0, true)
		_pad.draw_circle(b.at, r, MenuArt.INK, true, -1.0, true)
		_pad.draw_circle(b.at, r - 2.5, back.darkened(0.12) if held else back, true, -1.0, true)
		_pad.draw_arc(b.at, r - 6.0, PI * 1.15, PI * 1.85, 20, Color(1, 1, 1, 0.55), 2.5, true)
		var pic := _icon(b.icon, b.lit)
		var side: float = r * (1.4 if ResourceLoader.exists(MenuArt.FOLDER % b.icon) else 1.1)
		_pad.draw_texture_rect(pic, Rect2(b.at - Vector2(side, side) * 0.5, Vector2(side, side)), false)
		if b.text != "":
			var wide: float = font.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
			var p: Vector2 = b.at + Vector2(-wide * 0.5, b.r + 25.0)
			_pad.draw_string_outline(font, p, b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 8, MenuArt.INK)
			_pad.draw_string(font, p, b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)


func _icon(id: String, light: bool) -> Texture2D:
	var k := id + str(light)
	if not _icons.has(k):
		# without a painted picture, a plain drawing reads better here than a badge on a button
		var painted := ResourceLoader.exists(MenuArt.FOLDER % id)
		_icons[k] = WasdUi.icon(id if painted else "line_" + id, Color.WHITE if light else MenuArt.INK, 72)
	return _icons[k]
