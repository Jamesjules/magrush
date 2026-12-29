extends StaticBody2D
## Cracked wall: a fast-moving crate smashes it.
const Art := preload("res://scripts/art.gd")
var height := 200.0

func _ready() -> void:
	add_to_group("breakable")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, height)
	shape.shape = rect
	shape.position = Vector2(0, -height / 2.0)
	add_child(shape)

func _draw() -> void:
	Art.box(self, Rect2(-18, -height, 36, height), Color("8a5a48"))
	for i in 6:
		var y := -height + 14.0 + i * height / 6.0
		draw_polyline(PackedVector2Array([Vector2(-16, y), Vector2(2, y + 10), Vector2(-4, y + 18), Vector2(15, y + 26)]), Color("1a0f12"), 3.0)
