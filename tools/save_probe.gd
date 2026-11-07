extends Node
## Dev-only: exercises SaveService and prints results to stdout.
## Run: godot --headless --path . res://tools/save_probe.tscn

func _ready() -> void:
	print("PROBE: before points=", SaveService.points())
	var s: Dictionary = SaveService.record_answer(true, 10)
	print("PROBE: after correct points=", SaveService.points(), " summary=", s)
	var s2: Dictionary = SaveService.record_answer(false, 0)
	print("PROBE: after wrong points=", SaveService.points(), " wrong=", SaveService.wrong(), " summary=", s2)
	SaveService.reset_for_testing()
	print("PROBE: reset points=", SaveService.points())
	get_tree().quit()
