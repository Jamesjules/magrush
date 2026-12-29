extends "res://scripts/room.gd"
## Chapter 1, part 2 (Deep Scrapyard): three puzzle rooms.
## To add a puzzle: place a crate with _add(Scrap.new(), ...) and call _gate().
## A crate on the plate opens its gate for good, so nobody gets shut in.
var gates: Array = [] # each: {plate: Vector2, gate: StaticBody2D, open: bool}

func _build_level() -> void:
	checkpoints = [Vector2(120, 560), Vector2(1050, 560), Vector2(2000, 560), Vector2(2760, 560)]
	add_child(Backdrop.new())
	_block(-60, 0, 60, 700)
	_block(0, 600, 2200, 200)
	_block(2700, 600, 1100, 200)
	_block(3800, 0, 60, 700)
	# Room 1, teach: drag the crate onto the plate.
	_add(Scrap.new(), Vector2(300, 580))
	_gate(Vector2(650, 600), 900.0)
	# Room 2, combine: the plate is up on a ledge, so climb first and pull the crate up.
	_block(1500, 500, 220, 100)
	_add(Scrap.new(), Vector2(1300, 580))
	_gate(Vector2(1620, 500), 1850.0)
	# Room 3, twist: swing over, smash the wall, then reuse the same crate.
	_add(Anchor.new(), Vector2(2450, 330))
	_add(Scrap.new(), Vector2(2870, 580))
	_add(Wall.new(), Vector2(3000, 600))
	_gate(Vector2(3200, 600), 3450.0)
	player = Player.new()
	_add(player, checkpoints[0])
	player.cam.limit_right = 3860

func _gate(plate: Vector2, x: float) -> void:
	var mark := Polygon2D.new()
	mark.polygon = PackedVector2Array([Vector2(-34, -6), Vector2(34, -6), Vector2(34, 0), Vector2(-34, 0)])
	mark.color = Color("ffd23f")
	mark.z_index = 1
	_add(mark, plate)
	var gate := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(30, 260)
	shape.shape = rect
	gate.add_child(shape)
	var art := Node2D.new()
	art.draw.connect(func() -> void: Art.box(art, Rect2(-15, -130, 30, 260), Color("6b7280")))
	gate.add_child(art)
	_add(gate, Vector2(x, 470))
	gates.append({"plate": plate, "gate": gate, "open": false})

func _update_choice() -> void:
	for entry in gates:
		for scrap in get_tree().get_nodes_in_group("scrap"):
			var on_plate: bool = absf(scrap.position.x - entry.plate.x) < 34.0 \
					and absf(scrap.position.y + 20.0 - entry.plate.y) < 8.0
			if on_plate and not entry.open:
				entry.open = true
				create_tween().tween_property(entry.gate, "position:y", 140.0, 0.6)

func _update_exit() -> void:
	if player.position.x > 3700.0:
		set_physics_process(false)
		Story.checkpoint = 0
		get_tree().change_scene_to_file.call_deferred("res://chapter2.tscn")

func _update_rush(_delta: float) -> void:
	pass

func _return_to_checkpoint() -> void:
	player.respawn(checkpoints[checkpoint])
	for scrap in get_tree().get_nodes_in_group("scrap"):
		scrap.reset()
