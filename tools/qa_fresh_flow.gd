extends Node
## Fresh Player GUI QA / flow validation (in-process real-scene interaction).
## Launch with isolated QA save profile (production save untouched):
##   Godot --path D:\FIGURIXORA --rendering-method gl_compatibility res://tools/qa_fresh_flow.tscn -- --qa-fresh-profile --qa-fresh-reset --qa-fresh-flow
## Visible desktop window: omit --headless. Normal launches must NOT pass QA args.
var _failures := 0
var _checks := 0
const OUT := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/fresh_player_gui_qa"

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.find("--qa-fresh-flow") == -1 and args.find("--capture-qa-fresh") == -1 and args.find("--qa-gui-flow") == -1:
		set_process(false); return
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new(); anchor.name = "QAGUIAnchor"
	get_tree().root.add_child(anchor); get_tree().current_scene = anchor
	DirAccess.make_dir_recursive_absolute(OUT)
	await _run()

func _check(cond: bool, label: String) -> void:
	_checks += 1
	print(("QA PASS: " if cond else "QA FAIL: ") + label)
	if not cond: _failures += 1

func _goto(path: String, settle: float = 0.55) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
	await get_tree().create_timer(settle).timeout

func _snap(name: String, wait_frames: int = 10) -> void:
	for _i in range(wait_frames): await get_tree().process_frame
	var vp := get_viewport()
	if vp == null or vp.get_texture() == null:
		print("QA SHOT: %s skipped (no viewport)" % name); return
	var img := vp.get_texture().get_image()
	if img:
		var err := img.save_png(OUT + "/" + name + ".png")
		print("QA SHOT: ", OUT + "/" + name + ".png err=", err)

func _scene() -> String:
	return get_tree().current_scene.name if get_tree().current_scene else "none"

func _btn(root: Node, text: String) -> Button:
	if root == null: return null
	for c in root.find_children("*", "Button", true, false):
		var b := c as Button
		if b and b.text == text and b.visible: return b
	for c in root.find_children("*", "Button", true, false):
		var b := c as Button
		if b and b.text == text: return b
	return null

func _named(root: Node, n: String) -> Node:
	return root.find_child(n, true, false) if root else null

func _press(root: Node, text: String) -> bool:
	var b := _btn(root, text)
	if b:
		b.emit_signal("pressed")
		return true
	return false

func _advance(root: Node, labels: Array) -> bool:
	for t in labels:
		var b := _btn(root, String(t))
		if b:
			b.emit_signal("pressed"); return true
	return false

func _find_label_contains(root: Node, needle: String) -> bool:
	if root == null: return false
	for c in root.find_children("*", "Label", true, false):
		var l := c as Label
		if l and l.visible and l.text.to_upper().find(needle.to_upper()) != -1:
			return true
	return false

func _pick_survivor() -> void:
	var id := "aivan"
	for e in GameData.characters():
		var cid := String(e.get("id", ""))
		var card := _named(get_tree().current_scene, "SurvivorCard_" + cid)
		if card:
			id = cid
			var sc := get_tree().current_scene
			if sc and sc.has_method("_toggle_select"): sc.call("_toggle_select", id)
			else: card.emit_signal("gui_input", InputEventMouseButton.new())
			break
	await get_tree().create_timer(0.25).timeout
	var start := _named(get_tree().current_scene, "StartButton") as Button
	if start: start.emit_signal("pressed")
	await get_tree().create_timer(0.55).timeout

func _fill_name_and_start(who: String) -> void:
	var sc := get_tree().current_scene
	if sc == null: return
	var le: LineEdit = null
	for c in sc.find_children("*", "LineEdit", true, false): le = c; break
	if le: le.text = who
	if sc.has_method("_on_solo_start"):
		sc.call("_on_solo_start")
	await get_tree().create_timer(0.6).timeout

