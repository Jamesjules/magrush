extends Node2D
## Grey-box Chapter 1 (Scrapyard): input, level, respawn, Bolt choice, compactor rush.
## STORY: a spare core sits on the high ledge. Carry it to Bolt to repair him, OR press
## "use" near it to fit it into Nine (longer magnet range). The player chooses by acting.
## MAINTENANCE: edit the level in _build_level(). Coordinates are pixels, y points DOWN.
## No score, lives or HUD by design.

const Player := preload("res://scripts/player.gd")
const Scrap := preload("res://scripts/scrap.gd")
const Anchor := preload("res://scripts/anchor.gd")
const Story := preload("res://scripts/story.gd")
const Backdrop := preload("res://scripts/backdrop.gd")
const Bolt := preload("res://scripts/bolt.gd")
const RUSH_START := 3500.0    # crossing this x starts the compactor
const RUSH_END := 5600.0      # safety: compactor stops
const CRUSH_HOME := 3100.0
const CRUSH_SPEED := 190.0    # player runs at 260
const KILL_Y := 900.0 # anything below this has fallen out of the level
## Silent checkpoints (left to right). The player returns to the last one reached.
var checkpoints: Array[Vector2] = [Vector2(120, 560), Vector2(960, 560), Vector2(1760, 560), Vector2(2700, 560), Vector2(3400, 560)]

var player: Player
var checkpoint := 0
var bolt: Bolt
var part: Scrap            # null once used
var crusher: Polygon2D
var rushing := false
var ground_color := Color("4a3b32")   # per-chapter art colours
var edge_color := Color("c07a3e")

func _ready() -> void:
	_setup_input()
	_build_level()
	player.magnet_range = Story.magnet_range

func _build_level() -> void:
	add_child(Backdrop.new())
	# _block(x, y, width, height), x/y = top-left corner.
	_block(-60, 0, 60, 700)     # left wall
	_block(0, 600, 1150, 200)   # first floor
	_block(700, 470, 200, 130)  # 1) too high to jump: use a crate as a step
	_block(1700, 600, 2500, 200) # second floor (the gap before it needs a swing)
	_block(3750, 530, 60, 70)    # rush hurdles
	_block(4000, 510, 60, 90)
	_block(4700, 600, 1350, 200) # floor after the rush pit
	_block(5100, 520, 80, 80)
	_block(2250, 340, 250, 30)  # 3) high ledge: needs a launch
	_block(6000, 0, 60, 700)     # right wall
	_add(Scrap.new(), Vector2(420, 580))
	_add(Anchor.new(), Vector2(1425, 330)) # 2) swing across the pit
	_add(Anchor.new(), Vector2(2180, 650)) # launch pad: stand on it and push
	_add(Anchor.new(), Vector2(4450, 330)) # rush pit swing
	part = Scrap.new()
	part.size = 20.0
	part.color = Color("ffd23f")
	_add(part, Vector2(2420, 325))
	bolt = Bolt.new()
	_add(bolt, Vector2(2850, 588))
	crusher = Polygon2D.new()
	var teeth := PackedVector2Array([Vector2(-900, 0)])
	for i in 15: # jagged crushing face
		teeth.append(Vector2(-30, i * 60))
		teeth.append(Vector2(0, i * 60 + 30))
	teeth.append(Vector2(-900, 900))
	crusher.polygon = teeth
	crusher.color = Color("7a2e2e")
	crusher.z_index = 3
	crusher.visible = false
	_add(crusher, Vector2(CRUSH_HOME, 0))
	player = Player.new()
	_add(player, checkpoints[0])

func _add(node: Node2D, pos: Vector2) -> void:
	node.position = pos
	add_child(node)

func _block(x: float, y: float, w: float, h: float) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w, h)
	shape.shape = rect
	shape.position = Vector2(w, h) / 2.0
	var art := Polygon2D.new()
	art.polygon = PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, h), Vector2(0, h)])
	art.color = ground_color
	var edge := Polygon2D.new() # lit top edge
	edge.polygon = PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, 6), Vector2(0, 6)])
	edge.color = edge_color
	body.add_child(shape)
	body.add_child(art)
	body.add_child(edge)
	_add(body, Vector2(x, y))

