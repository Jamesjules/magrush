extends "res://scripts/room.gd"
## Chapter 4 (The Lab). New power: press "use" on a surface to flip polarity and walk
## the ceiling. Then outrun the collapse. ENDING: stop on the blue plate to shut the
## tower down, or walk on to the red throne to take control.
const CHASE_HOME := 2500.0
var chase: Polygon2D

func _build_level() -> void:
	checkpoints = [Vector2(120, 560), Vector2(2850, 560)]
	ground_color = Color("1f2b45")
	edge_color = Color("7de8ff")
	var back := Backdrop.new()
	back.style = 2
	add_child(back)
	_block(-60, 0, 60, 700)
	for f in [[0, 900], [1400, 600], [2600, 2800]]:
		_block(f[0], 600, f[1], 200)
	for c in [[600, 1000], [1900, 900]]:
		_block(c[0], 250, c[1], 40)
	_block(3500, 530, 60, 70)
	_block(4000, 515, 60, 85)
	_block(5400, 0, 60, 700)
	_pad(4700, Color("40d8ff"))
	_pad(5100, Color("ee2b24"))
	chase = Polygon2D.new()
	chase.polygon = PackedVector2Array([Vector2(-900, 0), Vector2(0, 0), Vector2(-60, 300), Vector2(0, 600), Vector2(-900, 900)])
	chase.color = Color("140b1c")
	chase.z_index = 3
	chase.visible = false
	_add(chase, Vector2(CHASE_HOME, 0))
	player = Player.new()
	_add(player, checkpoints[0])
	player.cam.limit_right = 5460
	if Story.bolt_repaired:
		bolt = Bolt.new()
		_add(bolt, checkpoints[0])
		bolt.repair(player)

func _pad(x: float, color: Color) -> void:
	var pad := Polygon2D.new()
	pad.polygon = PackedVector2Array([Vector2(-50, -8), Vector2(50, -8), Vector2(50, 0), Vector2(-50, 0)])
	pad.color = color
	pad.z_index = 1
	_add(pad, Vector2(x, 600))

func _update_choice() -> void:
	if Input.is_action_just_pressed("use") and player.is_on_floor():
		player.grav = -player.grav
		player.up_direction = Vector2(0, -player.grav)
	if player.position.y < -100.0:
		_return_to_checkpoint()

func _update_exit() -> void:
	var x := player.position.x
	var shut := absf(x - 4700.0) < 40.0 and player.is_on_floor() and absf(player.velocity.x) < 5.0
	if shut:
		Story.ending = "together" if Story.units_freed and Story.units_saved else "release"
	elif x > 5080.0:
		Story.ending = "replace"
	else:
		return
	set_physics_process(false)
	get_tree().change_scene_to_file.call_deferred("res://ending.tscn")

func _update_rush(delta: float) -> void:
	if not rushing and player.position.x > 3200.0 and player.position.x < 4550.0:
		rushing = true
		chase.visible = true
	if rushing and chase.position.x < 4500.0:
		chase.position.x += 190.0 * delta
		if player.position.x - 14.0 < chase.position.x:
			_return_to_checkpoint()

func _return_to_checkpoint() -> void:
	player.respawn(checkpoints[checkpoint])
	rushing = false
	chase.visible = false
	chase.position.x = CHASE_HOME