func _assert_lesson_page(expect_progress: String, expect_button: String, label: String) -> void:
	_check(_scene() == "LessonsScreen", label + ": on LessonsScreen")
	_check(_btn(get_tree().current_scene, "SKIP") != null, label + ": SKIP visible")
	_check(_btn(get_tree().current_scene, expect_button) != null, label + ": %s button visible" % expect_button)
	var prog := _named(get_tree().current_scene, "PageIndicator")
	var prog_ok := false
	if prog:
		for c in prog.find_children("*", "Label", true, false):
			var l := c as Label
			if l and l.text.find(expect_progress) != -1: prog_ok = true
	_check(prog_ok, label + ": progress shows %s" % expect_progress)
	var explorer := _named(get_tree().current_scene, "ExplorerGuide")
	var stage_view := _named(get_tree().current_scene, "LessonStageView")
	if explorer == null:
		# Current implementation: 3D stage viewport + hidden SVG fallback
		explorer = stage_view as Node
	if explorer == null:
		for c in get_tree().current_scene.find_children("*", "TextureRect", true, false):
			var tr := c as TextureRect
			if tr and tr.visible and tr.texture and String(tr.texture.resource_path).to_lower().find("explorer") != -1:
				explorer = tr; break
	if explorer == null:
		for c in get_tree().current_scene.find_children("*", "TextureRect", true, false):
			var tr := c as TextureRect
			if tr and tr.visible and tr.name.to_lower().find("explor") != -1: explorer = tr; break
	var explorer_ok := explorer != null and ((explorer is CanvasItem and (explorer as CanvasItem).visible) or explorer.get_class() == "Node3D")
	_check(explorer_ok, label + ": explorer guide node visible (pixel appearance not inspected)")

