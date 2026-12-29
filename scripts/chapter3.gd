extends "res://scripts/room.gd"
## Chapter 3 (Transit Line). Ride the tram and swing from the moving magnet, then flee
## the runaway train. CHOICE: drag the crate onto the switch before the train arrives
## to divert the carriage of units, or just keep running.
const SWITCH_X := 3100.0
const TRAIN_HOME := 1900.0
var tram: AnimatableBody2D
var hook: Node2D
var train: Node2D
var carriage: Node2D
var clock := 0.0

func _build_level() -> void:
	checkpoints = [Vector2(120, 560), Vector2(2100, 560)]
	ground_color = Color("34213f")
	edge_color = Color("e8a56a")
	var back := Backdrop.new()
	back.style = 2
	add_child(back)
	_block(-60, 0, 60, 700)
	_block(0, 600, 900, 200)
	_block(2000, 600, 4000, 200)
	_block(3900, 520, 60, 80)
	_block(4400, 520, 60, 80)
	_block(6000, 0, 60, 700)
	tram = AnimatableBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(180, 20)
	shape.shape = rect
	tram.add_child(shape)
	var art := Node2D.new()
	art.draw.connect(func() -> void: Art.box(art, Rect2(-90, -10, 180, 20), Color("8fa3b8"), 14.0))
	tram.add_child(art)
	_add(tram, Vector2(1090, 610))
	hook = Anchor.new()
	_add(hook, Vector2(1450, 320))
	_add(Scrap.new(), Vector2(2700, 580))
	carriage = Node2D.new()
	carriage.draw.connect(_draw_carriage)
	_add(carriage, Vector2(3600, 600))
	train = Node2D.new()
	train.z_index = 3
	train.visible = false
	train.draw.connect(_draw_train)
	_add(train, Vector2(TRAIN_HOME, 600))
	player = Player.new()
	_add(player, checkpoints[0])
	if Story.bolt_repaired:
		bolt = Bolt.new()
		_add(bolt, checkpoints[0])
		bolt.repair(player)

func _draw_train() -> void:
	for i in 4: # front of the train is at x = 0
		var x := -200.0 - i * 210.0
		Art.box(train, Rect2(x, -150, 200, 130), Color("8c3434"), 24.0)
		for k in 2:
			Art.ball(train, Vector2(x + 50 + k * 100, -18), 18.0, Color("555b66"))
	Art.ball(train, Vector2(-20, -90), 14.0, Color("ffe27a"))

func _draw_carriage() -> void:
	Art.box(carriage, Rect2(SWITCH_X - 3630, -6, 60, 6), Color("ffd23f")) # switch
	var y := -150.0 if Story.units_saved else 0.0 # lifted clear once diverted
	Art.box(carriage, Rect2(-70, y - 60, 140, 50), Color("4f6273"), 16.0)
	for i in 3:
		Art.ball(carriage, Vector2(-40 + i * 40, y - 45), 7.0, Color("7dffb0"))

func _update_choice() -> void:
	if not Story.units_saved and train.position.x < carriage.position.x:
		for scrap in get_tree().get_nodes_in_group("scrap"):
			if absf(scrap.position.x - SWITCH_X) < 30.0 and scrap.position.y > 560.0:
				Story.units_saved = true
	carriage.queue_redraw()

func _update_exit() -> void:
	if player.position.x > 5700.0: # until Chapter 4
		set_physics_process(false)
		Story.checkpoint = 0
		get_tree().change_scene_to_file.call_deferred("res://chapter4.tscn")

func _update_rush(delta: float) -> void:
	clock += delta
	tram.position.x = 1450.0 - cos(clock * 0.8) * 360.0
	hook.position.x = 1450.0 + cos(clock * 0.8) * 260.0
	if not rushing and player.position.x > 2400.0 and player.position.x < 5200.0:
		rushing = true
		train.visible = true
	if rushing and train.position.x < 5200.0:
		train.position.x += 200.0 * delta
		if player.position.x - 14.0 < train.position.x:
			_return_to_checkpoint()

func _return_to_checkpoint() -> void:
	player.respawn(checkpoints[checkpoint])
	rushing = false
	train.visible = false
	train.position.x = TRAIN_HOME
	for scrap in get_tree().get_nodes_in_group("scrap"):
		scrap.reset()
