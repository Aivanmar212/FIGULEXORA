extends Node
## FIGULEXORA save service — schema v2 (offline; user://figulexora.cfg).
##
## Sections
##   meta      schema version
##   profile   name / survivor / mode / story_complete / intro_seen
##   progress  points, correct, wrong, answered, streak, best_streak (solo aggregate)
##   levels    <question_id> = {attempts, wrong, first_try, cleared, stars, best_time}
##   sessions  <session_id> = {learn: bool, explore: bool, practice_stars: int}
##   badges    <badge_id> = true once earned (never revoked)
##   settings  audio / font / style / rank
##   group     players[]{name,survivor,points,correct,wrong,answered,earned[]}, active
##
## Guarantees:
##   * atomic writes (tmp + rename) and a one-time .bak of schema v1
##   * completing an already-cleared level never awards points twice
##   * grouped play keeps one score per named player; each player earns a
##     question's points at most once (no farming), progress itself is shared

const PROD_SAVE_PATH := "user://figulexora.cfg"
const PROD_BACKUP_PATH := "user://figulexora.v1.bak.cfg"
const QA_SAVE_PATH := "user://figulexora_qa_fresh.cfg"
const QA_BACKUP_PATH := "user://figulexora_qa_fresh.v1.bak.cfg"
const QA_PROFILE_ARG := "--qa-fresh-profile"
const QA_RESET_ARG := "--qa-fresh-reset"
const QA_UNLOCK_ALL_ARG := "--qa-unlock-all"
const TESTING_UNLOCK_KEY := "testing_unlock_enabled"
# Compatibility aliases (production paths); active path is dynamic via is_qa_profile().
const SAVE_PATH := PROD_SAVE_PATH
const BACKUP_PATH := PROD_BACKUP_PATH
const SCHEMA_VERSION := 5
const CRASH_MIGRATION_V3_KEY := "crash_story_migrated_v3"
const CRASH_SITE_MIGRATION_V4_KEY := "crash_site_migrated_v4"
const CRASH_SITE_MIGRATION_V5_KEY := "crash_site_migrated_v5"

var _qa_profile := false
var _qa_reset := false
var _qa_unlock_all := false
var _save_path := PROD_SAVE_PATH
var _backup_path := PROD_BACKUP_PATH

func is_qa_profile() -> bool:
	return _qa_profile

## Full-unlock testing mode: only ever true for the isolated QA profile when
## launched with --qa-unlock-all. Production progression is never affected.
func is_qa_unlock_all() -> bool:
	return _qa_profile and _qa_unlock_all

## Centralized testing-mode check consulted by every level/mission access
## gate (map landmarks, region/session/node unlocks, hub Play readiness,
## Play gate). Active when ANY of these hold:
##  - QA full unlock (CLI --qa-unlock-all / testing_build feature / Settings flag)
##  - launched by pressing Play in the editor (F5/F6): the editor passes
##    --remote-debug (separate-window runs) or embeds the game in its own
##    process (--editor present in cmdline). NOTE: OS.has_feature("editor")
##    is true for ANY run of the editor binary (incl. CLI test suites), so
##    it must NOT be used as the discriminator.
##  - env var FIGULEXORA_TEST_UNLOCK=1 (automated verification)
## Never true in production exports. Read-only: gates open, but completion
## state/progress records stay truthful (nothing is seeded by this check).
func is_testing_unlock_active() -> bool:
	if is_qa_unlock_all():
		return true
	if OS.get_environment("FIGULEXORA_TEST_UNLOCK") == "0":
		return false
	var engine_args := OS.get_cmdline_args()
	if engine_args.has("--remote-debug") or engine_args.has("--editor"):
		return true
	# Editor Play (F5 embedded window / F6 current scene): the editor binary
	# reports the "editor" feature, while CLI test-suite runs pass a
	# res://tools/*.tscn scene argument. A project-local marker file
	# (testing_mode.enabled, inert in exports where "editor" is absent)
	# turns testing unlock on for editor launches of game scenes.
	if OS.has_feature("editor"):
		var scene_arg := ""
		for a in engine_args:
			if a.ends_with(".tscn"):
				scene_arg = a
				break
		var is_cli_suite := scene_arg.begins_with("res://tools/")
		if not is_cli_suite:
			if scene_arg == "":
				return true
			if FileAccess.file_exists("res://testing_mode.enabled"):
				return true
	return OS.get_environment("FIGULEXORA_TEST_UNLOCK") == "1"

func save_file_path() -> String:
	return _save_path

func resolved_save_path() -> String:
	return ProjectSettings.globalize_path(_save_path)

