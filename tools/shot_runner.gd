extends Node
## Dev-only screenshot harness.
##   -- --capture     : M2 screen set  -> PHASE3/screenshots/m2
##   -- --capture-m3  : M3 screen set  -> PHASE3/screenshots/m3
## Inert without an argument (no file writes). Launched either as an autoload or
## directly via res://tools/shot_runner.tscn; the current scene is handed to an
## empty anchor so scene swaps never free this node.

const OUT_M2 := "res://FIGULEXORA_PLANNING/PHASE3/screenshots/m2"
const OUT_M3 := "res://FIGULEXORA_PLANNING/PHASE3/screenshots/m3"

var _mode := ""
var _out := ""
var _queue: Array = []
var _current: Dictionary = {}
var _frames := 0

const OUT_M5 := "res://FIGULEXORA_PLANNING/PHASE3/screenshots/m5"
const OUT_PASS2 := "res://FIGURIXORA_PLANNING/VISUAL_UPGRADE/screenshots/final_visual_pass"
const OUT_NAVFLOW := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/nav_flow_final_order"
const OUT_NAV_STAB := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/navigation_stabilization"
const OUT_INITIAL_FLOW := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/initial_flow_map_redesign"
const OUT_INTRO_CRASH := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/intro_and_crash_story_flow"
const OUT_CLIENT_VISUAL := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/client_visual_production"
const OUT_CURRENT_APP := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/current_app_screens"
const OUT_CRASH_FIX := "res://FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/screenshots/crash_site_story_fix"
const OUT_CRASH_MODAL := "res://FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/screenshots/crash_site_modal"
const OUT_ADVENTURE_MODALS := "res://FIGULEXORA_PLANNING/SYSTEM_FLOW_AUDIT/screenshots/adventure_transition_modals"
const OUT_UI_MOD := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/screenshots/ui_modernization"
const OUT_REFERENCE := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/COMPLETE_REFERENCE_DRIVEN_REDESIGN/screenshots"
const OUT_PHASE2 := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_2_PREMIUM_UI_UX_ENHANCEMENT/screenshots"
const OUT_PHASE3 := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_3_ANIMATION_EXPERIENCE/screenshots"
const OUT_PHASE4 := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_4_VISUAL_ACCEPTANCE/screenshots"
const OUT_INTRO := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/MOBILE_INTRO_REDESIGN/screenshots"
const OUT_PHASE6 := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_6_GLOBAL_POLISH/screenshots"
const OUT_UX_BEFORE := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/UI_UX_TRANSFORMATION/before"
const OUT_UX_AFTER := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/UI_UX_TRANSFORMATION/after"

var _modal_seq := false
var _adventure_seq := false
var _uimod_seq := false
var _reference_seq := false
var _phase2_seq := false
var _phase3_seq := false
var _phase4_seq := false
var _intro_seq := false

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.find("--capture-uxtransform-after") != -1:
		_mode = "uxtransafter"
		_out = OUT_UX_AFTER
	elif args.find("--capture-uxaudit-before") != -1:
		_mode = "uxauditbefore"
		_out = OUT_UX_BEFORE
	elif args.find("--capture-phase6-home") != -1:
		_mode = "phase6home"
		_out = OUT_PHASE6
	elif args.find("--capture-phase6") != -1:
		_mode = "phase6"
		_out = OUT_PHASE6
	elif args.find("--capture-intro") != -1:
		_mode = "intro"
		_out = OUT_INTRO
		_intro_seq = true
	elif args.find("--capture-phase4") != -1:
		_mode = "phase4"
		_out = OUT_PHASE4
		_phase4_seq = true
	elif args.find("--capture-phase3") != -1:
		_mode = "phase3"
		_out = OUT_PHASE3
		_phase3_seq = true
	elif args.find("--capture-phase2") != -1:
		_mode = "phase2"
		_out = OUT_PHASE2
		_phase2_seq = true
	elif args.find("--capture-reference") != -1:
		_mode = "reference"
		_out = OUT_REFERENCE
		_reference_seq = true
	elif args.find("--capture-ui-modernization") != -1:
		_mode = "uimod"
		_out = OUT_UI_MOD
		_uimod_seq = true
	elif args.find("--capture-adventure-transition-modals") != -1:
		_mode = "adventuremodals"
		_out = OUT_ADVENTURE_MODALS
		_adventure_seq = true
	elif args.find("--capture-crash-site-modal") != -1:
		_mode = "crashmodal"
		_out = OUT_CRASH_MODAL
		_modal_seq = true
	elif args.find("--capture-crash-site-fix") != -1:
		_mode = "crashfix"
		_out = OUT_CRASH_FIX
	elif args.find("--capture-current-app") != -1:
		_mode = "currentapp"
		_out = OUT_CURRENT_APP
	elif args.find("--capture-client-visual-prod") != -1:
		_mode = "clientvisual"
		_out = OUT_CLIENT_VISUAL
	elif args.find("--capture-intro-crash-flow") != -1:
		_mode = "introcrash"
		_out = OUT_INTRO_CRASH
	elif args.find("--capture-initial-flow") != -1:
		_mode = "initialflow"
		_out = OUT_INITIAL_FLOW
	elif args.find("--capture-nav-stabilization") != -1:
		_mode = "navstab"
		_out = OUT_NAV_STAB
	elif args.find("--capture-navflow") != -1:
		_mode = "navflow"
		_out = OUT_NAVFLOW
	elif args.find("--capture-test") != -1:
		_mode = "test"
		_out = OUT_PASS2
	elif args.find("--capture-refinement2") != -1 or args.find("--capture-pass2") != -1:
		_mode = "pass2"
		_out = OUT_PASS2
	elif args.find("--capture-m5") != -1:
		_mode = "m5"
		_out = OUT_M5
	elif args.find("--capture-m3") != -1:
		_mode = "m3"
		_out = OUT_M3
	elif args.find("--capture") != -1:
		_mode = "m2"
		_out = OUT_M2
	else:
		set_process(false)
		return
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "ShotRunnerAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	DirAccess.make_dir_recursive_absolute(_out)
	if _modal_seq:
		_run_crash_modal_sequence()
		return
	if _adventure_seq:
		_run_adventure_modal_sequence()
		return
	if _uimod_seq:
		_run_ui_modernization_sequence()
		return
	if _reference_seq:
		_run_reference_sequence()
		return
	if _phase3_seq:
		_run_reference_sequence()
		return
	if _phase4_seq:
		_run_reference_sequence()
		return
	if _intro_seq:
		_run_intro_sequence()
		return
	if _phase2_seq:
		_run_reference_sequence()
		return
	if _mode == "test":
		_queue = _pass2_targets().slice(0, 3)
	elif _mode == "crashfix":
		_queue = _crash_fix_targets()
	elif _mode == "phase6home":
		_queue = [
			{"scene": "res://scenes/world_map/world_map.tscn", "out": "13_world_map", "frames": 100, "setup": "nav_map"},
		]
	elif _mode == "phase6":
		_queue = _current_app_targets()
	elif _mode == "uxtransafter":
		_queue = _uxtransform_after_targets()
	elif _mode == "uxauditbefore":
		_queue = _current_app_targets()
	elif _mode == "currentapp":
		_queue = _current_app_targets()
	elif _mode == "clientvisual":
		_queue = _client_visual_targets()
	elif _mode == "introcrash":
		_queue = _intro_crash_targets()
	elif _mode == "pass2":
		_queue = _pass2_targets()
	elif _mode == "m5":
		_queue = _m5_targets()
	elif _mode == "initialflow":
		_queue = _initial_flow_targets()
	elif _mode == "navstab":
		_queue = _nav_stabilization_targets()
	elif _mode == "navflow":
		_queue = _navflow_targets()
	elif _mode == "m3":
		_queue = _m3_targets()
	else:
		_queue = _m2_targets()
	_start_next()

