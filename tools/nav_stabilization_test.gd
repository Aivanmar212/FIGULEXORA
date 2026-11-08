extends Node
## Stabilization tests: save migration + abandoned Crash Site intro flows.
## Run: --headless --path D:\FIGURIXORA res://tools/nav_stabilization_test.tscn -- --nav-stabilization-test

var _failures := 0
var _checks := 0

func _ready() -> void:
	if OS.get_cmdline_user_args().find("--nav-stabilization-test") == -1:
		set_process(false)
		return
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "NavStabAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	await _run()

func _check(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("NAV STAB PASS: ", label)
	else:
		_failures += 1
		print("NAV STAB FAIL: ", label)

func _goto(path: String, settle: float = 0.45) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
	await get_tree().create_timer(settle).timeout

func _press_text(root: Node, text: String) -> bool:
	if root == null:
		return false
	for c in root.find_children("*", "Button", true, false):
		var b := c as Button
		if b and b.text == text:
			b.emit_signal("pressed")
			return true
	return false

func _scene_name() -> String:
	return get_tree().current_scene.name if get_tree().current_scene else "none"

func _test_migration() -> void:
	# 1. Completely new profile (defaults).
	SaveService.reset_for_testing()
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "intro_seen")
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "crash_story_seen")
	SaveService._ensure_defaults()
	_check(SaveService.intro_seen() == false, "migration 1: new/missing intro_seen defaults false")
	_check(SaveService.crash_story_seen() == false, "migration 1: new/missing crash_story_seen defaults false")

	# 2. Legacy profile intro_seen=true, no crash_story_seen key.
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "crash_story_seen")
	# preserve some progress to prove additive migration
	SaveService._cfg.set_value(SaveService.LEVELS, "sim_01", {"cleared": true, "attempts": 1, "stars": 5})
	SaveService._cfg.set_value(SaveService.PROGRESS, "points", 77)
	SaveService._ensure_defaults()
	_check(SaveService.intro_seen() == true, "migration 2: intro_seen preserved true")
	_check(SaveService.crash_story_seen() == true, "migration 2: legacy intro_seen=true -> crash_story_seen migrated true (no forced repeat)")
	_check(SaveService._cfg.has_section_key(SaveService.PROFILE, "crash_story_seen"), "migration 2: crash_story_seen key now present")
	_check(SaveService.is_cleared("sim_01"), "migration 2: progress preserved (level)")
	_check(int(SaveService._cfg.get_value(SaveService.PROGRESS, "points", 0)) == 77, "migration 2: progress preserved (points)")

	# 3. Legacy profile intro_seen=false, no crash_story_seen key.
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "crash_story_seen")
	SaveService._ensure_defaults()
	_check(SaveService.intro_seen() == false, "migration 3: intro_seen stays false")
	_check(SaveService.crash_story_seen() == false, "migration 3: missing crash_story_seen defaults false (no auto-complete)")

	# 4. Both keys present and true.
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", true)
	SaveService._ensure_defaults()
	_check(SaveService.intro_seen() == true and SaveService.crash_story_seen() == true, "migration 4: both true preserved")

	# 5. intro_seen=true, crash_story_seen=false (both present).
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.SESSIONS, "simile_1", {"learn": true})
	SaveService._ensure_defaults()
	_check(SaveService.intro_seen() == true, "migration 5: intro_seen preserved true")
	_check(SaveService.crash_story_seen() == false, "migration 5: existing crash_story_seen=false preserved (not overwritten)")
	_check(SaveService.session_learned("simile_1"), "migration 5: session progress preserved")

	# 6. intro_seen=false, crash_story_seen=true (both present).
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", true)
	SaveService._ensure_defaults()
	_check(SaveService.intro_seen() == false, "migration 6: intro_seen=false preserved")
	_check(SaveService.crash_story_seen() == true, "migration 6: crash_story_seen=true preserved (independent state)")

	# 7. Existing save with other gameplay progress (group/badges/progress untouched).
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "crash_story_seen")
	SaveService._cfg.set_value(SaveService.PROGRESS, "points", 120)
	SaveService._cfg.set_value(SaveService.BADGES, "badge_jungle", true)
	SaveService._cfg.set_value(SaveService.GROUP, "players", [{"name":"A","survivor":"adrian","points":5,"correct":1,"wrong":0,"answered":1,"earned":["x"]}])
	SaveService._cfg.set_value(SaveService.GROUP, "active", 0)
	SaveService._cfg.set_value(SaveService.SESSIONS, "simile_2", {"explore": true})
	SaveService._ensure_defaults()
	_check(int(SaveService._cfg.get_value(SaveService.PROGRESS, "points", 0)) == 120, "migration 7: points preserved")
	_check(SaveService.badge_earned("badge_jungle"), "migration 7: badges preserved")
	_check(SaveService.group_players().size() == 1, "migration 7: group players preserved")
	_check(SaveService.session_explored("simile_2"), "migration 7: session progress preserved")
	_check(SaveService.crash_story_seen() == true, "migration 7: additive migration applied without resetting data")

func _open_crash_site_story() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn")
	var crash := get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout

