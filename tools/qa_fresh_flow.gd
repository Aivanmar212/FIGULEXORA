extends Node
## Fresh QA flow validation (in-process real-scene interaction). Run with active save moved aside.
## -- --qa-fresh-flow  |  -- --capture-qa-fresh (saves screenshots)
var _failures := 0
var _checks := 0
var _capture := false
const OUT := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/fresh_player_flow_validation"

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.find("--qa-fresh-flow") == -1 and args.find("--capture-qa-fresh") == -1:
		set_process(false); return
	_capture = true # always capture for this validation
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new(); anchor.name = "QAFreshAnchor"
	get_tree().root.add_child(anchor); get_tree().current_scene = anchor
	DirAccess.make_dir_recursive_absolute(OUT)
	await _run()

func _check(cond: bool, label: String) -> void:
	_checks += 1
	print(("QA PASS: " if cond else "QA FAIL: ") + label)
	if not cond: _failures += 1

func _goto(path: String, settle: float = 0.5) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
	await get_tree().create_timer(settle).timeout

func _snap(name: String, wait_frames: int = 6) -> void:
	for _i in range(wait_frames): await get_tree().process_frame
	var vp := get_viewport()
	if vp == null or vp.get_texture() == null: return
	var img := vp.get_texture().get_image()
	if img: print("QA SHOT: ", OUT + "/" + name + ".png err=", img.save_png(OUT + "/" + name + ".png"))

func _scene() -> String:
	return get_tree().current_scene.name if get_tree().current_scene else "none"

func _btn(root: Node, text: String) -> Button:
	if root == null: return null
	for c in root.find_children("*", "Button", true, false):
		var b := c as Button
		if b and b.text == text: return b
	return null
func _named(root: Node, n: String) -> Node:
	return root.find_child(n, true, false) if root else null
func _press(root: Node, text: String) -> bool:
	var b := _btn(root, text)
	if b: b.emit_signal("pressed"); return true
	return false
func _advance(root: Node, labels: Array) -> bool:
	for t in labels:
		var b := _btn(root, String(t))
		if b: b.emit_signal("pressed"); return true
	return false

func _pick_survivor(name: String) -> void:
	var id := "aivan"
	for e in GameData.characters():
		if String(e.get("id","")) == id: break
	var card := _named(get_tree().current_scene, "SurvivorCard_" + id)
	if card == null:
		for e in GameData.characters():
			var c := _named(get_tree().current_scene, "SurvivorCard_" + String(e.get("id","")))
			if c: card = c; id = String(e.get("id","")); break
	if card:
		card.emit_signal("gui_input", InputEventMouseButton.new()) # fallback
		# call toggle if exposed
		var sc := get_tree().current_scene
		if sc and sc.has_method("_toggle_select"): sc.call("_toggle_select", id)
	await get_tree().create_timer(0.25).timeout
	var start := _named(get_tree().current_scene, "StartButton") as Button
	if start: start.emit_signal("pressed")
	await get_tree().create_timer(0.5).timeout

func _fill_name_and_start(who: String) -> void:
	var sc := get_tree().current_scene
	if sc == null: return
	var le: LineEdit = null
	for c in sc.find_children("*", "LineEdit", true, false): le = c; break
	if le: le.text = who
	# solo/group start methods
	if sc.has_method("_on_solo_start"): sc.call("_on_solo_start")
	elif sc.has_method("_on_group_next"):
		# group may need multiple steps; fill repeatedly
		for _i in range(5):
			if _scene() != "NameScreen": break
			le = null
			for c in get_tree().current_scene.find_children("*","LineEdit",true,false): le=c; break
			if le: le.text = who + str(_i+1)
			if get_tree().current_scene.has_method("_on_group_next"): get_tree().current_scene.call("_on_group_next")
			await get_tree().create_timer(0.35).timeout
		return
	await get_tree().create_timer(0.55).timeout

