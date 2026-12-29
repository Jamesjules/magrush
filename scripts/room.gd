extends Node2D
const Art := preload("res://scripts/art.gd")
const Settings := preload("res://scripts/settings.gd")
const Wall := preload("res://scripts/wall.gd")
const Touch := preload("res://scripts/touch.gd")
const View3D := preload("res://three/view3d.gd")
const Fx := preload("res://scripts/fx.gd")
const Pause := preload("res://scripts/pause.gd")
## Grey-box Chapter 1 (Scrapyard): input, level, respawn, Bolt choice, compactor rush.
## STORY: a spare core sits on the high ledge. Carry it to Bolt to repair him, OR press
## "use" near it to fit it into Nine (longer magnet range). The player chooses by acting.
## MAINTENANCE: edit the level in _build_level(). Coordinates are pixels, y points DOWN.
## No score, lives or HUD by design.

const Player := preload("res://scripts/player.gd")
const Scrap := preload("res://scripts/scrap.gd")
const Anchor := preload("res://scripts/anchor.gd")
const Story := preload("res://scripts/story.gd")
const Backdrop := preload("res://scripts/backdrop.gd")
const Bolt := preload("res://scripts/bolt.gd")
const RUSH_START := 3500.0    # crossing this x starts the compactor
const RUSH_END := 5600.0      # safety: compactor stops
const CRUSH_HOME := 3100.0
const CRUSH_SPEED := 190.0    # player runs at 260
const KILL_Y := 900.0 # anything below this has fallen out of the level
## Silent checkpoints (left to right). The player returns to the last one reached.
var checkpoints: Array[Vector2] = [Vector2(120, 560), Vector2(960, 560), Vector2(1760, 560), Vector2(2700, 560), Vector2(3400, 560)]

var player: Player
var checkpoint := 0
var bolt: Bolt
var part: Scrap            # null once used
var crusher: Polygon2D
var rushing := false
var shake_end := RUSH_END - 100.0 # camera shake stops past this x
var ground_color := Color("43232c")   # per-chapter art colours
var edge_color := Color("d9693f")

func _ready() -> void:
	Settings.apply()
	Story.save(scene_file_path)
	var pause := Pause.new()
	pause.room = self
	add_child(pause)
	_build_level()
	player.magnet_range = Story.magnet_range
	checkpoint = mini(Story.checkpoint, checkpoints.size() - 1)
	Story.checkpoint = checkpoint
	player.position = checkpoints[checkpoint]
	if DisplayServer.is_touchscreen_available():
		add_child(Touch.new())
	for point in checkpoints: # visible save points
		var beacon := Polygon2D.new()
		beacon.polygon = PackedVector2Array([Vector2(-5, 40), Vector2(-3, -20), Vector2(0, -30), Vector2(3, -20), Vector2(5, 40)])
		beacon.color = Color("7dffb0")
		_add(beacon, point)
	var fx := Fx.new() # after the level, so it finds the player and magnets
	fx.room = self
	add_child(fx)
	var view := View3D.new() # 2.5D picture of the level
	view.room = self
	add_child(view)

