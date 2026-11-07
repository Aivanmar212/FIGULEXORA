extends Node
## FIGULEXORA local save service (offline, user://figulexora.cfg).
## Solo: single profile + points. Group (pass-and-play 2-4): roster with individual
## names/scores; active player tracked. Settings persist here too.
## Backup-then-write; atomic via tmp+rename; survives forced kills.

const SAVE_PATH := "user://figulexora.cfg"
const PROGRESS := "progress"
const SETTINGS := "settings"
const PROFILE := "profile"
const GROUP := "group"

const DEFAULT_PROGRESS := {
	"points": 0, "correct": 0, "wrong": 0, "answered": 0,
	"streak": 0, "best_streak": 0,
	"figure": "simile", "level": 1,
}
const DEFAULT_SETTINGS := {
	"sfx_on": true, "music_on": true,
	"sfx_vol": 0.8, "music_vol": 0.6,
	"font_step": 1,          # 0=small 1=normal 2=large
	"hot_style": "default",  # default | colored
	"rank": "Safe",          # cosmetic ONLY — no effect on gameplay (documented)
}
const DEFAULT_PROFILE := {
	"name": "Explorer", "survivor": "aivan", "mode": "solo",
	"story_complete": false,
}
const DEFAULT_GROUP := {
	"players": [], "active": 0,
}

var _cfg := ConfigFile.new()

func _ready() -> void:
	_load()

func _load() -> void:
	var err := _cfg.load(SAVE_PATH)
	if err != OK:
		_set_defaults()
		_flush()

func _set_defaults() -> void:
	for key in DEFAULT_PROGRESS:
		_cfg.set_value(PROGRESS, key, DEFAULT_PROGRESS[key])
	for key in DEFAULT_SETTINGS:
		_cfg.set_value(SETTINGS, key, DEFAULT_SETTINGS[key])
	for key in DEFAULT_PROFILE:
		_cfg.set_value(PROFILE, key, DEFAULT_PROFILE[key])
	for key in DEFAULT_GROUP:
		_cfg.set_value(GROUP, key, DEFAULT_GROUP[key])

func _flush() -> void:
	var tmp := SAVE_PATH + ".tmp"
	var err := _cfg.save(tmp)
	if err != OK:
		push_warning("SaveService: save(tmp) failed: %s" % err)
		return
	var res := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(SAVE_PATH))
	if res != OK:
		push_warning("SaveService: rename(tmp) failed: %s" % res)

## ---------- solo / shared progress ----------
func get_value(key: String) -> Variant:
	return _cfg.get_value(PROGRESS, key, DEFAULT_PROGRESS.get(key))

func points() -> int: return int(get_value("points"))
func correct() -> int: return int(get_value("correct"))
func wrong() -> int: return int(get_value("wrong"))
func answered() -> int: return int(get_value("answered"))

func progress_summary() -> Dictionary:
	var out := {}
	for key in DEFAULT_PROGRESS:
		out[key] = get_value(key)
	return out

func active_points() -> int:
	## Group mode: points of the active player. Solo: shared points.
	if mode() == "group":
		var players := group_players()
		var idx := active_player_index()
		if idx < players.size():
			return int(players[idx].get("points", 0))
		return 0
	return points()

func record_answer(is_correct: bool, award: int = 10) -> Dictionary:
	## Routes to solo or active group player. Unlimited retries honored by callers.
	if mode() == "group":
		var players := group_players()
		var idx := active_player_index()
		if idx < players.size():
			var p: Dictionary = players[idx]
			p["answered"] = int(p.get("answered", 0)) + 1
			p["correct"] = int(p.get("correct", 0)) + (1 if is_correct else 0)
			p["wrong"] = int(p.get("wrong", 0)) + (0 if is_correct else 1)
			p["points"] = int(p.get("points", 0)) + (award if is_correct else 0)
			players[idx] = p
			_cfg.set_value(GROUP, "players", players)
			_flush()
			return p
		return {}
	var answered_v: int = answered() + 1
	var correct_v: int = correct() + (1 if is_correct else 0)
	var wrong_v: int = wrong() + (0 if is_correct else 1)
	var points_v: int = points() + (award if is_correct else 0)
	var streak_v: int = (int(get_value("streak")) + 1) if is_correct else 0
	var best_v: int = maxi(int(get_value("best_streak")), streak_v)
	_cfg.set_value(PROGRESS, "answered", answered_v)
	_cfg.set_value(PROGRESS, "correct", correct_v)
	_cfg.set_value(PROGRESS, "wrong", wrong_v)
	_cfg.set_value(PROGRESS, "points", points_v)
	_cfg.set_value(PROGRESS, "streak", streak_v)
	_cfg.set_value(PROGRESS, "best_streak", best_v)
	_flush()
	return progress_summary()