## In-game TESTING MODE switch state: true while the QA full-unlock profile
## is active (args/feature/flag), or while the persisted Settings toggle is
## on and waiting for the next launch to take effect.
func testing_unlock_enabled() -> bool:
	if is_qa_unlock_all():
		return true
	if _qa_profile:
		return false
	var peek := ConfigFile.new()
	if peek.load(PROD_SAVE_PATH) == OK:
		return bool(peek.get_value(META, TESTING_UNLOCK_KEY, false))
	return false

## Persists the Settings TESTING MODE toggle into the production profile
## meta. Takes effect on the NEXT launch (boot peek switches to the QA
## profile + unlock seed); the active session's profile is not swapped
## mid-run. Production progress data is otherwise untouched.
func set_testing_unlock_enabled(on: bool) -> void:
	if not _qa_profile:
		_cfg.set_value(META, TESTING_UNLOCK_KEY, on)
		_flush()
		return
	var peek := ConfigFile.new()
	if peek.load(PROD_SAVE_PATH) != OK:
		peek = ConfigFile.new()
		peek.set_value(META, "schema", SCHEMA_VERSION)
	peek.set_value(META, TESTING_UNLOCK_KEY, on)
	peek.save(PROD_SAVE_PATH)


## Testing-mode full unlock (QA profile only; no-op otherwise). Idempotent:
## marks intro/Crash Site seen, passes every session LEARN/EXPLORE gate,
## clears all 95 levels through the real complete_level() (points/badges
## evaluated by the game), and awards every catalog badge. Called deferred
## at boot when launched with --qa-fresh-profile --qa-unlock-all, from ANY
## entry scene (Splash/main scene included), and by the test-mode launcher.
func seed_qa_unlock_all() -> void:
	if not _qa_profile:
		return
	if not has_profile() or player_name() == "":
		set_identity("Tester", "aivan", "solo")
	set_intro_seen(true)
	set_crash_site_seen(true)
	set_crash_story_seen(true)
	set_intro_lesson_page(0)
	set_story_complete(false)
	for sess in Content.sessions():
		var sid := str(sess.get("id", ""))
		mark_learned(sid)
		mark_explored(sid)
	for fig in ["simile", "metaphor", "personification"]:
		for q in Content.questions(fig):
			complete_level(q, true, 1.0)
	for q in Content.mastery_questions():
		complete_level(q, true, 1.0)
	for b in GameData.badges():
		award_badge(str(b.get("id", "")))
	flush()

const META := "meta"
const PROGRESS := "progress"
const SETTINGS := "settings"
const PROFILE := "profile"
const GROUP := "group"
const LEVELS := "levels"
const SESSIONS := "sessions"
const BADGES := "badges"
const TRANSITIONS := "transitions"

const DEFAULT_PROGRESS := {
	"points": 0, "correct": 0, "wrong": 0, "answered": 0,
	"streak": 0, "best_streak": 0,
	"session_hearts": 3,
}
const DEFAULT_SETTINGS := {
	"sfx_on": true, "music_on": true, "muted": false,
	"master_vol": 1.0, "sfx_vol": 0.8, "music_vol": 0.55,
	"fullscreen": false,
	"font_step": 1,          # 0=small 1=normal 2=large
	"hot_style": "default",  # default | colored
	"rank": "Safe",          # cosmetic ONLY — no effect on gameplay
	"push_on": false,        # PDF p2 Settings mockup; local UI state only (no external push API)
}
const DEFAULT_PROFILE := {
	"name": "Explorer", "survivor": "aivan", "mode": "solo",
	"story_complete": false, "intro_seen": false, "crash_story_seen": false,
	# crash_site_seen: the NEW Crash Site experience (CHAPTER 1 — story + SIMILE
	# lesson + completion) completed by the player. Distinct from crash_story_seen
	# so legacy saves that saw the old 10-second text panel do NOT bypass the full
	# Crash Site experience (client spec 2026-11-19).
	"crash_site_seen": false,
	"intro_lesson_page": 0, "has_profile": false,
}

var _cfg := ConfigFile.new()

func _ready() -> void:
	_configure_profile()
	_load()
	if is_qa_unlock_all():
		# Deferred so Content (autoload #3) has loaded its questions first.
		call_deferred("seed_qa_unlock_all")

