extends RefCounted
## Choices carried between chapters. Add new story flags here.
static var magnet_range := 340.0
static var bolt_repaired := false
static var units_freed := false
static var units_saved := false

const FILE := "user://save.cfg"

static func reset() -> void:
	magnet_range = 340.0
	bolt_repaired = false
	units_freed = false
	units_saved = false

static func save(scene: String) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("s", "scene", scene)
	cfg.set_value("s", "range", magnet_range)
	cfg.set_value("s", "bolt", bolt_repaired)
	cfg.save(FILE)

static func has_save() -> bool:
	return FileAccess.file_exists(FILE)

## Restores choices and returns the chapter to open.
static func load_save() -> String:
	reset()
	var cfg := ConfigFile.new()
	if cfg.load(FILE) != OK:
		return "res://main.tscn"
	magnet_range = cfg.get_value("s", "range", 340.0)
	bolt_repaired = cfg.get_value("s", "bolt", false)
	return cfg.get_value("s", "scene", "res://main.tscn")
