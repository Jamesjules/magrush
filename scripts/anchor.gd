extends Node2D
const Art := preload("res://scripts/art.gd")
## Fixed magnetic point: pull to swing, push to launch. It has no collision.

func _ready() -> void:
	add_to_group("magnetic")
	add_to_group("anchor")
	z_index = 1 # stays visible when set into the floor

func _draw() -> void:
	Art.ball(self, Vector2.ZERO, 17.0, Color("8fa3b8"))
	draw_arc(Vector2.ZERO, 11.0, 0.0, PI, 16, Color("ff5a6e"), 5.0)
	draw_arc(Vector2.ZERO, 11.0, PI, TAU, 16, Color("40d8ff"), 5.0)
	draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 32, Color(0.25, 0.85, 1.0, 0.25), 2.0)
