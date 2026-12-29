extends "res://scripts/room.gd"
## Chapter 4 (The Lab). "use" flips polarity, but ONLY under a lit metal strip, and only
## once per landing (so nobody can hover by toggling). Leaving the strip drops you.
## LEVEL DESIGN: add strips in _build_level with _strip(from_x, to_x, flickers). ENDING: stop on the blue plate to shut the
## tower down, or walk on to the red throne to take control.
const CHASE_HOME := 4300.0
const PLATE_X := 4000.0
var gate: StaticBody2D
var gate_open := false
var chase: Polygon2D
var strips: Array = [] # each: {from, to, flicker, art}
var flipped_this_air := false
var clock := 0.0
const ON_TIME := 4.5   # flickering strips: lit, then dark
const OFF_TIME := 1.5

func _build_level() -> void:
	checkpoints = [Vector2(120, 560), Vector2(1500, 560), Vector2(2850, 560), Vector2(4850, 560)]
	ground_color = Color("1f2b45")
	edge_color = Color("7de8ff")
	var back := Backdrop.new()
	back.style = 2
	add_child(back)
	_block(-60, 0, 60, 700)
	for f in [[0, 900], [1400, 600], [2600, 1750], [4800, 2300]]:
		_block(f[0], 600, f[1], 200)
	for c in [[600, 1000], [1900, 900]]:
		_block(c[0], 250, c[1], 40)
	# 4 combine: flip, lift the crate over the barrier, open the gate, swing out.
	_block(3000, 250, 800, 40)
	_block(3350, 400, 50, 200)
	_add(Scrap.new(), Vector2(3120, 580))
	_gate(4200.0)
	_add(Anchor.new(), Vector2(4575, 330))
	# 5 finale
	_block(5050, 250, 550, 40)
	_block(5390, 400, 50, 200)   # floor barrier: go over it on the ceiling
	_block(5880, 290, 50, 200)   # hanging barrier: be back on the floor
	_block(7100, 0, 60, 700)
	_strip(600, 1600, false)     # 1 teach
	_strip(1900, 2800, true)     # 2 twist: wait until it is lit
	_strip(3000, 3800, false)    # 4 combine
	_strip(5050, 5600, false)    # 5 finale
	_pad(6400, Color("40d8ff"))
	_pad(6800, Color("ee2b24"))
	chase = Polygon2D.new()
	chase.polygon = PackedVector2Array([Vector2(-900, 0), Vector2(0, 0), Vector2(-60, 300), Vector2(0, 600), Vector2(-900, 900)])
	chase.color = Color("140b1c")
	chase.z_index = 3
	chase.visible = false
	_add(chase, Vector2(CHASE_HOME, 0))
	player = Player.new()
	_add(player, checkpoints[0])
	player.cam.limit_right = 7160
	shake_end = 6200.0
	if Story.bolt_repaired:
		bolt = Bolt.new()
		_add(bolt, checkpoints[0])
		bolt.repair(player)

func _gate(x: float) -> void:
	_pad(PLATE_X, Color("ffd23f"))
	gate = StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(30, 560)
	shape.shape = rect
	gate.add_child(shape)
	var art := Node2D.new()
	art.draw.connect(func() -> void: Art.box(art, Rect2(-15, -280, 30, 560), Color("6b7280")))
	gate.add_child(art)
	_add(gate, Vector2(x, 320))

func _pad(x: float, color: Color) -> void:
	var pad := Polygon2D.new()
	pad.polygon = PackedVector2Array([Vector2(-50, -8), Vector2(50, -8), Vector2(50, 0), Vector2(-50, 0)])
	pad.color = color
	pad.z_index = 1
	_add(pad, Vector2(x, 600))

func _strip(from_x: float, to_x: float, flicker: bool) -> void:
	var art := Polygon2D.new()
	art.polygon = PackedVector2Array([Vector2(from_x, 290), Vector2(to_x, 290), Vector2(to_x, 300), Vector2(from_x, 300)])
	art.z_index = 2
	add_child(art)
	strips.append({"from": from_x, "to": to_x, "flicker": flicker, "art": art})

func _lit(strip: Dictionary) -> bool:
	return not strip.flicker or fmod(clock, ON_TIME + OFF_TIME) < ON_TIME

func _set_polarity(value: float) -> void:
	player.grav = value
	player.up_direction = Vector2(0, -value)

func _update_choice() -> void:
	clock += get_physics_process_delta_time()
	var under := false
	for scrap in get_tree().get_nodes_in_group("scrap"):
		if not gate_open and absf(scrap.position.x - PLATE_X) < 40.0 and scrap.position.y > 560.0:
			gate_open = true
			create_tween().tween_property(gate, "position:y", -300.0, 0.6)
	for strip in strips:
		var lit := _lit(strip)
		# Blink during the last second as a warning.
		var warning: bool = strip.flicker and lit and fmod(clock, ON_TIME + OFF_TIME) > ON_TIME - 1.0
		strip.art.color = Color("40d8ff") if lit and not (warning and fmod(clock, 0.2) < 0.1) else Color("23303f")
		if lit and player.position.x > strip.from and player.position.x < strip.to and player.position.y > 270.0:
			under = true
	if player.is_on_floor():
		flipped_this_air = false
	if player.grav < 0.0 and not under:
		_set_polarity(1.0) # left the metal: fall
	elif under and not flipped_this_air and Input.is_action_just_pressed("use"):
		_set_polarity(-player.grav)
		flipped_this_air = true
	if player.position.y < -100.0:
		_return_to_checkpoint()

func _update_exit() -> void:
	var x := player.position.x
	var shut := absf(x - 6400.0) < 40.0 and player.is_on_floor() and absf(player.velocity.x) < 5.0
	if shut:
		Story.ending = "together" if Story.units_freed and Story.units_saved else "release"
	elif x > 6780.0:
		Story.ending = "replace"
	else:
		return
	set_physics_process(false)
	get_tree().change_scene_to_file.call_deferred("res://ending.tscn")

func _update_rush(delta: float) -> void:
	if not rushing and player.position.x > 5000.0 and player.position.x < 6250.0:
		rushing = true
		chase.visible = true
	if rushing and chase.position.x < 6200.0:
		chase.position.x += 190.0 * delta
		if player.position.x - 14.0 < chase.position.x:
			_return_to_checkpoint()

func _return_to_checkpoint() -> void:
	player.respawn(checkpoints[checkpoint])
	clock = 0.0
	flipped_this_air = false
	for scrap in get_tree().get_nodes_in_group("scrap"):
		scrap.reset()
	rushing = false
	chase.visible = false
	chase.position.x = CHASE_HOME