## ---------- profile / survivor ----------
func mode() -> String:
	return String(_cfg.get_value(PROFILE, "mode", "solo"))

func player_name() -> String:
	return String(_cfg.get_value(PROFILE, "name", "Explorer"))

func survivor() -> String:
	return String(_cfg.get_value(PROFILE, "survivor", "aivan"))

func story_complete() -> bool:
	return bool(_cfg.get_value(PROFILE, "story_complete", false))

func set_identity(player_name_v: String, survivor_id: String, play_mode: String) -> void:
	_cfg.set_value(PROFILE, "name", player_name_v.substr(0, 24))
	_cfg.set_value(PROFILE, "survivor", survivor_id)
	_cfg.set_value(PROFILE, "mode", play_mode)
	_flush()

func set_story_complete(v: bool) -> void:
	_cfg.set_value(PROFILE, "story_complete", v)
	_flush()

## ---------- group roster (pass-and-play 2-4) ----------
func group_players() -> Array:
	var raw = _cfg.get_value(GROUP, "players", [])
	return raw if raw is Array else []

func set_group_players(players: Array) -> void:
	var clean: Array = []
	for p in players:
		var entry := {
			"name": String(p.get("name", "Player")).substr(0, 24),
			"survivor": String(p.get("survivor", "aivan")),
			"points": int(p.get("points", 0)),
			"correct": int(p.get("correct", 0)),
			"wrong": int(p.get("wrong", 0)),
			"answered": int(p.get("answered", 0)),
		}
		clean.append(entry)
	_cfg.set_value(GROUP, "players", clean)
	_cfg.set_value(GROUP, "active", 0)
	_flush()

func clear_group() -> void:
	_cfg.set_value(GROUP, "players", [])
	_cfg.set_value(GROUP, "active", 0)
	_flush()

func active_player_index() -> int:
	var idx := int(_cfg.get_value(GROUP, "active", 0))
	var players := group_players()
	if players.is_empty():
		return 0
	_cfg_set_silent(GROUP, "active", clampi(idx, 0, players.size() - 1))
	return idx

func advance_active_player() -> void:
	## Pass the device in group mode.
	var players := group_players()
	if players.is_empty():
		return
	var next := (active_player_index() + 1) % players.size()
	_cfg.set_value(GROUP, "active", next)
	_flush()

func group_leaderboard() -> Array:
	var players := group_players()
	var sorted := players.duplicate(true)
	sorted.sort_custom(func(a, b): return int(a.get("points", 0)) > int(b.get("points", 0)))
	return sorted

func _cfg_set_silent(section: String, key: String, value: Variant) -> void:
	_cfg.set_value(section, key, value)

## ---------- settings ----------
func setting(key: String) -> Variant:
	return _cfg.get_value(SETTINGS, key, DEFAULT_SETTINGS.get(key))

func set_setting(key: String, value: Variant) -> void:
	_cfg.set_value(SETTINGS, key, value)
	_flush()

func sfx_on() -> bool: return bool(setting("sfx_on"))
func music_on() -> bool: return bool(setting("music_on"))
func sfx_volume() -> float: return float(setting("sfx_vol"))
func music_volume() -> float: return float(setting("music_vol"))
func font_step() -> int: return int(setting("font_step"))
func hot_style() -> String: return String(setting("hot_style"))
func rank() -> String: return String(setting("rank"))

func apply_audio_settings() -> void:
	## Push stored volumes to the audio buses (Music / SFX).
	var music_bus := AudioServer.get_bus_index("Music")
	var sfx_bus := AudioServer.get_bus_index("SFX")
	if music_bus >= 0:
		AudioServer.set_bus_mute(music_bus, not music_on())
		AudioServer.set_bus_volume_db(music_bus, linear_to_db(clampf(music_volume(), 0.0, 1.0) + 0.0001))
	if sfx_bus >= 0:
		AudioServer.set_bus_mute(sfx_bus, not sfx_on())
		AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(clampf(sfx_volume(), 0.0, 1.0) + 0.0001))
func reset_for_testing() -> void:
	_set_defaults()
	_flush()
