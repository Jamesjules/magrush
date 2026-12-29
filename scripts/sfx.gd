extends Node
## Sound effects, synthesised in code (no audio files). It watches the room and plays
## sounds on changes, so gameplay scripts need no audio calls.
const Story := preload("res://scripts/story.gd")
const RATE := 22050
var room: Node2D
var voices := {}
var last_pos := Vector2.ZERO
var was_floor := true
var was_launch := true
var flags := []

func _ready() -> void:
	#        name      from   to     secs  noise  volume loop
	_make("jump",   260.0, 520.0, 0.14, 0.0, 0.35)
	_make("land",   120.0,  60.0, 0.10, 0.6, 0.35)
	_make("launch", 180.0, 900.0, 0.35, 0.2, 0.45)
	_make("fail",   300.0,  60.0, 0.50, 0.3, 0.45)
	_make("chime",  520.0, 1040.0, 0.45, 0.0, 0.35)
	_make("hum",    110.0, 110.0, 0.50, 0.0, 0.10, true)
	_make("rumble",  70.0,  70.0, 1.00, 0.0, 0.18, true) # soft throb, no noise
	_start_music()
	last_pos = room.player.position
	flags = _flags()

func _flags() -> Array:
	return [Story.magnet_range, Story.bolt_repaired, Story.units_freed, Story.units_saved]

func _process(_delta: float) -> void:
	var p: CharacterBody2D = room.player
	var floored: bool = p.is_on_floor()
	if p.position.distance_to(last_pos) > 200.0:
		_play("fail") # teleported back to a checkpoint
	elif was_launch and not p.can_launch:
		_play("launch")
	elif was_floor and not floored and p.velocity.y < -350.0:
		_play("jump")
	elif floored and not was_floor:
		_play("land")
	_loop("hum", p.target != null)
	_loop("rumble", room.rushing)
	if flags != _flags():
		flags = _flags()
		_play("chime")
	last_pos = p.position
	was_floor = floored
	was_launch = p.can_launch

func _play(n: String) -> void:
	voices[n].play()

func _loop(n: String, on: bool) -> void:
	var v: AudioStreamPlayer = voices[n]
	if on and not v.playing:
		v.play()
	elif not on and v.playing:
		v.stop()

func _make(n: String, from: float, to: float, secs: float, noise: float, vol: float, loop := false) -> void:
	var count := int(secs * RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in count:
		var t := float(i) / count
		phase += TAU * lerpf(from, to, t) / RATE
		var sample := lerpf(sin(phase), randf_range(-1.0, 1.0), noise)
		var envelope := 0.7 + 0.3 * sin(TAU * 2.0 * t) if loop else minf(t * 30.0, 1.0) * (1.0 - t)
		data.encode_s16(i * 2, int(sample * envelope * vol * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = count
	var voice := AudioStreamPlayer.new()
	voice.stream = wav
	# A real recording replaces the synth: audio/<name>.ogg (set Loop in Import for loops).
	var file := "res://audio/%s.ogg" % n
	if ResourceLoader.exists(file):
		voice.stream = load(file)
	add_child(voice)
	voices[n] = voice

## Loops audio/music_<scene>.ogg if present (music_main, music_chapter2, music_chapter3).
func _start_music() -> void:
	var file := "res://audio/music_%s.ogg" % room.scene_file_path.get_file().get_basename().replace("chapter1b", "main")
	if not ResourceLoader.exists(file):
		return
	var stream: AudioStreamOggVorbis = load(file)
	stream.loop = true
	var music := AudioStreamPlayer.new()
	music.stream = stream
	music.volume_db = -8.0
	add_child(music)
	music.play()