func _uxtransform_after_targets() -> Array:
	return [
		{"scene": "res://scenes/splash/splash.tscn", "out": "01_splash_after", "frames": 70},
		{"scene": "res://scenes/welcome/welcome.tscn", "out": "02_welcome_after_new", "frames": 75, "setup": "new_home"},
		{"scene": "res://scenes/welcome/welcome.tscn", "out": "03_welcome_after_returning", "frames": 75, "setup": "mid"},
		{"scene": "res://scenes/home/home.tscn", "out": "04_home_after_new", "frames": 75, "setup": "new_home"},
		{"scene": "res://scenes/home/home.tscn", "out": "05_home_after_mid", "frames": 75, "setup": "mid"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "06_world_map_after", "frames": 95, "setup": "mid"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "06b_world_map_crash_locked_after", "frames": 95, "setup": "nav_map_fresh_crash"},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "07a_survivor_solo_after", "frames": 80, "setup": "solo_select"},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "07b_survivor_group_after", "frames": 80, "setup": "group_select"},
		{"scene": "res://scenes/name/name.tscn", "out": "08_name_after", "frames": 70, "setup": "new_identity"},
		{"scene": "res://scenes/mastery/mastery.tscn", "out": "11_mastery_after", "frames": 75, "setup": "mastery_ready"},
		{"scene": "res://scenes/finale/finale.tscn", "out": "12_finale_after", "frames": 75, "setup": "finale_ready"},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "13_crash_story_after", "frames": 75, "setup": "nav_crash_story"},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "09_lessons_after", "frames": 75, "setup": "nav_crash_lessons", "lesson_page": 2},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "10_story_intro_after", "frames": 70, "setup": "nav_crash_story"},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "13a_crash_fix_story_after", "frames": 72, "setup": "nav_crash_story"},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "13b_crash_fix_lesson_examples_after", "frames": 72, "setup": "nav_crash_story", "crash_step": 13},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "13c_crash_fix_ending_after", "frames": 72, "setup": "nav_crash_story", "crash_step": 15},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "13d_crash_fix_jungle_mission_after", "frames": 75, "setup": "nav_simile_map"},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "10b_crash_site_examples_after", "frames": 70, "setup": "nav_crash_story", "crash_step": 13},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "10c_crash_site_ending_after", "frames": 70, "setup": "nav_crash_story", "crash_step": 15},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "15a_crash_chapter_cover_after", "frames": 75, "setup": "nav_crash_story"},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "15b_crash_chapter_storm_after", "frames": 70, "setup": "nav_crash_story", "crash_step": 2},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "15c_crash_chapter_guide_after", "frames": 70, "setup": "nav_crash_story", "crash_step": 7},
	]

func _m2_targets() -> Array:
	return [
		{"scene": "res://scenes/splash/splash.tscn", "out": "01_splash", "frames": 60},
		{"scene": "res://scenes/home/home.tscn", "out": "02_home", "frames": 60},
		{"scene": "res://scenes/settings/settings.tscn", "out": "03_settings", "frames": 60},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "04_survivor", "frames": 75},
		{"scene": "res://scenes/name/name.tscn", "out": "05_name", "frames": 60},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "06_story", "frames": 60},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "07_lessons", "frames": 60},
		{"scene": "res://scenes/world/world.tscn", "out": "08_world", "frames": 120},
		{"scene": "res://scenes/play/play.tscn", "out": "09_play", "frames": 60},
		{"scene": "res://scenes/how_to/how_to.tscn", "out": "10_how_to", "frames": 60},
		{"scene": "res://scenes/badges/badges.tscn", "out": "11_badges", "frames": 60},
		{"scene": "res://scenes/progress/progress.tscn", "out": "12_progress", "frames": 60},
		{"scene": "res://scenes/bag/bag.tscn", "out": "13_bag", "frames": 60},
	]

func _m3_targets() -> Array:
	return [
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "01_world_map", "frames": 60, "setup": "early"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "02_mission_map", "frames": 60, "setup": "early", "session": 1},
		{"scene": "res://scenes/session_hub/session_hub.tscn", "out": "03_session_hub", "frames": 60, "setup": "early", "session": 1},
		{"scene": "res://scenes/learn/learn.tscn", "out": "04_learn", "frames": 60, "setup": "early", "session": 1},
		{"scene": "res://scenes/explore/explore.tscn", "out": "05_explore_hotspot", "frames": 60, "setup": "early", "session": 1},
		{"scene": "res://scenes/simulate/simulate.tscn", "out": "06_simulate", "frames": 70, "setup": "early", "session": 1},
		{"scene": "res://scenes/play/play.tscn", "out": "07_play", "frames": 70, "setup": "play_ready", "session": 1},
		{"scene": "res://scenes/session_end/session_end.tscn", "out": "08_session_end", "frames": 60, "setup": "session_done", "session": 1},
		{"scene": "res://scenes/explore/explore.tscn", "out": "09_explore_sort", "frames": 60, "setup": "mastery_ready", "session": 10},
		{"scene": "res://scenes/mastery/mastery.tscn", "out": "10_mastery", "frames": 60, "setup": "mastery_ready"},
		{"scene": "res://scenes/finale/finale.tscn", "out": "11_finale", "frames": 60, "setup": "finale_ready"},
		{"scene": "res://scenes/home/home.tscn", "out": "12_home_continue", "frames": 60, "setup": "mid"},
		{"scene": "res://scenes/progress/progress.tscn", "out": "13_progress", "frames": 60, "setup": "mid"},
		{"scene": "res://scenes/badges/badges.tscn", "out": "14_badges", "frames": 60, "setup": "mid"},
		{"scene": "res://scenes/bag/bag.tscn", "out": "15_bag", "frames": 60, "setup": "mid"},
		{"scene": "res://scenes/settings/settings.tscn", "out": "16_settings", "frames": 60, "setup": "mid"},
	]

