extends CharacterBody3D
## Nine in 2.5D. Moves only on the X/Y plane. Units are metres.
const RUN := 6.5
const GRAVITY := 30.0
const JUMP := 12.0          # height = JUMP^2 / (2*GRAVITY) = 2.4 m
const RANGE := 8.5
const Look := preload("res://three/look.gd")
var model := Node3D.new()
var legs: Array[Node3D] = []
var scarf: Array[Node3D] = []
var face: Array[Node3D] = [] # eye and core, kept on the camera side
var beam := MeshInstance3D.new()
var target: Node3D = null
var rope := 0.0
var stride := 0.0
var facing := 1.0
var can_launch := true

func _ready() -> void:
	axis_lock_linear_z = true
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.5
	shape.shape = capsule
	add_child(shape)
	add_child(model)
	var navy := Color("2b3152")
	Look.capsule(model, Vector3(0, -0.12, 0), 0.3, 0.75, navy)   # coat
	Look.ball(model, Vector3(0, 0.48, 0), 0.38, navy)            # head
	face.append(Look.ball(model, Vector3(0.27, 0.5, 0.26), 0.14, Color("ffd27a"), 3.0))
	face.append(Look.ball(model, Vector3(0.12, -0.1, 0.29), 0.09, Color("ffd27a"), 2.0))
	for side in [-0.16, 0.16]:
		var hip := Node3D.new()
		hip.position = Vector3(0, -0.35, side)
		model.add_child(hip)
		Look.capsule(hip, Vector3(0, -0.2, 0), 0.1, 0.45, navy)
		legs.append(hip)
	for i in 6: # scarf segments trail behind
		scarf.append(Look.ball(model, Vector3.ZERO, 0.15 - i * 0.014, Color("ee2b24")))
	var lamp := OmniLight3D.new()
	lamp.light_color = Color("ffb36b")
	lamp.omni_range = 5.0
	lamp.position = Vector3(0, 0, 1.0)
	add_child(lamp)
	var rod := CylinderMesh.new()
	rod.top_radius = 0.04
	rod.bottom_radius = 0.04
	rod.height = 1.0
	rod.material = Look.material(Color("9fefff"), 3.0)
	beam.mesh = rod
	beam.top_level = true
	add_child(beam)

func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("left", "right")
	if dir != 0.0:
		facing = signf(dir)
	if is_on_floor():
		can_launch = true
		if Input.is_action_just_pressed("jump"):
			velocity.y = JUMP
	else:
		velocity.y -= GRAVITY * delta
	var pull := Input.is_action_pressed("pull")
	var push := Input.is_action_pressed("push")
	if not pull and not push:
		target = null
	elif target == null or Input.is_action_just_pressed("pull") or Input.is_action_just_pressed("push"):
		target = _nearest()
		if target:
			rope = position.distance_to(target.position)
	var swinging := false
	if target:
		var away := (position - target.position).normalized()
		if target is RigidBody3D:
			var wanted := away * 9.0 if push else -away * 9.0
			if pull and position.distance_to(target.position) < 1.3:
				wanted = velocity
			target.linear_velocity = target.linear_velocity.move_toward(wanted, 70.0 * delta)
		elif push and can_launch and Input.is_action_just_pressed("push"):
			velocity = away * 22.0
			can_launch = false
		elif pull:
			swinging = true
			rope = move_toward(rope, 1.5, 2.0 * delta)
	if swinging:
		velocity.x += dir * 14.0 * delta
		var offset := position + velocity * delta - target.position
		if offset.length() > rope:
			velocity = (target.position + offset.normalized() * rope - position) / delta
	elif is_on_floor() or (dir != 0.0 and (signf(velocity.x) != dir or absf(velocity.x) < RUN)):
		velocity.x = move_toward(velocity.x, dir * RUN, 45.0 * delta)
	velocity.z = 0.0
	move_and_slide()
	_animate(delta)

func _nearest() -> Node3D:
	var best: Node3D = null
	var cost := RANGE
	for node in get_tree().get_nodes_in_group("magnet3d"):
		var to: Vector3 = node.position - position
		var score := to.length() * (0.7 if signf(to.x) == facing else 1.0)
		if to.length() < RANGE and score < cost:
			cost = score
			best = node
	return best

func _animate(delta: float) -> void:
	stride += velocity.x * delta * 2.2
	model.rotation.y = lerp_angle(model.rotation.y, 0.0 if facing > 0.0 else PI, delta * 12.0)
	for part in face:
		part.position.z = absf(part.position.z) * facing
	var swing := sin(stride) * 0.8 if is_on_floor() else 0.5
	legs[0].rotation.z = swing
	legs[1].rotation.z = -swing
	var t := Time.get_ticks_msec() * 0.012
	for i in scarf.size(): # local -X is always behind
		var lag := 0.16 + absf(velocity.x) * 0.012
		scarf[i].position = Vector3(-0.18 - i * lag, 0.18 - i * 0.02 - velocity.y * i * 0.008 + sin(t - i) * 0.04 * i, 0)
	beam.visible = target != null
	if target:
		var span := target.position - position
		var side := span.cross(Vector3.BACK).normalized()
		beam.global_transform = Transform3D(Basis(side, span, side.cross(span).normalized()), position + span * 0.5)
