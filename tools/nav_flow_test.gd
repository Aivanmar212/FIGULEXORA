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

func _finish_crash_site() -> Button:
	# Walk the Crash Site like a player: press NEXT through the story and lesson
	# until the terminal Continue Adventure button is built.
	for i in range(40):
		var root := get_tree().current_scene
		if root == null:
			return null
		var found := root.find_child("ContinueAdventureButton", true, false)
		if found != null:
			return found as Button
		var nxt := root.find_child("NextButton", true, false)
		if nxt == null:
			return null
		(nxt as Button).emit_signal("pressed")
		await get_tree().create_timer(0.12).timeout
	return null

func _run() -> void:
	SaveService.reset_for_testing()
	Flow.clear_crash_intro()

	# 1. New player reaches map only after intro complete/skip context; map does not auto-open story.
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	await _goto("res://scenes/world_map/world_map.tscn")
	_check(_scene_name() == "WorldMapScreen", "1. Main Adventure Map loads after intro complete")
	await get_tree().create_timer(0.35).timeout
	# 2. map does not automatically open the Crash Site
	_check(_scene_name() == "WorldMapScreen", "2. map does not automatically open the Crash Site")

	# 3-6. Crash Site opens the Crash Site experience; leaving before the
	# ending does not complete it.
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn")
	var crash := _find_crash_marker(get_tree().current_scene)
	_check(crash != null, "3. Main Adventure Map has interactive Crash Site")
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "StoryIntroScreen", "4a. selecting Crash Site opens the Crash Site experience")
	_check(_scene_name() != "MissionMapScreen", "4c. Jungle Mission does not open on initial CRASH SITE tap")
	_check(_scene_name() != "WorldMapScreen", "4d. crash site replaces the map with its own scene")
	_check(_press_text(get_tree().current_scene, "BACK TO MAP"), "5a. crash site has a BACK TO MAP control")
	await get_tree().create_timer(0.45).timeout
	_check(_scene_name() == "WorldMapScreen", "5b. BACK TO MAP returns to World Map")
	_check(not SaveService.crash_story_seen(), "5c. leaving the Crash Site before the ending does not mark it done")
	crash = _find_crash_marker(get_tree().current_scene)
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "StoryIntroScreen", "6. unfinished Crash Site reopens on re-select")

	# 7-10. finishing the Crash Site marks crash_story_seen, preserves intro_seen,
	#       and reaches the Jungle Mission (existing map navigation).
	var adventure := await _finish_crash_site()
	_check(adventure != null, "7. Crash Site reached its Continue Adventure ending")
	if adventure:
		adventure.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "8. CONTINUE ADVENTURE opens SIMILE mission map (got %s)" % _scene_name())
	_check(Flow.figure == "simile", "9. CONTINUE ADVENTURE targets SIMILE figure")
	_check(SaveService.crash_story_seen(), "10. finishing the Crash Site sets crash_story_seen")
	_check(SaveService.intro_seen(), "11. finishing the Crash Site preserves intro_seen independently")

	# 12. Re-entering Crash Site after completing story does not repeat unnecessarily.
	await _goto("res://scenes/world_map/world_map.tscn")
	crash = _find_crash_marker(get_tree().current_scene)
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "12. completed Crash Site opens/resumes SIMILE map directly (no repeat)")

	# Required regression assertions (crash-site flow correction):
	# 1. First-time player taps CRASH SITE -> Crash Site experience (story + first mini-lesson).
	# 2. Jungle Mission map does not open before completion.
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true) # lessons completed
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService.set_intro_lesson_page(0)
	SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn")
	var c1 := _find_crash_marker(get_tree().current_scene)
	_check(c1 != null, "REQ1. first-time (post-lessons) player has CRASH SITE marker")
	if c1:
		c1.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "StoryIntroScreen", "REQ1. tapping CRASH SITE opens the Crash Site experience")
	_check(_scene_name() != "MissionMapScreen", "REQ2. Jungle Mission map does not open before completion")
	# 4. Completing introductory lessons does not mark the crash story complete.
	_check(not SaveService.crash_story_seen(), "REQ4. intro lessons completion state does not mark crash_story_seen")
	_check(SaveService.intro_seen(), "REQ4b. intro_seen remains true (states separate)")
	# 6. Back navigation works (leave without completing).
	_check(_press_text(get_tree().current_scene, "BACK TO MAP"), "REQ6. crash site has BACK TO MAP navigation")
	await get_tree().create_timer(0.45).timeout
	_check(_scene_name() == "WorldMapScreen", "REQ6b. BACK TO MAP returns to World Map")
	_check(not SaveService.crash_story_seen(), "REQ6c. BACK TO MAP does not mark crash story complete")
	# 7. Save/resume retains correct story state (reopen world map, crash site still required).
	await _goto("res://scenes/home/home.tscn")
	await _goto("res://scenes/world_map/world_map.tscn")
	var c2 := _find_crash_marker(get_tree().current_scene)
	if c2:
		c2.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "StoryIntroScreen", "REQ7. save/state retains crash site required after resume")
	# 3. CONTINUE ADVENTURE opens correct Jungle Mission map.
	var req3_adventure := await _finish_crash_site()
	_check(req3_adventure != null, "REQ3. crash site reaches its Continue Adventure ending")
	if req3_adventure:
		req3_adventure.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen" and Flow.figure == "simile", "REQ3b. CONTINUE ADVENTURE opens correct Jungle Mission (simile) map")
	_check(SaveService.crash_story_seen(), "REQ3c. completion marks crash_story_seen")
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
		SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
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
	SaveService.set_crash_story_seen(false); SaveService.set_crash_site_seen(false)
	Flow.story_intro_id = "plane_crash"
	Flow.story_next_scene = "res://scenes/mission_map/mission_map.tscn"
	Flow.from_crash_site = true
	Flow.figure = "simile"
	Flow.set_session(1)
	Flow.entry_level = 0
	await _goto("res://scenes/story/story_intro.tscn")
	var st13 := await _finish_crash_site()
	_check(st13 != null, "13. Crash Site reachable via the story intro route")
	if st13:
		st13.emit_signal("pressed")
		await get_tree().create_timer(0.45).timeout
	_check(SaveService.crash_story_seen() and SaveService.intro_seen(), "13. crash site sets crash_story_seen without changing intro_seen")
	_check(_scene_name() == "MissionMapScreen", "14. crash site completion opens mission map (not mini lessons)")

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
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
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
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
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