func _configure_profile() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var all_args: PackedStringArray = OS.get_cmdline_args()
	_qa_profile = args.has(QA_PROFILE_ARG) or all_args.has(QA_PROFILE_ARG)
	_qa_reset = args.has(QA_RESET_ARG) or all_args.has(QA_RESET_ARG)
	_qa_unlock_all = args.has(QA_UNLOCK_ALL_ARG) or all_args.has(QA_UNLOCK_ALL_ARG)
	# Dedicated testing/presentation builds (export preset features
	# "testing_build" / "presentation_build"): boot straight into the
	# isolated QA profile with full unlock, no CLI args needed. Production
	# exports never carry these features.
	if OS.has_feature("testing_build") or OS.has_feature("presentation_build"):
		_qa_profile = true
		_qa_unlock_all = true
	# In-game Settings toggle (persisted in the production profile meta):
	# works in EVERY build/editor launch with no arguments at all. Peeking
	# the prod file here decides the active profile before _load().
	if not _qa_profile:
		var peek := ConfigFile.new()
		if peek.load(PROD_SAVE_PATH) == OK and bool(peek.get_value(META, TESTING_UNLOCK_KEY, false)):
			_qa_profile = true
			_qa_unlock_all = true
	if _qa_profile:
		_save_path = QA_SAVE_PATH
		_backup_path = QA_BACKUP_PATH
	else:
		_save_path = PROD_SAVE_PATH
		_backup_path = PROD_BACKUP_PATH
		_qa_reset = false # never reset production via QA flag

func _load() -> void:
	if _qa_profile and _qa_reset:
		_cfg = ConfigFile.new()
		_set_defaults()
		_cfg.set_value(META, "schema", SCHEMA_VERSION)
		_flush()
		return
	var err := _cfg.load(_save_path)
	if err != OK:
		_set_defaults()
		_cfg.set_value(META, "schema", SCHEMA_VERSION)
		_flush()
		return
	var schema := int(_cfg.get_value(META, "schema", 1))
	var changed := false
	if schema < SCHEMA_VERSION:
		# Keep the original file once so an upgrade can never lose a profile.
		if not FileAccess.file_exists(_backup_path) and FileAccess.file_exists(_save_path):
			DirAccess.copy_absolute(
				ProjectSettings.globalize_path(_save_path),
				ProjectSettings.globalize_path(_backup_path))
		changed = _migrate_to_latest(schema) or changed
		_cfg.set_value(META, "schema", SCHEMA_VERSION)
		changed = true
	_ensure_defaults()
	if changed:
		_flush()

func _set_defaults() -> void:
	for key in DEFAULT_PROGRESS:
		_cfg.set_value(PROGRESS, key, DEFAULT_PROGRESS[key])
	for key in DEFAULT_SETTINGS:
		_cfg.set_value(SETTINGS, key, DEFAULT_SETTINGS[key])
	for key in DEFAULT_PROFILE:
		_cfg.set_value(PROFILE, key, DEFAULT_PROFILE[key])
	_cfg.set_value(GROUP, "players", [])
	_cfg.set_value(GROUP, "active", 0)

func _ensure_defaults() -> void:
	for key in DEFAULT_PROGRESS:
		if not _cfg.has_section_key(PROGRESS, key):
			_cfg.set_value(PROGRESS, key, DEFAULT_PROGRESS[key])
	for key in DEFAULT_SETTINGS:
		if not _cfg.has_section_key(SETTINGS, key):
			_cfg.set_value(SETTINGS, key, DEFAULT_SETTINGS[key])
	for key in DEFAULT_PROFILE:
		if not _cfg.has_section_key(PROFILE, key):
			# Keep intro lessons and Crash Site story as separate states.
			# Missing crash_story_seen must NOT be inferred from intro_seen (lesson completion
			# does not complete the Plane Crash story). Default false ensures a first-time
			# CRASH SITE tap shows the story before Jungle Mission (client flow).
			if key == "has_profile":
				var n := String(_cfg.get_value(PROFILE, "name", ""))
				var derived := n != "" and (n != "Explorer" or bool(_cfg.get_value(PROFILE, "intro_seen", false)))
				_cfg.set_value(PROFILE, key, derived)
			else:
				_cfg.set_value(PROFILE, key, DEFAULT_PROFILE[key])

