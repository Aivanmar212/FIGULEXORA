extends Control
## Screenshot evidence for the Simile tropical jungle map replacement.
## Run (windowed, never headless):
##   godot --path . res://tools/simile_tropical_capture.tscn -- --qa-fresh-profile --state=fresh --res=1920x1080
## Options: --state=fresh|mid|done  --res=1920x1080|1600x900|1280x720  --figure=simile|metaphor|personification
## Writes into FIGULEXORA_PLANNING/SIMILE_TROPICAL_MAP/.

const OUT := "res://FIGULEXORA_PLANNING/SIMILE_TROPICAL_MAP"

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
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	SaveService.set_crash_site_seen(true)
	Flow.clear_crash_intro()
	Flow.figure = figure
	Flow.set_session(4 if figure == "metaphor" else (7 if figure == "personification" else 1))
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
	var found: Array[String] = []
	for n in ["Node1","Node2","Node3","Node4","Node5","Node6","Node7","Node8","Node9","Node10","StartSign","ProceedSign","CompassRose","BackButton","Band1","Band2","Band3","WorldMapButton","OpenHubButton","BandInfo"]:
		if map.find_child(n, true, false) != null:
			found.append(n)
	print("TROPICAL CAPTURE nodes found (%d): %s" % [found.size(), ",".join(found)])
	for _i in range(6):
		await get_tree().process_frame
	var image: Image = get_viewport().get_texture().get_image()
	var base := Content.figure_environment(figure)
	var path := "%s/simile_tropical_%s_%s_%dx%d.png" % [OUT, base, state, res.x, res.y]
	if figure != "simile":
		path = "%s/simile_tropical_%s_%s_%dx%d.png" % [OUT, figure, state, res.x, res.y]
	var err := image.save_png(path)
	print("TROPICAL MAP CAPTURE: ", path, " err=", err, " size=", image.get_size())
	get_tree().quit(0)
