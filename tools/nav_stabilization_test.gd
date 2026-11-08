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

func _start_crash_intro_to_story() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	# brand-new: intro incomplete
	await _goto("res://scenes/world_map/world_map.tscn")
	var crash := get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout

func _test_abandoned_flows() -> void:
	# Abandon from opening story -> world map (intentional away), re-enter Crash Site.
	await _start_crash_intro_to_story()
	_check(_scene_name() == "StoryScreen", "abandon-story: Crash Site opens story")
	await _goto("res://scenes/world_map/world_map.tscn")
	_check(_scene_name() == "WorldMapScreen", "abandon-story: can return to world map")
	_check(not SaveService.crash_story_seen(), "abandon-story: crash_story_seen not set")
	_check(not SaveService.intro_seen(), "abandon-story: intro_seen not set")
	# re-enter Crash Site
	var crash := get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "StoryScreen", "abandon-story: re-enter Crash Site shows story again (not completed)")

	# Abandon during lesson page 1 (after story YES set crash_story_seen).
	await _start_crash_intro_to_story()
	_press_text(get_tree().current_scene, "YES!")
	await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "LessonsScreen", "abandon-lesson1: reached lessons")
	_check(SaveService.crash_story_seen(), "abandon-lesson1: story completion set crash_story_seen")
	_check(not SaveService.intro_seen(), "abandon-lesson1: intro_seen still false before lesson completion")
	await _goto("res://scenes/world_map/world_map.tscn")
	crash = get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "LessonsScreen", "abandon-lesson1: re-enter resumes intro lessons (story done, lessons not done)")

	# Abandon during middle lesson page.
	await _start_crash_intro_to_story()
	_press_text(get_tree().current_scene, "YES!")
	await get_tree().create_timer(0.45).timeout
	_press_text(get_tree().current_scene, "BEGIN") # page 1 -> 2
	await get_tree().create_timer(0.3).timeout
	_press_text(get_tree().current_scene, "NEXT")  # page 2 -> 3 (middle)
	await get_tree().create_timer(0.3).timeout
	_check(_scene_name() == "LessonsScreen", "abandon-mid: still in lessons")
	await _goto("res://scenes/world_map/world_map.tscn")
	crash = get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "LessonsScreen", "abandon-mid: re-enter resumes lessons")
	_check(not SaveService.intro_seen(), "abandon-mid: intro_seen not falsely set")

	# Abandon on final lesson page (before START).
	await _start_crash_intro_to_story()
	_press_text(get_tree().current_scene, "YES!")
	await get_tree().create_timer(0.45).timeout
	for label in ["BEGIN", "NEXT", "NEXT", "NEXT"]:
		_press_text(get_tree().current_scene, label)
		await get_tree().create_timer(0.28).timeout
	_check(_scene_name() == "LessonsScreen", "abandon-final: on final lesson page")
	_check(not SaveService.intro_seen(), "abandon-final: intro_seen not set before START")
	await _goto("res://scenes/world_map/world_map.tscn")
	crash = get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "LessonsScreen", "abandon-final: re-enter resumes lessons")

	# Navigate to another mission with stale pending state -> must not corrupt navigation.
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	# unlock simile path for marker; keep metaphor locked normally, but test marker behavior via stale pending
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

	# Complete introduction normally.
	await _start_crash_intro_to_story()
	_press_text(get_tree().current_scene, "YES!")
	await get_tree().create_timer(0.45).timeout
	for label in ["BEGIN", "NEXT", "NEXT", "NEXT", "START"]:
		_press_text(get_tree().current_scene, label)
		await get_tree().create_timer(0.32).timeout
	_check(_scene_name() == "MissionMapScreen", "complete-normal: intro completes to SIMILE mission map")
	_check(SaveService.intro_seen() and SaveService.crash_story_seen(), "complete-normal: both states saved")
	_check(not Flow.crash_intro_pending, "complete-normal: pending consumed")

	# Relaunch/saved-progress behavior (simulate by reloading scene state with saved flags).
	await _goto("res://scenes/world_map/world_map.tscn")
	crash = get_tree().current_scene.find_child("Marker_crash", true, false) as Button
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "relaunch-sim: saved complete intro resumes to SIMILE map, no repeat")



func _test_start_adventure_flow() -> void:
	# 1. New player Start Adventure path (name screen) -> Mini Lessons, not world map.
	SaveService.reset_for_testing()
	SaveService.set_identity("New", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
	SaveService._flush()
	await _goto("res://scenes/name/name.tscn")
	# solo flow shows start button; simulate completing name
	var name_screen := get_tree().current_scene
	if name_screen and name_screen.has_method("_on_solo_start"):
		var field := name_screen.get_node_or_null("MarginContainer/VBoxContainer/LineEdit")
		# fallback: find LineEdit
		var le: LineEdit = null
		for c in name_screen.find_children("*", "LineEdit", true, false):
			le = c; break
		if le: le.text = "Tester"
		name_screen.call("_on_solo_start")
		await get_tree().create_timer(0.55).timeout
	_check(_scene_name() == "LessonsScreen", "start-adventure: new player routes to Mini Lessons (not world map)")

	# 2. Complete final lesson from Start Adventure context -> Main Adventure Map.
	Flow.clear_crash_intro()
	# already on lessons page 0
	for label in ["BEGIN", "NEXT", "NEXT", "NEXT", "START"]:
		_press_text(get_tree().current_scene, label)
		await get_tree().create_timer(0.32).timeout
	_check(_scene_name() == "WorldMapScreen", "start-adventure: final lesson completion opens Main Adventure Map")
	_check(SaveService.intro_seen(), "start-adventure: intro_seen set only after final completion")

	# 3. Abandon intro and resume correct lesson page.
	SaveService.reset_for_testing()
	SaveService.set_identity("New", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService.set_intro_lesson_page(2)
	await _goto("res://scenes/lessons/lessons.tscn")
	_check(_scene_name() == "LessonsScreen", "resume-lesson: lessons screen loads")
	var cs := get_tree().current_scene
	var resumed := -1
	if cs and "_page" in cs:
		resumed = int(cs._page)
	_check(resumed == 2, "resume-lesson: resumes saved lesson page (got %d)" % resumed)
	_check(not SaveService.intro_seen(), "resume-lesson: opening lessons does not mark intro_seen")

	# 4. Returning player with intro_seen=true -> world map from Start Adventure path.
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

func _run() -> void:
	_test_migration()
	await _test_abandoned_flows()
	await _test_start_adventure_flow()
	print("NAV STAB SUMMARY: %d checks, %d failed" % [_checks, _failures])
	get_tree().quit(0 if _failures == 0 else 1)
