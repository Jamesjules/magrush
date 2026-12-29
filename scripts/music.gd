extends RefCounted
## Loops audio/music_<name>.ogg under the given node.
static func play(parent: Node, name: String) -> void:
	var file := "res://audio/music_%s.ogg" % name
	if not ResourceLoader.exists(file):
		return
	var stream: AudioStreamOggVorbis = load(file)
	stream.loop = true
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = -8.0
	parent.add_child(player)
	player.play()
