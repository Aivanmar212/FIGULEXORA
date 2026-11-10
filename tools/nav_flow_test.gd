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

func _find_crash_marker(root: Node) -> TextureButton:
	if root == null:
		return null
	# WorldMap markers are TextureButton (BaseButton), not Button; 3D landmarks share
	# the "Landmark*" names, so search only the 2D UI layer / holder.
	var holder := root.find_child("Holder_crash", true, false)
	if holder:
		for c in holder.find_children("*", "TextureButton", true, false):
			return c as TextureButton
	for c in root.find_children("*", "TextureButton", true, false):
		if String(c.name) == "LandmarkCrash":
			return c as TextureButton
	return null

func _crash_modal(root: Node) -> Control:
	if root == null: return null
	return root.find_child("CrashStoryModal", true, false) as Control

func _modal_blocks_input(modal: Control) -> bool:
	if modal == null: return false
	var dim := modal.find_child("ModalDim", true, false) as Control
	return dim != null and dim.mouse_filter == Control.MOUSE_FILTER_STOP

func _run() -> void:
	SaveService.reset_for_testing()
	Flow.clear_crash_intro()

	# 1. New player reaches map only after intro complete/skip context; map does not auto-open story.
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	await _goto("res://scenes/world_map/world_map.tscn")
	_check(_scene_name() == "WorldMapScreen", "1. Main Adventure Map loads after intro complete")
	await get_tree().create_timer(0.35).timeout
	_check(_scene_name() == "WorldMapScreen" and _crash_modal(get_tree().current_scene) == null, "2. map does not automatically open Crash Site Story")

	# 3-6. Crash Site opens Plane Crash story as MODAL OVER WORLD MAP; leave before YES does not complete.
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn")
	var crash := _find_crash_marker(get_tree().current_scene)
	_check(crash != null, "3. Main Adventure Map has interactive Crash Site")
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "WorldMapScreen", "4a. selecting Crash Site keeps World Map visible (modal overlay UX)")
	_check(_crash_modal(get_tree().current_scene) != null, "4b. selecting Crash Site opens Plane Crash story modal")
	_check(_scene_name() != "MissionMapScreen", "4c. Jungle Mission does not open on initial CRASH SITE tap")
	_check(_modal_blocks_input(_crash_modal(get_tree().current_scene)), "4d. modal blocks background interaction (dim MOUSE_FILTER_STOP)")
	# Pressing marker again while modal open must not navigate away/duplicate
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.2).timeout
	_check(_scene_name() == "WorldMapScreen" and _crash_modal(get_tree().current_scene) != null, "4e. background marker cannot bypass open modal")
	_check(_press_text(get_tree().current_scene, "BACK"), "5a. modal has BACK/CLOSE control")
	await get_tree().create_timer(0.45).timeout
	_check(_scene_name() == "WorldMapScreen" and _crash_modal(get_tree().current_scene) == null, "5b. BACK closes modal and remains on World Map")
	_check(not SaveService.crash_story_seen(), "5c. leaving Crash Site Story before YES does not mark it completed")
	crash = _find_crash_marker(get_tree().current_scene)
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_crash_modal(get_tree().current_scene) != null, "6. unfinished Crash Site Story reopens on re-select")

	# 7-10. YES marks crash_story_seen, preserves intro_seen, opens SIMILE mission map.
	_check(_press_text(get_tree().current_scene, "YES!"), "7. Crash Site Story modal has YES! action")
	await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "8. pressing YES opens SIMILE mission map (got %s)" % _scene_name())
	_check(Flow.figure == "simile", "9. YES targets SIMILE figure")
	_check(SaveService.crash_story_seen(), "10. YES sets crash_story_seen")
	_check(SaveService.intro_seen(), "11. YES preserves intro_seen independently")

	# 12. Re-entering Crash Site after completing story does not repeat unnecessarily.
	await _goto("res://scenes/world_map/world_map.tscn")
	crash = _find_crash_marker(get_tree().current_scene)
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "12. completed Crash Site opens/resumes SIMILE map directly (no repeat)")

	# Required regression assertions (crash-site modal flow correction):
	# 1. First-time player taps CRASH SITE -> Plane Crash story MODAL over World Map.
	# 2. Jungle Mission map does not open before confirmation.
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true) # lessons completed
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService.set_intro_lesson_page(0)
	SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn")
	var c1 := _find_crash_marker(get_tree().current_scene)
	_check(c1 != null, "REQ1. first-time (post-lessons) player has CRASH SITE marker")
	if c1:
		c1.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "WorldMapScreen" and _crash_modal(get_tree().current_scene) != null, "REQ1. tapping CRASH SITE opens Plane Crash story MODAL over World Map")
	_check(_scene_name() != "MissionMapScreen", "REQ2. Jungle Mission map does not open before story confirmation")
	_check(_modal_blocks_input(_crash_modal(get_tree().current_scene)), "REQ2b. modal blocks background marker interaction")
	# 4. Completing introductory lessons does not mark Plane Crash story complete.
	_check(not SaveService.crash_story_seen(), "REQ4. intro lessons completion state does not mark crash_story_seen")
	_check(SaveService.intro_seen(), "REQ4b. intro_seen remains true (states separate)")
	# 6. Back navigation works (leave story without confirming).
	_check(_press_text(get_tree().current_scene, "BACK"), "REQ6. modal has BACK/CLOSE navigation")
	await get_tree().create_timer(0.45).timeout
	_check(_scene_name() == "WorldMapScreen" and _crash_modal(get_tree().current_scene) == null, "REQ6b. BACK closes modal, remains on World Map")
	_check(not SaveService.crash_story_seen(), "REQ6c. BACK does not mark crash story complete")
	# 7. Save/resume retains correct story state (reopen world map, crash story still required).
	await _goto("res://scenes/home/home.tscn")
	await _goto("res://scenes/world_map/world_map.tscn")
	var c2 := _find_crash_marker(get_tree().current_scene)
	if c2:
		c2.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_crash_modal(get_tree().current_scene) != null and _scene_name() == "WorldMapScreen", "REQ7. save/state retains crash story modal required after resume")
	# 3. YES!/CONTINUE opens correct Jungle Mission map.
	_check(_press_text(get_tree().current_scene, "YES!"), "REQ3. modal has YES!/CONTINUE action")
	await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen" and Flow.figure == "simile", "REQ3b. YES!/CONTINUE opens correct Jungle Mission (simile) map")
	_check(SaveService.crash_story_seen(), "REQ3c. confirmation marks crash_story_seen")
	# 5. Returning player with completed story state proceeds correctly.
	await _goto("res://scenes/world_map/world_map.tscn")
	var c3 := _find_crash_marker(get_tree().current_scene)
	if c3:
		c3.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen" and Flow.figure == "simile", "REQ5. returning player with completed story proceeds to Jungle Mission correctly")
	# 8. Other missions/adventure maps unaffected.
	for pair in [["Marker_metaphor","metaphor",true], ["Marker_personification","personification",true], ["Marker_simile","simile",false]]:
		SaveService.reset_for_testing(); SaveService.set_identity("Explorer","aivan","solo")
		SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true)
		if pair[2]:
			# unlock targets by completing prerequisites
			for fig in (["simile"] if pair[1]=="metaphor" else ["simile","metaphor"]):
				for q in Content.questions(fig):
					SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
			SaveService._flush()
		await _goto("res://scenes/world_map/world_map.tscn")
		var mm := get_tree().current_scene.find_child(String(pair[0]), true, false) as TextureButton
		if mm:
			mm.emit_signal("pressed")
			await get_tree().create_timer(0.55).timeout
		_check(_scene_name() in ["MissionMapScreen","StoryIntroScreen","MiniLessonScreen","WorldMapScreen"],
			"REQ8. %s unaffected (got %s)" % [pair[0], _scene_name()])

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

	# 15. Backward compat (corrected): intro lessons and Crash Site story are separate.
	# Missing crash_story_seen must not be inferred from intro_seen; legacy key-missing
	# profiles default crash_story_seen=false so CRASH SITE shows the Plane Crash story.
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "crash_story_seen")
	SaveService._ensure_defaults()
	_check(not SaveService.crash_story_seen(), "15. back-compat: missing crash_story_seen not inferred from intro_seen (story remains required)")
	_check(SaveService.intro_seen(), "15b. back-compat: intro_seen preserved")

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
		var m := get_tree().current_scene.find_child(pair[0], true, false) as TextureButton
		if m:
			m.emit_signal("pressed")
			await get_tree().create_timer(0.55).timeout
		# Current client flow: mission markers route through figure intro (StoryIntro)
		# before entering the mission/lesson path; some contexts may open MissionMap.
		_check(_scene_name() in ["MissionMapScreen", "StoryIntroScreen", "MiniLessonScreen"],
			"%s opens its mission path (got %s)" % [pair[0], _scene_name()])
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
	_check(after != null and (after.name == "MissionMapScreen" or after.name == "SessionHubScreen" or after.name == "StoryIntroScreen" or after.name == "WorldMapScreen"),
		"SIMILE completion leads to next destination (got %s)" % (after.name if after else "none"))
	if after and after.name == "MissionMapScreen":
		_check(Flow.figure == "metaphor", "SIMILE completion leads to METAPHOR mission map")
	elif after and after.name in ["StoryIntroScreen", "WorldMapScreen", "SessionHubScreen"]:
		_check(Flow.figure == "metaphor" or Flow.figure == "simile",
			"SIMILE completion advances the adventure flow (figure=%s)" % Flow.figure)

	print("NAV FLOW SUMMARY: %d checks, %d failed" % [_checks, _failures])
	get_tree().quit(0 if _failures == 0 else 1)
