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

func _find_crash_marker(root: Node) -> TextureButton:
	if root == null:
		return null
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

func _test_migration() -> void:
	# 1. Completely new profile (defaults).
	SaveService.reset_for_testing()
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "intro_seen")
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "crash_story_seen")
	SaveService._ensure_defaults()
	_check(SaveService.intro_seen() == false, "migration 1: new/missing intro_seen defaults false")
	_check(SaveService.crash_story_seen() == false, "migration 1: new/missing crash_story_seen defaults false")

	# 2. Legacy profile intro_seen=true, no crash_story_seen key (corrected separation).
	# Intro lessons and Plane Crash story are independent; missing crash_story_seen must
	# NOT be inferred from intro_seen. Player may see Crash Site story once (correct flow).
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.erase_section_key(SaveService.PROFILE, "crash_story_seen")
	# preserve some progress to prove additive migration
	SaveService._cfg.set_value(SaveService.LEVELS, "sim_01", {"cleared": true, "attempts": 1, "stars": 5})
	SaveService._cfg.set_value(SaveService.PROGRESS, "points", 77)
	SaveService._ensure_defaults()
	_check(SaveService.intro_seen() == true, "migration 2: intro_seen preserved true")
	_check(SaveService.crash_story_seen() == false, "migration 2: missing crash_story_seen NOT inferred from intro_seen (story required)")
	_check(SaveService._cfg.has_section_key(SaveService.PROFILE, "crash_story_seen"), "migration 2: crash_story_seen key now present (default false)")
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
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", true)
	SaveService._ensure_defaults()
	_check(SaveService.intro_seen() == true and SaveService.crash_story_seen() == true, "migration 4: both true preserved")

	# 5. intro_seen=true, crash_story_seen=false (both present).
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._cfg.set_value(SaveService.SESSIONS, "simile_1", {"learn": true})
	SaveService._ensure_defaults()
	_check(SaveService.intro_seen() == true, "migration 5: intro_seen preserved true")
	_check(SaveService.crash_story_seen() == false, "migration 5: existing crash_story_seen=false preserved (not overwritten)")
	_check(SaveService.session_learned("simile_1"), "migration 5: session progress preserved")

	# 6. intro_seen=false, crash_story_seen=true (both present).
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", true)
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
	_check(SaveService.crash_story_seen() == false, "migration 7: additive migration keeps crash_story_seen independent (no intro->story inference), data preserved")

	# v3 migration (controlled legacy recovery): affected profile with incorrectly persisted
	# crash_story_seen=true, intro_seen=true, NO gameplay progress -> clear crash_story_seen
	# so player sees required Plane Crash modal once. Ambiguity documented (may re-show once).
	SaveService.reset_for_testing()
	SaveService._cfg.erase_section_key(SaveService.META, SaveService.CRASH_MIGRATION_V3_KEY)
	SaveService._cfg.erase_section_key(SaveService.META, "crash_story_v3_action")
	SaveService._cfg.set_value(SaveService.META, "schema", 2)
	SaveService._cfg.set_value(SaveService.PROFILE, "name", "sd")
	SaveService._cfg.set_value(SaveService.PROFILE, "survivor", "dimple")
	SaveService._cfg.set_value(SaveService.PROFILE, "mode", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "has_profile", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
	# no levels/sessions/badges/group activity/progress counters
	var changed := SaveService._migrate_to_latest(2)
	_check(changed, "migration v3a: affected legacy profile migration reports change")
	_check(SaveService.crash_story_seen() == false, "migration v3a: affected legacy (crash_story_seen=true, intro_seen=true, no progress) -> crash_story_seen cleared (controlled recovery)")
	_check(SaveService.intro_seen() == true, "migration v3a: intro_seen preserved")
	_check(SaveService.player_name() == "sd", "migration v3a: identity name preserved")
	_check(SaveService.survivor() == "dimple", "migration v3a: survivor preserved")
	_check(SaveService.mode() == "solo", "migration v3a: mode preserved")
	_check(String(SaveService._cfg.get_value(SaveService.META, "crash_story_v3_action", "")) == "cleared_no_progress", "migration v3a: records controlled recovery action")

	# v3: legitimate returning player with gameplay progress -> preserve crash_story_seen=true.
	SaveService.reset_for_testing()
	SaveService._cfg.erase_section_key(SaveService.META, SaveService.CRASH_MIGRATION_V3_KEY)
	SaveService._cfg.erase_section_key(SaveService.META, "crash_story_v3_action")
	SaveService._cfg.set_value(SaveService.META, "schema", 2)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "name", "Player2")
	SaveService._cfg.set_value(SaveService.PROGRESS, "points", 50)
	SaveService._cfg.set_value(SaveService.PROGRESS, "answered", 5)
	SaveService._cfg.set_value(SaveService.LEVELS, "sim_01", {"cleared": true, "attempts": 1, "stars": 5})
	SaveService._cfg.set_value(SaveService.BADGES, "badge_jungle", true)
	SaveService._cfg.set_value(SaveService.GROUP, "players", [{"name":"G","points":10,"correct":1,"wrong":0,"answered":1,"earned":["sim_01"],"survivor":"aivan"}])
	SaveService._cfg.set_value(SaveService.GROUP, "active", 0)
	SaveService._migrate_to_latest(2)
	_check(SaveService.crash_story_seen() == true, "migration v3b: legitimate progressed player keeps crash_story_seen=true (no unnecessary repeat)")
	_check(int(SaveService._cfg.get_value(SaveService.PROGRESS, "points", 0)) == 50, "migration v3b: points preserved")
	_check(SaveService.is_cleared("sim_01"), "migration v3b: level progress preserved")
	_check(SaveService.badge_earned("badge_jungle"), "migration v3b: badges preserved")
	_check(SaveService.group_players().size() == 1, "migration v3b: group players preserved")
	_check(SaveService.player_name() == "Player2", "migration v3b: identity preserved")
	_check(String(SaveService._cfg.get_value(SaveService.META, "crash_story_v3_action", "")) == "preserved", "migration v3b: records preserved action")

	# v3: level-attempt evidence alone preserves (conservative).
	SaveService.reset_for_testing()
	SaveService._cfg.erase_section_key(SaveService.META, SaveService.CRASH_MIGRATION_V3_KEY)
	SaveService._cfg.erase_section_key(SaveService.META, "crash_story_v3_action")
	SaveService._cfg.set_value(SaveService.META, "schema", 2)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", true)
	SaveService._cfg.set_value(SaveService.LEVELS, "sim_02", {"cleared": false, "attempts": 1, "wrong": 1})
	SaveService._migrate_to_latest(2)
	_check(SaveService.crash_story_seen() == true, "migration v3c: gameplay attempt evidence preserves crash_story_seen")

	# v3: session progress evidence preserves.
	SaveService.reset_for_testing()
	SaveService._cfg.erase_section_key(SaveService.META, SaveService.CRASH_MIGRATION_V3_KEY)
	SaveService._cfg.erase_section_key(SaveService.META, "crash_story_v3_action")
	SaveService._cfg.set_value(SaveService.META, "schema", 2)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", true)
	SaveService._cfg.set_value(SaveService.SESSIONS, "simile_1", {"learn": true})
	SaveService._migrate_to_latest(2)
	_check(SaveService.crash_story_seen() == true, "migration v3d: session progress preserves crash_story_seen")

	# v3: crash_story_seen=false not touched; intro_seen=false not wrongly cleared.
	SaveService.reset_for_testing()
	SaveService._cfg.erase_section_key(SaveService.META, SaveService.CRASH_MIGRATION_V3_KEY)
	SaveService._cfg.erase_section_key(SaveService.META, "crash_story_v3_action")
	SaveService._cfg.set_value(SaveService.META, "schema", 2)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._migrate_to_latest(2)
	_check(SaveService.crash_story_seen() == false and SaveService.intro_seen() == false, "migration v3e: new/false states preserved")

	# v4: the crash-site flag is NEVER auto-granted by migration.
	SaveService.reset_for_testing()
	SaveService._cfg.erase_section_key(SaveService.META, SaveService.CRASH_SITE_MIGRATION_V4_KEY)
	SaveService._cfg.erase_section_key(SaveService.META, "crash_site_v4_action")
	SaveService._cfg.set_value(SaveService.META, "schema", 3)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", true)
	SaveService._cfg.set_value(SaveService.LEVELS, "sim_03", {"cleared": true, "attempts": 2, "stars": 3})
	SaveService._migrate_to_latest(3)
	_check(SaveService.crash_site_seen() == false, "migration v4a: crash_site_seen is NOT auto-granted by progress evidence")
	_check(String(SaveService._cfg.get_value(SaveService.META, "crash_site_v4_action", "")) == "crash_site_required", "migration v4b: records crash_site_required")

	# v5: revoke the erroneous v4 grandfathering (grandfathered by progress -> flag set).
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.META, "schema", 4)
	SaveService._cfg.set_value(SaveService.META, SaveService.CRASH_SITE_MIGRATION_V4_KEY, true)
	SaveService._cfg.set_value(SaveService.META, "crash_site_v4_action", "preserved_has_progress")
	SaveService._cfg.erase_section_key(SaveService.META, SaveService.CRASH_SITE_MIGRATION_V5_KEY)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", true)
	SaveService._cfg.set_value(SaveService.LEVELS, "sim_04", {"cleared": true, "attempts": 1})
	SaveService._migrate_to_latest(4)
	_check(SaveService.crash_site_seen() == false, "migration v5a: auto-grandfathered crash_site_seen is revoked (client's bypass)")
	_check(String(SaveService._cfg.get_value(SaveService.META, "crash_site_v5_action", "")) == "revoked_grandfathered", "migration v5b: records revoked_grandfathered")

	# v5: legitimately completed Chapter 1 (no v4 grandfathering stamp) is preserved.
	SaveService.reset_for_testing()
	SaveService._cfg.set_value(SaveService.META, "schema", 4)
	SaveService._cfg.set_value(SaveService.META, SaveService.CRASH_SITE_MIGRATION_V4_KEY, true)
	SaveService._cfg.set_value(SaveService.META, "crash_site_v4_action", "crash_site_required")
	SaveService._cfg.erase_section_key(SaveService.META, SaveService.CRASH_SITE_MIGRATION_V5_KEY)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", true)
	SaveService._cfg.set_value(SaveService.LEVELS, "sim_05", {"cleared": true, "attempts": 1})
	SaveService._migrate_to_latest(4)
	_check(SaveService.crash_site_seen() == true, "migration v5c: legitimate Chapter 1 completion preserved (no false re-gate)")

