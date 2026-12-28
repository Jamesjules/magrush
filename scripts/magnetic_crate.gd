extends RigidBody2D
# ==============================================================================
# FILE: scripts/magnetic_crate.gd
# PROJECT: magrush (Godot 4.8)
# PURPOSE: Marks a physics object as magnetic and gives it weighted damping.
# ATTACH TO: MagneticCrate (RigidBody2D) in scenes/magnetic_crate.tscn
# ==============================================================================

@export var magnetic_enabled: bool = true
@export var linear_drag: float = 1.4
@export var angular_drag: float = 2.0

func _ready() -> void:
	linear_damp = linear_drag
	angular_damp = angular_drag
	add_to_group("magnetic")

func _physics_process(_delta: float) -> void:
	var in_group := is_in_group("magnetic")
	if magnetic_enabled and not in_group:
		add_to_group("magnetic")
	elif not magnetic_enabled and in_group:
		remove_from_group("magnetic")
