extends Node2D
const Art := preload("res://scripts/art.gd")
## Parallax skyline behind a chapter. Change the colours to re-theme.
var sky := Color("1d1a22")
var far := Color("2e2630")

func _ready() -> void:
	z_index = -10

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var c := cam.get_screen_center_position()
	draw_rect(Rect2(c - Vector2(1200, 900), Vector2(2400, 1800)), sky)
	var moon := c + Vector2(330, -210)
	for r in [90.0, 65.0]:
		draw_circle(moon, r, Color(far.lightened(0.4), 0.15))
	Art.ball(self, moon, 42.0, far.lightened(0.55))
	for layer in [[0.7, 0.0], [0.45, 90.0]]: # far then near towers
		var shade: Color = far.darkened(0.35) if layer[1] == 0.0 else far
		for i in range(-6, 34):
			var x: float = i * 260.0 + c.x * layer[0] + layer[1]
			var h: float = 140.0 + float(posmod(i * 137, 220)) + layer[1]
			Art.box(self, Rect2(x, 720.0 - h, 110, h + 400.0), shade, 22.0)
	for i in range(-6, 30): # hanging chains, close to the player
		var x: float = i * 340.0 + c.x * 0.2
		var length := 70.0 + float(posmod(i * 91, 160))
		for k in int(length / 14.0):
			draw_arc(Vector2(x, c.y - 360.0 + k * 14.0), 6.0, 0.0, TAU, 10, far.darkened(0.55), 3.0)
	for i in 4: # low haze
		draw_rect(Rect2(c.x - 1200, 520.0 + i * 45.0, 2400, 400), Color(far.lightened(0.25), 0.07))
