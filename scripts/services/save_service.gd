extends Node
## Local save service for the FIGULEXORA prototype.
## Offline only: writes user://figulexora.cfg (ConfigFile).
## Never touches TAGORA saves. Backup-then-write for safety.

const SAVE_PATH := "user://figulexora.cfg"
const SECTION := "progress"

const DEFAULTS := {
	"points": 0,
	"correct": 0,
	"wrong": 0,
	"answered": 0,
	"best_streak": 0,
	"streak": 0,
	"figure": "simile",
	"level": 1,
}

var _cfg := ConfigFile.new()

func _ready() -> void:
	_load()

func _load() -> void:
	var err := _cfg.load(SAVE_PATH)
	if err != OK:
		for key in DEFAULTS:
			_cfg.set_value(SECTION, key, DEFAULTS[key])
		_flush()

func _flush() -> void:
	var tmp := SAVE_PATH + ".tmp"
	var err := _cfg.save(tmp)
	if err != OK:
		push_warning("SaveService: failed to write temp save: %s" % err)
		return
	DirAccess.rename_absolute(tmp, ProjectSettings.globalize_path(SAVE_PATH))

func get_value(key: String) -> Variant:
	return _cfg.get_value(SECTION, key, DEFAULTS.get(key))

func points() -> int:
	return int(get_value("points"))

func correct() -> int:
	return int(get_value("correct"))

func wrong() -> int:
	return int(get_value("wrong"))

func answered() -> int:
	return int(get_value("answered"))

func summary() -> Dictionary:
	var out := {}
	for key in DEFAULTS:
		out[key] = get_value(key)
	return out

## Records one PLAY attempt. correct=true awards `award` points.
## Unlimited retries by design; wrong answers never remove points.
func record_answer(is_correct: bool, award: int = 10) -> Dictionary:
	var answered_v := answered() + 1
	var correct_v := correct() + (1 if is_correct else 0)
	var wrong_v := wrong() + (0 if is_correct else 1)
	var points_v := points() + (award if is_correct else 0)
	var streak_v: int = (int(get_value("streak")) + 1) if is_correct else 0
	var best_v: int = maxi(int(get_value("best_streak")), streak_v)
	_cfg.set_value(SECTION, "answered", answered_v)
	_cfg.set_value(SECTION, "correct", correct_v)
	_cfg.set_value(SECTION, "wrong", wrong_v)
	_cfg.set_value(SECTION, "points", points_v)
	_cfg.set_value(SECTION, "streak", streak_v)
	_cfg.set_value(SECTION, "best_streak", best_v)
	_flush()
	return summary()

## Test helper: wipe the prototype save (never used by gameplay code).
func reset_for_testing() -> void:
	for key in DEFAULTS:
		_cfg.set_value(SECTION, key, DEFAULTS[key])
	_flush()
