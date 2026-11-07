extends Node
## Dev-only capture harness for M2. Activated via temporary autoload in dev sessions,
## inert otherwise (no --capture arg → set_process(false) and no file system writes).
## Captures the M2 screen set in order; writes PNGs to FIGULEXORA_PLANNING/PHASE3/screenshots/m2/.

const OUT := "res://FIGULEXORA_PLANNING/PHASE3/screenshots/m2"
var _targets: Array = [
	{"scene": "res://scenes/splash/splash.tscn", "out": "01_splash", "frames": 60},
	{"scene": "res://scenes/home/home.tscn", "out": "02_home", "frames": 60},
	{"scene": "res://scenes/settings/settings.tscn", "out": "03_settings", "frames": 60},
	{"scene": "res://scenes/survivor/survivor.tscn", "out": "04_survivor", "frames": 75},
	{"scene": "res://scenes/name/name.tscn", "out": "05_name", "frames": 60},
	{"scene": "res://scenes/story/story.tscn", "out": "06_story", "frames": 60},
	{"scene": "res://scenes/lessons/lessons.tscn", "out": "07_lessons", "frames": 60},
	{"scene": "res://scenes/world/world.tscn", "out": "08_world", "frames": 120},
	{"scene": "res://scenes/play/play.tscn", "out": "09_play", "frames": 60},
	{"scene": "res://scenes/how_to/how_to.tscn", "out": "10_how_to", "frames": 60},
	{"scene": "res://scenes/badges/badges.tscn", "out": "11_badges", "frames": 60},
	{"scene": "res://scenes/progress/progress.tscn", "out": "12_progress", "frames": 60},
	{"scene": "res://scenes/bag/bag.tscn", "out": "13_bag", "frames": 60},
]
var _queue: Array = []
var _current: Dictionary = {}
var _frames := 0

func _ready() -> void:
	# Dev-only capture tool; inert unless launched with -- --capture.
	if OS.get_cmdline_user_args().find("--capture") == -1:
		set_process(false)
		return
	DirAccess.make_dir_recursive_absolute(OUT)
	_queue = _targets.duplicate(true)
	_start_next()

func _start_next() -> void:
	if _queue.is_empty():
		print("SHOT RUNNER: done")
		get_tree().quit(0)
		return
	_current = _queue.pop_front()
	_frames = 0
	var packed: PackedScene = load(_current["scene"])
	get_tree().change_scene_to_packed.call_deferred(packed)

func _process(_delta: float) -> void:
	_frames += 1
	if _frames >= int(_current.get("frames", 60)):
		_capture()
		_start_next()

func _capture() -> void:
	var image := get_viewport().get_texture().get_image()
	if image == null:
		printerr("SHOT RUNNER: viewport image is null")
		get_tree().quit(2)
		return
	var path := OUT + "/" + String(_current["out"]) + ".png"
	var err := image.save_png(path)
	print("SHOT RUNNER: saved ", path, " err=", err)