func _run() -> void:
	# Profile safety
	_check(SaveService.is_qa_profile(), "profile: running with --qa-fresh-profile (isolated QA save)")
	var spath := SaveService.resolved_save_path() if SaveService.has_method("resolved_save_path") else ""
	_check(spath.find("figulexora_qa_fresh") != -1, "profile: save path is isolated QA file (%s)" % spath)
	_check(spath.find("figulexora.cfg") == -1 or spath.find("figulexora_qa_fresh.cfg") != -1, "profile: production figulexora.cfg path not used")

	# Fresh QA state (QA profile + reset expected)
	SaveService.reset_for_testing()
	_check(SaveService.intro_seen() == false, "fresh: intro_seen=false")
	_check(SaveService.intro_lesson_page() == 0, "fresh: intro_lesson_page=0")
	_check(SaveService.crash_story_seen() == false, "fresh: crash_story_seen=false")
	_check(SaveService.points() == 0 and SaveService.correct() == 0, "fresh: zero points/progress counters")
	_check(SaveService.figure_cleared_count("simile") == 0, "fresh: no mission progress")

	# 1. Visible GUI flow: Splash -> Welcome -> Home -> SOLO -> Character/Survivor -> Name -> Start Adventure -> Mini Lessons
	await _goto("res://scenes/splash/splash.tscn", 0.5)
	_check(_scene() == "SplashScreen", "gui: splash screen loads")
	await _snap("01_splash", 12)
	var tap := _named(get_tree().current_scene, "TapToBegin") as Button
	if tap: tap.emit_signal("pressed")
	elif get_tree().current_scene.has_method("_go_home"): get_tree().current_scene.call("_go_home")
	await get_tree().create_timer(0.65).timeout
	# Splash and Home are separate screens with Welcome between them
	if _scene() == "WelcomeScreen":
		var start := _named(get_tree().current_scene, "StartButton") as Button
		_check(start != null, "gui: Welcome screen shows START button")
		if start: start.emit_signal("pressed")
		await get_tree().create_timer(0.65).timeout
	_check(_scene() == "HomeScreen", "gui: home screen appears")
	await _snap("02_home", 10)

	var solo := _named(get_tree().current_scene, "SoloButton") as Button
	_check(solo != null, "gui: SOLO selection available")
	if solo: solo.emit_signal("pressed")
	await get_tree().create_timer(0.6).timeout
	_check(_scene() == "SurvivorScreen", "gui: character/survivor selection appears")
	await _snap("03_character_selection", 10)
	await _pick_survivor()
	_check(_scene() == "NameScreen", "gui: player name entry appears")
	await _snap("04_player_name_entry", 10)
	# Required first-time flow: Name -> Mini Lesson -> world map (which waits for
	# the player) -> Crash Site on the map opens the story + SIMILE mini-lesson.
	# Home must NOT appear between character-name confirmation and the Mini Lesson.
	var le: LineEdit = null
	for c in get_tree().current_scene.find_children("*", "LineEdit", true, false):
		le = c; break
	if le: le.text = "QAPlayer"
	var ok := _named(get_tree().current_scene, "OkButton") as Button
	_check(ok != null, "gui: name entry shows LET'S GO")
	if ok: ok.emit_signal("pressed")
	await get_tree().create_timer(0.8).timeout
	_check(_scene() == "LessonsScreen", "gui: name confirmation routes directly to Mini Lesson (not Home)")
	_check(SaveService.player_name() == "QAPlayer", "gui: entered character name saved before Mini Lesson")
	await _snap("04b_name_confirm_to_mini_lesson", 12)
	_check(SaveService.crash_site_seen() == false, "gui: crash site not seen yet (fresh profile)")
	_assert_lesson_page("1 / 6", "YES", "stage 1")
	_check(_find_label_contains(get_tree().current_scene, "READY") or _find_label_contains(get_tree().current_scene, "WELCOME") or _find_label_contains(get_tree().current_scene, "survivors"), "stage 1: welcome/explorer text readable")
	await _snap("05_mini_lesson_1_welcome", 10)

	# 2. Six illustrated stages
	_advance(get_tree().current_scene, ["YES"]); await get_tree().create_timer(0.4).timeout
	_assert_lesson_page("2 / 6", "START", "stage 2")
	_check(_find_label_contains(get_tree().current_scene, "GREAT") or _find_label_contains(get_tree().current_scene, "journey") or _find_label_contains(get_tree().current_scene, "home"), "stage 2: journey text readable")
	await _snap("06_mini_lesson_2_great", 10)

	_advance(get_tree().current_scene, ["START"]); await get_tree().create_timer(0.4).timeout
	_assert_lesson_page("3 / 6", "NEXT", "stage 3 SIMILE")
	_check(_find_label_contains(get_tree().current_scene, "SIMILE"), "stage 3: SIMILE content readable")
	await _snap("07_mini_lesson_3_simile", 10)

	_advance(get_tree().current_scene, ["NEXT"]); await get_tree().create_timer(0.4).timeout
	_assert_lesson_page("4 / 6", "NEXT", "stage 4 METAPHOR")
	_check(_find_label_contains(get_tree().current_scene, "METAPHOR"), "stage 4: METAPHOR content readable")
	await _snap("08_mini_lesson_4_metaphor", 10)

	_advance(get_tree().current_scene, ["NEXT"]); await get_tree().create_timer(0.4).timeout
	_assert_lesson_page("5 / 6", "NEXT", "stage 5 PERSONIFICATION")
	_check(_find_label_contains(get_tree().current_scene, "PERSONIFICATION"), "stage 5: PERSONIFICATION content readable")
	await _snap("09_mini_lesson_5_personification", 10)

	_advance(get_tree().current_scene, ["NEXT"]); await get_tree().create_timer(0.4).timeout
	_assert_lesson_page("6 / 6", "START", "stage 6 FINAL")
	_check(_find_label_contains(get_tree().current_scene, "SIMILE") or _find_label_contains(get_tree().current_scene, "test") or _find_label_contains(get_tree().current_scene, "knowledge"), "stage 6: final summary readable")
	await _snap("10_mini_lesson_6_final", 10)

	# 4. SKIP validation (from an intro state) - do before final START consumes flow; use isolated segment
	# (final START test below will use fresh segment)

	# 3/5. Final START transition
	_advance(get_tree().current_scene, ["START"]); await get_tree().create_timer(0.65).timeout
	_check(_scene() == "WorldMapScreen", "transition: final START -> Main Adventure Map")
	_check(SaveService.intro_seen() == true, "transition: intro_seen becomes true")
	_check(SaveService.intro_lesson_page() == 0, "transition: intro_lesson_page resets to zero")
	_check(not SaveService.crash_site_seen(), "transition: crash site NOT seen yet (fresh profile)")
	await _snap("11_main_adventure_map_after_intro", 14)
	_check(_scene() == "WorldMapScreen", "transition: map does not auto-open Crash Site")

	# 5. TEST A — fresh player clicks CRASH SITE on the map: the story + lesson must open.
	var crash: TextureButton = null
	var holder := _named(get_tree().current_scene, "Holder_crash")
	if holder:
		for c in holder.find_children("*", "TextureButton", true, false):
			crash = c as TextureButton
			break
	if crash == null:
		for c in get_tree().current_scene.find_children("*", "TextureButton", true, false):
			if String(c.name) == "LandmarkCrash":
				crash = c as TextureButton
				break
	_check(crash != null, "crash: Crash Site selectable on map")
	# 5a. Jungle Mission (SIMILE) must be locked until the Crash Site completes.
	var simile_btn: TextureButton = null
	for c in get_tree().current_scene.find_children("*", "TextureButton", true, false):
		if String(c.name) == "Marker_simile":
			simile_btn = c as TextureButton
			break
	if simile_btn:
		simile_btn.emit_signal("pressed")
		await get_tree().create_timer(0.4).timeout
		_check(_scene() == "WorldMapScreen", "crash: SIMILE stays locked on the map until the Crash Site completes")
	if crash: crash.emit_signal("pressed")
	await get_tree().create_timer(0.6).timeout
	_check(_scene() == "StoryIntroScreen", "crash: fresh tap opens the Crash Site (story + SIMILE mini-lesson), NOT Jungle Mission")
	await _snap("12_crash_site_story", 12)
	# Walk the story, the mini-lesson and the ending, like a player.
	var continue_btn: Button = null
	for i in range(40):
		var found := _named(get_tree().current_scene, "ContinueAdventureButton")
		if found != null:
			continue_btn = found as Button
			break
		var nxt := _named(get_tree().current_scene, "NextButton") as Button
		if nxt:
			nxt.emit_signal("pressed")
			await get_tree().create_timer(0.22).timeout
	_check(continue_btn != null, "crash: story + mini-lesson reaches the Continue Adventure ending")
	await _snap("12b_crash_site_ending", 10)
	if continue_btn:
		continue_btn.emit_signal("pressed")
	await get_tree().create_timer(0.7).timeout
	_check(_scene() == "MissionMapScreen", "crash: CONTINUE ADVENTURE opens Jungle Mission (SIMILE)")
	_check(Flow.figure == "simile", "crash: targets SIMILE")
	_check(SaveService.crash_site_seen() == true, "crash: completion marks the Crash Site seen")
	_check(SaveService.crash_story_seen() == true, "crash: completion keeps crash_story_seen true")
	await _snap("13_simile_mission_map", 10)
	# back to map should not reopen mini lessons
	await _goto("res://scenes/world_map/world_map.tscn", 0.6)
	_check(_scene() == "WorldMapScreen", "crash: returning to map does not reopen mini lessons")
	# 5b. Completed Crash Site: the marker now goes straight to Jungle Mission (replay is not in this design).
	var crash2: TextureButton = null
	var holder2 := _named(get_tree().current_scene, "Holder_crash")
	if holder2:
		for c in holder2.find_children("*", "TextureButton", true, false):
			crash2 = c as TextureButton
			break
	if crash2 == null:
		for c in get_tree().current_scene.find_children("*", "TextureButton", true, false):
			if String(c.name) == "LandmarkCrash":
				crash2 = c as TextureButton
				break
	if crash2: crash2.emit_signal("pressed")
	await get_tree().create_timer(0.5).timeout
	_check(_scene() == "MissionMapScreen", "crash: completed Crash Site continues to Jungle Mission directly")
	await _goto("res://scenes/world_map/world_map.tscn", 0.6)

	# 4. SKIP flow (isolated QA state reset to intro-incomplete; still QA profile only)
	SaveService.reset_for_testing(); SaveService.set_identity("QA","aivan","solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._flush()
	await _goto("res://scenes/lessons/lessons.tscn", 0.5)
	_press(get_tree().current_scene, "SKIP"); await get_tree().create_timer(0.25).timeout
	_check(_btn(get_tree().current_scene, "SKIP INTRO") != null and _btn(get_tree().current_scene, "CONTINUE INTRO") != null, "skip: confirmation shown (CONTINUE INTRO / SKIP INTRO)")
	await _snap("14_skip_confirmation", 10)
	_press(get_tree().current_scene, "CONTINUE INTRO"); await get_tree().create_timer(0.25).timeout
	_check(_scene() == "LessonsScreen" and not SaveService.intro_seen(), "skip: CONTINUE INTRO returns to lesson")
	_press(get_tree().current_scene, "SKIP"); await get_tree().create_timer(0.2).timeout
	_press(get_tree().current_scene, "SKIP INTRO"); await get_tree().create_timer(0.6).timeout
	_check(_scene() == "WorldMapScreen", "skip: SKIP INTRO completes intro presentation -> Main Adventure Map")
	_check(SaveService.intro_seen() == true, "skip: confirmed sets intro_seen")
	_check(SaveService.intro_lesson_page() == 0, "skip: intro_lesson_page reset")
	_check(SaveService.points() == 0 and SaveService.correct() == 0, "skip: no points/badges/gameplay rewards")
	_check(not SaveService.crash_story_seen(), "skip: crash_story_seen unchanged by skip")

	# 6. Abandon and resume (QA profile persisted file). Simulated relaunch by reloading from splash path with persisted QA save.
	SaveService.reset_for_testing(); SaveService.set_identity("QA","aivan","solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
	SaveService._flush()
	await _goto("res://scenes/lessons/lessons.tscn", 0.5)
	_advance(get_tree().current_scene, ["YES"]); await get_tree().create_timer(0.3).timeout
	_advance(get_tree().current_scene, ["START"]); await get_tree().create_timer(0.3).timeout
	_check(_scene() == "LessonsScreen" and not SaveService.intro_seen(), "resume: left intro halfway (incomplete)")
	var saved_page := SaveService.intro_lesson_page()
	_check(saved_page > 0, "resume: intro_lesson_page saved (%d)" % saved_page)
	await _snap("15_abandon_mid_intro", 8)
	# Simulated relaunch: re-enter normal flow entry; QA save persists (no --qa-fresh-reset mid-process; SaveService keeps state)
	await _goto("res://scenes/splash/splash.tscn", 0.4)
	await get_tree().create_timer(0.2).timeout
	# reload SaveService view from QA file to mimic relaunch reading persisted state
	SaveService._cfg = ConfigFile.new()
	var lerr := SaveService._cfg.load(SaveService.save_file_path())
	SaveService._ensure_defaults()
	_check(lerr == OK, "resume: QA save file reloaded (simulated relaunch read)")
	await _goto("res://scenes/lessons/lessons.tscn", 0.5)
	var resumed := int(get_tree().current_scene._page) if get_tree().current_scene and "_page" in get_tree().current_scene else -1
	_check(resumed == saved_page, "resume: correct saved lesson page resumes (%d)" % resumed)
	_check(not SaveService.intro_seen(), "resume: incomplete intro does not expose map")
	await _snap("16_resumed_saved_page", 10)
	# map guard still holds
	await _goto("res://scenes/world_map/world_map.tscn", 0.55)
	_check(_scene() == "LessonsScreen", "resume: map blocked while intro incomplete")
	# complete intro, then verify not repeated unnecessarily
	SaveService.set_intro_seen(true); SaveService._flush()
	await _goto("res://scenes/world_map/world_map.tscn", 0.55)
	_check(_scene() == "WorldMapScreen", "resume: completed intro does not repeat; map accessible")

	print("QA GUI/FRESH FLOW SUMMARY: %d checks, %d failed" % [_checks, _failures])
	print("QA SAVE PROFILE: %s" % spath)
	get_tree().quit(0 if _failures == 0 else 1)
