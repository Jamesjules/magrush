extends Node2D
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
	draw_circle(Vector2.ZERO, 11.0, Color("6b7280"))
	draw_circle(Vector2.ZERO, 4.0, Color("7dffb0") if lit else Color("24332b"))
