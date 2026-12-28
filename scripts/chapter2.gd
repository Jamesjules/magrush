extends "res://scripts/room.gd"
## Chapter 2 (Foundry). CHOICE: ride the lift (fast, high route) or stay low, drag a
## crate onto the plate and free the units. Freed units slow the molten metal.
const PLATE_X := 1700.0
var lift: AnimatableBody2D
var cage: Node2D
var lava: Polygon2D
var entry := Vector2.ZERO # where the climb restarts

func _build_level() -> void:
	checkpoints = [Vector2(120, 560)]
	ground_color = Color("33262a")
	edge_color = Color("ff8a3d")
	var back := Backdrop.new()
	back.sky = Color("241211")
	back.far = Color("3b1c17")
	add_child(back)
	_block(-60, -500, 60, 1200)
	_block(0, 600, 3000, 200)       # foundry floor
	_block(660, 300, 1740, 24)      # high walkway (lift route)
	_block(1150, 440, 120, 20)      # crate shelf
	for p in [Vector2(2460, 510), Vector2(2700, 420), Vector2(2460, 330),
			Vector2(2700, 240), Vector2(2460, 150), Vector2(2700, 60)]:
		_block(p.x, p.y, 180, 20)   # climb
	_block(3000, -30, 600, 40)      # exit
	_block(3600, -500, 60, 1200)
	lift = AnimatableBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(80, 16)
	shape.shape = rect
	lift.add_child(shape)
	var art := Node2D.new()
	art.draw.connect(func() -> void: Art.box(art, Rect2(-40, -8, 80, 16), Color("8fa3b8")))
	lift.add_child(art)
	_add(lift, Vector2(610, 606))
	_add(Scrap.new(), Vector2(1210, 420))
	cage = Node2D.new()
	cage.draw.connect(_draw_cage)
	_add(cage, Vector2(2000, 600))
	lava = Polygon2D.new()
	lava.polygon = PackedVector2Array([Vector2(2400, 0), Vector2(3600, 0), Vector2(3600, 900), Vector2(2400, 900)])
	lava.color = Color(1.0, 0.42, 0.1, 0.92)
	lava.z_index = 3
	_add(lava, Vector2(0, 780))
	var glow := Line2D.new()
	glow.points = PackedVector2Array([Vector2(2400, 0), Vector2(3600, 0)])
	glow.default_color = Color("ffe27a")
	glow.width = 10.0
	lava.add_child(glow)
	player = Player.new()
	_add(player, checkpoints[0])
	player.cam.limit_right = 3660
	if Story.bolt_repaired:
		bolt = Bolt.new()
		_add(bolt, checkpoints[0])
		bolt.repair(player)

func _draw_cage() -> void:
	var free := Story.units_freed
	cage.draw_rect(Rect2(PLATE_X - 2030, -6, 60, 6), Color("ffd23f")) # plate
	for i in 3: # the trapped units
		var x := -30.0 + i * 30.0
		Art.box(cage, Rect2(x - 8, -28, 16, 28), Color("9aa0a8"), 6.0)
		cage.draw_circle(Vector2(x, -21), 3.0, Color("7dffb0") if free else Color("555b66"))
	if not free:
		for i in 7:
			cage.draw_line(Vector2(-48 + i * 16, -60), Vector2(-48 + i * 16, 0), Color("c07a3e"), 3.0)

func _update_choice() -> void:
	for scrap in get_tree().get_nodes_in_group("scrap"):
		if absf(scrap.position.x - PLATE_X) < 30.0 and scrap.position.y > 560.0:
			Story.units_freed = true
	cage.queue_redraw()
	var on_lift := player.is_on_floor() and absf(player.position.x - lift.position.x) < 40.0 \
			and absf(player.position.y + 22.0 - (lift.position.y - 8.0)) < 8.0
	var goal := 308.0 if on_lift else 606.0
	lift.position.y = move_toward(lift.position.y, goal, 140.0 * get_physics_process_delta_time())

func _update_exit() -> void:
	if player.position.x > 3480.0 and player.position.y < 0.0: # until Chapter 3
		set_physics_process(false)
		get_tree().change_scene_to_file.call_deferred("res://menu.tscn")

func _update_rush(delta: float) -> void:
	var p := player.position
	if not rushing and p.x > 2420.0 and p.x < 3000.0 and player.is_on_floor():
		rushing = true
		entry = Vector2(p.x, p.y - 4.0) # restart where the climb began
	if rushing and p.x < 3020.0 or rushing and p.y > 0.0:
		lava.position.y -= (28.0 if Story.units_freed else 42.0) * delta
		if p.y + 22.0 > lava.position.y:
			_return_to_checkpoint()

func _return_to_checkpoint() -> void:
	player.respawn(entry if rushing else checkpoints[0])
	rushing = false
	lava.position.y = 780.0
	for scrap in get_tree().get_nodes_in_group("scrap"):
		scrap.reset()
