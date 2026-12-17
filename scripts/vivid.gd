class_name Vivid
extends Node
## Keeps the picture colourful: the look sets a muted film curve every time the day moves, this sets its own after it.

var look: Node
var world: World
var _lift := 1.0
# the browser's renderer draws darker and harsher than the one on the desktop; these bring the two together
var light := 1.0
var rich := 1.0
var hard := 1.0


func _ready() -> void:
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		light = 1.34
		rich = 0.96
		hard = 0.92
	process_priority = 100


func _process(delta: float) -> void:
	var e: Environment = look.environment
	# low sun and night get more light, the dull sky over the Frost Valley as well
	var dusk := maxf(smoothstep(16.6, 18.4, look.hour), 1.0 - smoothstep(6.0, 8.4, look.hour))
	var want: float = 1.0 + 0.35 * dusk + 0.45 * look.overcast
	if world.realm.area == "frost":
		want += 0.12
	_lift = lerpf(_lift, want, 1.0 - exp(-delta * 2.0))
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.tonemap_exposure = float(look._shown.get("exposure", 1.0)) * look.exposure * 0.58 * _lift * light
	e.adjustment_saturation = (1.12 + 0.3 * look.overcast) * rich
	e.adjustment_contrast = hard