extends Node
## Phase 7.1 GUI evidence: standalone story, story_intro, home, mini-lesson (landscape viewport).

const OUT := "res://FIGURIXORA_PLANNING/VISUAL_UPGRADE/screenshots/phase_7_1_gui"

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.find("--phase71-extra") == -1:
		set_process(false)
		return
	_run.call_deferred()

func _cap(name: String) -> void:
	for i in range(3):
		await get_tree().process_frame
	var vp := get_viewport()
	if vp == null or vp.get_texture() == null:
		printerr("PHASE71: null viewport for ", name)
		return
	var img := vp.get_texture().get_image()
	if img == null:
		printerr("PHASE71: null image for ", name)
		return
	DirAccess.make_dir_recursive_absolute(OUT)
	var path := OUT + "/" + name + ".png"
	var err := img.save_png(path)
	print("PHASE71: saved ", path, " err=", err)

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _goto(path: String, frames: int = 90) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
	await _wait_frames(frames)

func _run() -> void:
	# Anchor so scene swaps don't free us
	var anchor := Node.new()
	anchor.name = "Phase71Anchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor

	if OS.get_cmdline_user_args().has("--phase71-landscape-welcome"):
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
		SaveService._flush()
		Flow.clear_crash_intro()
		get_tree().root.content_scale_size = Vector2i(1920, 1080)
		get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		UIKit.set_presentation(false)
		await _goto("res://scenes/welcome/welcome.tscn", 110)
		await _cap("10_welcome_landscape_split")
		print("PHASE71: landscape welcome capture done")
		get_tree().quit(0)
		return

	if OS.get_cmdline_user_args().has("--phase71-world"):
		get_tree().root.content_scale_size = Vector2i(1920, 1080)
		get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		UIKit.set_presentation(false)
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService.set_intro_seen(true)
		Flow.clear_story_route()
		await _goto("res://scenes/world/world.tscn", 120)
		await _cap("22_crash_site_3d_upgrade")
		print("PHASE71: world capture done")
		get_tree().quit(0)
		return

	if OS.get_cmdline_user_args().has("--phase71-home"):
		get_tree().root.content_scale_size = Vector2i(1920, 1080)
		get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		UIKit.set_presentation(false)
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService.set_intro_seen(true)
		SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
		SaveService._flush()
		Flow.clear_crash_intro()
		await _goto("res://scenes/home/home.tscn", 100)
		await _cap("30_home_refined")
		print("PHASE71: home capture done")
		get_tree().quit(0)
		return

	if OS.get_cmdline_user_args().has("--phase71-ui-screens"):
		get_tree().root.content_scale_size = Vector2i(1920, 1080)
		get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		UIKit.set_presentation(false)
		# Name entry
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", true)
		SaveService._flush()
		Flow.clear_story_route()
		await _goto("res://scenes/name/name.tscn", 95)
		await _cap("11_name_entry_premium")
		# Survivor selection
		await _goto("res://scenes/survivor/survivor.tscn", 95)
		await _cap("12_survivor_selection_premium")
		# Session hub (session 1)
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService.set_intro_seen(true)
		Flow.figure = "simile"
		Flow.set_session(1)
		Flow.entry_level = 0
		await _goto("res://scenes/session_hub/session_hub.tscn", 100)
		await _cap("13_session_hub_premium")
		# Learn
		Flow.return_scene = "res://scenes/session_hub/session_hub.tscn"
		await _goto("res://scenes/learn/learn.tscn", 95)
		await _cap("23_learn_premium")
		# Explore
		await _goto("res://scenes/explore/explore.tscn", 95)
		await _cap("24_explore_premium")
		# Simulate
		await _goto("res://scenes/simulate/simulate.tscn", 95)
		await _cap("25_simulate_premium")
		# Play
		Flow.return_scene = "res://scenes/session_hub/session_hub.tscn"
		await _goto("res://scenes/play/play.tscn", 100)
		await _cap("26_play_premium")
		# Mission map
		Flow.figure = "simile"
		Flow.set_session(1)
		Flow.entry_level = 0
		await _goto("res://scenes/mission_map/mission_map.tscn", 100)
		await _cap("27_mission_map_premium")
		# Mini lesson (simulate from world map path)
		Flow.figure = "simile"
		await _goto("res://scenes/learn/mini_lesson.tscn", 95)
		await _cap("28_mini_lesson_premium")
		# Lessons (mini-lesson intro pages)
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
		SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
		SaveService._flush()
		Flow.clear_story_route()
		await _goto("res://scenes/lessons/lessons.tscn", 100)
		await _cap("29_lessons_premium")
		# Session end (simulated complete)
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		Flow.figure = "simile"
		Flow.set_session(1)
		Flow.session_correct = 6
		Flow.session_hearts_left = 2
		Flow.session_points_start = 0
		await _goto("res://scenes/session_end/session_end.tscn", 100)
		await _cap("14_session_end_premium")
		# Mastery
		SaveService.reset_for_testing()
		SaveService.set_identity("Explorer", "aivan", "solo")
		Flow.figure = "mastery"
		Flow.set_session(10)
		await _goto("res://scenes/mastery/mastery.tscn", 100)
		await _cap("15_mastery_premium")
		# Finale
		await _goto("res://scenes/finale/finale.tscn", 100)
		await _cap("16_finale_premium")
		# Progress
		Flow.return_scene = "res://scenes/home/home.tscn"
		await _goto("res://scenes/progress/progress.tscn", 90)
		await _cap("17_progress_premium")
		# Badges
		await _goto("res://scenes/badges/badges.tscn", 90)
		await _cap("18_badges_premium")
		# Bag
		await _goto("res://scenes/bag/bag.tscn", 90)
		await _cap("19_bag_premium")
		# How to play
		await _goto("res://scenes/how_to/how_to.tscn", 90)
		await _cap("20_how_to_premium")
		# Settings
		await _goto("res://scenes/settings/settings.tscn", 90)
		await _cap("21_settings_premium")
		print("PHASE71: UI screen capture done")
		get_tree().quit(0)
		return

	# Crash Site experience (story introduction)
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._flush()
	Flow.story_intro_id = "plane_crash"
	Flow.story_next_scene = "res://scenes/world_map/world_map.tscn"
	Flow.from_crash_site = true
	await _goto("res://scenes/story/story_intro.tscn", 95)
	await _cap("06_crash_site_story")

	# Story intro bridge (data-driven)
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	Flow.story_intro_id = "plane_crash"
	Flow.story_next_scene = "res://scenes/world_map/world_map.tscn"
	await _goto("res://scenes/story/story_intro.tscn", 90)
	await _cap("07_story_intro_plane_crash")
	Flow.clear_story_route()

	# Home (adventure hub, returning/new context visual)
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService._flush()
	Flow.clear_crash_intro()
	await _goto("res://scenes/home/home.tscn", 100)
	await _cap("08_home_adventure_hub")

	# Mini lesson introduction (page 1)
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_story_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "crash_site_seen", false)
	SaveService._cfg.set_value(SaveService.PROFILE, "intro_lesson_page", 0)
	SaveService._flush()
	Flow.clear_crash_intro()
	await _goto("res://scenes/lessons/lessons.tscn", 100)
	await _cap("09_mini_lesson_intro_p1")

	print("PHASE71: extra capture done")
	get_tree().quit(0)
