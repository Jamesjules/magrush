extends Node2D
const Art := preload("res://scripts/art.gd")
## Fixed magnetic point: pull to swing, push to launch. It has no collision.

func _ready() -> void:
	add_to_group("magnetic")
	add_to_group("anchor")
	z_index = 1 # stays visible when set into the floor

func _draw() -> void:
	draw_texture_rect(preload("res://art/anchor.svg"), Rect2(-20, -20, 40, 40), false)
