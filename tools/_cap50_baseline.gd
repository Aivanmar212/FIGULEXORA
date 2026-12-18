extends Node
## Phase 5.0 Gate 0 baseline capture harness.
## Read-only w.r.t. gameplay: resets only the QA/test save profile, never the
## production save. Writes new PNGs into PHASE_5_0_BASELINE (never overwrites).
const OUT := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_5_0_BASELINE"

func _ready():
	print("CAP50: ready")
	var ok := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	print("CAP50: outdir=", ProjectSettings.globalize_path(OUT), " err=", ok)
	# Watchdog so a stalled renderer can never hang the batch runner.
	var wd := Timer.new()
	wd.wait_time = 120.0
	wd.one_shot = true
	wd.autostart = true
	wd.timeout.connect(func():
		print("CAP50: WATCHDOG TIMEOUT - aborting")
		get_tree().quit(2))
	add_child(wd)
	_bootstrap.call_deferred()

func _bootstrap():
	var anchor := Node.new()
	anchor.name = "Cap50Baseline"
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
	var path: String = OUT + "/" + name + ".png"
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
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await _open_map()
	var m = _map()

	# 1. Full overview (default authored framing)
	await _capture("01_full_world_map_overview")

	if m and m.has_method("focus_landmark"):
		# 2. Main island (simile = central island destination)
		m.focus_landmark("simile"); await _wait(55)
		await _capture("02_main_island")
		m.reset_view(); await _wait(45)

		# 3. Secondary islands (personification = eastern island)
		m.focus_landmark("personification"); await _wait(55)
		await _capture("03_secondary_islands")
		m.reset_view(); await _wait(45)

		# 4. Ocean and shoreline (pan off-centre toward the coast, wide FOV)
		m.zoom_by(1.0)
		m.pan_by(Vector2(-300, 200)); await _wait(40)
		await _capture("04_ocean_and_shoreline")
		m.reset_view(); await _wait(45)

		# 5. River and bridges (metaphor sits on the river; nudge toward the crossing)
		m.focus_landmark("metaphor"); await _wait(55)
		m.pan_by(Vector2(160, 120)); await _wait(35)
		await _capture("05_river_and_bridges")
		m.reset_view(); await _wait(45)

		# 6. Mission markers and landmarks (default framing, markers visible)
		await _capture("06_mission_markers_and_landmarks")

	# 7. Portrait composition
	DisplayServer.window_set_size(Vector2i(1080, 1920)); await _wait(30)
	await _open_map()
	await _capture("07_portrait_composition")

	DisplayServer.window_set_size(Vector2i(1920, 1080))
	print("PHASE 5.0 BASELINE CAPTURE DONE")
	get_tree().quit(0)
