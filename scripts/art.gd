extends RefCounted
## Fake-3D helpers. Light comes from the upper left. All shapes use these two.

static func box(c: CanvasItem, r: Rect2, col: Color, d := 8.0) -> void:
	var up := Vector2(d, -d * 0.6)
	var tl := r.position
	var top_right := Vector2(r.end.x, tl.y)
	var bl := Vector2(tl.x, r.end.y)
	c.draw_colored_polygon(PackedVector2Array([tl, tl + up, top_right + up, top_right]), col.lightened(0.3))
	c.draw_colored_polygon(PackedVector2Array([top_right, top_right + up, r.end + up, r.end]), col.darkened(0.5))
	c.draw_polygon(PackedVector2Array([tl, top_right, r.end, bl]),
			PackedColorArray([col.lightened(0.1), col, col.darkened(0.35), col.darkened(0.25)]))
	c.draw_line(tl, top_right, col.lightened(0.5), 2.0)

static func ball(c: CanvasItem, p: Vector2, radius: float, col: Color) -> void:
	for i in 5:
		var t := i / 5.0
		c.draw_circle(p - Vector2(radius, radius) * 0.35 * t, radius * (1.0 - t * 0.75), col.darkened(0.4).lerp(col.lightened(0.6), t))