func _m5_targets() -> Array:
	return [
		{"scene": "res://scenes/splash/splash.tscn", "out": "01_splash", "frames": 50},
		{"scene": "res://scenes/home/home.tscn", "out": "02_home", "frames": 60, "setup": "mid"},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "03_survivor", "frames": 70, "setup": "early"},
		{"scene": "res://scenes/how_to/how_to.tscn", "out": "04_how_to", "frames": 60, "setup": "early"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "05_world_map", "frames": 60, "setup": "mid"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "06_mission_map_simile", "frames": 60, "setup": "mid", "session": 1},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "07_mission_map_metaphor", "frames": 60, "setup": "mid", "session": 4},
		{"scene": "res://scenes/session_hub/session_hub.tscn", "out": "08_session_hub", "frames": 60, "setup": "mid", "session": 4},
		{"scene": "res://scenes/learn/learn.tscn", "out": "09_learn", "frames": 60, "setup": "mid", "session": 4},
		{"scene": "res://scenes/play/play.tscn", "out": "10_play", "frames": 70, "setup": "play_ready", "session": 4},
		{"scene": "res://scenes/mastery/mastery.tscn", "out": "11_mastery", "frames": 60, "setup": "mastery_ready"},
		{"scene": "res://scenes/finale/finale.tscn", "out": "12_finale", "frames": 60, "setup": "finale_ready"},
		{"scene": "res://scenes/progress/progress.tscn", "out": "13_progress", "frames": 60, "setup": "mid"},
		{"scene": "res://scenes/badges/badges.tscn", "out": "14_badges", "frames": 60, "setup": "mid"},
		{"scene": "res://scenes/bag/bag.tscn", "out": "15_bag", "frames": 60, "setup": "mid"},
		{"scene": "res://scenes/settings/settings.tscn", "out": "16_settings", "frames": 60, "setup": "mid"},
	]


func _pass2_targets() -> Array:
	return [
		{"scene": "res://scenes/splash/splash.tscn", "out": "01_splash", "frames": 55},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "02_introduction", "frames": 60, "setup": "early"},
		{"scene": "res://scenes/home/home.tscn", "out": "03_home", "frames": 60, "setup": "mid"},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "04_character_selection", "frames": 70, "setup": "early"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "05_world_map", "frames": 70, "setup": "mid"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "06_mission_map", "frames": 65, "setup": "mid", "session": 1},
		{"scene": "res://scenes/session_hub/session_hub.tscn", "out": "07_session_hub", "frames": 65, "setup": "mid", "session": 1},
		{"scene": "res://scenes/learn/learn.tscn", "out": "08_learn", "frames": 65, "setup": "mid", "session": 1},
		{"scene": "res://scenes/explore/explore.tscn", "out": "09_explore", "frames": 70, "setup": "play_ready", "session": 1},
		{"scene": "res://scenes/simulate/simulate.tscn", "out": "10_simulate", "frames": 70, "setup": "play_ready", "session": 1},
		{"scene": "res://scenes/play/play.tscn", "out": "11_play", "frames": 75, "setup": "play_ready", "session": 1},
		{"scene": "res://scenes/mastery/mastery.tscn", "out": "12_mastery", "frames": 65, "setup": "mastery_ready"},
		{"scene": "res://scenes/session_end/session_end.tscn", "out": "13_session_ending", "frames": 65, "setup": "session_done", "session": 1},
		{"scene": "res://scenes/finale/finale.tscn", "out": "14_finale", "frames": 65, "setup": "finale_ready"},
		{"scene": "res://scenes/settings/settings.tscn", "out": "15_settings", "frames": 55, "setup": "mid"},
		{"scene": "res://scenes/progress/progress.tscn", "out": "16_progress", "frames": 55, "setup": "mid"},
		{"scene": "res://scenes/badges/badges.tscn", "out": "17_badges", "frames": 55, "setup": "mid"},
		{"scene": "res://scenes/bag/bag.tscn", "out": "18_explorer_bag", "frames": 55, "setup": "mid"},
		{"scene": "res://scenes/how_to/how_to.tscn", "out": "19_how_to_play", "frames": 55, "setup": "mid"},
	]

func _start_next() -> void:
	if _queue.is_empty():
		print("SHOT RUNNER: done")
		get_tree().quit(0)
		return
	_current = _queue.pop_front()
	_frames = 0
	if _current.has("setup"):
		_apply_setup(String(_current["setup"]))
	if _current.has("session"):
		Flow.set_session(int(_current["session"]))
	Flow.entry_level = 0
	var packed: PackedScene = load(String(_current["scene"]))
	if packed == null:
		printerr("SHOT RUNNER: cannot load ", String(_current["scene"]))
		get_tree().quit(2)
		return
	get_tree().change_scene_to_packed.call_deferred(packed)

func _process(_delta: float) -> void:
	if _current.is_empty():
		return
	_frames += 1
	if _frames == 8 and _current.has("lesson_page"):
		var cs := get_tree().current_scene
		if cs and cs.has_method("_show_page"):
			cs.call("_show_page", int(_current["lesson_page"]))
	if _frames == 8 and _current.has("crash_step"):
		var cs2 := get_tree().current_scene
		for i in range(int(_current["crash_step"])):
			var nxt := cs2.find_child("NextButton", true, false) if cs2 else null
			if nxt == null:
				break
			(nxt as Button).emit_signal("pressed")
	if _frames >= int(_current.get("frames", 60)):
		_capture()
		_start_next()

func _capture() -> void:
	var vp := get_viewport()
	var tex := vp.get_texture() if vp else null
	var image: Image = tex.get_image() if tex else null
	if image == null:
		printerr("SHOT RUNNER: viewport image null for ", String(_current.get("out", "?")), " (skipping)")
		return
	var path := _out + "/" + String(_current["out"]) + ".png"
	var err := image.save_png(path)
	print("SHOT RUNNER: saved ", path, " err=", err)

## ---------------------------------------------------------------- state setups




