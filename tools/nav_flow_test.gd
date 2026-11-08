extends Node
## Navigation/mission flow correction validator (client PDF flow).
## Run: --headless --path D:\FIGURIXORA res://tools/nav_flow_test.tscn -- --nav-flow-test
## Dev-only; inert without --nav-flow-test.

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
	for c in root.find_children("*", "Button", true, false):
		var b := c as Button
		if b and b.text == text:
			b.emit_signal("pressed")
			return true
	return false

func _advance_lessons_to_end(max_steps := 8) -> bool:
	for _i in range(max_steps):
		var cur := get_tree().current_scene
		if cur == null or cur.name != "LessonsScreen":
			return cur != null and cur.name != "LessonsScreen"
		var ok := _press_text(cur, "BEGIN") or _press_text(cur, "NEXT") or _press_text(cur, "START")
		if not ok:
			return false
		await get_tree().create_timer(0.38).timeout
	return false

func _run() -> void:
	SaveService.reset_for_testing()
	Flow.from_crash_site = false
	Flow.crash_intro_pending = false

	# --- First-time onboarding (exact client-aligned architecture) ---
	# Brand-new player reaches Main Adventure Map (post-identity). Crash Site is next.
	await _goto("res://scenes/world_map/world_map.tscn")
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "WorldMapScreen",
		"1. brand-new player reaches Main Adventure Map")
	var crash := get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	_check(crash != null, "2. Main Adventure Map has interactive Crash Site")
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "StoryScreen",
		"3. selecting Crash Site opens Opening Story / Plane Crash intro")
	_check(_press_text(get_tree().current_scene, "YES!"), "4. opening story has YES! action")
	await get_tree().create_timer(0.5).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "LessonsScreen",
		"5. story YES leads to introductory lessons (part of Crash Site intro experience)")
	await _advance_lessons_to_end(8)
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "MissionMapScreen",
		"6. completing intro lessons routes to Jungle SIMILE Mission Map")
	_check(Flow.figure == "simile", "7. intro completion targets SIMILE figure")
	_check(SaveService.intro_seen(), "8. intro_seen set after completing lessons")
	_check(SaveService.crash_story_seen(), "9. crash_story_seen set after opening story (distinct state)")

	# Reopen Crash Site: must not repeat completed intro.
	await _goto("res://scenes/world_map/world_map.tscn")
	var crash2 := get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash2:
		crash2.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "MissionMapScreen",
		"10. reopening Crash Site does not repeat completed intro (goes to SIMILE map)")

	# --- Save-state distinction / no conflation ---
	_check(not (not SaveService.intro_seen() and SaveService.crash_story_seen()),
		"11. crash_story_seen not used as substitute for intro_seen in normal completion")
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(false)
	SaveService.set_crash_story_seen(false)
	Flow.crash_intro_pending = true
	Flow.from_crash_site = true
	await _goto("res://scenes/story/story.tscn")
	_press_text(get_tree().current_scene, "YES!")
	await get_tree().create_timer(0.45).timeout
	_check(SaveService.crash_story_seen() and not SaveService.intro_seen(),
		"12. story completion sets crash_story_seen without setting intro_seen")
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "LessonsScreen",
		"13. crash intro continues to lessons when intro_seen is false")
	# complete lessons in crash-intro context -> mission map
	await _advance_lessons_to_end(8)
	_check(SaveService.intro_seen() and SaveService.crash_story_seen(),
		"14. completing lessons sets intro_seen while preserving crash_story_seen")

	# Backward compat: old save with intro_seen but no crash_story_seen key should not re-force story.
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "crash_story_seen")
	SaveService._ensure_defaults()
	_check(SaveService.crash_story_seen(), "15. back-compat: intro_seen without crash_story_seen key does not force repeat")

	# --- Existing save/progress intact; mission markers still open own maps ---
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
		_check(get_tree().current_scene != null and get_tree().current_scene.name == "MissionMapScreen",
			"%s opens own mission map" % pair[0])
		_check(Flow.figure == pair[1], "%s targets %s" % [pair[0], pair[1]])

	# --- SIMILE completion still leads to METAPHOR ---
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
