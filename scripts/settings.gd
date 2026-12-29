extends RefCounted
## Controls and options, saved to user://settings.cfg.
## MAINTENANCE: to add an action, add one row to ACTIONS. Pad codes: a button
## number, or 100 + axis number for triggers.
const FILE := "user://settings.cfg"
const ACTIONS := [ # name, label, default key, default pad
	["left", "Move left", KEY_A, JOY_BUTTON_DPAD_LEFT],
	["right", "Move right", KEY_D, JOY_BUTTON_DPAD_RIGHT],
	["jump", "Jump", KEY_SPACE, JOY_BUTTON_A],
	["pull", "Magnet pull", KEY_E, 100 + JOY_AXIS_TRIGGER_RIGHT],
	["push", "Magnet push", KEY_Q, 100 + JOY_AXIS_TRIGGER_LEFT],
	["use", "Use spare core", KEY_F, JOY_BUTTON_X],
	["restart", "Checkpoint", KEY_R, JOY_BUTTON_BACK]]
const PAD_NAMES := {0: "A / Cross", 1: "B / Circle", 2: "X / Square", 3: "Y / Triangle",
	4: "Back / Share", 9: "LB / L1", 10: "RB / R1", 11: "D-pad up", 12: "D-pad down",
	13: "D-pad left", 14: "D-pad right", 104: "LT / L2", 105: "RT / R2"}
static var keys := {}
static var pads := {}
static var fullscreen := false
static var volume := 1.0
static var loaded := false

static func defaults() -> void:
	for a in ACTIONS:
		keys[a[0]] = a[2]
		pads[a[0]] = a[3]

static func apply() -> void:
	if not loaded:
		loaded = true
		defaults()
		var cfg := ConfigFile.new()
		if cfg.load(FILE) == OK:
			for a in ACTIONS:
				keys[a[0]] = cfg.get_value("keys", a[0], a[2])
				pads[a[0]] = cfg.get_value("pads", a[0], a[3])
			fullscreen = cfg.get_value("video", "fullscreen", false)
			volume = cfg.get_value("audio", "volume", 1.0)
		set_screen()
		set_volume()
	for a in ACTIONS:
		var n: String = a[0]
		_reset(n)
		_add(n, _key(keys[n]))
		var code: int = pads[n]
		_add(n, _axis(code - 100, 1.0) if code >= 100 else _button(code))
	# Fixed extras: sticks, arrow keys, W, mouse, pause.
	_add("left", _axis(JOY_AXIS_LEFT_X, -1.0))
	_add("right", _axis(JOY_AXIS_LEFT_X, 1.0))
	_add("left", _key(KEY_LEFT))
	_add("right", _key(KEY_RIGHT))
	_add("jump", _key(KEY_W))
	if not DisplayServer.is_touchscreen_available():
		_add("pull", _mouse(MOUSE_BUTTON_LEFT))
		_add("push", _mouse(MOUSE_BUTTON_RIGHT))
	for aim in [["aim_left", 2, -1.0], ["aim_right", 2, 1.0], ["aim_up", 3, -1.0], ["aim_down", 3, 1.0]]:
		_reset(aim[0])
		_add(aim[0], _axis(aim[1], aim[2]))
	_reset("pause")
	_add("pause", _key(KEY_ESCAPE))
	_add("pause", _button(JOY_BUTTON_START))
	_add("ui_accept", _button(JOY_BUTTON_A))
	_add("ui_cancel", _button(JOY_BUTTON_B))

static func save() -> void:
	var cfg := ConfigFile.new()
	for n in keys:
		cfg.set_value("keys", n, keys[n])
		cfg.set_value("pads", n, pads[n])
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.set_value("audio", "volume", volume)
	cfg.save(FILE)

## Sets a new binding; an action already using it takes the old one (swap).
static func rebind(table: Dictionary, action: String, code: int) -> void:
	for other in table:
		if table[other] == code:
			table[other] = table[action]
	table[action] = code
	apply()
	save()

static func set_volume() -> void:
	AudioServer.set_bus_mute(0, volume <= 0.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.01)))

static func set_screen() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

static func _reset(n: String) -> void:
	if InputMap.has_action(n):
		InputMap.action_erase_events(n)
	else:
		InputMap.add_action(n, 0.3)

static func _add(n: String, e: InputEvent) -> void:
	e.device = -1
	if not InputMap.action_has_event(n, e):
		InputMap.action_add_event(n, e)

static func _key(code: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e

static func _button(b: int) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	return e

static func _axis(a: int, v: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = a
	e.axis_value = v
	return e

static func _mouse(b: int) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = b
	return e
