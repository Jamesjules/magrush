extends CharacterBody2D
# ==============================================================================
# FILE: scripts/player.gd
# PROJECT: magrush (Godot 4.8)
# CHARACTER: "Unit-09" (Scrapyard Prototype) — Silhouette with glowing magnet core
# PURPOSE:
#   - Limbo-style 2D platformer movement + Double Jump + Coyote Time.
#   - Character "life": squash-and-stretch, idle breathing, facing eye, core pulse.
#   - Magnetic pull/push physics on RigidBody2D objects inside MagnetField.
# ==============================================================================

@export_group("Movement")
@export var move_speed: float = 250.0
@export var acceleration: float = 1900.0
@export var friction: float = 2300.0
@export var jump_velocity: float = -430.0
@export var double_jump_velocity: float = -390.0
@export var max_jumps: int = 2
@export var coyote_time: float = 0.12

@export_group("Magnetism")
@export var magnet_force: float = 1200.0
@export var max_pull_speed: float = 540.0
@export var min_distance: float = 36.0
@export var pull_color: Color = Color(0.25, 0.85, 1.0, 0.95) # Sci-fi cyan / pull
@export var push_color: Color = Color(1.0, 0.35, 0.45, 0.95) # Repel / push
@export var idle_core_color: Color = Color(0.95, 0.65, 0.25, 0.9) # Warm scrapyard amber

@export_group("Character Life")
@export var breathe_speed: float = 3.2
@export var breathe_amount: float = 0.04

var _coyote_timer: float = 0.0
var _jumps_left: int = 2
var _was_on_floor: bool = false
var _facing: float = 1.0
var _time: float = 0.0
var _active_target: RigidBody2D = null
var _spawn_pos: Vector2 = Vector2.ZERO

@onready var visual_root: Node2D = get_node_or_null("VisualRoot")
@onready var eye_node: ColorRect = get_node_or_null("VisualRoot/Eye")
@onready var core_node: ColorRect = get_node_or_null("VisualRoot/Core")
@onready var magnet_field: Area2D = get_node_or_null("MagnetField")
@onready var beam_line: Line2D = get_node_or_null("BeamLine")

func _ready() -> void:
	_spawn_pos = global_position
	if beam_line != null:
		beam_line.top_level = true
		beam_line.width = 3.0
		beam_line.visible = false

func _physics_process(delta: float) -> void:
	_time += delta
	_update_movement(delta)
	_update_magnet(delta)
	move_and_slide()
	_update_character_life(delta)

	# Respawn if player falls into a scrapyard pit.
	if global_position.y > 900.0:
		respawn()

func respawn() -> void:
	global_position = _spawn_pos
	velocity = Vector2.ZERO
	_jumps_left = max_jumps

func _update_movement(delta: float) -> void:
	var on_floor := is_on_floor()

	if on_floor:
		_coyote_timer = coyote_time
		_jumps_left = max_jumps
	else:
		velocity += get_gravity() * delta
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)

	var dir := Input.get_axis("move_left", "move_right")
	if is_zero_approx(dir):
		dir = Input.get_axis("ui_left", "ui_right")

	if not is_zero_approx(dir):
		_facing = signf(dir)
		velocity.x = move_toward(velocity.x, dir * move_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	# First jump (with coyote time) + Double jump in mid-air.
	var jump_pressed := Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("ui_accept")
	if jump_pressed:
		if _coyote_timer > 0.0:
			velocity.y = jump_velocity
			_coyote_timer = 0.0
			_jumps_left = max_jumps - 1
			_apply_squash(Vector2(0.78, 1.25))
		elif _jumps_left > 0:
			velocity.y = double_jump_velocity
			_jumps_left -= 1
			_apply_squash(Vector2(1.22, 0.80)) # Mid-air magnetic pulse hop feel

	# Landing squash feedback.
	if on_floor and not _was_on_floor:
		_apply_squash(Vector2(1.28, 0.74))
	_was_on_floor = on_floor

func _update_character_life(delta: float) -> void:
	if visual_root == null:
		return

	# Subtle breathing while idle on ground, leaning forward when running.
	var target_scale := Vector2.ONE
	if is_on_floor() and absf(velocity.x) < 15.0:
		var breath := sin(_time * breathe_speed) * breathe_amount
		target_scale = Vector2(1.0 - breath * 0.5, 1.0 + breath)

	visual_root.scale = visual_root.scale.lerp(target_scale, clampf(delta * 10.0, 0.0, 1.0))
	visual_root.rotation = lerpf(visual_root.rotation, (velocity.x / move_speed) * 0.09, clampf(delta * 12.0, 0.0, 1.0))

	# Shift the glowing eye in the direction Unit-09 is facing.
	if eye_node != null:
		var target_eye_x := 4.0 if _facing > 0.0 else -10.0
		eye_node.position.x = lerpf(eye_node.position.x, target_eye_x, clampf(delta * 16.0, 0.0, 1.0))

	# Pulse the magnet core color based on active power.
	if core_node != null:
		if Input.is_action_pressed("magnet_pull"):
			core_node.color = pull_color
		elif Input.is_action_pressed("magnet_push"):
			core_node.color = push_color
		else:
			var pulse := 0.85 + 0.15 * sin(_time * 4.5)
			core_node.color = Color(idle_core_color.r * pulse, idle_core_color.g * pulse, idle_core_color.b * pulse, 1.0)

func _apply_squash(squash: Vector2) -> void:
	if visual_root != null:
		visual_root.scale = squash

func _update_magnet(delta: float) -> void:
	var pulling := Input.is_action_pressed("magnet_pull")
	var pushing := Input.is_action_pressed("magnet_push")

	if not pulling and not pushing:
		_active_target = null
		if beam_line != null:
			beam_line.visible = false
		return

	if _active_target == null or not is_instance_valid(_active_target) or not _is_in_field(_active_target):
		_active_target = _find_closest_magnetic_body()

	if _active_target == null:
		if beam_line != null:
			beam_line.visible = false
		return

	var to_player := global_position - _active_target.global_position
	var dist := maxf(to_player.length(), min_distance)
	var direction_to_player := to_player / dist

	var sign_mult := 1.0 if pulling else -1.0
	var falloff := clampf(1.0 - (dist / 420.0), 0.35, 1.0)
	var force_vec := direction_to_player * magnet_force * falloff * sign_mult

	_active_target.sleeping = false
	_active_target.apply_central_force(force_vec * delta * 60.0)

	if _active_target.linear_velocity.length() > max_pull_speed:
		_active_target.linear_velocity = _active_target.linear_velocity.normalized() * max_pull_speed

	if beam_line != null:
		beam_line.visible = true
		beam_line.default_color = pull_color if pulling else push_color
		beam_line.points = PackedVector2Array([global_position, _active_target.global_position])

func _is_in_field(body: RigidBody2D) -> bool:
	if magnet_field == null:
		return false
	return body in magnet_field.get_overlapping_bodies()

func _find_closest_magnetic_body() -> RigidBody2D:
	if magnet_field == null:
		return null

	var best: RigidBody2D = null
	var best_dist := INF

	for body in magnet_field.get_overlapping_bodies():
		if body is RigidBody2D and body.is_in_group("magnetic"):
			var d := global_position.distance_squared_to(body.global_position)
			if d < best_dist:
				best_dist = d
				best = body

	return best