func _run() -> void:
	# 0. Fresh QA state assertions (active save was moved aside before launch).
	_check(SaveService.intro_seen() == false, "fresh: intro_seen=false")
	_check(SaveService.crash_story_seen() == false, "fresh: crash_story_seen=false")
	_check(SaveService.intro_lesson_page() == 0, "fresh: intro_lesson_page=0")
	_check(SaveService.points() == 0 and SaveService.correct() == 0, "fresh: no pre-awarded points/progress counters")
	_check(SaveService.figure_cleared_count("simile") == 0, "fresh: no mission progress")

	# 1. Normal startup entry point: splash.
	await _goto("res://scenes/splash/splash.tscn", 0.4)
	_check(_scene() == "SplashScreen", "startup: splash loads (normal entry)")
	await _snap("01_fresh_app_launch", 8)
	# advance splash
	var tap := _named(get_tree().current_scene, "TapToBegin") as Button
	if tap: tap.emit_signal("pressed")
	else:
		var scs := get_tree().current_scene
		if scs and scs.has_method("_go_home"): scs.call("_go_home")
	await get_tree().create_timer(0.6).timeout
	_check(_scene() == "HomeScreen", "startup: splash -> Home")

	# 2. Home SOLO -> survivor -> name.
	var solo := _named(get_tree().current_scene, "SoloButton") as Button
	_check(solo != null, "home: SOLO button exists")
	if solo: solo.emit_signal("pressed")
	await get_tree().create_timer(0.55).timeout
	_check(_scene() == "SurvivorScreen", "solo: Home -> Survivor selection")
	await _pick_survivor("aivan")
	_check(_scene() == "NameScreen", "solo: Survivor -> Name/Identity")
	await _snap("02_player_identity", 8)
	await _fill_name_and_start("QAPlayer")
	await get_tree().create_timer(0.2).timeout
	_check(_scene() == "LessonsScreen", "fresh solo: Name/START ADVENTURE -> Mini Lessons (NOT world map)")
	await _snap("03_mini_lesson_page1", 8)

	# 3. Six stages: YES, START, NEXT, NEXT, NEXT, START -> Main Adventure Map
	_advance(get_tree().current_scene, ["YES","NEXT"]); await get_tree().create_timer(0.35).timeout
	_check(_scene() == "LessonsScreen", "mini: stage 1 YES -> stage 2"); await _snap("04_mini_lesson_page2", 6)
	_advance(get_tree().current_scene, ["START","NEXT"]); await get_tree().create_timer(0.35).timeout
	_check(_scene() == "LessonsScreen", "mini: stage 2 START -> SIMILE"); await _snap("05_simile_lesson", 6)
	_advance(get_tree().current_scene, ["NEXT"]); await get_tree().create_timer(0.35).timeout
	_check(_scene() == "LessonsScreen", "mini: SIMILE NEXT -> METAPHOR"); await _snap("06_metaphor_lesson", 6)
	_advance(get_tree().current_scene, ["NEXT"]); await get_tree().create_timer(0.35).timeout
	_check(_scene() == "LessonsScreen", "mini: METAPHOR NEXT -> PERSONIFICATION"); await _snap("07_personification_lesson", 6)
	_advance(get_tree().current_scene, ["NEXT"]); await get_tree().create_timer(0.35).timeout
	_check(_scene() == "LessonsScreen", "mini: PERSONIFICATION NEXT -> final"); await _snap("08_final_introduction", 6)
	_advance(get_tree().current_scene, ["START","CONTINUE"]); await get_tree().create_timer(0.6).timeout
	_check(_scene() == "WorldMapScreen", "mini: final START -> Main Adventure Map")
	_check(SaveService.intro_seen(), "mini: completion sets intro_seen")
	_check(not SaveService.crash_story_seen(), "mini: completion does not set crash_story_seen")
	await _snap("09_main_map_after_completion", 12)

	# 4. SKIP flow (separate fresh segment) - cancelled stays, confirmed goes to map.
	SaveService.reset_for_testing()
	await _goto("res://scenes/lessons/lessons.tscn", 0.45)
	_press(get_tree().current_scene, "SKIP"); await get_tree().create_timer(0.25).timeout
	_check(_btn(get_tree().current_scene, "SKIP INTRO") != null, "skip: confirmation appears")
	await _snap("10_skip_confirmation", 6)
	_press(get_tree().current_scene, "CONTINUE INTRO"); await get_tree().create_timer(0.25).timeout
	_check(_scene() == "LessonsScreen", "skip: cancelled SKIP stays in Mini Lessons")
	_check(not SaveService.intro_seen(), "skip: cancelled does not set intro_seen")
	_press(get_tree().current_scene, "SKIP"); await get_tree().create_timer(0.2).timeout
	_press(get_tree().current_scene, "SKIP INTRO"); await get_tree().create_timer(0.55).timeout
	_check(_scene() == "WorldMapScreen", "skip: confirmed SKIP -> Main Adventure Map")
	_check(SaveService.intro_seen(), "skip: confirmed sets intro_seen")
	_check(not SaveService.crash_story_seen(), "skip: confirmed does not set crash_story_seen")
	_check(SaveService.points() == 0, "skip: no points/rewards")
	await _snap("11_main_map_after_confirmed_skip", 10)

	# 5. Crash Site Story (separate) -> SIMILE mission map.
	SaveService.reset_for_testing(); SaveService.set_identity("QA","aivan","solo"); SaveService.set_intro_seen(true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false); SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn", 0.6)
	var crash := _named(get_tree().current_scene, "Marker_crash") as Button
	_check(crash != null, "map: Crash Site marker exists")
	if crash: crash.emit_signal("pressed")
	await get_tree().create_timer(0.55).timeout
	_check(_scene() == "StoryScreen", "crash site: opens separate Crash Site Story")
	await _snap("12_crash_site_story", 8)
	_press(get_tree().current_scene, "YES!"); await get_tree().create_timer(0.55).timeout
	_check(_scene() == "MissionMapScreen", "crash story: YES -> SIMILE Mission Map")
	_check(Flow.figure == "simile", "crash story: targets SIMILE")
	_check(SaveService.crash_story_seen(), "crash story: sets crash_story_seen")
	_check(SaveService.intro_seen(), "crash story: preserves intro_seen")
	await _snap("13_simile_mission_map", 10)

	# 6. Abandon/resume and returning player.
	SaveService.reset_for_testing(); SaveService.set_identity("QA","aivan","solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._flush()
	await _goto("res://scenes/lessons/lessons.tscn", 0.45)
	_advance(get_tree().current_scene, ["YES","NEXT"]); await get_tree().create_timer(0.3).timeout
	_advance(get_tree().current_scene, ["START","NEXT"]); await get_tree().create_timer(0.3).timeout
	_check(_scene() == "LessonsScreen" and not SaveService.intro_seen(), "abandon: mid-lesson, intro incomplete")
	var saved_page := SaveService.intro_lesson_page()
	_check(saved_page > 0, "abandon: saved lesson page recorded (%d)" % saved_page)
	# simulate relaunch by reloading scene
	await _goto("res://scenes/lessons/lessons.tscn", 0.45)
	var resumed := int(get_tree().current_scene._page) if get_tree().current_scene and "_page" in get_tree().current_scene else -1
	_check(resumed == saved_page, "resume: relaunched/resumed to saved page (%d)" % resumed)
	await _snap("14_resumed_mini_lesson", 8)
	# returning player
	SaveService.reset_for_testing(); SaveService.set_identity("QA","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true)
	await _goto("res://scenes/world_map/world_map.tscn", 0.6)
	_check(_scene() == "WorldMapScreen", "returning: completed intro opens Main Adventure Map directly")
	await _snap("15_returning_player_main_map", 10)

	# 7. Map access guard: world map redirects if intro not seen.
	SaveService.reset_for_testing(); SaveService._cfg.set_value(SaveService.PROFILE,"intro_seen",false); SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn", 0.6)
	_check(_scene() == "LessonsScreen", "guard: world_map inaccessible before intro -> redirects to lessons")

	print("QA FRESH FLOW SUMMARY: %d checks, %d failed" % [_checks, _failures])
	get_tree().quit(0 if _failures == 0 else 1)
