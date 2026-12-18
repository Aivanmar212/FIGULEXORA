extends Node
## Illustrated World Map contract + navigation regression.
## QA profile only; production save is never touched.
## Run:
##   Godot --headless --path D:\FIGURIXORA res://tools/world_map_illustrated_test.tscn \
##        -- --qa-fresh-profile --qa-fresh-reset --qa-worldmap-test

var _failures := 0
var _checks := 0
var _elapsed := 0.0
var _done := false

const MAP := "res://scenes/world_map/world_map.tscn"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.find("--qa-worldmap-test") == -1:
		set_process(false)
		return
	if args.find("--qa-fresh-profile") == -1:
		print("WORLDMAP TEST ABORT: refusing to run without --qa-fresh-profile")
		get_tree().quit(3)
		return
	_bootstrap.call_deferred()


func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "WorldMapTestAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	_run()


func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _elapsed > 180.0:
		print("WORLDMAP TEST FAIL: watchdog timeout")
		get_tree().quit(2)


func _check(cond: bool, label: String) -> void:
	_checks += 1
	print(("WORLDMAP PASS: " if cond else "WORLDMAP FAIL: ") + label)
	if not cond:
		_failures += 1


func _goto(path: String, settle: float = 0.5) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
	await get_tree().create_timer(settle).timeout


func _scene_name() -> String:
	return get_tree().current_scene.name if get_tree().current_scene else "none"


func _named(root: Node, n: String) -> Node:
	return root.find_child(n, true, false) if root else null


func _complete_figure(figure: String) -> void:
	for q in Content.questions(figure):
		SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id", "")),
				{"cleared": true, "attempts": 1, "stars": 5, "first_try": true})
	SaveService._flush()


func _reset(intro_seen: bool, crash_seen: bool) -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("QAMap", "aivan", "solo")
	SaveService.set_intro_seen(intro_seen)
	SaveService.set_crash_story_seen(crash_seen); SaveService.set_crash_site_seen(crash_seen)
	SaveService.set_intro_lesson_page(0)
	Flow.clear_crash_intro()


func _press_marker(id: String) -> bool:
	var m := _named(get_tree().current_scene, "Marker_" + id) as TextureButton
	if m == null:
		return false
	m.emit_signal("pressed")
	return true


func _status_text(id: String) -> String:
	var s := _named(get_tree().current_scene, "Status_" + id) as Label
	return s.text if s else ""


func _toast() -> bool:
	return _named(get_tree().current_scene, "Toast") != null


