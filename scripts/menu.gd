extends Control
## Title menu, options and key mapping. Works with mouse, keyboard and gamepad.
const Settings := preload("res://scripts/settings.gd")
const Story := preload("res://scripts/story.gd")
var box: VBoxContainer
var waiting := "" # action being rebound
var waiting_pad := false

func _ready() -> void:
	get_tree().paused = false
	Settings.apply()
	set_anchors_preset(PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("17141c")
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(PRESET_FULL_RECT)
	add_child(center)
	box = VBoxContainer.new()
	center.add_child(box)
	_main()

func _page(title: String) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	var label := Label.new()
	label.text = title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 44)
	box.add_child(label)

func _button(text: String, action: Callable, parent: Node = null) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(220, 40)
	b.pressed.connect(action)
	(parent if parent else box).add_child(b)
	return b

func _main() -> void:
	_page("MAGRUSH")
	var first: Button
	if Story.has_save():
		first = _button("Continue", _continue)
	var new_game := _button("New game", _new_game)
	_button("Controls", _controls)
	_button("Fullscreen on / off", _toggle_screen)
	_button("Quit", get_tree().quit)
	(first if first else new_game).grab_focus()

func _new_game() -> void:
	Story.reset()
	get_tree().change_scene_to_file("res://intro.tscn")

func _continue() -> void:
	get_tree().change_scene_to_file(Story.load_save())

func _toggle_screen() -> void:
	Settings.fullscreen = not Settings.fullscreen
	Settings.set_screen()
	Settings.save()

func _controls() -> void:
	_page("Controls")
	var grid := GridContainer.new()
	grid.columns = 3
	box.add_child(grid)
	for heading in ["Action", "Keyboard", "Gamepad"]:
		var h := Label.new()
		h.text = heading
		grid.add_child(h)
	var first: Button
	for a in Settings.ACTIONS:
		var label := Label.new()
		label.text = a[1]
		grid.add_child(label)
		var n: String = a[0]
		var k := _button(OS.get_keycode_string(Settings.keys[n]), _wait.bind(n, false), grid)
		_button(Settings.PAD_NAMES.get(Settings.pads[n], "Button %d" % Settings.pads[n]), _wait.bind(n, true), grid)
		if first == null:
			first = k
	var note := Label.new()
	note.text = "Fixed: left stick moves, right stick aims, mouse buttons pull/push, Esc / Start pauses."
	box.add_child(note)
	_button("Reset to defaults", _reset_controls)
	_button("Back", _main)
	first.grab_focus()

func _wait(action: String, pad: bool) -> void:
	waiting = action
	waiting_pad = pad
	_page("Press a gamepad button or trigger" if pad else "Press a key")
	var hint := Label.new()
	hint.text = "Esc or Start cancels"
	box.add_child(hint)

func _reset_controls() -> void:
	Settings.defaults()
	Settings.apply()
	Settings.save()
	_controls()

func _input(event: InputEvent) -> void:
	if waiting == "":
		return
	get_viewport().set_input_as_handled()
	var cancel: bool = event.is_action_pressed("pause")
	var code := -1
	if not waiting_pad and event is InputEventKey and event.pressed:
		code = event.physical_keycode
	elif waiting_pad and event is InputEventJoypadButton and event.pressed:
		code = event.button_index
	elif waiting_pad and event is InputEventJoypadMotion and event.axis >= 4 and event.axis_value > 0.5:
		code = 100 + event.axis
	if code < 0 and not cancel:
		return
	if not cancel:
		Settings.rebind(Settings.pads if waiting_pad else Settings.keys, waiting, code)
	waiting = ""
	_controls()