func _open_crash_site_story() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn")
	var crash := _find_crash_marker(get_tree().current_scene)
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout

func _test_abandoned_flows() -> void:
	# Crash Site: abandon before completion -> stays available; re-enter shows it again.
	await _open_crash_site_story()
	_check(_scene_name() == "StoryIntroScreen", "abandon-story: Crash Site opens its own scene")
	_check(_press_text(get_tree().current_scene, "BACK TO MAP"), "abandon-story: BACK TO MAP control works")
	await get_tree().create_timer(0.45).timeout
	_check(_scene_name() == "WorldMapScreen", "abandon-story: BACK TO MAP returns to world map")
	_check(not SaveService.crash_story_seen(), "abandon-story: crash_story_seen not set")
	_check(SaveService.intro_seen(), "abandon-story: intro_seen preserved")
	var crash := _find_crash_marker(get_tree().current_scene)
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "StoryIntroScreen", "abandon-story: re-enter Crash Site shows the story again")

	# Crash Site completion opens SIMILE mission map (separate from mini-lessons).
	await _open_crash_site_story()
	_check(_scene_name() == "StoryIntroScreen", "crash-story-yes: crash site open before completion")
	var crash_adv := await _finish_crash_site()
	_check(crash_adv != null, "crash-story-yes: reached Continue Adventure ending")
	if crash_adv:
		crash_adv.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "crash-story-yes: opens SIMILE mission map")
	_check(Flow.figure == "simile", "crash-story-yes: targets SIMILE")
	_check(SaveService.crash_story_seen(), "crash-story-yes: sets crash_story_seen")
	_check(SaveService.intro_seen(), "crash-story-yes: preserves intro_seen")
	_check(not Flow.crash_intro_pending, "crash-story-yes: consumes pending")

	# Completed Crash Site does not repeat story unnecessarily.
	await _goto("res://scenes/world_map/world_map.tscn")
	crash = _find_crash_marker(get_tree().current_scene)
	if crash:
		crash.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(_scene_name() == "MissionMapScreen", "crash-story-done: re-enter resumes SIMILE map, no repeat")

	# Mini Lesson Introduction abandon/resume (pre-map flow, 6 pages).
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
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
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	Flow.crash_intro_pending = true
	Flow.from_crash_site = true
	await _goto("res://scenes/world_map/world_map.tscn")
	var sim := get_tree().current_scene.find_child("Marker_simile", true, false) as TextureButton
	if sim:
		sim.emit_signal("pressed")
		await get_tree().create_timer(0.55).timeout
	_check(_scene_name() in ["MissionMapScreen", "StoryIntroScreen", "MiniLessonScreen"],
		"stale-pending: selecting another mission opens its mission path (got %s)" % _scene_name())
	_check(Flow.figure == "simile", "stale-pending: mission target correct")
	_check(not Flow.crash_intro_pending, "stale-pending: mission navigation clears stale crash intro pending")