func _test_abandoned_flows() -> void:
	# Crash Site Story: abandon before YES -> returns; re-enter shows story again.
	await _open_crash_site_story()
	_check(_scene_name() == "StoryScreen", "abandon-story: Crash Site opens separate story")
	await _goto("res://scenes/world_map/world_map.tscn")
	_check(_scene_name() == "WorldMapScreen", "abandon-story: can return to world map")
	_check(not SaveService.crash_story_seen(), "abandon-story: crash_story_seen not set")
	_check(SaveService.intro_seen(), "abandon-story: intro_seen preserved")
	var crash := get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "StoryScreen", "abandon-story: re-enter Crash Site shows story again")

	# Crash Site Story YES opens SIMILE mission map (separate from mini-lessons).
	await _open_crash_site_story()
	_press_text(get_tree().current_scene, "YES!")
	await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "crash-story-yes: opens SIMILE mission map")
	_check(Flow.figure == "simile", "crash-story-yes: targets SIMILE")
	_check(SaveService.crash_story_seen(), "crash-story-yes: sets crash_story_seen")
	_check(SaveService.intro_seen(), "crash-story-yes: preserves intro_seen")
	_check(not Flow.crash_intro_pending, "crash-story-yes: consumes pending")

	# Completed Crash Site does not repeat story unnecessarily.
	await _goto("res://scenes/world_map/world_map.tscn")
	crash = get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "crash-story-done: re-enter resumes SIMILE map, no repeat")

	# Mini Lesson Introduction abandon/resume (pre-map flow, 6 pages).
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._flush()
	await _goto("res://scenes/lessons/lessons.tscn")
	_check(_scene_name() == "LessonsScreen", "abandon-lesson1: mini lessons load")
	var adv := _find_any_button(get_tree().current_scene, ["YES","NEXT","START","BEGIN"])
	if adv: adv.emit_signal("pressed")
	await get_tree().create_timer(0.28).timeout
	_check(not SaveService.intro_seen(), "abandon-lesson1: intro_seen still false")
	await _goto("res://scenes/home/home.tscn")
	await _goto("res://scenes/lessons/lessons.tscn")
	var cs := get_tree().current_scene
	var resumed := int(cs._page) if cs and "_page" in cs else -1
	_check(resumed == 1, "abandon-lesson1: resumes saved page (got %d)" % resumed)

	# Abandon middle page.
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService.set_intro_lesson_page(3)
	await _goto("res://scenes/lessons/lessons.tscn")
	cs = get_tree().current_scene
	resumed = int(cs._page) if cs and "_page" in cs else -1
	_check(resumed == 3, "abandon-mid: resumes middle lesson page (got %d)" % resumed)
	_check(not SaveService.intro_seen(), "abandon-mid: intro_seen not falsely set")

	# Abandon on final lesson page (before START).
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService.set_intro_lesson_page(5)
	await _goto("res://scenes/lessons/lessons.tscn")
	cs = get_tree().current_scene
	resumed = int(cs._page) if cs and "_page" in cs else -1
	_check(resumed == 5, "abandon-final: resumes final lesson page (got %d)" % resumed)
	_check(not SaveService.intro_seen(), "abandon-final: intro_seen not set before START")

	# Stale pending state must not corrupt mission navigation.
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	Flow.crash_intro_pending = true
	Flow.from_crash_site = true
	await _goto("res://scenes/world_map/world_map.tscn")
	var sim := get_tree().current_scene.find_child("Marker_simile", true, false) as Button
	if sim:
		sim.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "stale-pending: selecting another mission opens its mission map")
	_check(Flow.figure == "simile", "stale-pending: mission target correct")
	_check(not Flow.crash_intro_pending, "stale-pending: mission navigation clears stale crash intro pending")



