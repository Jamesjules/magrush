extends Node2D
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
	for i in range(-4, 30): # towers / chimneys, moving at half speed
		var x := i * 260.0 + c.x * 0.5
		var h := 180.0 + float(posmod(i * 137, 220))
		draw_rect(Rect2(x, 700.0 - h, 110, h + 500.0), far)
		draw_rect(Rect2(x + 40, 660.0 - h, 24, 40), far)