func _test_start_adventure_flow() -> void:
	# 1. New player establishes identity via Name screen -> Mini Lesson directly
	#    (identity persisted; Home must NOT appear between Name and Mini Lesson;
	#     see flow_test for the lessons->map journey).
	SaveService.reset_for_testing()
	SaveService.set_identity("New", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
	SaveService._flush()
	await _goto("res://scenes/name/name.tscn")
	var name_screen := get_tree().current_scene
	if name_screen and name_screen.has_method("_on_identity_ok"):
		var le: LineEdit = null
		for c in name_screen.find_children("*", "LineEdit", true, false):
			le = c; break
		if le: le.text = "Tester"
		name_screen.call("_on_identity_ok")
		await get_tree().create_timer(0.55).timeout
	_check(_scene_name() == "LessonsScreen", "start-adventure: new player identity entry routes directly to Mini Lesson (not Home)")

	# 2. NEXT advances through all 6 pages of the Mini Lesson Introduction; final START opens Main Adventure Map.
	#    (Driven directly from lessons.tscn, matching the abandon-lesson blocks.)
	SaveService.reset_for_testing()
	SaveService.set_identity("New", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
	SaveService._flush()
	Flow.clear_crash_intro()
	await _goto("res://scenes/lessons/lessons.tscn")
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
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	await _goto("res://scenes/name/name.tscn")
	var ns2 := get_tree().current_scene
	var le2: LineEdit = null
	for c in ns2.find_children("*", "LineEdit", true, false): le2 = c; break
	if le2: le2.text = "OldPlayer"
	if ns2 and ns2.has_method("_on_identity_ok"): ns2.call("_on_identity_ok")
	await get_tree().create_timer(0.55).timeout
	_check(_scene_name() == "WorldMapScreen", "returning: intro_seen player identity entry routes directly to World Map (not Home)")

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

func _transition_modal(root: Node) -> Control:
	if root == null: return null
	return root.find_child("AdventureTransitionModal", true, false) as Control

func _clear_figure(figure: String) -> void:
	for q in Content.questions(figure):
		SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
	SaveService._flush()

func _open_session_end(session_num: int, setup_complete_figure: String = "") -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	if setup_complete_figure != "":
		_clear_figure(setup_complete_figure)
	var sess := Content.session(session_num)
	var sid := String(sess.get("id", ""))
	# mark session cleared/learned/explored for stable session-end state
	for q in Content.session_questions(sess):
		SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
	SaveService._flush()
	if sid != "":
		SaveService.mark_learned(sid)
		SaveService.mark_explored(sid)
	Flow.set_session(session_num)
	await _goto("res://scenes/session_end/session_end.tscn", 0.45)

func _test_transition_modals() -> void:
	# 1. CRASH SITE opens its own scene (regression guard, updated to the
	# cinematic crash-site experience; the old modal overlay is retired).
	await _open_crash_site_story()
	_check(_scene_name() == "StoryIntroScreen", "crash-site: opens the Crash Site experience")
	_press_text(get_tree().current_scene, "BACK TO MAP")
	await get_tree().create_timer(0.35).timeout

	# 2-3. Simile completion shows correct congratulations modal; Metaphor map does not open before confirmation.
	await _open_session_end(3, "simile")
	_check(_scene_name() == "SessionEndScreen", "T1 simile-complete: session end loads (S3, all simile cleared)")
	_check(Progress.mission_complete("simile"), "T1 simile-complete: genuine simile mission completion")
	var sbtn := _find_any_button(get_tree().current_scene, ["NEXT", "FINISH"])
	_check(sbtn != null, "T1 simile-complete: session end has action")
	if sbtn: sbtn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	_check(_scene_name() == "SessionEndScreen", "T1: stays on session end while modal overlay shown (no abrupt map change)")
	var tm := _transition_modal(get_tree().current_scene)
	_check(tm != null, "T2: Simile completion shows congratulations/transition modal")
	if tm:
		var pbtn := tm.find_child("PrimaryButton", true, false) as Button
		var ptxt := pbtn.text if pbtn else ""
		_check(ptxt.to_upper().find("METAPHOR") != -1 or ptxt.to_upper().find("START") != -1, "T2: modal primary action starts Metaphor adventure (got '%s')" % ptxt)
	_check(_scene_name() != "MissionMapScreen" or (tm != null), "T3: Metaphor mission map does not open before modal confirmation")
	# 8/close behavior: secondary closes to world map without acknowledging next-adventure intro
	if tm:
		var sec := tm.find_child("SecondaryButton", true, false) as Button
		if sec: sec.emit_signal("pressed")
		await get_tree().create_timer(0.45).timeout
	_check(_scene_name() == "WorldMapScreen", "T8a: secondary closes modal and returns safely")
	_check(not SaveService.transition_acknowledged("simile_to_metaphor"), "T8b: secondary does not acknowledge transition")
	_check(Progress.mission_complete("simile"), "T8c: mission completion remains genuine (not revoked)")
	# reopen session end -> modal appears again (not acknowledged)
	Flow.set_session(3)
	await _goto("res://scenes/session_end/session_end.tscn", 0.45)
	sbtn = _find_any_button(get_tree().current_scene, ["NEXT", "FINISH"])
	if sbtn: sbtn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	tm = _transition_modal(get_tree().current_scene)
	_check(tm != null, "T9a: unacknowledged transition modal reappears after interruption/close")
	# confirm primary
	if tm:
		var pbtn := tm.find_child("PrimaryButton", true, false) as Button
		if pbtn: pbtn.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(SaveService.transition_acknowledged("simile_to_metaphor"), "T9b: primary confirmation persists transition acknowledgement")
	_check(Progress.mission_complete("metaphor") == false, "T5 guard: confirming Simile transition does not complete Metaphor")
	_check(_scene_name() != "SessionEndScreen", "T1-confirm: confirmation advances from session end")

	# 4. Metaphor completion shows its own modal.
	await _open_session_end(6, "simile")
	_clear_figure("metaphor")
	# rebuild S6 session end context with metaphor complete
	Flow.set_session(6)
	await _goto("res://scenes/session_end/session_end.tscn", 0.45)
	_check(Progress.mission_complete("metaphor"), "T4 setup: genuine metaphor completion")
	sbtn = _find_any_button(get_tree().current_scene, ["NEXT", "FINISH"])
	if sbtn: sbtn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	tm = _transition_modal(get_tree().current_scene)
	_check(tm != null, "T4: Metaphor completion shows its own transition modal")
	if tm:
		var pbtn := tm.find_child("PrimaryButton", true, false) as Button
		_check(pbtn != null and pbtn.text.to_upper().find("PERSON") != -1 or (pbtn != null and pbtn.text.to_upper().find("START") != -1), "T4b: modal targets Personification")
		pbtn = tm.find_child("PrimaryButton", true, false) as Button
		if pbtn: pbtn.emit_signal("pressed")
		await get_tree().create_timer(0.45).timeout
	_check(SaveService.transition_acknowledged("metaphor_to_personification"), "T4c: metaphor transition acknowledgement persisted")
	_check(not Progress.mission_complete("personification"), "T5: Personification not unlocked/completed prematurely by metaphor confirmation")

	# 5b. Repair Mission (Personification) completion -> Mastery gameplay connection.
	_clear_figure("personification")
	Flow.set_session(9)
	await _goto("res://scenes/session_end/session_end.tscn", 0.45)
	_check(Progress.mission_complete("personification"), "repair-complete: genuine Repair (Personification) completion")
	sbtn = _find_any_button(get_tree().current_scene, ["NEXT", "FINISH"])
	if sbtn: sbtn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	tm = _transition_modal(get_tree().current_scene)
	_check(tm != null, "repair-complete: Repair completion shows transition modal")
	if tm:
		var rpbtn := tm.find_child("PrimaryButton", true, false) as Button
		_check(rpbtn != null and rpbtn.text.to_upper().find("MASTERY") != -1, "repair-complete: modal targets Mastery (Repair -> Mastery)")
		if rpbtn: rpbtn.emit_signal("pressed")
		await get_tree().create_timer(0.55).timeout
	_check(SaveService.transition_acknowledged("personification_to_mastery"), "repair-complete: personification_to_mastery acknowledged")
	_check(_scene_name() == "WorldMapScreen", "repair-complete: confirmation continues to World Map")
	_check(Flow.figure == "mastery" and Flow.session_index == 10, "repair-complete: Flow set to Mastery session 10")
	_check(not Progress.mission_complete("mastery"), "repair-complete guard: Mastery not auto-completed by transition")
	var rmark := get_tree().current_scene.find_child("Marker_mastery", true, false) as TextureButton
	if rmark: rmark.emit_signal("pressed")
	await get_tree().create_timer(0.55).timeout
	_check(_scene_name() == "MasteryScreen", "repair-complete: Mastery marker opens Mastery screen (connection continues)")

	# 6. Mastery completion correctly recognized (genuine only).
	await _open_session_end(10, "simile")
	_clear_figure("metaphor"); _clear_figure("personification"); _clear_figure("mastery")
	Flow.set_session(10)
	await _goto("res://scenes/session_end/session_end.tscn", 0.45)
	_check(Progress.mission_complete("mastery"), "T6 setup: genuine mastery completion")
	sbtn = _find_any_button(get_tree().current_scene, ["NEXT", "FINISH"])
	if sbtn: sbtn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	tm = _transition_modal(get_tree().current_scene)
	_check(tm != null, "T6: Mastery completion shows transition/completion modal")
	if tm:
		var pbtn := tm.find_child("PrimaryButton", true, false) as Button
		if pbtn: pbtn.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	_check(SaveService.transition_acknowledged("mastery_complete"), "T6b: mastery completion acknowledgement persisted")

	# 7. Finale/whole-game completion not falsely marked by single mission.
	SaveService.reset_for_testing(); SaveService.set_identity("T","aivan","solo"); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	_clear_figure("simile")
	_check(Progress.mission_complete("simile"), "T7a: simile complete alone")
	_check(not Progress.mission_complete("mastery"), "T7b: mastery not complete from simile alone")
	_check(not Progress.mission_complete("personification"), "T7c: personification not complete from simile alone")

	# 10. App restart while modal pending handled (no ack -> modal can appear again; completion persists).
	await _open_session_end(3, "simile")
	sbtn = _find_any_button(get_tree().current_scene, ["NEXT", "FINISH"])
	if sbtn: sbtn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	tm = _transition_modal(get_tree().current_scene)
	_check(tm != null, "T10a: modal pending shown")
	# simulate restart: reload scene context without ack
	await _goto("res://scenes/home/home.tscn", 0.35)
	Flow.set_session(3)
	await _goto("res://scenes/session_end/session_end.tscn", 0.45)
	sbtn = _find_any_button(get_tree().current_scene, ["NEXT", "FINISH"])
	if sbtn: sbtn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	_check(_transition_modal(get_tree().current_scene) != null, "T10b: restart while pending (unacknowledged) shows modal again safely")
	_check(Progress.mission_complete("simile"), "T10c: genuine completion persisted across restart simulation")

	# 11. Solo progression works (modal path).
	SaveService.reset_for_testing(); SaveService.set_identity("Solo","aivan","solo"); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	_clear_figure("simile")
	Flow.set_session(3); await _goto("res://scenes/session_end/session_end.tscn", 0.45)
	sbtn = _find_any_button(get_tree().current_scene, ["NEXT","FINISH"])
	if sbtn: sbtn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	tm = _transition_modal(get_tree().current_scene)
	if tm:
		var pb := tm.find_child("PrimaryButton", true, false) as Button
		if pb: pb.emit_signal("pressed")
		await get_tree().create_timer(0.45).timeout
	_check(SaveService.mode() == "solo" and SaveService.transition_acknowledged("simile_to_metaphor"), "T11: solo progression modal confirm works")

	# 12. Group progression works.
	SaveService.reset_for_testing(); SaveService.set_identity("G1","aivan","group")
	SaveService.set_group_players([{"name":"A","survivor":"aivan"},{"name":"B","survivor":"ruby"}])
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	_clear_figure("simile")
	Flow.set_session(3); await _goto("res://scenes/session_end/session_end.tscn", 0.45)
	sbtn = _find_any_button(get_tree().current_scene, ["NEXT","FINISH"])
	if sbtn: sbtn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	tm = _transition_modal(get_tree().current_scene)
	if tm:
		var pb := tm.find_child("PrimaryButton", true, false) as Button
		if pb: pb.emit_signal("pressed")
		await get_tree().create_timer(0.45).timeout
	_check(SaveService.mode() == "group" and SaveService.group_players().size() == 2 and SaveService.transition_acknowledged("simile_to_metaphor"), "T12: group progression modal confirm works, group identity preserved")

	# 13. No duplicate completion states/rewards (ack idempotent; mission complete not duplicated).
	SaveService.reset_for_testing(); SaveService.set_identity("T","aivan","solo"); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	_clear_figure("simile")
	SaveService.acknowledge_transition("simile_to_metaphor")
	SaveService.acknowledge_transition("simile_to_metaphor")
	_check(SaveService.transition_acknowledged("simile_to_metaphor"), "T13a: duplicate ack idempotent")
	Flow.set_session(3); await _goto("res://scenes/session_end/session_end.tscn", 0.45)
	sbtn = _find_any_button(get_tree().current_scene, ["NEXT","FINISH"])
	if sbtn: sbtn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	_check(_transition_modal(get_tree().current_scene) == null, "T13b: acknowledged transition modal not repeated")

	# 14. Existing unrelated navigation remains intact.
	SaveService.reset_for_testing(); SaveService.set_identity("T","aivan","solo"); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	_clear_figure("simile")
	await _goto("res://scenes/world_map/world_map.tscn")
	var meta_m := get_tree().current_scene.find_child("Marker_metaphor", true, false) as TextureButton
	if meta_m:
		meta_m.emit_signal("pressed")
		await get_tree().create_timer(0.55).timeout
	_check(_scene_name() in ["MissionMapScreen","StoryIntroScreen","MiniLessonScreen","WorldMapScreen"], "T14: unrelated metaphor navigation intact (got %s)" % _scene_name())

func _run() -> void:
	_test_migration()
	await _test_abandoned_flows()
	await _test_transition_modals()
	await _test_start_adventure_flow()
	print("NAV STAB SUMMARY: %d checks, %d failed" % [_checks, _failures])
	get_tree().quit(0 if _failures == 0 else 1)
