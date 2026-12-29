extends RefCounted
## Toon materials and simple meshes. Change the look of the whole 2.5D scene here.

static func material(color: Color, glow := 0.0, outline := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.rim_enabled = true
	m.rim = 0.6
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	if outline: # dark inverted hull behind the mesh
		var o := StandardMaterial3D.new()
		o.albedo_color = Color("0d0b14")
		o.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		o.cull_mode = BaseMaterial3D.CULL_FRONT
		o.grow = true
		o.grow_amount = 0.035
		m.next_pass = o
	return m

static func add(parent: Node, mesh: PrimitiveMesh, pos: Vector3, color: Color, glow := 0.0, outline := true) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	mesh.material = material(color, glow, outline)
	node.mesh = mesh
	node.position = pos
	parent.add_child(node)
	return node

static func ball(parent: Node, pos: Vector3, radius: float, color: Color, glow := 0.0) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return add(parent, mesh, pos, color, glow)

static func capsule(parent: Node, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return add(parent, mesh, pos, color)

static func box(parent: Node, pos: Vector3, size: Vector3, color: Color, outline := true) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return add(parent, mesh, pos, color, 0.0, outline)
