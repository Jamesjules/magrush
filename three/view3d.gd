extends Node3D
## 2.5D renderer. The 2D level stays the "truth" (physics, puzzles) but is hidden;
## this mirrors it in 3D every frame. New level pieces appear automatically.
const Look := preload("res://three/look.gd")
const Nine := preload("res://three/nine3d.gd")
const S := 0.01 # metres per 2D pixel
const THEMES := [ # sky, halo, scenery
	[Color("0d3440"), Color("f0a356"), Color("17323c")],
	[Color("55182a"), Color("f7a53a"), Color("2e1022")],
	[Color("43264f"), Color("f2c877"), Color("261538")]]
var room: Node2D
var theme: Array
var camera := Camera3D.new()
var views := {} # 2D node id -> [2D node, 3D node]
var spinners: Array[Node3D] = []
var lamps: Array[Node3D] = []
var beam: MeshInstance3D
var time := 0.0

func _ready() -> void:
	var file: String = room.scene_file_path
	theme = THEMES[1 if "chapter2" in file else (2 if "chapter3" in file or "chapter4" in file else 0)]
	room.visible = false # CanvasLayers (pause, touch) stay visible
	camera.fov = 35.0
	add_child(camera)
	camera.current = true
	_sky()
	_scenery()
	var rod := CylinderMesh.new()
	rod.top_radius = 0.012
	rod.bottom_radius = 0.012
	rod.height = 1.0
	rod.material = Look.material(Color("9fefff"), 3.0)
	beam = MeshInstance3D.new()
	beam.mesh = rod
	add_child(beam)

func to3(p: Vector2, z := 0.0) -> Vector3:
	return Vector3(p.x * S, -p.y * S, z)

func _process(delta: float) -> void:
	time += delta
	var cam2: Camera2D = room.player.cam
	var centre := cam2.get_screen_center_position() + cam2.offset
	# At this distance the z = 0 plane lines up with the 2D view, so mouse aim still works.
	var distance := get_viewport().get_visible_rect().size.y * S / 2.0 / tan(deg_to_rad(17.5))
	camera.position = to3(centre, distance)
	for child in room.get_children():
		if child is Node2D:
			_mirror(child)
	for id in views.keys():
		if not is_instance_valid(views[id][0]):
			views[id][1].queue_free()
			views.erase(id)
		else:
			_sync(views[id][0], views[id][1])
	for i in spinners.size():
		spinners[i].rotation.z += delta * (0.5 if i % 2 == 0 else -0.35)
	for i in lamps.size():
		lamps[i].visible = fmod(time + i * 0.71, 5.0) > 0.25
	var target: Node2D = room.player.target
	beam.visible = target != null and is_instance_valid(target)
	if beam.visible:
		var a := to3(room.player.position)
		var span := to3(target.global_position) - a
		var side := span.cross(Vector3.BACK).normalized()
		beam.global_transform = Transform3D(Basis(side, span, side.cross(span).normalized()), a + span * 0.5)

func _mirror(node: Node2D) -> void:
	var id := node.get_instance_id()
	if views.has(id):
		return
	var view := Node3D.new()
	if node == room.player:
		view = Nine.new()
	elif node is RigidBody2D:
		var core: bool = node.size < 30.0
		Look.box(view, Vector3.ZERO, Vector3.ONE * node.size * S, node.color)
		if core:
			Look.ball(view, Vector3.ZERO, 0.13, Color("ffd23f"), 2.0)
		else:
			Look.box(view, Vector3.ZERO, Vector3(node.size * 0.6, node.size * 0.6, node.size * 1.08) * S, node.color.darkened(0.35))
	elif node is StaticBody2D or node is AnimatableBody2D:
		for shape in node.get_children():
			if shape is CollisionShape2D:
				_solid(view, node, shape)
	elif node.is_in_group("anchor"):
		var ring := TorusMesh.new()
		ring.inner_radius = 0.09
		ring.outer_radius = 0.17
		var mesh := Look.add(view, ring, Vector3.ZERO, Color("40d8ff"), 2.0)
		mesh.rotation.x = PI / 2.0
		spinners.append(view)
	elif node == room.get("bolt"):
		Look.ball(view, Vector3.ZERO, 0.11, Color("6b7598"))
		Look.ball(view, Vector3(0.04, 0, 0.09), 0.04, Color("7dffb0"), 2.5)
		Look.box(view, Vector3(0, 0.15, 0), Vector3(0.26, 0.015, 0.04), Color("cfd3d8")).name = "rotor"
	elif node == room.get("train"):
		for i in 4:
			var x := (-100.0 - i * 210.0) * S
			Look.box(view, Vector3(x, 0.85, 0), Vector3(2.0, 1.3, 1.2), Color("8c3434"))
			for k in [-0.55, 0.55]:
				Look.ball(view, Vector3(x + k, 0.18, 0.55), 0.18, Color("555b66"))
		Look.ball(view, Vector3(0.05, 0.9, 0.4), 0.14, Color("ffe27a"), 3.0)
	elif node == room.get("cage") or node == room.get("carriage"):
		for i in 3: # the trapped units
			Look.capsule(view, Vector3(-0.3 + i * 0.3, 0.17, 0), 0.08, 0.3, Color("9aa0a8"))
		if node == room.get("cage"):
			for i in 7:
				Look.box(view, Vector3(-0.48 + i * 0.16, 0.3, 0.2), Vector3(0.025, 0.6, 0.025), Color("c07a3e")).add_to_group("bars")
			Look.box(view, Vector3(-3.0, 0.03, 0), Vector3(0.6, 0.06, 0.8), Color("ffd23f"))
		else:
			Look.box(view, Vector3(0, -0.05, 0), Vector3(1.4, 0.1, 1.0), Color("4f6273"))
	elif node is Polygon2D:
		var shape := CSGPolygon3D.new()
		var points := PackedVector2Array()
		for p in node.polygon:
			points.append(Vector2(p.x, -p.y) * S)
		shape.polygon = points
		shape.depth = 1.2
		shape.position.z = 0.6
		shape.material = Look.material(node.color, 0.6)
		view.add_child(shape)
	else:
		view.free()
		return
	add_child(view)
	views[id] = [node, view]
	_sync(node, view)
	view.reset_physics_interpolation()

