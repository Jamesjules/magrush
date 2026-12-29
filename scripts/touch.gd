extends CanvasLayer
## On-screen buttons for phones. Each one presses an input action.
const LAYOUT := [["left", "<", 30, -150], ["right", ">", 170, -150], ["jump", "JUMP", -150, -150],
	["pull", "PULL", -290, -150], ["push", "PUSH", -150, -290], ["use", "USE", -290, -290], ["pause", "II", -150, 20]]

func _ready() -> void:
	layer = 4
	var view := get_viewport().get_visible_rect().size
	for item in LAYOUT:
		var button := TouchScreenButton.new()
		var img := Image.create(120, 120, false, Image.FORMAT_RGBA8)
		img.fill(Color(1, 1, 1, 0.18))
		button.texture_normal = ImageTexture.create_from_image(img)
		button.action = item[0]
		button.position = Vector2(item[2] + (view.x if item[2] < 0 else 0), item[3] + (view.y if item[3] < 0 else 0))
		var label := Label.new()
		label.text = item[1]
		label.size = Vector2(120, 120)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 28)
		button.add_child(label)
		add_child(button)
