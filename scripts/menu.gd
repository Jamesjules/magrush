extends Control
## Title menu, options and key mapping. Works with mouse, keyboard and gamepad.
const Music := preload("res://scripts/music.gd")
const Settings := preload("res://scripts/settings.gd")
const Art := preload("res://scripts/art.gd")
const Story := preload("res://scripts/story.gd")
var box: VBoxContainer
var waiting := "" # action being rebound
var waiting_pad := false

func _ready() -> void:
	get_tree().paused = false
	Settings.apply()
	Music.play(self, "menu")
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	theme = _make_theme()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	_main()

func _page(title: String) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	var label := Label.new()
	label.text = title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 56 if title == "MAGRUSH" else 32)
	label.add_theme_color_override("font_color", Color("ffb347"))
	box.add_child(label)

func _button(text: String, action: Callable, parent: Node = null) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(260, 42)
	b.pressed.connect(action)
	(parent if parent else box).add_child(b)
	return b

func _main() -> void:
	_page("MAGRUSH")
	var first: Button
	if Story.has_save():
		first = _button("Continue", _continue)
	_button("Load game", _load_page)
	var new_game := _button("New game", _new_game)
	_button("2.5D test room", get_tree().change_scene_to_file.bind("res://test3d.tscn"))
	_button("Controls", _controls)
	_button("Fullscreen on / off", _toggle_screen)
	_button("Sound: %d%%" % int(Settings.volume * 100), _cycle_volume)
	_button("Quit", get_tree().quit)
	(first if first else new_game).grab_focus()

func _new_game() -> void:
	Story.reset()
	get_tree().change_scene_to_file("res://intro.tscn")

func _continue() -> void:
	get_tree().change_scene_to_file(Story.load_save())

func _load_page() -> void:
	_page("Load game")
	for slot in [1, 2, 3]:
		var b := _button("Slot %d: %s" % [slot, Story.describe(slot)], _load.bind(slot))
		b.disabled = not Story.has_save(slot)
	_button("Back", _main).grab_focus()

func _load(slot: int) -> void:
	get_tree().change_scene_to_file(Story.load_save(slot))

func _toggle_screen() -> void:
	Settings.fullscreen = not Settings.fullscreen
	Settings.set_screen()
	Settings.save()

## 100% -> 50% -> off.
func _cycle_volume() -> void:
	Settings.volume = 1.0 if Settings.volume <= 0.0 else Settings.volume - 0.5
	Settings.set_volume()
	Settings.save()
	_main()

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

## Rounded panel and glowing focus. Change the colours here to restyle the menu.
func _make_theme() -> Theme:
	var t := Theme.new()
	t.set_stylebox("panel", "PanelContainer", _style(Color(0.08, 0.07, 0.11, 0.92), Color("4a3b52"), 28))
	t.set_stylebox("normal", "Button", _style(Color("2a2533"), Color("4a3b52"), 8))
	t.set_stylebox("hover", "Button", _style(Color("3a3346"), Color("40d8ff"), 8))
	t.set_stylebox("pressed", "Button", _style(Color("1d3b4a"), Color("40d8ff"), 8))
	t.set_stylebox("focus", "Button", _style(Color(0, 0, 0, 0), Color("40d8ff"), 8))
	t.set_font_size("font_size", "Button", 20)
	return t

func _style(fill: Color, border: Color, pad: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(10)
	s.set_content_margin_all(pad)
	return s

## Scenery behind the menu: halo moon over a dark skyline.
func _draw() -> void:
	var sky := Color("0f3d4a")
	draw_rect(Rect2(Vector2.ZERO, size), sky)
	Art.halo(self, Vector2(size.x * 0.18, size.y * 0.55), 90.0, sky, Color("f0a356"))
	for i in int(size.x / 120.0) + 1:
		var h := 110 + (i * 137) % 200
		draw_rect(Rect2(i * 120, size.y - h, 100, h), Color("17303b"))
		draw_rect(Rect2(i * 120 + 20 + i % 3 * 20, size.y - h + 30, 10, 14), Color("ffc46b"))
