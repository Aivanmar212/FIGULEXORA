extends Node
## Flow validator (dev harness, headless-safe). Matches corrected client flow:
## Mini Lesson Introduction (6 pages, NEXT/SKIP) -> Main Adventure Map.
## Crash Site Story (separate) YES -> SIMILE mission map.

var _failures := 0
var _checks := 0
var _elapsed := 0.0
var _done := false

func _ready() -> void:
	if OS.get_cmdline_user_args().find("--flow-test") == -1:
		set_process(false)
		return
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "FlowTestAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	_run()

func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _elapsed > 150.0:
		print("FLOW TEST FAIL: watchdog timeout (a step never completed)")
		get_tree().quit(2)

func _check(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("FLOW TEST PASS: ", label)
	else:
		_failures += 1
		print("FLOW TEST FAIL: ", label)

func _goto(path: String, settle: float = 0.35) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
	await get_tree().create_timer(settle).timeout

func _find_button_with_text(root: Node, text: String) -> Button:
	if root == null: return null
	for child in root.find_children("*", "Button", true, false):
		var b := child as Button
		if b and b.text == text:
			return b
	return null

func _run() -> void:
	SaveService.reset_for_testing()
	Flow.clear_crash_intro()

	# --- 1. Mini Lesson Introduction: 6 stages (YES,START,NEXT,NEXT,NEXT,START), SKIP visible ---
	await _goto("res://scenes/lessons/lessons.tscn")
	var lessons := get_tree().current_scene
	_check(lessons != null and lessons.name == "LessonsScreen", "mini lesson intro loads")
	_check(_find_button_with_text(lessons, "SKIP") != null, "mini lesson has visible SKIP")
	_check(lessons.find_child("PageIndicator", true, false) != null, "mini lesson has page progress indicator")
	var step_labels := [["YES","NEXT","BEGIN"], ["START","NEXT"], ["NEXT"], ["NEXT"], ["NEXT"]]
	for i in range(step_labels.size()):
		lessons = get_tree().current_scene
		var next_btn: Button = null
		for t in step_labels[i]:
			next_btn = _find_button_with_text(lessons, String(t))
			if next_btn: break
		_check(next_btn != null, "mini lesson stage %d has advance control" % (i + 1))
		if next_btn == null: break
		next_btn.emit_signal("pressed")
		await get_tree().create_timer(0.32).timeout
	lessons = get_tree().current_scene
	var start_btn := _find_button_with_text(lessons, "START")
	if start_btn == null: start_btn = _find_button_with_text(lessons, "CONTINUE")
	_check(start_btn != null, "mini lesson final page has START/CONTINUE")
	if start_btn: start_btn.emit_signal("pressed")
	await get_tree().create_timer(0.45).timeout
	var current := get_tree().current_scene
	_check(current != null and current.name == "WorldMapScreen", "mini lessons complete -> Main Adventure Map (got %s)" % (current.name if current else "none"))
	_check(SaveService.intro_seen(), "completing mini lessons sets intro_seen")
	_check(not SaveService.crash_story_seen(), "completing mini lessons does not set crash_story_seen")

	# --- 2. Crash Site: cinematic story + first mini-lesson (SIMILE), no quiz ---
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(false); SaveService.set_crash_site_seen(false)
	Flow.story_intro_id = "plane_crash"
	Flow.story_next_scene = "res://scenes/mission_map/mission_map.tscn"
	Flow.from_crash_site = true
	Flow.figure = "simile"; Flow.set_session(1); Flow.entry_level = 0
	await _goto("res://scenes/story/story_intro.tscn")
	var story := get_tree().current_scene
	_check(story != null and story.name == "StoryIntroScreen", "crash site scene loads (got %s)" % (story.name if story else "none"))
	_check(not SaveService.crash_story_seen(), "crash site starts unseen")
	var adventure: Button = null
	for i in range(40):
		story = get_tree().current_scene
		var found := story.find_child("ContinueAdventureButton", true, false) if story else null
		if found != null:
			adventure = found as Button
			break
		var nxt := story.find_child("NextButton", true, false) if story else null
		if nxt == null:
			break
		(nxt as Button).emit_signal("pressed")
		await get_tree().create_timer(0.15).timeout
	_check(adventure != null, "crash site reaches its Continue Adventure ending")
	if adventure: adventure.emit_signal("pressed")
	await get_tree().create_timer(0.5).timeout
	current = get_tree().current_scene
	_check(current != null and current.name == "MissionMapScreen", "crash site ending -> SIMILE mission map (got %s)" % (current.name if current else "none"))
	_check(Flow.figure == "simile", "crash site ending targets SIMILE")
	_check(SaveService.crash_story_seen(), "crash site completion sets crash_story_seen")
	_check(SaveService.intro_seen(), "crash site completion preserves intro_seen")

	# --- 3. Home plank bar navigation ---
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	Flow.clear_crash_intro()
	await _goto("res://scenes/home/home.tscn")
	var home := get_tree().current_scene
	_check(home != null and home.name == "HomeScreen", "home loads")
	for pair in [["HowToButton", "HowToScreen"], ["BadgesButton", "BadgesScreen"], ["ProgressButton", "ProgressScreen"], ["BagButton", "BagScreen"]]:
		var btn := home.find_child(String(pair[0]), true, false) as Button
		_check(btn != null, "home plank button %s exists" % pair[0])
		if btn == null:
			continue
		btn.emit_signal("pressed")
		await get_tree().create_timer(0.4).timeout
		var now := get_tree().current_scene
		_check(now != null and now.name == String(pair[1]), "home plank %s -> %s (got %s)" % [pair[0], pair[1], now.name if now else "none"])
		await _goto("res://scenes/home/home.tscn", 0.3)
		home = get_tree().current_scene

	# --- 4. Settings open/close round trip ---
	var gear := home.find_child("SettingsButton", true, false) as Button
	_check(gear != null, "home gear button exists")
	if gear:
		gear.emit_signal("pressed")
		await get_tree().create_timer(0.4).timeout
		_check(get_tree().current_scene != null and get_tree().current_scene.name == "SettingsScreen", "gear opens settings")
		var close_btn := get_tree().current_scene.find_child("CloseButton", true, false) as Button
		_check(close_btn != null, "settings close button exists")
		if close_btn: close_btn.emit_signal("pressed")
		await get_tree().create_timer(0.4).timeout
		_check(get_tree().current_scene != null and get_tree().current_scene.name == "HomeScreen", "settings X returns Home")

	# --- 5. Survivor selection: all 8 cards exist ---
	await _goto("res://scenes/survivor/survivor.tscn")
	var survivor := get_tree().current_scene
	var card_count := 0
	for entry in GameData.characters():
		var id := String(entry.get("id", ""))
		if survivor and survivor.find_child("SurvivorCard_" + id, true, false) != null:
			card_count += 1
	_check(card_count == 8, "all eight survivor cards exist (found %d)" % card_count)

	# --- 6. Local save integrity ---
	var before := SaveService.points()
	SaveService.record_answer(true, 10)
	_check(SaveService.points() == before + 10, "save records a correct answer (+10)")
	SaveService.reset_for_testing()
	_check(SaveService.points() == 0 and SaveService.correct() == 0, "save reset restores zeros")

	print("FLOW TEST SUMMARY: %d checks, %d failed" % [_checks, _failures])
	_done = true
	get_tree().quit(0 if _failures == 0 else 1)