func _current_app_targets() -> Array:
	# Phase A: current app screens (post P0-P4). QA-safe setups only (reset_for_testing).
	# Covers all 24 screens requested by visual polish task. Interaction states where meaningful.
	return [
		{"scene": "res://scenes/splash/splash.tscn", "out": "01_splash_logo", "frames": 55},
		{"scene": "res://scenes/home/home.tscn", "out": "02_home", "frames": 70, "setup": "mid"},
		{"scene": "res://scenes/settings/settings.tscn", "out": "03_settings", "frames": 65, "setup": "mid"},
		{"scene": "res://scenes/home/home.tscn", "out": "04_solo_group_selection_home", "frames": 70, "setup": "new_home"},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "05a_character_selection_solo", "frames": 80, "setup": "solo_select"},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "05b_character_selection_group", "frames": 80, "setup": "group_select"},
		{"scene": "res://scenes/name/name.tscn", "out": "06_player_naming", "frames": 70, "setup": "new_identity"},
		{"scene": "res://scenes/how_to/how_to.tscn", "out": "07_how_to_play", "frames": 70, "setup": "mid"},
		{"scene": "res://scenes/badges/badges.tscn", "out": "08_my_badges", "frames": 70, "setup": "mid"},
		{"scene": "res://scenes/progress/progress.tscn", "out": "09_my_progress", "frames": 70, "setup": "mid"},
		{"scene": "res://scenes/bag/bag.tscn", "out": "10_explorer_bag", "frames": 70, "setup": "mid"},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "11a_intro_story_lesson_p1", "frames": 65, "setup": "new_lessons", "lesson_page": 0},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "11b_intro_story_lesson_p2", "frames": 55, "setup": "new_lessons", "lesson_page": 1},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "11c_intro_story_lesson_simile", "frames": 55, "setup": "new_lessons", "lesson_page": 2},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "11d_intro_story_lesson_metaphor", "frames": 55, "setup": "new_lessons", "lesson_page": 3},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "11e_intro_story_lesson_personification", "frames": 55, "setup": "new_lessons", "lesson_page": 4},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "11f_intro_story_lesson_final", "frames": 55, "setup": "new_lessons", "lesson_page": 5},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "12_crash_story", "frames": 75, "setup": "nav_crash_story"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "13_world_map", "frames": 100, "setup": "nav_map"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "14_simile_adventure_map", "frames": 85, "setup": "nav_simile_map"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "15_metaphor_adventure_map", "frames": 85, "setup": "nav_metaphor_map"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "16_personification_adventure_map", "frames": 85, "setup": "nav_personification_map"},
		{"scene": "res://scenes/session_hub/session_hub.tscn", "out": "17_session_hub", "frames": 70, "setup": "mid", "session": 1},
		{"scene": "res://scenes/learn/learn.tscn", "out": "18_learn", "frames": 70, "setup": "mid", "session": 1},
		{"scene": "res://scenes/explore/explore.tscn", "out": "19_explore", "frames": 75, "setup": "play_ready", "session": 1},
		{"scene": "res://scenes/simulate/simulate.tscn", "out": "20_simulate", "frames": 80, "setup": "play_ready", "session": 1},
		{"scene": "res://scenes/play/play.tscn", "out": "21_play", "frames": 85, "setup": "play_ready", "session": 1},
		{"scene": "res://scenes/session_end/session_end.tscn", "out": "22a_results_completion_simile", "frames": 75, "setup": "nav_simile_complete"},
		{"scene": "res://scenes/session_end/session_end.tscn", "out": "22b_results_completion_metaphor", "frames": 75, "setup": "nav_metaphor_complete"},
		{"scene": "res://scenes/mastery/mastery.tscn", "out": "23_mastery", "frames": 80, "setup": "mastery_ready"},
		{"scene": "res://scenes/finale/finale.tscn", "out": "24_finale", "frames": 75, "setup": "finale_ready"},
	]

func _client_visual_targets() -> Array:
	return [
		{"scene": "res://scenes/splash/splash.tscn", "out": "01_splash", "frames": 55},
		{"scene": "res://scenes/home/home.tscn", "out": "02_home", "frames": 70, "setup": "new_home"},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "03_solo_selection", "frames": 75, "setup": "solo_select"},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "04_group_selection", "frames": 75, "setup": "group_select"},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "05_character_selection", "frames": 75, "setup": "solo_select"},
		{"scene": "res://scenes/settings/settings.tscn", "out": "06_settings", "frames": 65, "setup": "nav_map"},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "07_mini_lesson_page1", "frames": 65, "setup": "new_lessons", "lesson_page": 0},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "08_mini_lesson_page2", "frames": 55, "setup": "new_lessons", "lesson_page": 1},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "09_simile_lesson", "frames": 55, "setup": "new_lessons", "lesson_page": 2},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "10_metaphor_lesson", "frames": 55, "setup": "new_lessons", "lesson_page": 3},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "11_personification_lesson", "frames": 55, "setup": "new_lessons", "lesson_page": 4},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "12_final_mini_lesson", "frames": 55, "setup": "new_lessons", "lesson_page": 5},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "13_main_adventure_map", "frames": 95, "setup": "nav_map"},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "14_crash_site_story", "frames": 70, "setup": "nav_crash_story"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "15_simile_mission_map", "frames": 80, "setup": "nav_simile_map"},
		{"scene": "res://scenes/session_end/session_end.tscn", "out": "16_simile_completion", "frames": 75, "setup": "nav_simile_complete"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "17_metaphor_mission_map", "frames": 80, "setup": "nav_metaphor_map"},
		{"scene": "res://scenes/session_end/session_end.tscn", "out": "18_metaphor_completion", "frames": 75, "setup": "nav_metaphor_complete"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "19_personification_mission_map", "frames": 80, "setup": "nav_personification_map"},
		{"scene": "res://scenes/mastery/mastery.tscn", "out": "20_mastery", "frames": 75, "setup": "mastery_ready"},
		{"scene": "res://scenes/how_to/how_to.tscn", "out": "21_how_to_play", "frames": 65, "setup": "nav_map"},
		{"scene": "res://scenes/badges/badges.tscn", "out": "22_my_badges", "frames": 65, "setup": "nav_map"},
		{"scene": "res://scenes/progress/progress.tscn", "out": "23_my_progress", "frames": 65, "setup": "nav_map"},
		{"scene": "res://scenes/bag/bag.tscn", "out": "24_explorer_bag", "frames": 65, "setup": "nav_map"},
	]

func _intro_crash_targets() -> Array:
	return [
		{"scene": "res://scenes/name/name.tscn", "out": "01_name_identity", "frames": 65, "setup": "new_identity"},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "02_mini_lesson_page1_welcome", "frames": 60, "setup": "new_lessons", "lesson_page": 0},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "03_mini_lesson_page2_journey", "frames": 55, "setup": "new_lessons", "lesson_page": 1},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "04_mini_lesson_simile", "frames": 55, "setup": "new_lessons", "lesson_page": 2},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "05_mini_lesson_metaphor", "frames": 55, "setup": "new_lessons", "lesson_page": 3},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "06_mini_lesson_personification", "frames": 55, "setup": "new_lessons", "lesson_page": 4},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "07_mini_lesson_final_start_skip", "frames": 55, "setup": "new_lessons", "lesson_page": 5},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "08_main_map_after_completing_intro", "frames": 90, "setup": "nav_map"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "09_main_map_after_skipping_intro", "frames": 90, "setup": "nav_map"},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "10_crash_site_story_before_yes", "frames": 70, "setup": "nav_crash_story"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "11_simile_mission_map_after_yes", "frames": 80, "setup": "nav_simile_map"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "12_returning_player_map_direct", "frames": 90, "setup": "returning_map"},
	]

func _initial_flow_targets() -> Array:
	return [
		{"scene": "res://scenes/home/home.tscn", "out": "01_home_start_adventure", "frames": 70, "setup": "new_home"},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "02_mini_lessons_page_1", "frames": 65, "setup": "new_lessons"},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "03_mini_lessons_page_2", "frames": 55, "setup": "new_lessons", "lesson_page": 1},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "04_mini_lessons_page_3", "frames": 55, "setup": "new_lessons", "lesson_page": 2},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "05_mini_lessons_page_4", "frames": 55, "setup": "new_lessons", "lesson_page": 3},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "06_mini_lessons_final_page", "frames": 55, "setup": "new_lessons", "lesson_page": 4},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "07_main_adventure_map_after_completion", "frames": 90, "setup": "nav_map"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "08_main_adventure_map_all_destinations", "frames": 90, "setup": "mid"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "09_jungle_trail_simile_mission_map", "frames": 75, "setup": "nav_simile_map"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "10_tagbina_river_metaphor_mission_map", "frames": 75, "setup": "nav_metaphor_map"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "11_repair_site_personification_mission_map", "frames": 75, "setup": "nav_personification_map"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "12_mastery_destination_on_map", "frames": 90, "setup": "mastery_ready"},
	]

