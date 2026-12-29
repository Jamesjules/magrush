extends CanvasLayer
## Pause menu (Esc / Start).
var box: VBoxContainer
const Story := preload("res://scripts/story.gd")
var room: Node

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	layer = 5
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	box = VBoxContainer.new()
	center.add_child(box)
	for item in [["Resume", _toggle], ["Last checkpoint", _checkpoint], ["Main menu", _menu]]:
		var b := Button.new()
		b.text = item[0]
		b.custom_minimum_size = Vector2(220, 44)
		b.pressed.connect(item[1])
		box.add_child(b)
	for slot in [1, 2, 3]:
		var s := Button.new()
		s.text = "Save to slot %d" % slot
		s.pressed.connect(func() -> void:
			Story.save(room.scene_file_path, slot)
			s.text = "Saved to slot %d" % slot)
		box.add_child(s)
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle()

func _toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	if visible:
		box.get_child(0).grab_focus()

func _checkpoint() -> void:
	_toggle()
	room._return_to_checkpoint()

func _menu() -> void:
	get_tree().change_scene_to_file("res://menu.tscn")