func _migrate_to_latest(from_schema: int) -> bool:
	var changed := false
	# v3: controlled recovery for legacy saves where crash_story_seen may have been
	# incorrectly persisted by an old intro->crash migration. Do NOT blindly reset all
	# returning players. Preserve crash_story_seen=true when there is evidence of mission
	# gameplay progress (legitimate access past Crash Site gate). If crash_story_seen is
	# true but there is no gameplay progress and intro_seen is true, clear it so the
	# player can see the required Plane Crash modal once (ambiguous legacy case; documented).
	if from_schema < 3 and not bool(_cfg.get_value(META, CRASH_MIGRATION_V3_KEY, false)):
		if bool(_cfg.get_value(PROFILE, "crash_story_seen", false)) \
			and bool(_cfg.get_value(PROFILE, "intro_seen", false)) \
			and not _has_any_gameplay_progress():
			_cfg.set_value(PROFILE, "crash_story_seen", false)
			_cfg.set_value(META, CRASH_MIGRATION_V3_KEY, true)
			_cfg.set_value(META, "crash_story_v3_action", "cleared_no_progress")
			changed = true
		else:
			_cfg.set_value(META, CRASH_MIGRATION_V3_KEY, true)
			_cfg.set_value(META, "crash_story_v3_action", "preserved")
			changed = true
	# v4: the Crash Site is now the full CHAPTER 1 experience (cinematic story +
	# SIMILE lesson + completion). crash_site_seen is its completion flag,
	# independent of the legacy crash_story_seen (old 10-second text panel),
	# so an old save flag CANNOT bypass the required first-time experience.
	# The flag is NEVER granted by migration: Chapter 1 is mandatory for every
	# player who has not completed it (client spec 2026-11-19).
	if from_schema < 4 and not bool(_cfg.get_value(META, CRASH_SITE_MIGRATION_V4_KEY, false)):
		_cfg.set_value(META, CRASH_SITE_MIGRATION_V4_KEY, true)
		_cfg.set_value(META, "crash_site_v4_action", "crash_site_required")
		changed = true
	# v5: revoke the erroneous v4 grandfathering (auto-granted crash_site_seen to
	# any save with gameplay progress, which let existing players reach Jungle
	# Mission without ever experiencing Chapter 1 — the client's actual bug).
	# Only auto-grandfathered saves are reset; saves that legitimately completed
	# Chapter 1 (never stamped preserved_has_progress) keep crash_site_seen=true.
	if from_schema < 5 and not bool(_cfg.get_value(META, CRASH_SITE_MIGRATION_V5_KEY, false)):
		if String(_cfg.get_value(META, "crash_site_v4_action", "")) == "preserved_has_progress":
			_cfg.set_value(PROFILE, "crash_site_seen", false)
			_cfg.set_value(META, "crash_site_v5_action", "revoked_grandfathered")
			changed = true
		else:
			_cfg.set_value(META, "crash_site_v5_action", "preserved")
			changed = true
		_cfg.set_value(META, CRASH_SITE_MIGRATION_V5_KEY, true)
	return changed

func _has_any_gameplay_progress() -> bool:
	# Raw-config check (safe during load; does not depend on Content autoload).
	if int(_cfg.get_value(PROGRESS, "answered", 0)) > 0: return true
	if int(_cfg.get_value(PROGRESS, "correct", 0)) > 0: return true
	if int(_cfg.get_value(PROGRESS, "wrong", 0)) > 0: return true
	if int(_cfg.get_value(PROGRESS, "points", 0)) > 0: return true
	# Levels: any attempt/clear/wrong mark indicates play.
	if _cfg.has_section(LEVELS):
		for key in _cfg.get_section_keys(LEVELS):
			var st: Variant = _cfg.get_value(LEVELS, key, {})
			if st is Dictionary:
				if bool(st.get("cleared", false)): return true
				if int(st.get("attempts", 0)) > 0: return true
				if int(st.get("wrong", 0)) > 0: return true
	# Sessions: any learning/explore/simulate/ending progress.
	if _cfg.has_section(SESSIONS):
		for key in _cfg.get_section_keys(SESSIONS):
			var st: Variant = _cfg.get_value(SESSIONS, key, {})
			if st is Dictionary:
				if bool(st.get("learn", false)): return true
				if bool(st.get("explore", false)): return true
				if bool(st.get("simulate", false)): return true
				if bool(st.get("ending_seen", false)): return true
				if int(st.get("practice_stars", 0)) > 0: return true
	# Badges earned can indicate progress (but be conservative: if badges exist, keep state).
	if _cfg.has_section(BADGES):
		for key in _cfg.get_section_keys(BADGES):
			if bool(_cfg.get_value(BADGES, key, false)): return true
	# Group players with any recorded activity.
	var raw = _cfg.get_value(GROUP, "players", [])
	if raw is Array:
		for p in raw:
			if p is Dictionary:
				if int(p.get("answered", 0)) > 0: return true
				if int(p.get("points", 0)) > 0: return true
				if int(p.get("correct", 0)) > 0: return true
				var earned: Variant = p.get("earned", [])
				if earned is Array and not earned.is_empty(): return true
	return false

func flush() -> void:
	## Public save barrier (atomic write). Safe to call after critical updates.
	_flush()

func _flush() -> void:
	var tmp := _save_path + ".tmp"
	var err := _cfg.save(tmp)
	if err != OK:
		push_warning("SaveService: save(tmp) failed: %s" % err)
		return
	var res := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(tmp),
		ProjectSettings.globalize_path(_save_path))
	if res != OK:
		push_warning("SaveService: rename(tmp) failed: %s" % res)

## ---------------------------------------------------------------- progress
func get_value(key: String) -> Variant:
	return _cfg.get_value(PROGRESS, key, DEFAULT_PROGRESS.get(key))