func _test_start_adventure_flow() -> void:
	# 1. New player Start Adventure path (name screen) -> Mini Lessons, not world map.
	SaveService.reset_for_testing()
	SaveService.set_identity("New", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
	SaveService._flush()
	await _goto("res://scenes/name/name.tscn")
	var name_screen := get_tree().current_scene
	if name_screen and name_screen.has_method("_on_solo_start"):
		var le: LineEdit = null
		for c in name_screen.find_children("*", "LineEdit", true, false):
			le = c; break
		if le: le.text = "Tester"
		name_screen.call("_on_solo_start")
		await get_tree().create_timer(0.55).timeout
	_check(_scene_name() == "LessonsScreen", "start-adventure: new player routes to Mini Lessons (not world map)")

	# 2. NEXT advances through all 6 pages; final START opens Main Adventure Map.
	Flow.clear_crash_intro()
	var steps := [["YES","NEXT","BEGIN"],["START","NEXT"],["NEXT"],["NEXT"],["NEXT"]]
	for i in range(steps.size()):
		var btn := _find_any_button(get_tree().current_scene, steps[i])
		_check(btn != null, "next-sequence: page step %d has advance control" % (i + 1))
		if btn: btn.emit_signal("pressed")
		await get_tree().create_timer(0.28).timeout
	var start_btn := _find_any_button(get_tree().current_scene, ["START", "CONTINUE"])
	_check(start_btn != null, "next-sequence: final page has START/CONTINUE")
	if start_btn: start_btn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	_check(_scene_name() == "WorldMapScreen", "start-adventure: final lesson completion opens Main Adventure Map")
	_check(SaveService.intro_seen(), "start-adventure: intro_seen set only after final completion")
	_check(not SaveService.crash_story_seen(), "start-adventure: completing mini lessons does not set crash_story_seen")

	# 3. SKIP: cancelled stays in lessons; confirmed opens map with correct state.
	SaveService.reset_for_testing()
	SaveService.set_identity("Skip", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._flush()
	await _goto("res://scenes/lessons/lessons.tscn")
	_check(_find_any_button(get_tree().current_scene, ["SKIP"]) != null, "skip: SKIP button visible")
	_press_text(get_tree().current_scene, "SKIP")
	await get_tree().create_timer(0.2).timeout
	_check(_find_any_button(get_tree().current_scene, ["SKIP INTRO"]) != null, "skip: confirmation dialog appears")
	_press_text(get_tree().current_scene, "CONTINUE INTRO")
	await get_tree().create_timer(0.25).timeout
	_check(_scene_name() == "LessonsScreen", "skip-cancel: cancelled SKIP stays in Mini Lessons")
	_check(not SaveService.intro_seen(), "skip-cancel: does not set intro_seen")
	_press_text(get_tree().current_scene, "SKIP")
	await get_tree().create_timer(0.2).timeout
	_press_text(get_tree().current_scene, "SKIP INTRO")
	await get_tree().create_timer(0.45).timeout
	_check(_scene_name() == "WorldMapScreen", "skip-confirm: opens Main Adventure Map")
	_check(SaveService.intro_seen(), "skip-confirm: sets intro_seen=true")
	_check(not SaveService.crash_story_seen(), "skip-confirm: does not set crash_story_seen")
	_check(SaveService.points() == 0 and SaveService.correct() == 0, "skip-confirm: no points/rewards awarded")

	# 3b. Main Adventure Map blocked before intro completion (guard).
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn")
	_check(_scene_name() == "LessonsScreen", "guard: world_map blocked before intro -> redirects to lessons")

	# 3c. Home SOLO/GROUP entry routes go to survivor/name flow (not direct map); name->lessons for new player.
	SaveService.reset_for_testing()
	SaveService.set_identity("GroupQA", "aivan", "group")
	SaveService.set_group_players([{"name":"","survivor":"aivan"},{"name":"","survivor":"ruby"}])
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._flush()
	await _goto("res://scenes/name/name.tscn")
	var nsg := get_tree().current_scene
	for _gi in range(4):
		if _scene_name() != "NameScreen": break
		var leg: LineEdit = null
		for c in get_tree().current_scene.find_children("*","LineEdit",true,false): leg=c; break
		if leg: leg.text = "G%d" % (_gi+1)
		if get_tree().current_scene.has_method("_on_group_next"): get_tree().current_scene.call("_on_group_next")
		await get_tree().create_timer(0.35).timeout
	_check(_scene_name() == "LessonsScreen", "group: name completion routes new group to Mini Lessons (not map)")

	# 4. Abandon intro and resume correct lesson page.
	SaveService.reset_for_testing()
	SaveService.set_identity("New", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService.set_intro_lesson_page(2)
	await _goto("res://scenes/lessons/lessons.tscn")
	_check(_scene_name() == "LessonsScreen", "resume-lesson: lessons screen loads")
	var cs := get_tree().current_scene
	var resumed := int(cs._page) if cs and "_page" in cs else -1
	_check(resumed == 2, "resume-lesson: resumes saved lesson page (got %d)" % resumed)
	_check(not SaveService.intro_seen(), "resume-lesson: opening lessons does not mark intro_seen")

	# 5. Returning player with intro_seen=true -> world map.
	SaveService.reset_for_testing()
	SaveService.set_identity("Old", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	await _goto("res://scenes/name/name.tscn")
	var ns2 := get_tree().current_scene
	var le2: LineEdit = null
	for c in ns2.find_children("*", "LineEdit", true, false): le2 = c; break
	if le2: le2.text = "OldPlayer"
	if ns2 and ns2.has_method("_on_solo_start"): ns2.call("_on_solo_start")
	await get_tree().create_timer(0.55).timeout
	_check(_scene_name() == "WorldMapScreen", "returning: intro_seen player routes to Main Adventure Map")

func _find_any_button(root: Node, texts: Array) -> Button:
	if root == null: return null
	for t in texts:
		var b := _find_button_with_text(root, String(t))
		if b: return b
	return null

func _find_button_with_text(root: Node, text: String) -> Button:
	if root == null: return null
	for c in root.find_children("*", "Button", true, false):
		var b := c as Button
		if b and b.text == text:
			return b
	return null

func _run() -> void:
	_test_migration()
	await _test_abandoned_flows()
	await _test_start_adventure_flow()
	print("NAV STAB SUMMARY: %d checks, %d failed" % [_checks, _failures])
	get_tree().quit(0 if _failures == 0 else 1)
