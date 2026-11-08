class_name Flow
extends RefCounted
## Tiny cross-scene navigation state (no autoload, no serialization).
## Set by the map/hub before opening a learning screen; read by that screen.

static var figure := "simile"
static var session_index := 1
static var entry_level := 0          # 0 = start at the first uncleared level
static var return_scene := "res://scenes/world_map/world_map.tscn"
static var from_crash_site := false   # transient: story opened from world-map Crash Site
static var crash_intro_pending := false # transient: full Crash Site intro sequence -> SIMILE map

static func begin_crash_intro() -> void:
	from_crash_site = true
	crash_intro_pending = true
	figure = "simile"
	session_index = 1
	entry_level = 0
	return_scene = "res://scenes/world_map/world_map.tscn"

static func clear_crash_intro() -> void:
	from_crash_site = false
	crash_intro_pending = false

static func consume_crash_intro_for_simile() -> void:
	from_crash_site = false
	crash_intro_pending = false
	figure = "simile"
	session_index = 1
	entry_level = 0
	return_scene = "res://scenes/world_map/world_map.tscn"

static func set_session(session_number: int) -> void:
	session_index = session_number
	var sess: Dictionary = Content.session(session_number)
	if not sess.is_empty():
		figure = String(sess.get("figure", figure))

static func session() -> Dictionary:
	return Content.session(session_index)

static func session_number() -> int:
	return session_index

static func clear_entry() -> void:
	entry_level = 0