func points() -> int: return int(get_value("points"))
func correct() -> int: return int(get_value("correct"))
func wrong() -> int: return int(get_value("wrong"))
func answered() -> int: return int(get_value("answered"))
func session_hearts() -> int: return int(get_value("session_hearts"))

func set_session_hearts(value: int) -> void:
	_cfg.set_value(PROGRESS, "session_hearts", clampi(value, 0, 99))
	_flush()

func progress_summary() -> Dictionary:
	var out := {}
	for key in DEFAULT_PROGRESS:
		out[key] = get_value(key)
	return out

func active_points() -> int:
	if mode() == "group":
		var players := group_players()
		var idx := active_player_index()
		if idx < players.size():
			return int(players[idx].get("points", 0))
		return 0
	return points()

func record_answer(is_correct: bool, award: int = 10) -> Dictionary:
	## Raw counter update (kept for compatibility). complete_level() below is the
	## gameplay path and guarantees rewards are never duplicated.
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

## ---------------------------------------------------------------- levels
func level_state(qid: String) -> Dictionary:
	var raw: Variant = _cfg.get_value(LEVELS, qid, {})
	if raw is Dictionary:
		return raw
	return {}

func is_cleared(qid: String) -> bool:
	return bool(level_state(qid).get("cleared", false))

func level_attempts(qid: String) -> int:
	return int(level_state(qid).get("attempts", 0))

func level_was_first_try(qid: String) -> bool:
	return bool(level_state(qid).get("first_try", false))

func level_stars(qid: String) -> int:
	return int(level_state(qid).get("stars", 0))

func mark_wrong(qid: String) -> void:
	var st := level_state(qid)
	st["attempts"] = int(st.get("attempts", 0)) + 1
	st["wrong"] = int(st.get("wrong", 0)) + 1
	st["cleared"] = bool(st.get("cleared", false))
	st["first_try"] = false
	_cfg.set_value(LEVELS, qid, st)
	record_answer(false, 0)
	_flush()

func mark_timeout(qid: String) -> void:
	var st := level_state(qid)
	st["attempts"] = int(st.get("attempts", 0)) + 1
	st["wrong"] = int(st.get("wrong", 0)) + 1
	st["first_try"] = false
	st["cleared"] = bool(st.get("cleared", false))
	_cfg.set_value(LEVELS, qid, st)
	record_answer(false, 0)
	_flush()

## Complete a level. Returns {awarded:int, first_clear:bool, first_try:bool, points:int}
func complete_level(q: Dictionary, first_try: bool, elapsed: float = 0.0) -> Dictionary:
	var qid := String(q.get("question_id", ""))
	if qid.is_empty():
		return {"awarded": 0, "first_clear": false, "first_try": first_try, "points": active_points()}
	var st := level_state(qid)
	var was_cleared := bool(st.get("cleared", false))
	# progress itself is shared, but each named player may earn a question once.
	var clean_first := first_try and int(st.get("wrong", 0)) == 0
	if mode() == "group":
		# The per-player `earned[]` list below is the duplicate guard; another
		# player answering an already-cleared question still earns its points.
		pass
	else:
		clean_first = clean_first and not was_cleared
	var award := 0
	var first_clear := not was_cleared
	var earned_value := int(q.get("points", 10))
	if clean_first:
		if mode() == "group":
			var players := group_players()
			var idx := active_player_index()
			if idx < players.size():
				var p: Dictionary = players[idx]
				var earned: Array = p.get("earned", [])
				if not earned.has(qid):
					award = earned_value
					earned.append(qid)
					p["earned"] = earned
					players[idx] = p
					_cfg.set_value(GROUP, "players", players)
					record_answer(true, award)
				else:
					record_answer(true, 0)
		elif not was_cleared:
			award = earned_value
			record_answer(true, award)
		else:
			record_answer(true, 0)
	else:
		record_answer(true, 0)
	st["attempts"] = int(st.get("attempts", 0)) + 1
	st["cleared"] = true
	st["first_try"] = bool(st.get("first_try", false)) or clean_first
	st["stars"] = maxi(int(st.get("stars", 0)), (5 if clean_first else 3))
	if elapsed > 0.0:
		var best := float(st.get("best_time", 0.0))
		if best <= 0.0 or elapsed < best:
			st["best_time"] = elapsed
	_cfg.set_value(LEVELS, qid, st)
	_evaluate_badges()
	_flush()
	return {
		"awarded": award,
		"first_clear": first_clear,
		"first_try": clean_first,
		"points": active_points(),
	}