func _crash_fix_targets() -> Array:
	return [
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "01_world_map_crash_story_required", "frames": 90, "setup": "nav_map_crash_pending"},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "02_plane_crash_story", "frames": 75, "setup": "nav_crash_story"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "03_jungle_mission_simile_after_confirm", "frames": 85, "setup": "nav_simile_map"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "04_world_map_after_crash_story_seen", "frames": 90, "setup": "nav_map"},
	]

func _nav_stabilization_targets() -> Array:
	return [
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "01_main_adventure_map", "frames": 80, "setup": "nav_map_fresh"},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "02_crash_site_opening_story", "frames": 65, "setup": "nav_crash_story"},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "03_introductory_lesson_page_1", "frames": 55, "setup": "nav_crash_lessons", "lesson_page": 0},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "04_introductory_lesson_page_2", "frames": 55, "setup": "nav_crash_lessons", "lesson_page": 1},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "05_introductory_lesson_page_3", "frames": 55, "setup": "nav_crash_lessons", "lesson_page": 2},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "06_introductory_lesson_page_4", "frames": 55, "setup": "nav_crash_lessons", "lesson_page": 3},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "07_introductory_lesson_page_5", "frames": 55, "setup": "nav_crash_lessons", "lesson_page": 4},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "08_jungle_simile_mission_map", "frames": 70, "setup": "nav_simile_map"},
		{"scene": "res://scenes/session_end/session_end.tscn", "out": "09_simile_completion", "frames": 70, "setup": "nav_simile_complete"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "10_river_metaphor_mission_map", "frames": 70, "setup": "nav_metaphor_map"},
		{"scene": "res://scenes/session_end/session_end.tscn", "out": "11_metaphor_completion", "frames": 70, "setup": "nav_metaphor_complete"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "12_personification_destination", "frames": 70, "setup": "nav_personification_map"},
	]

func _navflow_targets() -> Array:
	return [
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "01_main_adventure_map_first_time", "frames": 80, "setup": "nav_map_fresh"},
		{"scene": "res://scenes/story/story_intro.tscn", "out": "02_crash_site_opening_story", "frames": 65, "setup": "nav_crash_story"},
		{"scene": "res://scenes/lessons/lessons.tscn", "out": "03_introductory_lesson_page1", "frames": 55, "setup": "nav_crash_lessons"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "04_simile_mission_map_after_intro", "frames": 70, "setup": "nav_simile_map"},
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "05_main_adventure_map_returning", "frames": 70, "setup": "nav_map"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "06_river_metaphor_mission_map", "frames": 70, "setup": "nav_metaphor_map"},
		{"scene": "res://scenes/session_end/session_end.tscn", "out": "07_simile_completion_to_metaphor", "frames": 70, "setup": "nav_simile_complete"},
		{"scene": "res://scenes/mission_map/mission_map.tscn", "out": "08_personification_destination", "frames": 70, "setup": "nav_personification_map"},
	]

func _apply_setup(name: String) -> void:
	if name == "solo_select":
		SaveService.reset_for_testing()
		SaveService.set_identity(SaveService.player_name(), SaveService.survivor(), "solo")
		SaveService.clear_group()
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._flush()
		Flow.clear_crash_intro(); return
	if name == "group_select":
		SaveService.reset_for_testing()
		SaveService.set_identity(SaveService.player_name(), SaveService.survivor(), "group")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._flush()
		Flow.clear_crash_intro(); return
	if name == "new_identity":
		SaveService.reset_for_testing()
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
		SaveService.set_identity(SaveService.player_name(), SaveService.survivor(), "solo")
		SaveService.clear_group()
		SaveService._flush()
		Flow.clear_crash_intro()
		return
	if name == "returning_map":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService.set_intro_seen(true)
		SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		SaveService.set_intro_lesson_page(0)
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return

	if name == "new_home":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return
	if name == "new_lessons":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return

	if name == "nav_map_fresh":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return
	if name == "nav_map":
		SaveService.reset_for_testing()
		SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		SaveService.set_intro_lesson_page(0)
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return
	if name == "nav_map_crash_pending":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService.set_intro_seen(true)
		SaveService.set_crash_story_seen(false); SaveService.set_crash_site_seen(false)
		SaveService.set_intro_lesson_page(0)
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return
	if name == "nav_crash_story":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
		SaveService._flush()
		Flow.begin_crash_intro()
		return
	if name == "nav_map_fresh_crash":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService.set_intro_seen(true)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
		SaveService.set_intro_lesson_page(0)
		SaveService._flush()
		Flow.clear_crash_intro()
		Flow.figure = "simile"; Flow.set_session(1)
		return
	if name == "nav_crash_lessons":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.crash_intro_pending = true
		Flow.figure = "simile"; Flow.set_session(1)
		return
	if name == "nav_simile_map":
		SaveService.reset_for_testing()
		SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1); Flow.entry_level = 0
		return
	if name == "nav_simile_complete":
		SaveService.reset_for_testing(); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(3)
		for q in Content.session_questions(Content.session(3)):
			SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
		SaveService._flush()
		return
	if name == "nav_metaphor_map":
		SaveService.reset_for_testing(); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		for q in Content.questions("simile"):
			SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "metaphor"; Flow.set_session(4); Flow.entry_level = 0
		return
	if name == "nav_metaphor_complete":
		SaveService.reset_for_testing(); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		for q in Content.questions("simile"):
			SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
		for q in Content.session_questions(Content.session(6)):
			SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "metaphor"; Flow.set_session(6)
		return
	if name == "nav_personification_map":
		SaveService.reset_for_testing(); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		for fig in ["simile", "metaphor"]:
			for q in Content.questions(fig):
				SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "personification"; Flow.set_session(7); Flow.entry_level = 0
		return
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	match name:
		"early":
			_clear("simile", 6)
			_mark_session_stages(1)
		"play_ready":
			_mark_session_stages(1)
		"session_done":
			_clear("simile", 10)
			_mark_session_stages(1)
		"mid":
			_clear("simile", 30)
			_clear("metaphor", 12)
			_mark_session_stages(1)
			_mark_session_stages(2)
			_mark_session_stages(3)
			_mark_session_stages(4)
		"mastery_ready":
			_clear("simile", 30)
			_clear("metaphor", 30)
			_clear("personification", 30)
			_clear("mastery", 2)
			_mark_session_stages(10)
		"finale_ready":
			_clear("simile", 30)
			_clear("metaphor", 30)
			_clear("personification", 30)
			_clear("mastery", 5)
			_mark_session_stages(10)

