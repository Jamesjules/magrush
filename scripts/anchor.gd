extends Node2D
## Fixed magnetic point: pull to swing, push to launch. It has no collision.

func _ready() -> void:
	add_to_group("magnetic")
	add_to_group("anchor")
	z_index = 1 # stays visible when set into the floor

func _draw() -> void:
	draw_circle(Vector2.ZERO, 16.0, Color("8fa3b8"))
	draw_circle(Vector2.ZERO, 6.0, Color("40d8ff"))
