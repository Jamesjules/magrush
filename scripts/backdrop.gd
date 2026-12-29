extends Node2D
## Painted sky, skyline and foreground frame. style: 0 teal night, 1 red sunset, 2 violet eclipse.
const Art := preload("res://scripts/art.gd")
const THEMES := [ # sky, sun, far city, near city, window
	[Color("0f3d4a"), Color("f0a356"), Color("2a5560"), Color("17303b"), Color("ffc46b")],
	[Color("8e2c33"), Color("f7e3a6"), Color("7a2838"), Color("431a2c"), Color("ff9a4a")],
	[Color("6b3f73"), Color("f2c877"), Color("4a2f62"), Color("2b1c43"), Color("ffd47a")]]
var style := 0
var front := Node2D.new()

func _ready() -> void:
	z_index = -10
	front.z_as_relative = false
	front.z_index = 6
	front.draw.connect(_draw_front)
	add_child(front)

func _process(_delta: float) -> void:
	queue_redraw()
	front.queue_redraw()

func _center() -> Vector2:
	var cam := get_viewport().get_camera_2d()
	return cam.get_screen_center_position() if cam else Vector2(640, 360)

func _draw() -> void:
	var t: Array = THEMES[style]
	var c := _center()
	draw_rect(Rect2(c - Vector2(1200, 900), Vector2(2400, 1800)), t[0])
	var sun := c + Vector2(240, -90)
	Art.halo(self, sun, 110.0, t[0], t[1])
	if style == 2: # eclipse: dark disc leaves a bright ring
		draw_circle(sun, 96.0, Color("140b1c"))
	for i in 3: # thin cloud streaks
		var y := c.y - 230.0 + i * 95.0
		var x := c.x - 500.0 + i * 260.0
		draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + 260, y - 8), Vector2(x + 520, y - 2), Vector2(x + 250, y + 3)]),
				Color(t[1], 0.35))
	for layer in 2:
		var shade: Color = t[2 + layer]
		var speed := 0.75 - layer * 0.3
		for i in range(-6, 40):
			var x: float = i * (170.0 + layer * 60.0) + c.x * speed
			if absf(x - c.x) > 900.0:
				continue
			var h := 90.0 + posmod(i * 137 + layer * 61, 170) + layer * 40.0
			var base := 640.0 + layer * 50.0
			draw_rect(Rect2(x, base - h, 110, h + 500.0), shade)
			if posmod(i, 3) == 0: # pointed roof
				draw_colored_polygon(PackedVector2Array([Vector2(x, base - h), Vector2(x + 55, base - h - 45), Vector2(x + 110, base - h)]), shade)
			for k in 8:
				if posmod(i * 7 + k * 3 + layer, 5) == 0:
					draw_rect(Rect2(x + 18 + (k % 3) * 30, base - h + 18 + int(k / 3.0) * 28, 10, 13), t[4])

## Black silhouettes framing the view; kept to the screen edges so play stays readable.
func _draw_front() -> void:
	var c := _center()
	var ink := Color("0c0810")
	for i in range(-8, 100):
		var x := i * 90.0 - c.x * 0.15
		if absf(x - c.x) < 760.0:
			for k in 6:
				front.draw_line(Vector2(x + k * 14, 730), Vector2(x + k * 14 + (k - 3) * 4, 700 - posmod(i * 31 + k * 17, 26)), ink, 3.0)
	for side in [-1.0, 1.0]: # bare branches in the top corners
		var root := c + Vector2(side * 660.0, -330.0)
		var tip := root + Vector2(-side * 190.0, 50.0)
		front.draw_line(root, tip, ink, 14.0)
		for k in range(1, 5):
			var p := root.lerp(tip, k / 5.0)
			var q := p + Vector2(-side * 45.0, -55.0 if k % 2 == 0 else 60.0)
			front.draw_line(p, q, ink, 6.0)
			front.draw_line(q, q + Vector2(-side * 30.0, -8.0), ink, 3.0)