func _clear(figure: String, count: int) -> void:
	var questions: Array = Content.questions(figure)
	var limit: int = mini(count, questions.size())
	for i in range(limit):
		SaveService.complete_level(questions[i], true, 3.4)

func _mark_session_stages(number: int) -> void:
	var sess: Dictionary = Content.session(number)
	var sid := String(sess.get("id", ""))
	if sid == "":
		return
	SaveService.mark_learned(sid)
	SaveService.mark_explored(sid)
	SaveService.mark_simulated(sid)

## ---------------------------------------------------------------- crash-site modal capture (GUI)
func _cap(name: String) -> void:
	var vp := get_viewport()
	var tex := vp.get_texture() if vp else null
	var image: Image = tex.get_image() if tex else null
	if image == null:
		printerr("SHOT RUNNER: null image ", name)
		return
	var path := _out + "/" + name + ".png"
	var err := image.save_png(path)
	print("SHOT RUNNER: saved ", path, " err=", err)

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _goto_wait(path: String, frames: int = 90) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
	await _wait_frames(frames)

func _find_crash_marker(root: Node) -> TextureButton:
	if root == null: return null
	var holder := root.find_child("Holder_crash", true, false)
	if holder:
		for c in holder.find_children("*", "TextureButton", true, false):
			return c as TextureButton
	for c in root.find_children("*", "TextureButton", true, false):
		if String(c.name) == "LandmarkCrash":
			return c as TextureButton
	return null

func _press_text(root: Node, text: String) -> bool:
	if root == null: return false
	for c in root.find_children("*", "Button", true, false):
		var b := c as Button
		if b and b.text == text:
			b.emit_signal("pressed")
			return true
	return false

func _run_crash_modal_sequence() -> void:
	# 1. World Map before tapping CRASH SITE (first-time/post-lessons, crash site required)
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
	SaveService._flush()
	Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
	await _goto_wait("res://scenes/world_map/world_map.tscn", 100)
	_cap("01_world_map_before_crash_site")

	# 2. Crash Site opens (cinematic story introduction, selected adventurer shown)
	var crash := _find_crash_marker(get_tree().current_scene)
	if crash:
		crash.emit_signal("pressed")
	await _wait_frames(50)
	_cap("02_world_map_plane_crash_modal_open")

	# 3. Story progresses — capture a later story page (page 3 of 10)
	for i in range(2):
		var nxt := get_tree().current_scene.find_child("NextButton", true, false) if get_tree().current_scene else null
		if nxt:
			(nxt as Button).emit_signal("pressed")
			await _wait_frames(45)
	_cap("03_modal_scrolled_bottom")

	# 4. Leave the Crash Site without completing (BACK TO MAP)
	_press_text(get_tree().current_scene, "BACK TO MAP")
	await _wait_frames(40)
	_cap("04_world_map_after_close_no_confirm")

	# 5. Crash Site completion -> Jungle Mission
	crash = _find_crash_marker(get_tree().current_scene)
	if crash:
		crash.emit_signal("pressed")
	await _wait_frames(45)
	for i in range(30):
		var found := get_tree().current_scene.find_child("ContinueAdventureButton", true, false) if get_tree().current_scene else null
		if found != null:
			break
		var nxt := get_tree().current_scene.find_child("NextButton", true, false) if get_tree().current_scene else null
		if nxt == null:
			break
		(nxt as Button).emit_signal("pressed")
		await _wait_frames(12)
	await _wait_frames(20)
	_press_text(get_tree().current_scene, "CONTINUE ADVENTURE")
	await _wait_frames(70)
	_cap("05_jungle_mission_after_yes")

	print("SHOT RUNNER: crash site sequence done")
	get_tree().quit(0)

## ---------------------------------------------------------------- adventure transition modals capture (GUI)
func _shot_clear_figure(fig: String) -> void:
	for q in Content.questions(fig):
		SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
	SaveService._flush()

func _shot_clear_session(sess: Dictionary) -> void:
	for q in Content.session_questions(sess):
		SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
	SaveService._flush()
	var sid := String(sess.get("id",""))
	if sid != "":
		SaveService.mark_learned(sid); SaveService.mark_explored(sid)

func _shot_press_next(root: Node) -> bool:
	return _press_text(root, "NEXT") or _press_text(root, "FINISH")

func _capture_transition(prefix: String, session_num: int, clear_figures: Array) -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	for f in clear_figures:
		_shot_clear_figure(String(f))
	var sess := Content.session(session_num)
	_shot_clear_session(sess)
	Flow.set_session(session_num); Flow.entry_level = 0
	await _goto_wait("res://scenes/session_end/session_end.tscn", 95)
	_shot_press_next(get_tree().current_scene)
	await _wait_frames(50)
	_cap("%s_modal" % prefix)
	# press primary (single action)
	var modal := get_tree().current_scene.find_child("AdventureTransitionModal", true, false) if get_tree().current_scene else null
	if modal:
		var pb := modal.find_child("PrimaryButton", true, false) as Button
		if pb:
			pb.emit_signal("pressed")
	await _wait_frames(80)
	_cap("%s_after_primary" % prefix)

func _run_adventure_modal_sequence() -> void:
	# CRASH SITE sequence (regression/preserved)
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._flush()
	Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1); Flow.entry_level = 0
	Flow.story_intro_id = "plane_crash"; Flow.story_next_scene = "res://scenes/mission_map/mission_map.tscn"
	Flow.from_crash_site = true
	await _goto_wait("res://scenes/world_map/world_map.tscn", 100)
	var crash := _find_crash_marker(get_tree().current_scene)
	if crash: crash.emit_signal("pressed")
	await _wait_frames(45)
	_cap("01_crash_site_story_modal")
	for i in range(30):
		var found := get_tree().current_scene.find_child("ContinueAdventureButton", true, false) if get_tree().current_scene else null
		if found != null:
			break
		var nxt := get_tree().current_scene.find_child("NextButton", true, false) if get_tree().current_scene else null
		if nxt == null:
			break
		(nxt as Button).emit_signal("pressed")
		await _wait_frames(12)
	await _wait_frames(10)
	_press_text(get_tree().current_scene, "CONTINUE ADVENTURE")
	await _wait_frames(70)
	_cap("01b_crash_site_after_yes")

	# Simile completion modal (T1) - all simile cleared, S3 end
	await _capture_transition("02_simile_completion", 3, ["simile"])

	# Metaphor completion modal (T2)
	await _capture_transition("03_metaphor_completion", 6, ["simile", "metaphor"])

	# Personification completion modal (T3)
	await _capture_transition("04_personification_completion", 9, ["simile", "metaphor", "personification"])

	# Mastery completion modal (T4)
	await _capture_transition("05_mastery_completion", 10, ["simile", "metaphor", "personification", "mastery"])

	# Finale completion experience (T5) - FinaleScreen stages (approved two-stage ending).
	# Captured as the final completion experience per app implementation; mastery modal is captured above.
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	for f in ["simile","metaphor","personification","mastery"]:
		_shot_clear_figure(f)
	SaveService._flush()
	await _goto_wait("res://scenes/finale/finale.tscn", 95)
	_cap("06_finale_completion_stage1")
	_press_text(get_tree().current_scene, "NEXT")
	await _wait_frames(50)
	_cap("06b_finale_completion_stage2")

	print("SHOT RUNNER: adventure modal sequence done")
	get_tree().quit(0)

