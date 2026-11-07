extends Node
## Screenshot/flow-check runner for the PoC (dev-only tool).
## Usage: godot --path . res://tools/shot.tscn
## Captures: splash, home, world, play (idle + after tapping correct answer).
## Runs against the FIGULEXORA project only; never touches TAGORA_dev.

const OUT := "res://FIGULEXORA_PLANNING/PHASE2/screenshots"
var _targets: Array = [
	{"scene": "res://scenes/splash/splash.tscn", "out": "01_splash", "frames": 90},
	{"scene": "res://scenes/home/home.tscn", "out": "02_home", "frames": 90},
	{"scene": "res://scenes/world/world.tscn", "out": "03_world", "frames": 150},
	{"scene": "res://scenes/play/play.tscn", "out": "04_play_idle", "frames": 90},
]
var _queue: Array = []
var _current: Dictionary = {}
var _frames := 0
var _phase := "scene"
var _actions: Array = []

func _ready() -> void:
	# Dev-only capture tool; inert unless launched with -- --capture.
	if OS.get_cmdline_user_args().find("--capture") == -1:
		set_process(false)
		return
	DirAccess.make_dir_recursive_absolute(OUT)
	_queue = _targets.duplicate(true)
	# after idle play capture, exercise the answer flow
	_queue.append({"scene": "res://scenes/play/play.tscn", "out": "05_play_correct", "frames": 60, "tap": 0})

	_start_next()

func _start_next() -> void:
	if _queue.is_empty():
		print("SHOT RUNNER: done")
		get_tree().quit(0)
		return
	_current = _queue.pop_front()
	_frames = 0
	_phase = "scene"
	var packed: PackedScene = load(_current["scene"])
	get_tree().change_scene_to_packed.call_deferred(packed)

func _process(_delta: float) -> void:
	_frames += 1
	if _phase == "scene" and _frames >= int(_current.get("frames", 60)):
		_capture()
		if _current.has("tap"):
			_phase = "tap"
			_frames = 0
			var root := get_tree().current_scene
			if root and root.has_method("_on_answer"):
				root.call("_on_answer", int(_current["tap"]))
			print("SHOT RUNNER: tapped answer ", _current["tap"])
		else:
			_start_next()
	elif _phase == "tap" and _frames >= 45:
		_capture()
		_start_next()

func _capture() -> void:
	var image := get_viewport().get_texture().get_image()
	if image == null:
		printerr("SHOT RUNNER: viewport image is null (rendering unavailable?)")
		get_tree().quit(2)
		return
	var path := OUT + "/" + String(_current["out"]) + ".png"
	var err := image.save_png(path)
	print("SHOT RUNNER: saved ", path, " err=", err)
