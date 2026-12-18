extends Node
## Phase 5.0.2A capture harness — same seven views and camera positions.
## Writes to a directory specified via --out= (never overwrites existing files).
const OUT := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_5_0_2A_SCREENSHOTS/before"
var _out := OUT

func _ready():
	print("CAP502A: ready")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.substr(6)
	var ok := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out))
	print("CAP502A: outdir ", _out, " err=", ok)
	var wd := Timer.new()
	wd.wait_time = 150.0
	wd.one_shot = true
	wd.autostart = true
	wd.timeout.connect(func():
		print("CAP502A: WATCHDOG TIMEOUT")
		get_tree().quit(2))
	add_child(wd)
	_bootstrap.call_deferred()

func _bootstrap():
	var anchor := Node.new()
	anchor.name = "Cap502A"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	await _run()

func _wait(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _capture(name: String) -> void:
	var vp := get_viewport()
	var tex = vp.get_texture() if vp else null
	var img = tex.get_image() if tex else null
	if img == null:
		print("null ", name)
		return
	var path: String = _out + "/" + name + ".png"
	if FileAccess.file_exists(path):
		print("skip_exists ", path)
		return
	var err = img.save_png(path)
	print("saved ", path, " err=", err)

func _setup():
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService.set_intro_lesson_page(0)
	Flow.clear_crash_intro()
	Flow.figure = "simile"
	Flow.set_session(1)

func _map():
	return get_tree().current_scene.get("_map3d")

func _open_map():
	_setup()
	get_tree().change_scene_to_file("res://scenes/world_map/world_map.tscn")
	await _wait(150)

func _run():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.substr(6)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await _open_map()
	var m = _map()

	await _capture("01_full_world_map_overview")

	if m and m.has_method("focus_landmark"):
		m.focus_landmark("simile"); await _wait(55)
		await _capture("02_main_island_and_shoreline")
		m.reset_view(); await _wait(45)

		m.focus_landmark("personification"); await _wait(55)
		await _capture("03_secondary_islands")
		m.reset_view(); await _wait(45)

		m.zoom_by(1.0)
		m.pan_by(Vector2(-300, 200)); await _wait(40)
		await _capture("04_ocean_depth_and_shoreline")
		m.reset_view(); await _wait(45)

		m.focus_landmark("metaphor"); await _wait(55)
		m.pan_by(Vector2(160, 120)); await _wait(35)
		await _capture("05_river_and_bridges")
		m.reset_view(); await _wait(45)

		await _capture("06_mission_markers_and_landmarks")

	DisplayServer.window_set_size(Vector2i(1080, 1920)); await _wait(30)
	await _open_map()
	await _capture("07_portrait_composition")

	DisplayServer.window_set_size(Vector2i(1920, 1080))
	print("PHASE 5.0.2A CAPTURE DONE")
	get_tree().quit(0)