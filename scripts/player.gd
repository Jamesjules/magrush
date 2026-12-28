extends CharacterBody2D
const Art := preload("res://scripts/art.gd")
## Unit-09: running, jumping and the magnet.
## MAINTENANCE: tune the feel with the constants below (pixels and seconds).

# Movement
const RUN_SPEED := 260.0
const GROUND_ACCEL := 1800.0
const AIR_ACCEL := 1200.0
const AIR_DRAG := 150.0      # slow-down in the air with no input
const GRAVITY := 1200.0
const JUMP_SPEED := 500.0    # jump height = JUMP_SPEED^2 / (2 * GRAVITY), about 104 px
const COYOTE_TIME := 0.1     # can still jump just after leaving a ledge
const JUMP_BUFFER := 0.12    # jump pressed just before landing still counts
# Magnet
const RANGE := 340.0
const MIN_ROPE := 60.0
const REEL_SPEED := 90.0     # how fast a swing pulls you in
const SWING_FORCE := 600.0
const LAUNCH_SPEED := 900.0

var cam: Camera2D
var stride := 0.0            # drives the leg animation
var target: Node2D = null    # the thing the magnet is latched to
var magnet_range := RANGE    # the spare core raises this
var rope := 0.0
var facing := 1.0
var coyote := 0.0
var buffer := 0.0
var can_launch := true       # one launch per landing
var use_mouse := false       # aim with mouse after it moves, else stick/facing

func _ready() -> void:
	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 14.0
	capsule.height = 44.0
	shape.shape = capsule
	add_child(shape)
	cam = Camera2D.new()
	cam.limit_left = -60
	cam.limit_right = 6060
	cam.limit_bottom = 720
	cam.position_smoothing_enabled = true
	add_child(cam)
	z_index = 2

func respawn(pos: Vector2) -> void:
	position = pos
	velocity = Vector2.ZERO
	target = null

func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		use_mouse = true
	elif event is InputEventKey or event is InputEventJoypadButton:
		use_mouse = false
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.3:
		use_mouse = false

func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("left", "right")
	if dir != 0.0:
		facing = signf(dir)
	if is_on_floor():
		coyote = COYOTE_TIME
		can_launch = true
	else:
		coyote -= delta
		velocity.y += GRAVITY * delta
	buffer -= delta
	if Input.is_action_just_pressed("jump"):
		buffer = JUMP_BUFFER

	_magnet(delta)
	var swinging := target != null and target.is_in_group("anchor") and Input.is_action_pressed("pull")

	if swinging:
		velocity.x += dir * SWING_FORCE * delta
	elif is_on_floor():
		velocity.x = move_toward(velocity.x, dir * RUN_SPEED, GROUND_ACCEL * delta)
	elif dir == 0.0:
		velocity.x = move_toward(velocity.x, 0.0, AIR_DRAG * delta)
	elif signf(velocity.x) != dir or absf(velocity.x) < RUN_SPEED:
		# Only steer when it would not throw away swing/launch momentum.
		velocity.x = move_toward(velocity.x, dir * RUN_SPEED, AIR_ACCEL * delta)

	if buffer > 0.0 and coyote > 0.0:
		velocity.y = -JUMP_SPEED
		buffer = 0.0
		coyote = 0.0

	if swinging:
		_apply_rope(delta)
	move_and_slide()
	stride += velocity.x * delta * 0.07
	queue_redraw()

func _magnet(delta: float) -> void:
	var pull := Input.is_action_pressed("pull")
	var push := Input.is_action_pressed("push")
	if not pull and not push:
		target = null
		return
	if target == null or position.distance_to(target.position) > magnet_range * 1.2 \
			or Input.is_action_just_pressed("pull") or Input.is_action_just_pressed("push"):
		target = _find_target()
		if target != null:
			rope = maxf(position.distance_to(target.position), MIN_ROPE)
	if target == null:
		return
	var away := (position - target.position).normalized()
	if target.is_in_group("scrap"):
		if _standing_on(target):
			return # otherwise you could fly by pulling your own step
		if pull:
			target.attract(position, velocity, delta)
		else:
			target.repel(-away, delta)
	elif push and can_launch and Input.is_action_just_pressed("push"):
		velocity = away * LAUNCH_SPEED
		can_launch = false
		coyote = 0.0
	elif pull:
		rope = move_toward(rope, MIN_ROPE, REEL_SPEED * delta)

## Keeps the player inside a circle around the anchor, preserving momentum.
func _apply_rope(delta: float) -> void:
	var offset := position + velocity * delta - target.position
	if offset.length() > rope:
		velocity = (target.position + offset.normalized() * rope - position) / delta

func _standing_on(body: Node) -> bool:
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		if hit.get_collider() == body and hit.get_normal().y < -0.7:
			return true
	return false

## Picks the magnetic object nearest to where the player is aiming.
func _find_target() -> Node2D:
	var aim := Vector2(facing, -0.6)
	var stick := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down", 0.4)
	var right_stick := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down", 0.4)
	if right_stick != Vector2.ZERO:
		aim = right_stick # right stick wins over everything
	elif use_mouse:
		aim = get_global_mouse_position() - global_position
	elif stick != Vector2.ZERO:
		aim = stick
	var best: Node2D = null
	var best_cost := INF
	for node in get_tree().get_nodes_in_group("magnetic"):
		var to: Vector2 = node.position - position
		if to.length() > magnet_range:
			continue
		var cost := to.length() * (1.0 + absf(aim.angle_to(to)))
		if cost < best_cost:
			best_cost = cost
			best = node
	return best

## Nine: all art is drawn in code, so there are no image files to manage.
func _draw() -> void:
	var metal := Color("cfd3d8")
	var dark := Color("2b2f38")
	var swing := sin(stride) * 6.0 if is_on_floor() else 4.0
	draw_line(Vector2(-6, 8), Vector2(-6 + swing, 21), dark, 6.0)  # legs
	draw_line(Vector2(6, 8), Vector2(6 - swing, 21), dark, 6.0)
	draw_circle(Vector2(0, 22), 13.0, Color(0, 0, 0, 0.25)) # contact shadow
	Art.box(self, Rect2(-12, -6, 24, 18), metal, 6.0)                       # body
	Art.box(self, Rect2(-13, -24, 26, 17), metal, 6.0)                      # head
	draw_rect(Rect2(-9 + facing * 2.0, -20, 18, 9), dark)          # visor
	Art.ball(self, Vector2(5.0 * facing, -15.5), 3.5, Color("ffb347")) # eye
	draw_line(Vector2(-6 * facing, -24), Vector2(-10 * facing, -31), dark, 2.0)
	var core := Color("ffb347")
	if Input.is_action_pressed("pull"):
		core = Color("40d8ff")
	elif Input.is_action_pressed("push"):
		core = Color("ff5a6e")
	Art.ball(self, Vector2(0, 3), 5.5, core)
	if target != null:
		draw_line(Vector2(0, 3), to_local(target.global_position), Color(core, 0.8), 3.0)