func _build_level() -> void:
	add_child(Backdrop.new())
	# _block(x, y, width, height), x/y = top-left corner.
	_block(-60, 0, 60, 700)     # left wall
	_block(0, 600, 1150, 200)   # first floor
	_block(700, 470, 200, 130)  # 1) too high to jump: use a crate as a step
	_block(1700, 600, 2500, 200) # second floor (the gap before it needs a swing)
	_block(3750, 530, 60, 70)    # rush hurdles
	_block(4000, 510, 60, 90)
	_block(4700, 600, 1350, 200) # floor after the rush pit
	_block(5100, 520, 80, 80)
	_block(2250, 340, 250, 30)  # 3) high ledge: needs a launch
	_block(6000, 0, 60, 700)     # right wall
	_add(Scrap.new(), Vector2(420, 580))
	_add(Anchor.new(), Vector2(1425, 330)) # 2) swing across the pit
	_add(Anchor.new(), Vector2(2180, 650)) # launch pad: stand on it and push
	# Room: break through. A crate waits beside the first cracked wall.
	_add(Scrap.new(), Vector2(1780, 580))
	_add(Wall.new(), Vector2(1900, 600))
	# Twist: the second crate must first be pulled down from a ledge.
	_block(2950, 440, 100, 20)
	_add(Scrap.new(), Vector2(3000, 420))
	_add(Wall.new(), Vector2(3200, 600))
	_add(Anchor.new(), Vector2(4450, 330)) # rush pit swing
	part = Scrap.new()
	part.size = 20.0
	part.color = Color("ffd23f")
	_add(part, Vector2(2420, 325))
	bolt = Bolt.new()
	_add(bolt, Vector2(2850, 588))
	crusher = Polygon2D.new()
	var teeth := PackedVector2Array([Vector2(-900, 0)])
	for i in 15: # jagged crushing face
		teeth.append(Vector2(-30, i * 60))
		teeth.append(Vector2(0, i * 60 + 30))
	teeth.append(Vector2(-900, 900))
	crusher.polygon = teeth
	crusher.color = Color("7a2e2e")
	crusher.z_index = 3
	crusher.visible = false
	_add(crusher, Vector2(CRUSH_HOME, 0))
	var rim := Line2D.new() # highlight on the teeth
	rim.points = teeth.slice(1, teeth.size() - 1)
	rim.default_color = Color("d86a5a")
	rim.width = 5.0
	crusher.add_child(rim)
	player = Player.new()
	_add(player, checkpoints[0])

func _add(node: Node2D, pos: Vector2) -> void:
	node.position = pos
	add_child(node)

func _block(x: float, y: float, w: float, h: float) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w, h)
	shape.shape = rect
	shape.position = Vector2(w, h) / 2.0
	var art := Node2D.new()
	var col := ground_color
	var top := edge_color
	art.draw.connect(func() -> void: Art.box(art, Rect2(0, 0, w, h), col, 14.0, top))
	body.add_child(shape)
	body.add_child(art)
	_add(body, Vector2(x, y))

func _physics_process(delta: float) -> void:
	for i in range(checkpoint + 1, checkpoints.size()):
		if player.is_on_floor() and player.position.x >= checkpoints[i].x:
			checkpoint = i
			Story.checkpoint = i
			Story.save(scene_file_path) # autosave at save points
	_update_choice()
	_update_exit()
	_update_rush(delta)
	if Input.is_action_just_pressed("restart") or player.position.y > KILL_Y:
		_return_to_checkpoint()
	for scrap in get_tree().get_nodes_in_group("scrap"):
		if scrap.position.y > KILL_Y:
			scrap.reset()

## Reaching the far end of Chapter 1 loads Chapter 2.
func _update_exit() -> void:
	if player.position.x > 5850.0:
		set_physics_process(false)
		Story.checkpoint = 0
		get_tree().change_scene_to_file.call_deferred("res://chapter1b.tscn")

## Restart keeps your story choice; it only resets positions.
func _return_to_checkpoint() -> void:
	player.respawn(checkpoints[checkpoint])
	rushing = false
	crusher.visible = false
	crusher.position.x = CRUSH_HOME
	for scrap in get_tree().get_nodes_in_group("scrap"):
		scrap.reset()

func _update_choice() -> void:
	if part == null:
		return
	if part.position.distance_to(bolt.position) < 50.0:
		bolt.repair(player)
		Story.bolt_repaired = true
		_use_part()
	elif Input.is_action_just_pressed("use") and part.position.distance_to(player.position) < 70.0:
		Story.magnet_range = 430.0
		player.magnet_range = 430.0
		_use_part()

func _use_part() -> void:
	player.target = null # never keep a pointer to a removed object
	part.remove_from_group("magnetic") # so it cannot be grabbed again this frame
	part.remove_from_group("scrap")
	part.queue_free()
	part = null

func _update_rush(delta: float) -> void:
	var x := player.position.x
	if not rushing and x > RUSH_START and x < RUSH_END:
		rushing = true
		crusher.visible = true
	if rushing and crusher.position.x < RUSH_END - 100.0:
		crusher.position.x += CRUSH_SPEED * delta
		if x - 14.0 < crusher.position.x:
			_return_to_checkpoint()