func _physics_process(delta: float) -> void:
	for i in range(checkpoint + 1, checkpoints.size()):
		if player.is_on_floor() and player.position.x >= checkpoints[i].x:
			checkpoint = i
	_update_choice()
	_update_exit()
	_update_rush(delta)
	if Input.is_action_just_pressed("restart") or player.position.y > KILL_Y:
		_return_to_checkpoint()
	for scrap in get_tree().get_nodes_in_group("scrap"):
		if scrap.position.y > KILL_Y:
			scrap.reset()

## Reaching the far end of Chapter 1 loads Chapter 2.
func _update_exit() -> void:
	if player.position.x > 5850.0:
		set_physics_process(false)
		get_tree().change_scene_to_file.call_deferred("res://chapter2.tscn")

## Restart keeps your story choice; it only resets positions.
func _return_to_checkpoint() -> void:
	player.respawn(checkpoints[checkpoint])
	rushing = false
	crusher.visible = false
	crusher.position.x = CRUSH_HOME
	for scrap in get_tree().get_nodes_in_group("scrap"):
		scrap.reset()

func _update_choice() -> void:
	if part == null:
		return
	if part.position.distance_to(bolt.position) < 50.0:
		bolt.repair(player)
		Story.bolt_repaired = true
		_use_part()
	elif Input.is_action_just_pressed("use") and part.position.distance_to(player.position) < 70.0:
		Story.magnet_range = 430.0
		player.magnet_range = 430.0
		_use_part()

func _use_part() -> void:
	player.target = null # never keep a pointer to a removed object
	part.queue_free()
	part = null

func _update_rush(delta: float) -> void:
	var x := player.position.x
	if not rushing and x > RUSH_START and x < RUSH_END:
		rushing = true
		crusher.visible = true
	if rushing and crusher.position.x < RUSH_END - 100.0:
		crusher.position.x += CRUSH_SPEED * delta
		if x - 14.0 < crusher.position.x:
			_return_to_checkpoint()

## Controls are defined here so they are easy to read and change.
func _setup_input() -> void:
	_bind("left", [KEY_A, KEY_LEFT], [], JOY_AXIS_LEFT_X, -1.0)
	_bind("right", [KEY_D, KEY_RIGHT], [], JOY_AXIS_LEFT_X, 1.0)
	_bind("jump", [KEY_SPACE, KEY_W], [JOY_BUTTON_A])
	_bind("pull", [KEY_E], [], JOY_AXIS_TRIGGER_RIGHT, 1.0, MOUSE_BUTTON_LEFT)
	_bind("push", [KEY_Q], [], JOY_AXIS_TRIGGER_LEFT, 1.0, MOUSE_BUTTON_RIGHT)
	_bind("use", [KEY_F], [JOY_BUTTON_X]) # Xbox X / PlayStation Square
	_bind("aim_left", [], [], JOY_AXIS_RIGHT_X, -1.0)
	_bind("aim_right", [], [], JOY_AXIS_RIGHT_X, 1.0)
	_bind("aim_up", [], [], JOY_AXIS_RIGHT_Y, -1.0)
	_bind("aim_down", [], [], JOY_AXIS_RIGHT_Y, 1.0)
	_bind("restart", [KEY_R], [JOY_BUTTON_START])

func _bind(action: String, keys: Array, buttons: Array, axis := -1, dir := 0.0, mouse := 0) -> void:
	if InputMap.has_action(action):
		return # already set up before a restart
	InputMap.add_action(action, 0.3)
	var events: Array[InputEvent] = []
	for k in keys:
		var e := InputEventKey.new()
		e.physical_keycode = k
		events.append(e)
	for b in buttons:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		events.append(e)
	if axis >= 0:
		var e := InputEventJoypadMotion.new()
		e.axis = axis
		e.axis_value = dir
		events.append(e)
	if mouse > 0:
		var e := InputEventMouseButton.new()
		e.button_index = mouse
		events.append(e)
	for e in events:
		e.device = -1 # any device
		InputMap.action_add_event(action, e)
