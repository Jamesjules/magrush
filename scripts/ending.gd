extends Control
## Shows the ending earned by the player's choices, then returns to the menu.
const Story := preload("res://scripts/story.gd")
const Music := preload("res://scripts/music.gd")
const TEXT := {
	"release": "The tower falls quiet. Nine's core goes dark...\nbut Bolt keeps one small spark safe.",
	"replace": "The tower obeys Nine now. It is very quiet up here.\nFar below, someone is still waiting.",
	"together": "Every unit Nine helped shares the load.\nThe tower stops, and Nine walks home with them."}

func _ready() -> void:
	Music.play(self, "ending")
	var label := Label.new()
	label.text = TEXT[Story.ending] + "\n\nPress Jump to return"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 30)
	add_child(label)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	label.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		get_tree().change_scene_to_file("res://menu.tscn")
