extends RefCounted
## Flat "poster" style: solid shapes, a warm lit top face, a dark side, no gradients.

static func box(c: CanvasItem, r: Rect2, col: Color, d := 8.0, top := Color(0, 0, 0, 0)) -> void:
	var up := Vector2(d, -d * 0.6)
	var tl := r.position
	var tr := Vector2(r.end.x, tl.y)
	var lit := top if top.a > 0.0 else col.lightened(0.28)
	c.draw_colored_polygon(PackedVector2Array([tl, tl + up, tr + up, tr]), lit)
	c.draw_colored_polygon(PackedVector2Array([tr, tr + up, r.end + up, r.end]), col.darkened(0.45))
	c.draw_rect(r, col)
	c.draw_line(tl, tr, lit.lightened(0.25), 2.0)
	if r.size.x < 60.0 or r.size.y < 20.0:
		return
	# Hand-drawn style stone joints and cracks (same pattern every run).
	var ink := col.darkened(0.5)
	for i in range(int(r.size.x / 120.0) + 1):
		var x := tl.x + i * 120.0 + 20.0 + posmod(i * 53, 40)
		if x > r.end.x - 20.0:
			break
		var h := minf(r.size.y - 4.0, 40.0 + posmod(i * 71, 50))
		c.draw_polyline(PackedVector2Array([Vector2(x, tl.y), Vector2(x - 6, tl.y + h * 0.4),
				Vector2(x + 5, tl.y + h * 0.7), Vector2(x - 2, tl.y + h)]), ink, 2.0)
		c.draw_line(Vector2(x - 6, tl.y + h * 0.4), Vector2(minf(x + 60, r.end.x), tl.y + h * 0.45), ink, 2.0)

static func ball(c: CanvasItem, p: Vector2, radius: float, col: Color) -> void:
	c.draw_circle(p, radius, col.darkened(0.25))
	c.draw_circle(p - Vector2(radius, radius) * 0.18, radius * 0.7, col)

## Concentric halo rings around a sun or moon.
static func halo(c: CanvasItem, p: Vector2, radius: float, sky: Color, glow: Color) -> void:
	for i in range(4, 0, -1):
		c.draw_circle(p, radius * (1.0 + i * 0.75), sky.lerp(glow, 0.5 - i * 0.1))
	c.draw_circle(p, radius, glow)
