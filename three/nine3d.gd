extends Node3D
## Nine's model and animation. Never still: breathes, looks around, blinks, scarf flutters.
const Look := preload("res://three/look.gd")
var torso := Node3D.new()
var head := Node3D.new()
var eye: MeshInstance3D
var core: MeshInstance3D
var antenna := Node3D.new()
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var scarf: Array[MeshInstance3D] = []
var time := 0.0
var stride := 0.0

func _ready() -> void:
	var navy := Color("343c66")
	add_child(torso)
	Look.capsule(torso, Vector3(0, -0.02, 0), 0.09, 0.24, navy)
	core = Look.ball(torso, Vector3(0.02, -0.01, 0.095), 0.032, Color("ffd27a"), 2.5)
	torso.add_child(head)
	head.position.y = 0.17
	Look.ball(head, Vector3.ZERO, 0.125, navy)
	eye = Look.ball(head, Vector3(0.075, 0, 0.095), 0.045, Color("ffd27a"), 3.0)
	head.add_child(antenna)
	antenna.position = Vector3(-0.04, 0.11, 0)
	Look.capsule(antenna, Vector3(0, 0.05, 0), 0.008, 0.1, navy)
	Look.ball(antenna, Vector3(0, 0.11, 0), 0.022, Color("ee2b24"), 1.5)
	for side in [-1.0, 1.0]:
		legs.append(_limb(self, Vector3(0, -0.11, side * 0.05), 0.032, navy))
		arms.append(_limb(torso, Vector3(0, 0.05, side * 0.11), 0.024, navy.lightened(0.15)))
	for i in 7:
		scarf.append(Look.ball(torso, Vector3.ZERO, 0.045 - i * 0.004, Color("ee2b24")))

func _limb(parent: Node3D, pos: Vector3, radius: float, color: Color) -> Node3D:
	var joint := Node3D.new()
	joint.position = pos
	parent.add_child(joint)
	Look.capsule(joint, Vector3(0, -0.055, 0), radius, 0.13, color)
	return joint

## velocity is in 2D pixels; aim is the direction to the magnet target (zero if none).
func animate(delta: float, velocity: Vector2, grounded: bool, facing: float, grav: float, aim: Vector2) -> void:
	time += delta
	stride += velocity.x * delta * 0.07
	var running := grounded and absf(velocity.x) > 20.0
	var idle := grounded and not running
	rotation.y = lerp_angle(rotation.y, 0.0 if facing > 0.0 else PI, delta * 12.0)
	rotation.x = lerp_angle(rotation.x, 0.0 if grav > 0.0 else PI, delta * 10.0)
	var breathe := sin(time * 2.6)
	torso.scale.y = 1.0 + (breathe * 0.035 if idle else 0.0)
	torso.position.y = breathe * 0.006 if idle else absf(sin(stride)) * 0.02
	torso.rotation.z = -0.18 if running else sin(time * 0.9) * 0.03
	head.rotation.y = sin(time * 0.7) * 0.7 * maxf(sin(time * 0.23), 0.0) if idle else 0.0
	head.rotation.z = sin(time * 1.3) * 0.06
	eye.scale.y = 0.1 if fmod(time, 3.7) < 0.12 else 1.0
	core.scale = Vector3.ONE * (1.0 + 0.2 * sin(time * 5.0))
	antenna.rotation.z = sin(time * 3.0) * 0.15 + velocity.x * facing * 0.0012
	var swing := sin(stride) * 0.9 if running else 0.0
	legs[0].rotation.z = swing if grounded else 0.7
	legs[1].rotation.z = -swing if grounded else -0.2
	if idle and fmod(time, 6.0) > 5.0:
		legs[1].rotation.z = absf(sin(time * 9.0)) * 0.25 # foot tap
	arms[0].rotation.z = -swing if grounded else -1.8
	arms[1].rotation.z = swing + sin(time * 1.7) * 0.08 if grounded else 1.8
	if aim != Vector2.ZERO:
		arms[1].rotation.z = atan2(-aim.y * grav, aim.x * facing) + PI / 2.0
	for i in scarf.size():
		var lag := 0.035 + absf(velocity.x) * 0.00013
		var drop := 0.012 if idle else velocity.y * grav * 0.00004
		scarf[i].position = Vector3(-0.07 - i * lag, 0.09 - i * drop + sin(time * 7.0 - i * 0.8) * 0.006 * i, 0.02)