## ---------------------------------------------------------------- UI modernization capture (GUI)
func _run_ui_modernization_sequence() -> void:
	# Splash (modernized)
	SaveService.reset_for_testing()
	Flow.clear_crash_intro()
	await _goto_wait("res://scenes/splash/splash.tscn", 95)
	_cap("01_splash_modern")

	# Welcome - new player
	SaveService.reset_for_testing()
	Flow.clear_crash_intro()
	await _goto_wait("res://scenes/welcome/welcome.tscn", 70)
	_cap("02_welcome_new")

	# Welcome - returning player
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService._flush()
	await _goto_wait("res://scenes/welcome/welcome.tscn", 70)
	_cap("03_welcome_returning")

	# Home
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService._flush()
	await _goto_wait("res://scenes/home/home.tscn", 80)
	_cap("04_home")

	# Survivor/character selection (solo context)
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	Flow.play_mode = "solo"
	await _goto_wait("res://scenes/survivor/survivor.tscn", 80)
	_cap("05_character_selection")

	# Name/identity
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	await _goto_wait("res://scenes/name/name.tscn", 70)
	_cap("06_player_naming")

	# How to play, settings, badges, progress, bag
	for spec in [["07_how_to_play","res://scenes/how_to/how_to.tscn"],["08_settings","res://scenes/settings/settings.tscn"],["09_my_badges","res://scenes/badges/badges.tscn"],["10_my_progress","res://scenes/progress/progress.tscn"],["11_explorer_bag","res://scenes/bag/bag.tscn"]]:
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer","aivan","solo")
		SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		_shot_clear_figure("simile") # some progress for visual richness
		SaveService._flush()
		await _goto_wait(spec[1], 75)
		_cap(spec[0])

	# World map
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	_shot_clear_figure("simile")
	SaveService._flush()
	Flow.clear_crash_intro(); Flow.figure = "metaphor"; Flow.set_session(4)
	await _goto_wait("res://scenes/world_map/world_map.tscn", 100)
	_cap("12_world_map")

	# Mission maps
	for spec in [["13_mission_map_simile","simile",1,[]],["14_mission_map_metaphor","metaphor",4,["simile"]]]:
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer","aivan","solo")
		SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		for f in spec[3]: _shot_clear_figure(f)
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = spec[1]; Flow.set_session(spec[2]); Flow.entry_level = 0
		await _goto_wait("res://scenes/mission_map/mission_map.tscn", 85)
		_cap(spec[0])

	# Session hub, learn, simulate, play
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService._flush()
	Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
	await _goto_wait("res://scenes/session_hub/session_hub.tscn", 75)
	_cap("15_session_hub")
	Flow.figure = "simile"; Flow.set_session(1)
	await _goto_wait("res://scenes/learn/learn.tscn", 75)
	_cap("16_learn")
	Flow.figure = "simile"; Flow.set_session(1)
	await _goto_wait("res://scenes/simulate/simulate.tscn", 80)
	_cap("17_simulate")
	SaveService.mark_learned("simile_1"); SaveService.mark_explored("simile_1"); SaveService.mark_simulated("simile_1")
	Flow.figure = "simile"; Flow.set_session(1); Flow.entry_level = 0
	await _goto_wait("res://scenes/play/play.tscn", 85)
	_cap("18_play")

	# Explore + mini lesson screen
	SaveService.mark_learned("simile_1")
	Flow.figure = "simile"; Flow.set_session(1)
	await _goto_wait("res://scenes/explore/explore.tscn", 85)
	_cap("18b_explore")
	await _goto_wait("res://scenes/lessons/lessons.tscn", 75)
	_cap("18c_lessons")

	# Transition modal sample
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	_shot_clear_figure("simile")
	var s3 := Content.session(3); _shot_clear_session(s3)
	Flow.set_session(3); Flow.entry_level = 0
	await _goto_wait("res://scenes/session_end/session_end.tscn", 90)
	_cap("19a_session_end")
	_shot_press_next(get_tree().current_scene)
	await _wait_frames(45)
	_cap("19_transition_modal")

	# Mastery and finale
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	for f in ["simile","metaphor","personification"]: _shot_clear_figure(f)
	SaveService._flush()
	Flow.figure = "mastery"; Flow.set_session(10)
	await _goto_wait("res://scenes/mastery/mastery.tscn", 85)
	_cap("20_mastery")
	for f in ["simile","metaphor","personification","mastery"]: _shot_clear_figure(f)
	SaveService._flush()
	await _goto_wait("res://scenes/finale/finale.tscn", 85)
	_cap("21_finale")

	print("SHOT RUNNER: ui modernization sequence done")
	get_tree().quit(0)

## ---------------------------------------------------------------- portrait intro capture
## Renders the redesigned portrait intro screens through SubViewports that
## exactly replicate the on-device content_scale configuration (1080x1920
## logical canvas, canvas_items, aspect=expand) at the three target device
## resolutions. Deterministic: no reliance on wall-clock frame pacing.
const INTRO_RESOLUTIONS := [
	Vector2i(720, 1280),
	Vector2i(1080, 1920),
	Vector2i(1080, 2340),
]

func _run_intro_sequence() -> void:
	print("SHOT RUNNER: portrait intro capture begin")
	for res in INTRO_RESOLUTIONS:
		var tag := "%dx%d" % [res.x, res.y]
		_intro_setup_fresh()
		await _cap_intro_subview("res://scenes/splash/splash.tscn", res, "01_splash_new_%s" % tag, 75)
		_intro_setup_fresh()
		await _cap_intro_subview("res://scenes/splash/splash.tscn", res, "02_splash_loaded_%s" % tag, 75, 0.78)
		_intro_setup_fresh()
		await _cap_intro_subview("res://scenes/welcome/welcome.tscn", res, "03_welcome_new_%s" % tag, 80)
		_intro_setup_returning()
		await _cap_intro_subview("res://scenes/welcome/welcome.tscn", res, "04_welcome_returning_%s" % tag, 80)
	# Restore a clean test-save baseline, matching other capture modes.
	_intro_setup_returning()
	print("SHOT RUNNER: portrait intro capture done")
	get_tree().quit(0)

func _force_alpha(node: Node) -> void:
	if node is Control:
		(node as Control).modulate.a = 1.0
	for child in node.get_children():
		_force_alpha(child)

func _intro_setup_fresh() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
	SaveService._cfg.set_value(SaveService.PROFILE, "points", 0)
	SaveService._flush()
	Flow.clear_crash_intro()

func _intro_setup_returning() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", true)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
	SaveService._flush()
	_clear("simile", 30)
	_clear("metaphor", 12)
	_mark_session_stages(1)
	_mark_session_stages(2)
	_mark_session_stages(3)
	_mark_session_stages(4)
	Flow.clear_crash_intro()

