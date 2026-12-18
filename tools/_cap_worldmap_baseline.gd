extends Node
## One-off baseline capture for the World Map visual reconstruction.
## Runs on the QA save profile only (pass --qa-fresh-profile --qa-fresh-reset).

const OUT := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/WORLD_MAP_RECONSTRUCTION/after"

func _ready() -> void:
	var wd := Timer.new()
	wd.wait_time = 90.0
	wd.one_shot = true
	wd.autostart = true
	wd.timeout.connect(func(): print("CAP WATCHDOG"); get_tree().quit(2))
	add_child(wd)
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "CapBaseline"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	await _run()

func _wait(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _capture(name: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("null ", name)
		return
	var path := OUT + "/" + name + ".png"
	print("saved ", path, " err=", img.save_png(path))

func _setup() -> void:
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService.set_intro_lesson_page(0)
	# Mid-journey visual state: Simile complete, Metaphor in progress.
	for q in Content.questions("simile"):
		SaveService.complete_level(q, true, 12.0)
	for i in range(12):
		var qs := Content.questions("metaphor")
		if i < qs.size():
			SaveService.complete_level(qs[i], true, 14.0)
	Flow.clear_crash_intro()
	Flow.figure = "simile"
	Flow.set_session(1)

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	_setup()
	get_tree().change_scene_to_file("res://scenes/world_map/world_map.tscn")
	await _wait(140)
	await _capture("01_world_map_after_1920x1080")
	DisplayServer.window_set_size(Vector2i(1600, 900))
	await _wait(30)
	await _capture("02_world_map_after_1600x900")
	# Typical Android 19.5:9 landscape aspect: verify portrait-style extremes do not
	# crop the nav, markers or HUD.
	DisplayServer.window_set_size(Vector2i(2340, 1080))
	await _wait(30)
	await _capture("03_world_map_after_2340x1080")
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await _wait(30)
	print("BASELINE CAPTURE DONE")
	get_tree().quit(0)
