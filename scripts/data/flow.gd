class_name Flow
extends RefCounted
## Tiny cross-scene navigation state (no autoload, no serialization).
## Set by the map/hub before opening a learning screen; read by that screen.

static var figure := "simile"
static var session_index := 1
static var entry_level := 0          # 0 = start at the first uncleared level
static var return_scene := "res://scenes/world_map/world_map.tscn"
static var play_mode := "solo"        # transient: "solo" | "group" from Home selection
static var from_crash_site := false   # transient: story opened from world-map Crash Site
static var crash_intro_pending := false # transient: full Crash Site intro sequence -> SIMILE map
# Story intro system
static var story_intro_id := ""        # e.g. plane_crash, car_breakdown, map_damaged
static var story_next_scene := "res://scenes/world_map/world_map.tscn"
# Transient session summary for Session End (set by PlayScreen).
static var session_points_start := 0
static var session_correct := 0
static var session_hearts_left := 3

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

## Reset story-intro routing so no stale bridge fires on the next transition.
static func clear_story_route(next_scene: String = "res://scenes/world_map/world_map.tscn") -> void:
	story_intro_id = ""
	story_next_scene = next_scene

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

## Back to fresh-install transient navigation (used by global game reset so
## no stale figure/session/story routing survives into the new game).
static func reset_transient() -> void:
	figure = "simile"
	session_index = 1
	entry_level = 0
	return_scene = "res://scenes/world_map/world_map.tscn"
	play_mode = "solo"
	from_crash_site = false
	crash_intro_pending = false
	story_intro_id = ""
	story_next_scene = "res://scenes/world_map/world_map.tscn"
	session_points_start = 0
	session_correct = 0
	session_hearts_left = 3
