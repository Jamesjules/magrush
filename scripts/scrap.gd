extends RigidBody2D
const Art := preload("res://scripts/art.gd")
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
	contact_monitor = true
	max_contacts_reported = 4
	lock_rotation = true # stays a dependable step
	can_sleep = false
	add_to_group("magnetic")
	add_to_group("scrap")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(size, size)
	shape.shape = rect
	add_child(shape)

var speed := 0.0 # speed before this frame's collision

func _physics_process(_delta: float) -> void:
	for body in get_colliding_bodies():
		if speed > 250.0 and body.is_in_group("breakable"):
			body.queue_free()
	speed = linear_velocity.length()

func attract(to: Vector2, carrier_velocity: Vector2, delta: float) -> void:
	var offset := to - position
	var wanted := carrier_velocity
	if offset.length() > HOLD_DISTANCE:
		wanted = offset.normalized() * SPEED
	# Caught on a corner: go straight up, because pushing sideways adds friction.
	if offset.y < -10.0 and offset.length() > HOLD_DISTANCE and get_contact_count() > 0 \
			and linear_velocity.length() < 20.0:
		linear_velocity = Vector2(0, -SPEED * 0.7)
		return
	linear_velocity = linear_velocity.move_toward(wanted, ACCEL * delta)

func repel(direction: Vector2, delta: float) -> void:
	linear_velocity = linear_velocity.move_toward(direction * SPEED, ACCEL * delta)

func reset() -> void:
	PhysicsServer2D.body_set_state(get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D(0.0, home))
	linear_velocity = Vector2.ZERO

func _draw() -> void:
	var file := "res://art/core.svg" if size < 30.0 else "res://art/crate.svg"
	draw_texture_rect(load(file), Rect2(-size / 2.0, -size / 2.0, size, size), false)