func _cap_intro_subview(scene_path: String, res: Vector2i, name: String, frames: int = 75, load_bar_value: float = -1.0) -> void:
	var sv := SubViewport.new()
	sv.name = "IntroCapture_%s" % name
	sv.size = res
	sv.transparent_bg = false
	# Mirror UIKit._apply_portrait_canvas: 1080 px wide logical canvas whose
	# height matches the target device aspect exactly (no crop/letterbox).
	var aspect := float(res.y) / float(res.x)
	var logical_h := int(round(1080.0 * aspect))
	sv.size_2d_override = Vector2i(1080, clampi(logical_h, 1000, 2800))
	sv.size_2d_override_stretch = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.handle_input_locally = false
	add_child(sv)
	var packed: PackedScene = load(scene_path)
	if packed == null:
		printerr("SHOT RUNNER: cannot load ", scene_path)
		sv.queue_free()
		return
	var scene := packed.instantiate()
	sv.add_child(scene)
	# Wall-clock wait: headless/GUI frame pacing is not tied to 60 fps, so a
	# fixed frame count can capture mid-fade. Wait for the full intro fade
	# (~2.4 s) plus a generous margin instead.
	# Wall-clock wait. Splash auto-advances at 3.0 s, so stay clear of it;
	# the welcome fade chain completes well under 3 s.
	var wait_s := 2.55
	if not scene_path.contains("splash"):
		wait_s = 3.0
	await get_tree().create_timer(wait_s).timeout
	# Wall-clock variance + scene instantiation delay can leave a trailing
	# fade at alpha 0 on some frames. Force all Controls to their final,
	# fully-visible state so the still capture reflects the shipped UI.
	_force_alpha(scene)
	if load_bar_value >= 0.0:
		var bar := scene.find_child("LoadBar", true, false) as ProgressBar
		if bar != null:
			bar.value = load_bar_value
	for _i in range(3):
		await get_tree().process_frame
	var image: Image = sv.get_texture().get_image()
	var path := "%s/%s.png" % [_out, name]
	var err := image.save_png(path)
	print("SHOT RUNNER: saved ", path, " err=", err, " size=", image.get_size())
	sv.queue_free()
	for _i in range(2):
		await get_tree().process_frame

## ---------------------------------------------------------------- reference redesign capture
func _run_reference_sequence() -> void:
	SaveService.reset_for_testing()
	Flow.clear_crash_intro()
	await _goto_wait("res://scenes/splash/splash.tscn", 95)
	_cap("01_splash_reference")
	SaveService.reset_for_testing()
	await _goto_wait("res://scenes/welcome/welcome.tscn", 70)
	_cap("02_welcome_new")
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService._flush()
	await _goto_wait("res://scenes/welcome/welcome.tscn", 70)
	_cap("03_welcome_returning")
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService._flush()
	await _goto_wait("res://scenes/home/home.tscn", 80)
	_cap("04_home")
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	Flow.play_mode = "solo"
	await _goto_wait("res://scenes/survivor/survivor.tscn", 80)
	_cap("05_survivor_solo")
	SaveService.set_identity("Explorer","aivan","group")
	Flow.play_mode = "group"
	await _goto_wait("res://scenes/survivor/survivor.tscn", 80)
	_cap("06_survivor_group")
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	await _goto_wait("res://scenes/name/name.tscn", 70)
	_cap("07_name")
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	_shot_clear_figure("simile")
	SaveService._flush()
	for spec in [["08_how_to","res://scenes/how_to/how_to.tscn"],["09_settings","res://scenes/settings/settings.tscn"],["10_badges","res://scenes/badges/badges.tscn"],["11_progress","res://scenes/progress/progress.tscn"],["12_bag","res://scenes/bag/bag.tscn"]]:
		await _goto_wait(spec[1], 75)
		_cap(spec[0])
	await _goto_wait("res://scenes/lessons/lessons.tscn", 75)
	_cap("13_lessons")
	await _goto_wait("res://scenes/world_map/world_map.tscn", 95)
	_cap("14_world_map")
	Flow.figure = "simile"; Flow.set_session(1); Flow.entry_level = 0
	await _goto_wait("res://scenes/mission_map/mission_map.tscn", 85)
	_cap("15_mission_simile")
	await _goto_wait("res://scenes/session_hub/session_hub.tscn", 75)
	_cap("16_session_hub")
	await _goto_wait("res://scenes/learn/learn.tscn", 75)
	_cap("17_learn")
	SaveService.mark_learned("simile_1")
	await _goto_wait("res://scenes/explore/explore.tscn", 85)
	_cap("18_explore")
	await _goto_wait("res://scenes/simulate/simulate.tscn", 80)
	_cap("19_simulate")
	SaveService.mark_explored("simile_1"); SaveService.mark_simulated("simile_1")
	Flow.figure = "simile"; Flow.set_session(1); Flow.entry_level = 0
	await _goto_wait("res://scenes/play/play.tscn", 85)
	_cap("20_play")
	# Crash story + transition modal
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._flush()
	Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
	Flow.story_intro_id = "plane_crash"; Flow.story_next_scene = "res://scenes/mission_map/mission_map.tscn"
	Flow.from_crash_site = true
	await _goto_wait("res://scenes/world_map/world_map.tscn", 90)
	var crash := _find_crash_marker(get_tree().current_scene)
	if crash: crash.emit_signal("pressed")
	await _wait_frames(45)
	_cap("21_crash_modal")
	for i in range(30):
		var found := get_tree().current_scene.find_child("ContinueAdventureButton", true, false) if get_tree().current_scene else null
		if found != null:
			break
		var nxt := get_tree().current_scene.find_child("NextButton", true, false) if get_tree().current_scene else null
		if nxt == null:
			break
		(nxt as Button).emit_signal("pressed")
		await _wait_frames(12)
	await _wait_frames(10)
	_press_text(get_tree().current_scene, "CONTINUE ADVENTURE")
	await _wait_frames(70)
	_cap("22_after_yes")
	# Session end + transition
	_shot_clear_figure("simile")
	var s3 := Content.session(3); _shot_clear_session(s3)
	Flow.set_session(3); Flow.entry_level = 0
	await _goto_wait("res://scenes/session_end/session_end.tscn", 90)
	_cap("23_session_end")
	_shot_press_next(get_tree().current_scene)
	await _wait_frames(45)
	_cap("24_transition_modal")
	# Mastery + finale
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer","aivan","solo")
	SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	for f in ["simile","metaphor","personification"]: _shot_clear_figure(f)
	SaveService._flush()
	Flow.figure = "mastery"; Flow.set_session(10)
	await _goto_wait("res://scenes/mastery/mastery.tscn", 85)
	_cap("25_mastery")
	for f in ["simile","metaphor","personification","mastery"]: _shot_clear_figure(f)
	SaveService._flush()
	await _goto_wait("res://scenes/finale/finale.tscn", 85)
	_cap("26_finale")
	print("SHOT RUNNER: reference sequence done")
	get_tree().quit(0)