func figure_cleared_count(figure: String) -> int:
	var n := 0
	if figure == "mastery":
		for q in Content.mastery_questions():
			if is_cleared(String(q.get("question_id", ""))):
				n += 1
		return n
	for q in Content.questions(figure):
		if is_cleared(String(q.get("question_id", ""))):
			n += 1
	return n

func first_try_clear_count() -> int:
	var n := 0
	for q in Content.all_questions():
		var qid := String(q.get("question_id", ""))
		var st := level_state(qid)
		if bool(st.get("cleared", false)) and bool(st.get("first_try", false)):
			n += 1
	# Levels are shared across solo/group; first_try is sticky, so this counts
	# distinct questions cleared on a first try (no replay farming).
	return n

func figure_total(figure: String) -> int:
	return Content.mastery_questions().size() if figure == "mastery" else Content.questions(figure).size()

func level_unlocked(figure: String, level: int) -> bool:
	if is_testing_unlock_active():
		return true
	if level <= 1:
		return true
	var prev: Dictionary = Content.question(figure, level - 1)
	if prev.is_empty():
		return false
	return is_cleared(String(prev.get("question_id", "")))

func next_level(figure: String) -> int:
	var total := figure_total(figure)
	for lvl in range(1, total + 1):
		if not is_cleared(String(Content.question(figure, lvl).get("question_id", ""))):
			return lvl
	return total

## ---------------------------------------------------------------- sessions
func mark_learned(sid: String) -> void:
	var st := session_state(sid)
	st["learn"] = true
	_cfg.set_value(SESSIONS, sid, st)
	_flush()

func mark_explored(sid: String) -> void:
	var st := session_state(sid)
	st["explore"] = true
	_cfg.set_value(SESSIONS, sid, st)
	_flush()

func session_state(sid: String) -> Dictionary:
	var raw: Variant = _cfg.get_value(SESSIONS, sid, {})
	if raw is Dictionary:
		return raw
	return {}

func session_learned(sid: String) -> bool:
	return bool(session_state(sid).get("learn", false))

func session_explored(sid: String) -> bool:
	return bool(session_state(sid).get("explore", false))

func session_simulated(sid: String) -> bool:
	return bool(session_state(sid).get("simulate", false))

func mark_simulated(sid: String) -> void:
	var st := session_state(sid)
	st["simulate"] = true
	_cfg.set_value(SESSIONS, sid, st)
	_flush()

## Session-complete interstitial is shown exactly once (including after restart).
func ending_seen(sid: String) -> bool:
	return bool(session_state(sid).get("ending_seen", false))

func mark_ending_seen(sid: String) -> void:
	var st := session_state(sid)
	st["ending_seen"] = true
	_cfg.set_value(SESSIONS, sid, st)
	_flush()

## Correct answers across solo + all group players (badge condition).
func total_correct() -> int:
	var n := correct()
	for p in group_players():
		n += int(p.get("correct", 0))
	return n

func practice_stars(sid: String) -> int:
	return int(session_state(sid).get("practice_stars", 0))

func set_practice_stars(sid: String, stars: int) -> void:
	var st := session_state(sid)
	st["practice_stars"] = maxi(int(st.get("practice_stars", 0)), clampi(stars, 0, 5))
	_cfg.set_value(SESSIONS, sid, st)
	_flush()

func session_cleared_count(sess: Dictionary) -> int:
	var n := 0
	for q in Content.session_questions(sess):
		if is_cleared(String(q.get("question_id", ""))):
			n += 1
	return n

func session_complete(sess: Dictionary) -> bool:
	var qs: Array = Content.session_questions(sess)
	if qs.is_empty():
		return false
	return session_cleared_count(sess) >= qs.size()

## ---------------------------------------------------------------- profile
func mode() -> String:
	return String(_cfg.get_value(PROFILE, "mode", "solo"))

func player_name() -> String:
	return String(_cfg.get_value(PROFILE, "name", "Explorer"))

func survivor() -> String:
	return String(_cfg.get_value(PROFILE, "survivor", "aivan"))

## Persists only the chosen survivor id (leaving name/mode/has_profile alone).
func set_survivor(id: String) -> void:
	_cfg.set_value(PROFILE, "survivor", id)
	_flush()

func story_complete() -> bool:
	return bool(_cfg.get_value(PROFILE, "story_complete", false))

func intro_seen() -> bool:
	return bool(_cfg.get_value(PROFILE, "intro_seen", false))

func set_intro_seen(v: bool) -> void:
	_cfg.set_value(PROFILE, "intro_seen", v)
	_flush()

func intro_lesson_page() -> int:
	return int(_cfg.get_value(PROFILE, "intro_lesson_page", 0))

func set_intro_lesson_page(page: int) -> void:
	_cfg.set_value(PROFILE, "intro_lesson_page", maxi(0, page))
	_flush()

