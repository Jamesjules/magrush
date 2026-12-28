extends CharacterBody2D
# ==============================================================================
# FILE: scripts/player.gd
# PROJECT: magrush (Godot 4.8)
# PURPOSE: Limbo-style 2D platformer movement + magnetic pull/push controller.
# ATTACH TO: Player (CharacterBody2D) in scenes/player.tscn
# REQUIRED CHILD NODES:
#   - CollisionShape2D (body hitbox)
#   - MagnetField (Area2D) -> with a CircleShape2D child (e.g., radius 260)
#   - BeamLine (Line2D) -> optional visual line showing active magnetic tether
# ==============================================================================

@export_group("Movement")
@export var move_speed: float = 240.0
@export var acceleration: float = 1800.0
@export var friction: float = 2200.0
@export var jump_velocity: float = -430.0
@export var coyote_time: float = 0.12

@export_group("Magnetism")
@export var magnet_force: float = 1150.0
@export var max_pull_speed: float = 520.0
@export var min_distance: float = 36.0 # Prevents jitter when crate touches player
@export var pull_color: Color = Color(0.25, 0.85, 1.0, 0.9) # Sci-fi cyan / pull
@export var push_color: Color = Color(1.0, 0.35, 0.45, 0.9) # Repel / push

var _coyote_timer: float = 0.0
var _active_target: RigidBody2D = null

@onready var magnet_field: Area2D = get_node_or_null("MagnetField")
@onready var beam_line: Line2D = get_node_or_null("BeamLine")

func _ready() -> void:
	if beam_line != null:
		beam_line.top_level = true
		beam_line.width = 3.0
		beam_line.visible = false

func _physics_process(delta: float) -> void:
	_update_movement(delta)
	_update_magnet(delta)
	move_and_slide()

func _update_movement(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
	else:
		_coyote_timer = coyote_time

	var dir := Input.get_axis("move_left", "move_right")
	if is_zero_approx(dir):
		dir = Input.get_axis("ui_left", "ui_right")

	if not is_zero_approx(dir):
		velocity.x = move_toward(velocity.x, dir * move_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	var jump_pressed := Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("ui_accept")
	if jump_pressed and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_coyote_timer = 0.0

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
