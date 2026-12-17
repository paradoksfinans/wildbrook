extends Node
## Sounds by name, music and the sound of the valley.

var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _beds := {}
var _track := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: String in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in 14:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)


func _stream(path: String) -> AudioStream:
	if not _streams.has(path):
		_streams[path] = load(path) if ResourceLoader.exists(path) else null
	return _streams[path]


func play(id: String, gain := 0.0, spread := 0.06) -> void:
	var s := _stream("res://audio/sfx/%s.wav" % id)
	if s == null:
		return
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = s
	p.volume_db = gain
	p.pitch_scale = randf_range(1.0 - spread, 1.0 + spread)
	p.play()


func music(id: String) -> void:
	if id == _track:
		return
	_track = id
	var t := create_tween()
	if _music.playing:
		t.tween_property(_music, "volume_db", -50.0, 0.7)
	t.tween_callback(func() -> void:
		var s := _stream("res://audio/music/%s.mp3" % id) if id != "" else null
		if s == null:
			_music.stop()
			return
		if s is AudioStreamMP3:
			(s as AudioStreamMP3).loop = true
		_music.stream = s
		_music.volume_db = -9.0
		_music.play())


## A looping sound bed with a level from 0 to 1.
func bed(id: String, level: float) -> void:
	if not _beds.has(id):
		if level <= 0.001:
			return
		var p := AudioStreamPlayer.new()
		p.stream = _stream("res://audio/sfx/%s.wav" % id)
		p.bus = "SFX"
		add_child(p)
		_beds[id] = p
	var b: AudioStreamPlayer = _beds[id]
	if b.stream == null:
		return
	if level <= 0.001:
		b.stop()
		return
	b.volume_db = linear_to_db(clampf(level, 0.001, 1.0))
	if not b.playing:
		b.play()
