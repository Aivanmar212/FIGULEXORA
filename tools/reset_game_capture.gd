extends Control
## Screenshot evidence for the global game reset.
## Run (windowed): godot --path . res://tools/reset_game_capture.tscn -- --qa-fresh-profile
## Seeds the QA profile with progress, then captures: (1) seeded welcome
## (CONTINUE visible), (2) Settings RESET ENTIRE GAME? dialog, (3) fresh
## welcome after a real confirm (guarded change_scene, so the fresh state
## is asserted in-process here and proven on disk by the restart test).
## Writes into FIGULEXORA_PLANNING/GLOBAL_RESET/.

const OUT := "res://FIGULEXORA_PLANNING/GLOBAL_RESET"

func _shot(tag: String) -> void:
	for _i in range(6):
		await get_tree().process_frame
	var image: Image = get_viewport().get_texture().get_image()
	var path := "%s/%s.png" % [OUT, tag]
	var err := image.save_png(path)
	print("CAPTURE: ", path, " err=", err, " size=", image.get_size())

func _clear_children() -> void:
	for c in get_children():
		c.queue_free()
	await get_tree().process_frame

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	# --- Seed a returning player ---------------------------------------
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "kate", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	SaveService.set_crash_site_seen(true)
	SaveService.complete_level(Content.questions("simile")[0], true, 3.0)
	SaveService.complete_level(Content.questions("simile")[1], true, 3.0)
	SaveService.award_badge("badge_rookie")
	# (1) Before: seeded welcome with CONTINUE ADVENTURE.
	var welcome: PackedScene = load("res://scenes/welcome/welcome.tscn")
	var w = welcome.instantiate()
	add_child(w)
	await get_tree().create_timer(1.8).timeout
	await _shot("01_before_seeded_welcome")
	await _clear_children()
	# (2) Settings reset-game dialog on the seeded profile.
	var settings_packed: PackedScene = load("res://scenes/settings/settings.tscn")
	var s = settings_packed.instantiate()
	add_child(s)
	await get_tree().create_timer(1.2).timeout
	var btn := s.find_child("ResetGameButton", true, false) as Button
	if btn:
		btn.emit_signal("pressed")
		await get_tree().create_timer(0.8).timeout
	await _shot("02_reset_dialog")
	# (3) Real confirm (guarded) -> fresh welcome.
	var confirm_btn := s.find_child("ResetGameConfirmButton", true, false) as Button
	if confirm_btn:
		s.set("_transitioning", true)
		confirm_btn.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	print("CAPTURE is_fresh after confirm (in-process): ", SaveService.is_fresh())
	await _clear_children()
	var w2 = welcome.instantiate()
	add_child(w2)
	await get_tree().create_timer(1.8).timeout
	await _shot("03_after_reset_fresh_welcome")
	print("RESET CAPTURE DONE")
	get_tree().quit(0)
