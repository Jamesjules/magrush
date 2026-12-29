extends Node2D
## Atmosphere for a chapter: dim ambient, coloured lights, particles, vignette, shake.
## MAINTENANCE: brighten or darken with AMBIENT. Set SHAKE to 0.0 to turn shake off.
const AMBIENT := Color(0.9, 0.87, 0.92)
const SHAKE := 3.0
const Sfx := preload("res://scripts/sfx.gd")
var room: Node2D
var core: PointLight2D
var sparks: CPUParticles2D
var dust: CPUParticles2D
var embers: CPUParticles2D
var was_on_floor := true

func _ready() -> void:
	var dim := CanvasModulate.new()
	dim.color = AMBIENT
	add_child(dim)
	core = _light(self, Color("ffb347"), 420.0, 0.9)
	for anchor in get_tree().get_nodes_in_group("anchor"):
		_light(anchor, Color("40d8ff"), 280.0, 0.9)
	for scrap in get_tree().get_nodes_in_group("scrap"):
		if scrap.size < 30.0:
			_light(scrap, Color("ffd23f"), 160.0, 1.0) # spare core
	sparks = _particles(Color("9fefff"), 24, 0.35, 120.0, Vector2.ZERO)
	dust = _particles(Color(0.75, 0.68, 0.6, 0.7), 16, 0.45, 80.0, Vector2(0, 120))
	dust.one_shot = true
	dust.explosiveness = 0.9
	embers = _particles(Color(room.edge_color, 0.7), 70, 5.0, 25.0, Vector2(8, -14))
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(800, 450)
	embers.preprocess = 5.0
	embers.emitting = true
	_vignette()
	var sfx := Sfx.new()
	sfx.room = room
	add_child(sfx)

func _process(_delta: float) -> void:
	var player: CharacterBody2D = room.player
	core.position = player.position
	var target: Node2D = player.target
	core.color = Color("40d8ff") if target != null else Color("ffb347")
	sparks.emitting = target != null and is_instance_valid(target)
	if sparks.emitting:
		sparks.position = target.position
	var on_floor: bool = player.is_on_floor()
	if on_floor and not was_on_floor:
		dust.position = player.position + Vector2(0, 22)
		dust.restart()
	was_on_floor = on_floor
	var cam: Camera2D = player.cam
	embers.position = cam.get_screen_center_position()
	cam.offset = Vector2.ZERO
	if room.rushing and player.position.x < room.RUSH_END - 100.0:
		cam.offset = Vector2(randf_range(-SHAKE, SHAKE), randf_range(-SHAKE, SHAKE))

func _light(parent: Node, color: Color, width: float, energy: float) -> PointLight2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = int(width)
	tex.height = int(width)
	var light := PointLight2D.new()
	light.texture = tex
	light.color = color
	light.energy = energy
	parent.add_child(light)
	return light

func _particles(color: Color, amount: int, life: float, speed: float, gravity: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = amount
	p.lifetime = life
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = gravity
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.5
	p.color = color
	p.z_index = 4
	p.emitting = false
	add_child(p)
	return p

func _vignette() -> void:
	var layer := CanvasLayer.new()
	var rect := ColorRect.new()
	var shader := Shader.new()
	shader.code = "shader_type canvas_item; void fragment() { COLOR = vec4(0.0, 0.0, 0.0, smoothstep(0.35, 0.8, distance(UV, vec2(0.5))) * 0.65); }"
	var mat := ShaderMaterial.new()
	mat.shader = shader
	rect.material = mat
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	add_child(layer)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
