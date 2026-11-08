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

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.find("--capture-client-visual-prod") != -1:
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
	if _mode == "test":
		_queue = _pass2_targets().slice(0, 3)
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

func _m2_targets() -> Array:
	return [
		{"scene": "res://scenes/splash/splash.tscn", "out": "01_splash", "frames": 60},
		{"scene": "res://scenes/home/home.tscn", "out": "02_home", "frames": 60},
		{"scene": "res://scenes/settings/settings.tscn", "out": "03_settings", "frames": 60},
		{"scene": "res://scenes/survivor/survivor.tscn", "out": "04_survivor", "frames": 75},
		{"scene": "res://scenes/name/name.tscn", "out": "05_name", "frames": 60},
		{"scene": "res://scenes/story/story.tscn", "out": "06_story", "frames": 60},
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
		{"scene": "res://scenes/story/story.tscn", "out": "02_introduction", "frames": 60, "setup": "early"},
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
		{"scene": "res://scenes/story/story.tscn", "out": "14_crash_site_story", "frames": 70, "setup": "nav_crash_story"},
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
		{"scene": "res://scenes/story/story.tscn", "out": "10_crash_site_story_before_yes", "frames": 70, "setup": "nav_crash_story"},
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

func _nav_stabilization_targets() -> Array:
	return [
		{"scene": "res://scenes/world_map/world_map.tscn", "out": "01_main_adventure_map", "frames": 80, "setup": "nav_map_fresh"},
		{"scene": "res://scenes/story/story.tscn", "out": "02_crash_site_opening_story", "frames": 65, "setup": "nav_crash_story"},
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
		{"scene": "res://scenes/story/story.tscn", "out": "02_crash_site_opening_story", "frames": 65, "setup": "nav_crash_story"},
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
		SaveService.set_mode("solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._flush()
		Flow.clear_crash_intro(); return
	if name == "group_select":
		SaveService.reset_for_testing()
		SaveService.set_mode("group")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._flush()
		Flow.clear_crash_intro(); return
	if name == "new_identity":
		SaveService.reset_for_testing()
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
		SaveService.set_mode("solo")
		SaveService._flush()
		Flow.clear_crash_intro()
		return
	if name == "returning_map":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService.set_intro_seen(true)
		SaveService.set_crash_story_seen(true)
		SaveService.set_intro_lesson_page(0)
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return

	if name == "new_home":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return
	if name == "new_lessons":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return

	if name == "nav_map_fresh":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return
	if name == "nav_map":
		SaveService.reset_for_testing()
		SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true)
		SaveService.set_intro_lesson_page(0)
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1)
		return
	if name == "nav_crash_story":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._flush()
		Flow.begin_crash_intro()
		return
	if name == "nav_crash_lessons":
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService.set_crash_story_seen(true)
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.crash_intro_pending = true
		Flow.figure = "simile"; Flow.set_session(1)
		return
	if name == "nav_simile_map":
		SaveService.reset_for_testing()
		SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true)
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(1); Flow.entry_level = 0
		return
	if name == "nav_simile_complete":
		SaveService.reset_for_testing(); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true)
		Flow.clear_crash_intro(); Flow.figure = "simile"; Flow.set_session(3)
		for q in Content.session_questions(Content.session(3)):
			SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
		SaveService._flush()
		return
	if name == "nav_metaphor_map":
		SaveService.reset_for_testing(); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true)
		for q in Content.questions("simile"):
			SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "metaphor"; Flow.set_session(4); Flow.entry_level = 0
		return
	if name == "nav_metaphor_complete":
		SaveService.reset_for_testing(); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true)
		for q in Content.questions("simile"):
			SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
		for q in Content.session_questions(Content.session(6)):
			SaveService._cfg.set_value(SaveService.LEVELS, String(q.get("question_id","")), {"cleared":true,"attempts":1,"stars":5,"first_try":true})
		SaveService._flush()
		Flow.clear_crash_intro(); Flow.figure = "metaphor"; Flow.set_session(6)
		return
	if name == "nav_personification_map":
		SaveService.reset_for_testing(); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true)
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
