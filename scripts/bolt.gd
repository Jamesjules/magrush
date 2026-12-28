extends Node2D
const Art := preload("res://scripts/art.gd")
## Bolt, the broken drone. Once repaired it follows Nine (hook for later chapters).

var leader: Node2D = null # null while broken
var time := 0.0

func repair(who: Node2D) -> void:
	leader = who

func _process(delta: float) -> void:
	time += delta
	if leader != null:
		var spot := leader.position + Vector2(-36, -40 + sin(time * 3.0) * 4.0)
		position = position.lerp(spot, minf(delta * 4.0, 1.0))
	queue_redraw()

func _draw() -> void:
	var lit := leader != null or fmod(time, 1.6) < 0.2 # weak blink when broken
	var spin := cos(time * 25.0) * 12.0 if leader != null else 9.0
	draw_line(Vector2(-spin, -15), Vector2(spin, -15), Color("cfd3d8"), 2.0) # rotor
	draw_line(Vector2(0, -15), Vector2(0, -9), Color("6b7280"), 2.0)
	Art.ball(self, Vector2.ZERO, 11.0, Color("6b7280"))
	draw_circle(Vector2.ZERO, 4.0, Color("7dffb0") if lit else Color("24332b"))
