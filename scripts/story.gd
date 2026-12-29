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
	checkpoint = 0

## Slot 0 is the autosave; 1-3 are the player's own saves.
static var checkpoint := 0
static var scene := "res://main.tscn"

static func path(slot: int) -> String:
	return "user://save%d.cfg" % slot

static func save(where: String, slot := 0) -> void:
	scene = where
	var cfg := ConfigFile.new()
	for key in ["scene", "checkpoint", "magnet_range", "bolt_repaired", "units_freed", "units_saved"]:
		cfg.set_value("s", key, {"scene": scene, "checkpoint": checkpoint, "magnet_range": magnet_range,
				"bolt_repaired": bolt_repaired, "units_freed": units_freed, "units_saved": units_saved}[key])
	cfg.save(path(slot))

static func has_save(slot := 0) -> bool:
	return FileAccess.file_exists(path(slot))

static func describe(slot: int) -> String:
	var cfg := ConfigFile.new()
	if cfg.load(path(slot)) != OK:
		return "empty"
	var file: String = cfg.get_value("s", "scene", "")
	var chapter := "1" if file.ends_with("main.tscn") else file.get_basename().trim_prefix("res://chapter")
	return "Chapter %s, point %d" % [chapter, int(cfg.get_value("s", "checkpoint", 0)) + 1]

static func load_save(slot := 0) -> String:
	reset()
	var cfg := ConfigFile.new()
	if cfg.load(path(slot)) != OK:
		return "res://main.tscn"
	checkpoint = cfg.get_value("s", "checkpoint", 0)
	magnet_range = cfg.get_value("s", "magnet_range", 340.0)
	bolt_repaired = cfg.get_value("s", "bolt_repaired", false)
	units_freed = cfg.get_value("s", "units_freed", false)
	units_saved = cfg.get_value("s", "units_saved", false)
	return cfg.get_value("s", "scene", "res://main.tscn")

static var ending := "release"
