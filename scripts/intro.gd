extends Node2D
## Opening story. Edit SLIDES to change the text. Jump/click advances, Esc/Start skips.
const Art := preload("res://scripts/art.gd")
const Music := preload("res://scripts/music.gd")
const Settings := preload("res://scripts/settings.gd")
const SLIDES := ["The tower takes what it calls useless, and crushes it.",
	"Unit-09 was its first prototype. It kept stopping to help others.",
	"The tower logged that as a fault, and threw it away.",
	"Tonight, in the scrapyard, a damaged core flickers back on."]
var index := 0
var time := 0.0
var label := Label.new()

func _ready() -> void:
	Settings.apply()
	Music.play(self, "intro")
	label.position = Vector2(140, 560)
	label.size = Vector2(1000, 80)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 28)
	add_child(label)

func _process(delta: float) -> void:
	time += delta
	label.text = SLIDES[index]
	label.modulate.a = minf(time, 1.0)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	var next: bool = event.is_action_pressed("ui_accept") or event.is_action_pressed("jump") \
			or (event is InputEventMouseButton and event.pressed)
	if event.is_action_pressed("pause"):
		index = SLIDES.size()
	elif next:
		index += 1
		time = 0.0
	if index >= SLIDES.size():
		index = SLIDES.size() - 1
		set_process_unhandled_input(false)
		get_tree().change_scene_to_file("res://main.tscn")

func _draw() -> void:
	var sky: Color = [Color("0f3d4a"), Color("6b3f73"), Color("8e2c33"), Color("0f3d4a")][index]
	draw_rect(Rect2(0, 0, 1280, 720), sky)
	Art.halo(self, Vector2(995, 200), 70.0, sky, Color("f0a356"))
	Art.box(self, Rect2(930, 120, 130, 380), Color("2c3446"), 30.0) # the tower
	Art.ball(self, Vector2(995, 150), 24.0, Color("ff5a6e"))
	Art.box(self, Rect2(140, 470, 1000, 40), Color("4a3b32"), 30.0)
	var lift := [0.0, 0.0, 60.0, 0.0][index] as float
	var p := Vector2(330 if index != 1 else 640, 440 - lift)
	Art.box(self, Rect2(p.x - 24, p.y - 16, 48, 40), Color("cfd3d8"), 14.0)
	Art.box(self, Rect2(p.x - 26, p.y - 54, 52, 34), Color("cfd3d8"), 14.0)
	var on := index != 3 or fmod(time, 0.6) > 0.2
	Art.ball(self, p + Vector2(10, -38), 7.0, Color("ffb347") if on else Color("3a3030"))
