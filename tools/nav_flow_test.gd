extends Node
## Navigation/mission flow correction validator (client PDF flow).
## Run: --headless --path D:\FIGURIXORA res://tools/nav_flow_test.tscn -- --nav-flow-test
## Prints PASS/FAIL lines and a summary. Dev-only; inert without --nav-flow-test.

var _failures := 0
var _checks := 0
var _done := false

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

func _button_text(node: Node) -> Button:
	for c in node.find_children("*", "Button", true, false):
		var b := c as Button
		if b and b.text == "YES!":
			return b
	return null

func _run() -> void:
	SaveService.reset_for_testing()
	Flow.from_crash_site = false

	# 1) First-time onboarding still works: name -> story -> lessons -> world map
	# (name_screen routing is covered by app flow; validate the core chain)
	await _goto("res://scenes/story/story.tscn")
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "StoryScreen", "story screen loads")
	var yes := _button_text(get_tree().current_scene)
	_check(yes != null, "story has YES! button")
	if yes:
		yes.emit_signal("pressed")
		await get_tree().create_timer(0.55).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "LessonsScreen",
		"onboarding story YES! leads to lessons")
	# Complete lessons quickly.
	for _i in range(8):
		var cur := get_tree().current_scene
		if cur == null or cur.name != "LessonsScreen":
			break
		var b: Button = null
		for label in ["BEGIN", "NEXT", "START"]:
			b = null
			for c in cur.find_children("*", "Button", true, false):
				var bt := c as Button
				if bt and bt.text == label:
					b = bt; break
			if b: break
		if b == null: break
		b.emit_signal("pressed")
		await get_tree().create_timer(0.35).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "WorldMapScreen",
		"lessons complete leads to Main Adventure Map")
	_check(SaveService.intro_seen(), "intro_seen set after lessons")
	_check(SaveService.crash_story_seen(), "crash_story_seen set after onboarding")

	# 2) World map has Crash Site marker and mission markers
	var wm := get_tree().current_scene
	_check(wm.find_child("Marker_crash", true, false) != null, "world map has interactive Crash Site marker")
	for n in ["Marker_simile", "Marker_metaphor", "Marker_personification", "Marker_mastery", "Marker_home"]:
		_check(wm.find_child(n, true, false) != null, "world map has %s" % n)

	# 3) Returning/onboarded: Crash Site goes to SIMILE mission map (no repeat story)
	var crash_marker := wm.find_child("Marker_crash", true, false) as Button
	if crash_marker:
		crash_marker.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "MissionMapScreen",
		"onboarded Crash Site opens SIMILE mission map")
	_check(Flow.figure == "simile", "Crash Site routes to simile figure")

	# 4) First-time crash-site story flow: world map -> Crash Site -> story -> YES -> SIMILE mission map
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true) # briefing done, but crash story not seen from map
	SaveService.set_crash_story_seen(false)
	await _goto("res://scenes/world_map/world_map.tscn")
	var wm2 := get_tree().current_scene
	var cm2 := wm2.find_child("Marker_crash", true, false) as Button
	_check(cm2 != null, "Crash Site marker exists for first-time map flow")
	if cm2:
		cm2.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "StoryScreen",
		"Crash Site opens opening story when crash story not seen")
	yes = _button_text(get_tree().current_scene)
	if yes:
		yes.emit_signal("pressed")
		await get_tree().create_timer(0.55).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "MissionMapScreen",
		"Crash Site story YES! opens Jungle SIMILE mission map")
	_check(Flow.figure == "simile", "story->mission map sets simile")
	_check(SaveService.crash_story_seen(), "crash story marked seen after YES")

	# 5) Mission markers open correct own maps (dedicated mission map per destination)
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	# unlock chain by completing missions in save state
	for fig in ["simile", "metaphor", "personification"]:
		for q in Content.questions(fig):
			SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
	SaveService.flush()
	await _goto("res://scenes/world_map/world_map.tscn")
	for pair in [["Marker_simile","simile"], ["Marker_metaphor","metaphor"], ["Marker_personification","personification"]]:
		await _goto("res://scenes/world_map/world_map.tscn")
		var m := get_tree().current_scene.find_child(pair[0], true, false) as Button
		if m:
			m.emit_signal("pressed")
			await get_tree().create_timer(0.5).timeout
		_check(get_tree().current_scene != null and get_tree().current_scene.name == "MissionMapScreen",
			"%s opens its mission map" % pair[0])
		_check(Flow.figure == pair[1], "%s sets figure %s" % [pair[0], pair[1]])

	# 6) Back navigation from mission map returns to world map
	await _goto("res://scenes/world_map/world_map.tscn")
	Flow.figure = "simile"
	await _goto("res://scenes/mission_map/mission_map.tscn")
	var back := get_tree().current_scene.find_child("BackButton", true, false) as Button
	_check(back != null, "mission map has BackButton")
	if back:
		back.emit_signal("pressed")
		await get_tree().create_timer(0.45).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "WorldMapScreen",
		"mission map BackButton returns to world map")

	# 7) SIMILE completion routing: session 3 ending -> next (METAPHOR) destination
	SaveService.reset_for_testing()
	Flow.set_session(3)
	Flow.figure = "simile"
	# mark simile_3 questions cleared so Progress/session state is consistent
	var s3: Dictionary = Content.session(3)
	for q in Content.session_questions(s3):
		SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
	SaveService._flush()
	await _goto("res://scenes/session_end/session_end.tscn")
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "SessionEndScreen", "SIMILE session 3 end screen loads")
	var cont := get_tree().current_scene.find_child("NextButton", true, false) as Button
	if cont == null:
		cont = get_tree().current_scene.find_child("ContinueButton", true, false) as Button
	_check(cont != null, "session end has Next/Continue action")
	if cont:
		cont.emit_signal("pressed")
		await get_tree().create_timer(0.55).timeout
	# figure-complete handoff: routes to next figure's mission map/mastery (client flow)
	var after := get_tree().current_scene
	var ok_dest := after != null and (after.name == "SessionHubScreen" or after.name == "MissionMapScreen" or after.name == "WorldMapScreen" or after.name == "MasteryScreen")
	_check(ok_dest, "SIMILE completion continues to next destination (got %s)" % (after.name if after else "none"))
	if after and after.name == "MissionMapScreen":
		_check(Flow.figure == "metaphor", "SIMILE completion opens METAPHOR mission map")
	elif after and after.name == "SessionHubScreen":
		_check(Flow.figure == "metaphor" or Flow.session_number() == 4, "next destination is METAPHOR/session 4")

	print("NAV FLOW SUMMARY: %d checks, %d failed" % [_checks, _failures])
	_done = true
	get_tree().quit(0 if _failures == 0 else 1)