func _solid(view: Node3D, body: Node2D, shape: CollisionShape2D) -> void:
	var size: Vector2 = shape.shape.size
	var size3 := Vector3(size.x * S, size.y * S, 1.3)
	var offset := Vector3(shape.position.x * S, -shape.position.y * S, 0)
	var colour: Color = room.ground_color
	if body.is_in_group("breakable"):
		colour = Color("9a6450")
	elif size.x <= 40.0:
		colour = Color("6b7280") # gates
	Look.box(view, offset, size3, colour)
	var tiles := maxi(int(size.x / 90.0), 1) # lit paving on top, uneven like real stone
	for i in tiles:
		var width := size3.x / tiles
		var top := offset + Vector3(-size3.x / 2.0 + width * (i + 0.5), size3.y / 2.0 - 0.03 + (i % 3) * 0.004, 0)
		Look.box(view, top, Vector3(width - 0.03, 0.07, 1.4), room.edge_color)

func _sync(node: Node2D, view: Node3D) -> void:
	view.position = to3(node.global_position)
	view.visible = node.visible
	if node == room.player:
		var aim := Vector2.ZERO
		if node.target != null and is_instance_valid(node.target):
			aim = node.target.global_position - node.global_position
		view.animate(get_process_delta_time(), node.velocity, node.is_on_floor(), node.facing, node.grav, aim)
	elif node == room.get("bolt"):
		view.position.y += sin(time * 3.0) * 0.03
		view.get_node("rotor").rotation.y = time * 30.0 if node.leader != null else 0.0
	elif node is Polygon2D:
		var material: StandardMaterial3D = view.get_child(0).material
		material.albedo_color = node.color
		material.emission = node.color
	elif node == room.get("cage"):
		for part in view.get_children():
			if part.is_in_group("bars"):
				part.visible = not room.Story.units_freed
	elif node == room.get("carriage") and room.Story.units_saved:
		view.position.y += 1.5

func _sky() -> void:
	var shader := Shader.new()
	shader.code = """shader_type sky;
uniform vec3 base : source_color; uniform vec3 halo : source_color;
void sky() {
	float d = distance(EYEDIR, normalize(vec3(0.25, 0.08, -1.0)));
	vec3 c = base;
	for (int i = 4; i > 0; i--) c = mix(c, mix(base, halo, 0.6 - float(i) * 0.12), step(d, 0.08 + float(i) * 0.11 + sin(TIME * 0.6 + float(i)) * 0.006));
	COLOR = mix(c, halo, step(d, 0.08));
}"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("base", theme[0])
	material.set_shader_parameter("halo", theme[1])
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = material
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = theme[0].lightened(0.45)
	env.glow_enabled = true
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 35, 0)
	sun.light_color = Color("ffd0a0")
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	add_child(sun)

## Living background: towers with flickering windows, turning gears and drifting motes.
func _scenery() -> void:
	for i in 70:
		var h := 2.0 + float((i * 37) % 45) / 10.0
		var pos := Vector3(i * 1.3 - 6.0, -8.0 + h / 2.0, -5.0 - (i % 2) * 4.0)
		Look.box(self, pos, Vector3(0.9, h, 0.8), theme[2], false)
		if i % 2 == 0:
			lamps.append(Look.box(self, pos + Vector3(0, h / 2.0 - 0.3, 0.42), Vector3(0.14, 0.2, 0.02), theme[1], false))
		if i % 6 == 0:
			var gear := Node3D.new()
			gear.position = pos + Vector3(0, h / 2.0 + 0.3, -0.5)
			add_child(gear)
			for k in 6:
				Look.box(gear, Vector3.ZERO, Vector3(1.4, 0.16, 0.1), theme[2].lightened(0.1), false).rotation.z = k * PI / 6.0
			spinners.append(gear)
	var motes := CPUParticles3D.new()
	var dot := SphereMesh.new()
	dot.radius = 0.012
	dot.height = 0.024
	dot.material = Look.material(theme[1], 2.0)
	motes.mesh = dot
	motes.amount = 90
	motes.lifetime = 6.0
	motes.preprocess = 6.0
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(7, 4, 1)
	motes.gravity = Vector3(0.05, 0.08, 0)
	camera.add_child(motes)
	motes.position = Vector3(0, -1, -10)
