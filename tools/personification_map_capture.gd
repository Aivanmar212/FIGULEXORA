extends Control
## Screenshot evidence for the PERSONIFICATION storybook map redesign.
## Run (windowed, never headless):
##   godot --path . res://tools/personification_map_capture.tscn -- --state=fresh --res=1920x1080
## States: fresh (region unlocked, none cleared) | locked (region locked)
##         mid (8 cleared) | done (30 cleared)
## Optional: --action=locked  (presses the first locked destination, keeps map)
## Writes into FIGULEXORA_PLANNING/PERSONIFICATION_MAP_REDESIGN/screenshots.

const OUT := "res://FIGULEXORA_PLANNING/PERSONIFICATION_MAP_REDESIGN/screenshots"


func _clear_figure(figure: String, count: int) -> void:
	var qs: Array = Content.questions(figure)
	for i in range(mini(count, qs.size())):
		SaveService.complete_level(qs[i], true, 3.4)


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var state := "fresh"
	var res := Vector2i(1920, 1080)
	var action := "none"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--state="):
			state = arg.get_slice("=", 1)
		elif arg.begins_with("--res="):
			var parts := arg.get_slice("=", 1).split("x")
			if parts.size() == 2:
				res = Vector2i(int(parts[0]), int(parts[1]))
		elif arg.begins_with("--action="):
			action = arg.get_slice("=", 1)
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	SaveService.set_crash_site_seen(true)
	Flow.clear_crash_intro()
	Flow.figure = "personification"
	Flow.set_session(7)
	Flow.entry_level = 0
	if state != "locked":
		_clear_figure("metaphor", 30)  # region unlock, as in real progression
	if state == "mid":
		_clear_figure("personification", 8)
	elif state == "done":
		_clear_figure("personification", 30)
	DisplayServer.window_set_size(res)
	await get_tree().process_frame
	var packed: PackedScene = load("res://scenes/mission_map/mission_map.tscn")
	var map := packed.instantiate()
	add_child(map)
	await get_tree().create_timer(2.0).timeout
	if action == "locked":
		for i in range(1, 6):
			var d := map.find_child("Destination%d" % i, true, false) as Button
			if d and d.get_node_or_null("Lock") != null:
				print("PERSON CAPTURE: pressing locked Destination%d" % i)
				d.emit_signal("pressed")
				break
		await get_tree().create_timer(0.5).timeout
	var found: Array[String] = []
	for n in ["Destination1", "Destination2", "Destination3", "Destination4", "Destination5",
			"Node1", "Node2", "Node10", "Band1", "Band2", "Band3", "BackButton",
			"WorldMapButton", "OpenHubButton", "BandInfo", "PersonificationBanner", "PersonGoalSign"]:
		if map.find_child(n, true, false) != null:
			found.append(n)
	print("PERSON CAPTURE nodes found (%d): %s" % [found.size(), ",".join(found)])
	for i in range(1, 6):
		var d := map.find_child("Destination%d" % i, true, false)
		if d:
			print("PERSON CAPTURE Destination%d lock=%s glow=%s starbadge=%s" % [
				i, d.get_node_or_null("Lock") != null, d.get_node_or_null("Glow") != null,
				d.get_node_or_null("StarBadge") != null])
	for _i in range(6):
		await get_tree().process_frame
	var image: Image = get_viewport().get_texture().get_image()
	var path := "%s/personification_map_%s_%s_%dx%d.png" % [OUT, state, action, res.x, res.y]
	if action != "none":
		path = "%s/personification_map_%s_%dx%d.png" % [OUT, state, res.x, res.y]
	var err := image.save_png(path)
	print("PERSON MAP CAPTURE: ", path, " err=", err, " size=", image.get_size())
	get_tree().quit(0)
