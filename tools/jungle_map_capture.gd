extends Control
## Dedicated evidence capture for the JUNGLE MISSION map redesign.
## Run (windowed, never headless):
##   godot --path . res://tools/jungle_map_capture.tscn -- --qa-fresh-profile --state=fresh --res=1920x1080
## Options: --state=fresh|mid|done   --res=1920x1080|1600x900|1280x720
## Writes into FIGULEXORA_PLANNING/VISUAL_UPGRADE/UI_UX_TRANSFORMATION/after/.
## --figure=jungle|river|repair switches the map (river/repair verify the
##   unchanged non-storybook presentations).

const OUT := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/UI_UX_TRANSFORMATION/after"

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var state := "fresh"
	var res := Vector2i(1920, 1080)
	var figure := "simile"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--state="):
			state = arg.get_slice("=", 1)
		elif arg.begins_with("--res="):
			var parts := arg.get_slice("=", 1).split("x")
			if parts.size() == 2:
				res = Vector2i(int(parts[0]), int(parts[1]))
		elif arg.begins_with("--figure="):
			figure = arg.get_slice("=", 1)
	# QA scratch save only (the --qa-fresh-profile flag is supplied by the caller).
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	SaveService.set_crash_site_seen(true)
	Flow.clear_crash_intro()
	Flow.figure = figure
	Flow.set_session(1)
	Flow.entry_level = 0
	var qs: Array = Content.questions(figure)
	var clear_count := 0
	if state == "mid":
		clear_count = 4
	elif state == "done":
		clear_count = 10
	for i in range(mini(clear_count, qs.size())):
		SaveService.complete_level(qs[i], true, 3.4)
	DisplayServer.window_set_size(res)
	await get_tree().process_frame
	var packed: PackedScene = load("res://scenes/mission_map/mission_map.tscn")
	var map := packed.instantiate()
	add_child(map)
	await get_tree().create_timer(1.8).timeout
	if state == "done":
		var band1 := map.find_child("Band1", true, false) as Button
		if band1:
			band1.emit_signal("pressed")
			await get_tree().create_timer(0.6).timeout
	for _i in range(6):
		await get_tree().process_frame
	var image: Image = get_viewport().get_texture().get_image()
	var base := Content.figure_environment(figure)
	var path := "%s/16_%s_map_%s_%s.png" % [OUT, base, state, "%dx%d" % [res.x, res.y]]
	var err := image.save_png(path)
	print("JUNGLE MAP CAPTURE: ", path, " err=", err, " size=", image.get_size())
	get_tree().quit(0)
