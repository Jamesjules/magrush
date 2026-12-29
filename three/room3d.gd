extends Node3D
## 2.5D test room: judge the look and feel. Crate step, pit swing, launch. Esc: menu.
const Look := preload("res://three/look.gd")
const Player3D := preload("res://three/player3d.gd")
const Settings := preload("res://scripts/settings.gd")
const START := Vector3(2, 2, 0)
var player: Player3D
var camera := Camera3D.new()
var crate: RigidBody3D

func _ready() -> void:
	Settings.apply()
	_sky()
	_block(-2, 16, 0)     # floor: from x, to x, top height
	_block(9, 12, 3.2)    # too high without the crate
	_block(23, 36, 0)     # beyond the pit
	_block(30, 34, 5.5, 0.6) # launch ledge
	_anchor(Vector3(19.5, 6.0, 0))
	_anchor(Vector3(28.0, -0.9, 0))
	_crate(Vector3(6, 1, 0))
	_scenery()
	player = Player3D.new()
	player.position = START
	add_child(player)
	camera.fov = 40.0
	camera.position = Vector3(2, 4, 17)
	add_child(camera)

func _block(x0: float, x1: float, top: float, depth := 8.0) -> void:
	var height := top + 8.0 if depth > 1.0 else depth
	var size := Vector3(x1 - x0, height, 3.0)
	var body := StaticBody3D.new()
	body.position = Vector3((x0 + x1) / 2.0, top - height / 2.0, 0)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	Look.box(body, Vector3.ZERO, size, Color("7a3b3a"))
	for i in int(size.x / 1.2): # individual paving stones catch the low sun
		var slab := Vector3(1.1, 0.18, 3.2)
		Look.box(body, Vector3(-size.x / 2.0 + 0.6 + i * 1.2, height / 2.0 - 0.08 + (i % 3) * 0.012, 0), slab, Color("d9784a"))
	add_child(body)

func _anchor(pos: Vector3) -> void:
	var node := Node3D.new()
	node.position = pos
	var ring := TorusMesh.new()
	ring.inner_radius = 0.3
	ring.outer_radius = 0.55
	var mesh := Look.add(node, ring, Vector3.ZERO, Color("40d8ff"), 2.0)
	mesh.rotation.x = PI / 2.0
	node.add_to_group("magnet3d")
	add_child(node)

func _crate(pos: Vector3) -> void:
	crate = RigidBody3D.new()
	crate.position = pos
	crate.axis_lock_linear_z = true
	crate.lock_rotation = true
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3.ONE * 1.2
	shape.shape = box
	crate.add_child(shape)
	Look.box(crate, Vector3.ZERO, Vector3.ONE * 1.2, Color("c98a3e"))
	crate.add_to_group("magnet3d")
	add_child(crate)

func _sky() -> void:
	var shader := Shader.new()
	shader.code = """shader_type sky;
void sky() {
	float d = distance(EYEDIR, normalize(vec3(0.3, 0.12, -1.0)));
	vec3 c = vec3(0.34, 0.07, 0.13);
	c = mix(c, vec3(0.55, 0.11, 0.10), step(d, 0.62));
	c = mix(c, vec3(0.75, 0.20, 0.08), step(d, 0.42));
	c = mix(c, vec3(0.90, 0.40, 0.10), step(d, 0.25));
	c = mix(c, vec3(1.0, 0.85, 0.55), step(d, 0.11));
	COLOR = c;
}"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	var sky := Sky.new()
	sky.sky_material = mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("5a3a6a")
	env.glow_enabled = true
	env.fog_enabled = true
	env.fog_light_color = Color("8a2f35")
	env.fog_density = 0.012
	env.fog_sky_affect = 0.0
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-28, 38, 0)
	sun.light_color = Color("ffc48a")
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	add_child(sun)

func _scenery() -> void:
	for i in 40: # two layers of towers fading into the haze
		var far := i % 2 == 0
		var h := 4.0 + float((i * 37) % 9)
		var pos := Vector3(-14 + i * 1.7, h / 2.0 - 6.0, -22.0 if far else -12.0)
		Look.box(self, pos, Vector3(1.8, h, 1.8), Color("4a1a2e") if far else Color("2c1024"), false)
		if i % 3 == 0:
			Look.box(self, pos + Vector3(0, h / 2.0 - 0.8, 0.95), Vector3(0.3, 0.4, 0.05), Color("ffd27a"), false)

func _process(delta: float) -> void:
	var goal := Vector3(player.position.x + player.velocity.x * 0.25, maxf(player.position.y, 0.0) + 3.0, 17)
	camera.position = camera.position.lerp(goal, 1.0 - exp(-4.0 * delta))
	if player.position.y < -9.0 or Input.is_action_just_pressed("restart"):
		player.position = START if player.position.x < 23.0 else Vector3(25, 2, 0)
		player.velocity = Vector3.ZERO
		crate.position = Vector3(6, 1, 0)
		crate.linear_velocity = Vector3.ZERO
	if Input.is_action_just_pressed("pause"):
		get_tree().change_scene_to_file("res://menu.tscn")
