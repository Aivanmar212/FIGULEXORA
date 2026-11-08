extends Node
## Navigation/mission/crash-story flow validator (corrected client flow).
## Run: --headless --path D:\FIGURIXORA res://tools/nav_flow_test.tscn -- --nav-flow-test

var _failures := 0
var _checks := 0

func _ready() -> void:
	if OS.get_cmdline_user_args().find("--nav-flow-test") == -1:
		set_process(false)
		return
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "NavFlowTestAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	await _run()

func _check(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("NAV FLOW PASS: ", label)
	else:
		_failures += 1
		print("NAV FLOW FAIL: ", label)

func _goto(path: String, settle: float = 0.45) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
	await get_tree().create_timer(settle).timeout

func _press_text(root: Node, text: String) -> bool:
	if root == null: return false
	for c in root.find_children("*", "Button", true, false):
		var b := c as Button
		if b and b.text == text:
			b.emit_signal("pressed")
			return true
	return false

func _scene_name() -> String:
	return get_tree().current_scene.name if get_tree().current_scene else "none"

func _run() -> void:
	SaveService.reset_for_testing()
	Flow.clear_crash_intro()

	# 1. New player reaches map only after intro complete/skip context; map does not auto-open story.
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	await _goto("res://scenes/world_map/world_map.tscn")
	_check(_scene_name() == "WorldMapScreen", "1. Main Adventure Map loads after intro complete")
	await get_tree().create_timer(0.35).timeout
	_check(_scene_name() == "WorldMapScreen", "2. map does not automatically open Crash Site Story")

	# 3-6. Crash Site opens separate Plane Crash Story; leave before YES does not complete.
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn")
	var crash := get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	_check(crash != null, "3. Main Adventure Map has interactive Crash Site")
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "StoryScreen", "4. selecting Crash Site opens separate Plane Crash Story")
	await _goto("res://scenes/world_map/world_map.tscn")
	_check(not SaveService.crash_story_seen(), "5. leaving Crash Site Story before YES does not mark it completed")
	crash = get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "StoryScreen", "6. unfinished Crash Site Story reopens on re-select")

	# 7-10. YES marks crash_story_seen, preserves intro_seen, opens SIMILE mission map.
	_check(_press_text(get_tree().current_scene, "YES!"), "7. Crash Site Story has YES! action")
	await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "8. pressing YES opens SIMILE mission map (got %s)" % _scene_name())
	_check(Flow.figure == "simile", "9. YES targets SIMILE figure")
	_check(SaveService.crash_story_seen(), "10. YES sets crash_story_seen")
	_check(SaveService.intro_seen(), "11. YES preserves intro_seen independently")

	# 12. Re-entering Crash Site after completing story does not repeat unnecessarily.
	await _goto("res://scenes/world_map/world_map.tscn")
	crash = get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "12. completed Crash Site opens/resumes SIMILE map directly (no repeat)")

	# 13-15. Save-state distinction.
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(false)
	Flow.begin_crash_intro()
	await _goto("res://scenes/story/story.tscn")
	_press_text(get_tree().current_scene, "YES!")
	await get_tree().create_timer(0.45).timeout
	_check(SaveService.crash_story_seen() and SaveService.intro_seen(), "13. crash story sets crash_story_seen without changing intro_seen")
	_check(_scene_name() == "MissionMapScreen", "14. crash story completion opens mission map (not mini lessons)")

	# 15. Backward compat: intro_seen without crash_story_seen key should not force repeat of intro.
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "crash_story_seen")
	SaveService._ensure_defaults()
	_check(SaveService.crash_story_seen(), "15. back-compat: intro_seen without crash_story_seen key migrates safely")

	# 16+. Mission markers still open own maps; progress intact.
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	for fig in ["simile", "metaphor", "personification"]:
		for q in Content.questions(fig):
			SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
	SaveService._flush()
	_check(SaveService.figure_cleared_count("simile") == 30, "16. progress data remains intact (simile cleared)")
	for pair in [["Marker_simile","simile"], ["Marker_metaphor","metaphor"], ["Marker_personification","personification"]]:
		await _goto("res://scenes/world_map/world_map.tscn")
		var m := get_tree().current_scene.find_child(pair[0], true, false) as Button
		if m:
			m.emit_signal("pressed")
			await get_tree().create_timer(0.5).timeout
		_check(_scene_name() == "MissionMapScreen", "%s opens own mission map" % pair[0])
		_check(Flow.figure == pair[1], "%s targets %s" % [pair[0], pair[1]])

	# SIMILE completion still leads to METAPHOR.
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true)
	Flow.set_session(3); Flow.figure = "simile"
	var s3: Dictionary = Content.session(3)
	for q in Content.session_questions(s3):
		SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
	SaveService._flush()
	await _goto("res://scenes/session_end/session_end.tscn")
	var next := get_tree().current_scene.find_child("NextButton", true, false) as Button
	if next == null and get_tree().current_scene:
		next = get_tree().current_scene.find_child("ContinueButton", true, false) as Button
	_check(next != null, "SIMILE completion screen has next action")
	if next:
		next.emit_signal("pressed")
		await get_tree().create_timer(0.55).timeout
	var after := get_tree().current_scene
	_check(after != null and (after.name == "MissionMapScreen" or after.name == "SessionHubScreen"),
		"SIMILE completion leads to next destination (got %s)" % (after.name if after else "none"))
	if after and after.name == "MissionMapScreen":
		_check(Flow.figure == "metaphor", "SIMILE completion leads to METAPHOR mission map")

	print("NAV FLOW SUMMARY: %d checks, %d failed" % [_checks, _failures])
	get_tree().quit(0 if _failures == 0 else 1)
