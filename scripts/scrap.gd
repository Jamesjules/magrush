extends RigidBody2D
## Loose metal crate. It is moved by setting velocity, so floor friction
## can't make the magnet feel weak.
var size := 40.0              # set before adding to the level
var color := Color("b06d33")
const SPEED := 380.0
const ACCEL := 2600.0
const HOLD_DISTANCE := 48.0 # where a pulled crate stops, next to the player

var home := Vector2.ZERO

func _ready() -> void:
	home = position
	lock_rotation = true # stays a dependable step
	can_sleep = false
	add_to_group("magnetic")
	add_to_group("scrap")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(size, size)
	shape.shape = rect
	add_child(shape)

func attract(to: Vector2, carrier_velocity: Vector2, delta: float) -> void:
	var offset := to - position
	var wanted := carrier_velocity
	if offset.length() > HOLD_DISTANCE:
		wanted = offset.normalized() * SPEED
	linear_velocity = linear_velocity.move_toward(wanted, ACCEL * delta)

func repel(direction: Vector2, delta: float) -> void:
	linear_velocity = linear_velocity.move_toward(direction * SPEED, ACCEL * delta)

func reset() -> void:
	PhysicsServer2D.body_set_state(get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D(0.0, home))
	linear_velocity = Vector2.ZERO

func _draw() -> void:
	draw_rect(Rect2(-size / 2, -size / 2, size, size), color)
	draw_rect(Rect2(-size / 2, -size / 2, size, size), color.darkened(0.45), false, 3.0)
	draw_line(Vector2(-size, -size) * 0.4, Vector2(size, size) * 0.4, color.darkened(0.3), 3.0)