func crash_story_seen() -> bool:
	return bool(_cfg.get_value(PROFILE, "crash_story_seen", false))

func set_crash_story_seen(v: bool) -> void:
	_cfg.set_value(PROFILE, "crash_story_seen", v)
	_flush()

func crash_site_seen() -> bool:
	return bool(_cfg.get_value(PROFILE, "crash_site_seen", false))

func set_crash_site_seen(v: bool) -> void:
	_cfg.set_value(PROFILE, "crash_site_seen", v)
	_flush()

func has_profile() -> bool:
	if bool(_cfg.get_value(PROFILE, "has_profile", false)):
		return true
	var n := String(_cfg.get_value(PROFILE, "name", ""))
	return n != "" and n != "Explorer"

func set_identity(player_name_v: String, survivor_id: String, play_mode: String) -> void:
	_cfg.set_value(PROFILE, "name", player_name_v.substr(0, 24))
	_cfg.set_value(PROFILE, "survivor", survivor_id)
	_cfg.set_value(PROFILE, "mode", play_mode)
	if player_name_v.strip_edges() != "" and player_name_v.strip_edges() != "Explorer":
		_cfg.set_value(PROFILE, "has_profile", true)
	_flush()

func set_story_complete(v: bool) -> void:
	_cfg.set_value(PROFILE, "story_complete", v)
	_flush()

## ---------------------------------------------------------------- group
func group_players() -> Array:
	var raw = _cfg.get_value(GROUP, "players", [])
	return raw if raw is Array else []

func set_group_players(players: Array) -> void:
	var clean: Array = []
	for p in players:
		var earned: Variant = p.get("earned", [])
		clean.append({
			"name": String(p.get("name", "Player")).substr(0, 24),
			"survivor": String(p.get("survivor", "aivan")),
			"points": int(p.get("points", 0)),
			"correct": int(p.get("correct", 0)),
			"wrong": int(p.get("wrong", 0)),
			"answered": int(p.get("answered", 0)),
			"earned": earned if earned is Array else [],
		})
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
	return clampi(idx, 0, players.size() - 1)

func advance_active_player() -> void:
	var players := group_players()
	if players.is_empty():
		return
	var next := (active_player_index() + 1) % players.size()
	_cfg.set_value(GROUP, "active", next)
	_flush()

func set_active_player(idx: int) -> void:
	_cfg.set_value(GROUP, "active", clampi(idx, 0, maxi(0, group_players().size() - 1)))
	_flush()

func group_leaderboard() -> Array:
	var players := group_players()
	var sorted := players.duplicate(true)
	sorted.sort_custom(func(a, b): return int(a.get("points", 0)) > int(b.get("points", 0)))
	return sorted

func active_player_name() -> String:
	if mode() != "group":
		return player_name()
	var players := group_players()
	var idx := active_player_index()
	if idx < players.size():
		return String(players[idx].get("name", "Player %d" % (idx + 1)))
	return "Player"

## ---------------------------------------------------------------- badges
func badge_earned(id: String) -> bool:
	return bool(_cfg.get_value(BADGES, id, false))

func award_badge(id: String) -> bool:
	if badge_earned(id):
		return false
	_cfg.set_value(BADGES, id, true)
	_flush()
	return true

func _evaluate_badges() -> void:
	if figure_cleared_count("simile") >= 30:
		_cfg.set_value(BADGES, "badge_jungle", true)
	if figure_cleared_count("metaphor") >= 30:
		_cfg.set_value(BADGES, "badge_river", true)
	if first_try_clear_count() >= 15:
		_cfg.set_value(BADGES, "badge_rookie", true)
	if figure_cleared_count("simile") >= 30 \
		and figure_cleared_count("metaphor") >= 30 \
		and figure_cleared_count("personification") >= 30:
		_cfg.set_value(BADGES, "badge_mapmaster", true)
	if figure_cleared_count("mastery") >= 5:
		_cfg.set_value(BADGES, "badge_homehero", true)

## ---------------------------------------------------------------- settings
func setting(key: String) -> Variant:
	return _cfg.get_value(SETTINGS, key, DEFAULT_SETTINGS.get(key))

func set_setting(key: String, value: Variant) -> void:
	_cfg.set_value(SETTINGS, key, value)
	_flush()

func sfx_on() -> bool: return bool(setting("sfx_on"))
func music_on() -> bool: return bool(setting("music_on"))
func muted() -> bool: return bool(setting("muted"))
func fullscreen() -> bool: return bool(setting("fullscreen"))
func master_volume() -> float: return float(setting("master_vol"))
func sfx_volume() -> float: return float(setting("sfx_vol"))
func music_volume() -> float: return float(setting("music_vol"))
func font_step() -> int: return int(setting("font_step"))
func hot_style() -> String: return String(setting("hot_style"))
func rank() -> String: return String(setting("rank"))
func push_on() -> bool: return bool(setting("push_on"))