func _run() -> void:
	_check(SaveService.is_qa_profile(), "profile: QA save profile is active")
	var spath := SaveService.resolved_save_path() if SaveService.has_method("resolved_save_path") else ""
	_check(spath.find("figulexora_qa_fresh") != -1, "profile: isolated QA save file (%s)" % spath)

	# ---------------------------------------------------------------- fresh state
	_reset(true, false)
	await _goto(MAP)
	_check(_scene_name() == "WorldMapScreen", "fresh: illustrated World Map loads")
	for id in ["simile", "metaphor", "personification", "mastery", "home"]:
		var m := _named(get_tree().current_scene, "Marker_" + id) as TextureButton
		_check(m != null, "contract: Marker_%s exists (TextureButton)" % id)
	_check(_named(get_tree().current_scene, "LandmarkCrash") != null, "contract: LandmarkCrash holder exists")
	for id in ["BagButton", "BadgesButton", "HowToPlayButton", "SettingsButton", "HomeButton"]:
		_check(_named(get_tree().current_scene, id) != null, "contract: %s exists" % id)
	_check(_named(get_tree().current_scene, "JourneyTracker") != null, "nav: JourneyTracker panel exists")
	_check(_named(get_tree().current_scene, "JourneyButton") != null, "nav: JourneyButton exists")
	_check(_named(get_tree().current_scene, "GuideCharacter") != null, "visual: explorer guide present")
	_check(_named(get_tree().current_scene, "BottomBar") != null, "nav: BottomBar present")

	# Locked chain: the Crash Site gates Jungle Mission; everything downstream stays locked.
	_check(_status_text("simile") == "LOCKED", "fresh: SIMILE locked until the Crash Site story completes")
	_check(_status_text("metaphor") == "LOCKED", "fresh: METAPHOR locked")
	_check(_status_text("personification") == "LOCKED", "fresh: PERSONIFICATION locked")
	_check(_status_text("mastery") == "LOCKED", "fresh: MASTERY locked")
	_check(_status_text("home") == "LOCKED", "fresh: HOME locked")

	# Locked press must not navigate and must surface a toast.
	for id in ["simile", "metaphor", "personification", "mastery", "home"]:
		_press_marker(id)
		await get_tree().create_timer(0.35).timeout
		_check(_scene_name() == "WorldMapScreen", "lock: %s press stays on World Map" % id)
		_check(_toast(), "lock: %s press shows guidance toast" % id)

	# ---------------------------------------------------------------- bottom nav
	for pair in [["BagButton", "BagScreen"], ["BadgesButton", "BadgesScreen"],
			["HowToPlayButton", "HowToScreen"], ["JourneyButton", "ProgressScreen"]]:
		await _goto(MAP)
		var btn := _named(get_tree().current_scene, pair[0]) as Button
		_check(btn != null, "nav: %s reachable from World Map" % pair[0])
		if btn == null:
			continue
		btn.emit_signal("pressed")
		await get_tree().create_timer(0.55).timeout
		_check(_scene_name() == pair[1], "nav: %s -> %s (got %s)" % [pair[0], pair[1], _scene_name()])
		_check(Flow.return_scene == MAP, "nav: %s sets World Map as return scene" % pair[0])

	# ---------------------------------------------------------------- progression
	_reset(true, true)
	_check(_status_text("simile") != "LOCKED", "crash-site-done: SIMILE unlocks once the Crash Site completes")
	_complete_figure("simile")
	await _goto(MAP)
	_check(_status_text("simile") == "DONE", "progress: SIMILE shows DONE")
	_check(_status_text("metaphor") != "LOCKED", "progress: METAPHOR unlocks after SIMILE")
	_check(_status_text("personification") == "LOCKED", "progress: PERSONIFICATION still locked")
	var journey := _named(get_tree().current_scene, "JourneyTracker")
	var jtext := ""
	if journey:
		for l in journey.find_children("*", "Label", true, false):
			if l and l.visible:
				jtext += l.text
	_check(jtext.find("1 / 5") != -1, "nav: journey shows 1 / 5 after SIMILE")

	_complete_figure("metaphor")
	await _goto(MAP)
	_check(_status_text("personification") != "LOCKED", "progress: PERSONIFICATION unlocks after METAPHOR")
	_check(_status_text("mastery") == "LOCKED", "progress: MASTERY still locked")

	_complete_figure("personification")
	await _goto(MAP)
	_check(_status_text("mastery") != "LOCKED", "progress: MASTERY unlocks after PERSONIFICATION")
	_check(_status_text("home") == "LOCKED", "progress: HOME still locked")

	_complete_figure("mastery")
	await _goto(MAP)
	_check(_status_text("home") == "FINISH", "progress: HOME shows FINISH after MASTERY")
	journey = _named(get_tree().current_scene, "JourneyTracker")
	jtext = ""
	if journey:
		for l in journey.find_children("*", "Label", true, false):
			if l and l.visible:
				jtext += l.text
	_check(jtext.find("5 / 5") != -1, "nav: journey shows 5 / 5 after MASTERY")

	# ---------------------------------------------------------------- open routing
	_reset(true, true)
	_complete_figure("simile")
	await _goto(MAP)
	_press_marker("simile")
	await get_tree().create_timer(0.6).timeout
	_check(_scene_name() == "MissionMapScreen", "routing: SIMILE opens mission map")
	_check(Flow.figure == "simile", "routing: Flow.figure=simile")

	_reset(true, true)
	_complete_figure("simile")
	_complete_figure("metaphor")
	_complete_figure("personification")
	await _goto(MAP)
	_press_marker("mastery")
	await get_tree().create_timer(0.6).timeout
	_check(_scene_name() == "MasteryScreen", "routing: MASTERY opens mastery scene")
	_check(Flow.session_index == 10, "routing: MASTERY uses session 10")

	_reset(true, true)
	for fig in ["simile", "metaphor", "personification", "mastery"]:
		_complete_figure(fig)
	await _goto(MAP)
	_press_marker("home")
	await get_tree().create_timer(0.6).timeout
	_check(_scene_name() == "FinaleScreen", "routing: HOME opens finale")

	print("WORLDMAP TEST SUMMARY: %d checks, %d failed" % [_checks, _failures])
	_done = true
	get_tree().quit(0 if _failures == 0 else 1)
