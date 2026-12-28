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
	for layer in [[0.7, 0.0], [0.45, 90.0]]: # far then near towers
		var shade: Color = far.darkened(0.35) if layer[1] == 0.0 else far
		for i in range(-6, 34):
			var x: float = i * 260.0 + c.x * layer[0] + layer[1]
			var h: float = 140.0 + float(posmod(i * 137, 220)) + layer[1]
			Art.box(self, Rect2(x, 720.0 - h, 110, h + 400.0), shade, 22.0)
