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
	if r.size.x < 60.0 or r.size.y < 20.0:
		return
	# Large surfaces get riveted plates and rust streaks (same pattern every run).
	var seam := col.darkened(0.45)
	for i in range(int(r.size.x / 90.0) + 1):
		var x := tl.x + i * 90.0 + 8.0
		if x > r.end.x - 8.0:
			break
		c.draw_line(Vector2(x, tl.y + 4), Vector2(x, r.end.y), seam, 2.0)
		c.draw_circle(Vector2(x + 7, tl.y + 10), 2.5, col.lightened(0.3))
		var rust := minf(8.0 + posmod(i * 37, 40), r.size.y - 6.0)
		c.draw_line(Vector2(x + 30, tl.y + 3), Vector2(x + 30, tl.y + rust), Color(0.55, 0.25, 0.1, 0.5), 4.0)

static func ball(c: CanvasItem, p: Vector2, radius: float, col: Color) -> void:
	for i in 5:
		var t := i / 5.0
		c.draw_circle(p - Vector2(radius, radius) * 0.35 * t, radius * (1.0 - t * 0.75), col.darkened(0.4).lerp(col.lightened(0.6), t))
