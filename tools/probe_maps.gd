extends Node
## One-off probe: confirms the RIVER (metaphor) and REPAIR (personification)
## mission maps keep their non-storybook presentation (all ten nodes, plain
## discs, no storybook faces/signs).
## Run: --headless --path . res://tools/probe_maps.tscn -- --probe-maps

var _failures := 0
var _checks := 0

func _ready() -> void:
	if OS.get_cmdline_user_args().find("--probe-maps") == -1:
		set_process(false)
		return
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	print("PROBE START")
	for figure in ["metaphor", "personification"]:
		_check_map(figure)
	print("MAP PROBE SUMMARY: %d checks, %d failed" % [_checks, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _check_map(figure: String) -> void:
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_site_seen(true)
	Flow.set_session(1)
	Flow.figure = figure
	var packed: PackedScene = load("res://scenes/mission_map/mission_map.tscn")
	var map := packed.instantiate()
	add_child(map)
	var ok := true
	var has_storybook := false
	for i in range(1, 11):
		var node := map.find_child("Node%d" % i, true, false)
		if node == null or node.disabled:
			ok = false
		if node != null:
			if node.get_node_or_null("Face") != null:
				has_storybook = true
			if node.get_node_or_null("Star") != null:
				has_storybook = true
			if node.get_node_or_null("Lock") != null:
				has_storybook = true
			if node.get_node_or_null("Glow") != null:
				has_storybook = true
	var start := map.find_child("StartSign", true, false) as Button
	var proceed := map.find_child("ProceedSign", true, false) as Button
	if figure == "metaphor":
		_check(ok, "metaphor map has ten enabled storybook nodes")
		_check(has_storybook, "metaphor storybook markers are present")
		_check(start != null, "metaphor map has a START sign")
		_check(proceed != null and proceed.text.contains("PERSONIFICATION"),
			"metaphor map ends with the PROCEED TO PERSONIFICATION sign")
	else:
		_check(ok and not has_storybook, "repair map keeps ten plain enabled discs")
		_check(start == null and proceed == null, "repair map stays on the classic layout")
	map.queue_free()

func _check(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("PROBE PASS: ", label)
	else:
		_failures += 1
		print("PROBE FAIL: ", label)