func apply_audio_settings() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	var music_bus := AudioServer.get_bus_index("Music")
	var sfx_bus := AudioServer.get_bus_index("SFX")
	var ambience_bus := AudioServer.get_bus_index("Ambience")
	if master_bus >= 0:
		AudioServer.set_bus_mute(master_bus, muted())
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(clampf(master_volume(), 0.0, 1.0) + 0.0001))
	if music_bus >= 0:
		AudioServer.set_bus_mute(music_bus, not music_on())
		AudioServer.set_bus_volume_db(music_bus, linear_to_db(clampf(music_volume(), 0.0, 1.0) + 0.0001))
	if sfx_bus >= 0:
		AudioServer.set_bus_mute(sfx_bus, not sfx_on())
		AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(clampf(sfx_volume(), 0.0, 1.0) + 0.0001))
	if ambience_bus >= 0:
		AudioServer.set_bus_mute(ambience_bus, not music_on())
		AudioServer.set_bus_volume_db(ambience_bus, linear_to_db(clampf(music_volume(), 0.0, 1.0) + 0.0001) - 4.0)

## Applies the persisted display mode. Headless QA runs leave the window alone.
func apply_window_settings() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.window_get_mode()
	var is_full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if fullscreen() == is_full:
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen() else DisplayServer.WINDOW_MODE_WINDOWED)

## Restores every preference to its default without touching profile or progress.
func reset_settings() -> void:
	for key in DEFAULT_SETTINGS:
		_cfg.set_value(SETTINGS, key, DEFAULT_SETTINGS[key])
	_flush()

## ---------------------------------------------------------------- transitions (explicit, persistent)
func transition_acknowledged(tid: String) -> bool:
	return bool(_cfg.get_value(TRANSITIONS, tid, false))

func acknowledge_transition(tid: String) -> void:
	_cfg.set_value(TRANSITIONS, tid, true)
	_flush()

func clear_transition_ack(tid: String) -> void:
	if _cfg.has_section_key(TRANSITIONS, tid):
		_cfg.erase_section_key(TRANSITIONS, tid)
		_flush()

## ---------------------------------------------------------------- testing
func reset_for_testing() -> void:
	_set_defaults()
	_cfg.set_value(META, "schema", SCHEMA_VERSION)
	for section in [LEVELS, SESSIONS, BADGES, GROUP, TRANSITIONS]:
		if _cfg.has_section(section):
			_cfg.erase_section(section)
	_cfg.set_value(GROUP, "players", [])
	_cfg.set_value(GROUP, "active", 0)
	_flush()

## Centralized GLOBAL game reset (player-facing). Writes fresh-install
## defaults to the active save file (profile + progress + levels + sessions
## + badges + group + transitions) and flushes atomically. Settings are
## ALSO restored to defaults (including rank), because a fresh install has
## no prior preferences — this differs from reset_settings(), which keeps
## progress, and reset_progress_keep_identity(), which keeps identity,
## group players, transitions and rank. Content/questions/config on disk
## are never touched; this only rewrites the single player save cfg.
## Callers must navigate away (see Settings RESET GAME) so no in-memory
## screen keeps showing stale progress after the wipe.
func reset_entire_game() -> void:
	_cfg = ConfigFile.new()
	_set_defaults()
	_cfg.set_value(META, "schema", SCHEMA_VERSION)
	_cfg.set_value(GROUP, "players", [])
	_cfg.set_value(GROUP, "active", 0)
	_flush()

## True ONLY when the active save is indistinguishable from a fresh
## install: default profile (no identity, no story flags), zeroed
## progress, no levels/sessions/badges/group/transitions records.
func is_fresh() -> bool:
	if not _has_any_gameplay_progress():
		if not bool(_cfg.get_value(PROFILE, "has_profile", false)):
			if not bool(_cfg.get_value(PROFILE, "intro_seen", false)) \
				and not bool(_cfg.get_value(PROFILE, "crash_story_seen", false)) \
				and not bool(_cfg.get_value(PROFILE, "crash_site_seen", false)) \
				and not bool(_cfg.get_value(PROFILE, "story_complete", false)):
				if int(_cfg.get_value(PROFILE, "intro_lesson_page", 0)) == 0:
					return true
	return false

func reset_progress_keep_identity() -> void:
	for key in DEFAULT_PROGRESS:
		_cfg.set_value(PROGRESS, key, DEFAULT_PROGRESS[key])
	for section in [LEVELS, SESSIONS, BADGES]:
		if _cfg.has_section(section):
			_cfg.erase_section(section)
	_flush()
