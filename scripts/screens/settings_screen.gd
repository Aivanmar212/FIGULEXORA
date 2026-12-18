class_name SettingsScreen
extends FigulexoraScreen
## Settings (2D): Native game menu — grouped AUDIO / DISPLAY / GAMEPLAY / NOTIFICATIONS.
## Uses premium toggle switches + compact sliders. Persists via SaveService (all keys preserved).

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_fantasy_page.svg")
	add_scrim(0.40)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var content := build_page("SETTINGS", "Make the adventure yours", _on_back, _on_back)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 18)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)

	# ---- AUDIO ----
	list.add_child(UIKit.make_section_header("AUDIO  🔊", UIKit.YELLOW))
	list.add_child(_master_volume_row())
	list.add_child(_mute_toggle_row())
	list.add_child(_sfx_toggle_row())
	list.add_child(_music_toggle_row())
	list.add_child(_sfx_volume_row())
	list.add_child(_music_volume_row())

	# ---- DISPLAY ----
	list.add_child(UIKit.make_section_header("DISPLAY  ✦", UIKit.SKY))
	list.add_child(_fullscreen_row())
	list.add_child(_theme_row())

	# ---- ACCESSIBILITY ----
	list.add_child(UIKit.make_section_header("ACCESSIBILITY  ‹A›", UIKit.ORANGE))
	list.add_child(_font_slider_row())

	# ---- GAMEPLAY ----
	list.add_child(UIKit.make_section_header("GAMEPLAY  🎯", UIKit.JUNGLE))
	list.add_child(_category_level_row())

	# ---- NOTIFICATIONS ----
	list.add_child(UIKit.make_section_header("NOTIFICATIONS  🔔", UIKit.PINK))
	list.add_child(_push_toggle_row())

	# ---- GENERAL ----
	list.add_child(UIKit.make_section_header("GENERAL  ⚙", UIKit.MUTED))
	list.add_child(_reset_row())
	list.add_child(_reset_game_row())

	# ---- TESTING ----
	list.add_child(UIKit.make_section_header("TESTING MODE  🧪", UIKit.ORANGE))
	list.add_child(_testing_mode_row())

	# Rank footer (cosmetic only, preserved from SaveService)
	list.add_child(_rank_row())
	list.add_child(UIKit.make_label("Settings save automatically. No account or internet needed.", 16, Color(1, 1, 1, 0.65), HORIZONTAL_ALIGNMENT_CENTER))
	# Ensure scroll starts at the top so the AUDIO header is fully visible on open.
	scroll.scroll_vertical = 0
	scroll.scroll_horizontal = 0

func _on_back() -> void:
	AudioManager.play_close()
	var target := Flow.return_scene if Flow.return_scene != "" else "res://scenes/home/home.tscn"
	Flow.return_scene = ""
	change_scene(target)

func _row(title: String, caption: String) -> HBoxContainer:
	var card := UIKit.make_game_card(Color("transparent"), UIKit.RADIUS_MD)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	card.add_child(row)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	row.add_child(box)
	box.add_child(UIKit.make_display(title, 26, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	box.add_child(UIKit.wrap_label(caption, 18, UIKit.MUTED))
	row.set_meta("card", card)
	return row

func _toggle_control(on: bool, name_hint: String) -> Button:
	# Game toggle — blue pill ON, grey pill OFF; 176×88 thumb-safe.
	var btn := UIKit.make_toggle(on, UIKit.BLUE)
	btn.name = name_hint
	btn.custom_minimum_size = Vector2(176, 104)
	return btn

func _master_volume_row() -> Control:
	var slider := UIKit.make_game_slider(UIKit.GOLD)
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = SaveService.master_volume()
	slider.name = "MasterVolumeSlider"
	slider.value_changed.connect(func(v: float):
		SaveService.set_setting("master_vol", v)
		SaveService.apply_audio_settings())
	slider.drag_ended.connect(func(_c: bool): AudioManager.play_click())
	return UIKit.make_settings_row(UIKit.ICON_SETTINGS, UIKit.GOLD, "MASTER VOLUME", "Overall loudness of music and effects.", slider)

func _mute_toggle_row() -> Control:
	var control := _toggle_control(SaveService.muted(), "MuteButton")
	control.pressed.connect(func():
		var on := not SaveService.muted()
		SaveService.set_setting("muted", on)
		SaveService.apply_audio_settings()
		UIKit.set_toggle_visual(control, on, UIKit.ORANGE)
		AudioManager.play_click())
	return UIKit.make_settings_row(UIKit.ICON_SOUND, UIKit.ORANGE, "MUTE ALL", "Silence every sound until you unmute.", control)

func _fullscreen_row() -> Control:
	var control := _toggle_control(SaveService.fullscreen(), "FullscreenButton")
	control.pressed.connect(func():
		var on := not SaveService.fullscreen()
		SaveService.set_setting("fullscreen", on)
		SaveService.apply_window_settings()
		UIKit.set_toggle_visual(control, on, UIKit.SKY)
		AudioManager.play_click())
	return UIKit.make_settings_row("⛶", UIKit.SKY, "FULLSCREEN", "Switch between windowed and fullscreen.", control)

func _sfx_toggle_row() -> Control:
	var control := _toggle_control(SaveService.sfx_on(), "SoundButton")
	control.pressed.connect(func():
		var on := not SaveService.sfx_on()
		SaveService.set_setting("sfx_on", on)
		SaveService.apply_audio_settings()
		UIKit.apply_settings()
		UIKit.set_toggle_visual(control, on, UIKit.BLUE)
		AudioManager.play_click())
	return UIKit.make_settings_row(UIKit.ICON_SOUND, UIKit.BLUE, "SOUND EFFECTS", "Turn sound effects on or off.", control)

func _music_toggle_row() -> Control:
	var control := _toggle_control(SaveService.music_on(), "MusicButton")
	control.pressed.connect(func():
		var on := not SaveService.music_on()
		SaveService.set_setting("music_on", on)
		SaveService.apply_audio_settings()
		UIKit.set_toggle_visual(control, on, UIKit.PINK)
		AudioManager.play_click())
	return UIKit.make_settings_row(UIKit.ICON_MUSIC, UIKit.PINK, "MUSIC", "Background adventure music.", control)

func _sfx_volume_row() -> Control:
	var slider := UIKit.make_game_slider(UIKit.BLUE)
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(SaveService.sfx_volume())
	slider.name = "SfxVolumeSlider"
	slider.value_changed.connect(func(v: float):
		SaveService.set_setting("sfx_vol", v)
		SaveService.apply_audio_settings())
	slider.drag_ended.connect(func(_c: bool): AudioManager.play_click())
	return UIKit.make_settings_row(UIKit.ICON_SOUND, UIKit.SKY, "SFX VOLUME", "Adjust sound effects volume.", slider)

func _music_volume_row() -> Control:
	var slider := UIKit.make_game_slider(UIKit.PINK)
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(SaveService.music_volume())
	slider.name = "MusicVolumeSlider"
	slider.value_changed.connect(func(v: float):
		SaveService.set_setting("music_vol", v)
		SaveService.apply_audio_settings())
	slider.drag_ended.connect(func(_c: bool): AudioManager.play_click())
	return UIKit.make_settings_row(UIKit.ICON_MUSIC, UIKit.PINK, "MUSIC VOLUME", "Adjust background music volume.", slider)

func _theme_row() -> Control:
	var current := SaveService.hot_style()
	var btn := UIKit.make_game_secondary("DEFAULT" if current == "default" else "COLORED", "", 22)
	btn.name = "ThemeButton"
	btn.custom_minimum_size = Vector2(230, 104)
	btn.pressed.connect(func():
		var n := "colored" if SaveService.hot_style() == "default" else "default"
		SaveService.set_setting("hot_style", n)
		UIKit.apply_settings()
		btn.text = "DEFAULT" if n == "default" else "COLORED"
		AudioManager.play_click())
	return UIKit.make_settings_row("🎨", UIKit.ORANGE, "THEME", "Default or Colored style.", btn)

func _font_slider_row() -> Control:
	var slider := UIKit.make_game_slider(UIKit.JUNGLE)
	slider.min_value = 0
	slider.max_value = 2
	slider.step = 1
	slider.value = float(SaveService.font_step())
	slider.name = "FontSizeSlider"
	var value_lbl := UIKit.make_pill(_font_label(SaveService.font_step()), "collected")
	slider.value_changed.connect(func(v: float):
		var step := int(round(v))
		SaveService.set_setting("font_step", step)
		UIKit.apply_settings()
		value_lbl.get_child(0).text = _font_label(step)
		AudioManager.play_click())
	return UIKit.make_settings_row("A", UIKit.JUNGLE, "FONT SIZE", "Small, Normal, or Large text.", slider)

func _font_label(step: int) -> String:
	match step:
		0: return "SMALL"
		2: return "LARGE"
		_: return "NORMAL"

## Full-unlock exploration mode: switches (on next launch) to the separate
## QA test profile where every level, mission and badge is unlocked. The
## production profile and its progress are kept untouched and return when
## the toggle is off. Works in every build with no launch arguments.
func _testing_mode_row() -> Control:
	var control := _toggle_control(SaveService.testing_unlock_enabled(), "TestingModeButton")
	control.pressed.connect(func():
		var on := not SaveService.testing_unlock_enabled()
		SaveService.set_testing_unlock_enabled(on)
		UIKit.set_toggle_visual(control, on, UIKit.ORANGE)
		AudioManager.play_click()
		show_toast("TESTING MODE %s — restart the game to apply. All levels, missions and badges unlock in the separate test profile; your real progress is kept safe." % ("ON" if on else "OFF"), UIKit.ORANGE))
	return UIKit.make_settings_row("🧪", UIKit.ORANGE, "TESTING MODE — UNLOCK ALL", "Exploration only: on the next launch, switches to the separate QA test profile with every level, mission and badge unlocked. Your real progress is kept safe. Restart the game to apply.", control)

func _push_toggle_row() -> Control:
	var control := _toggle_control(SaveService.push_on(), "PushButton")
	control.pressed.connect(func():
		var on := not SaveService.push_on()
		SaveService.set_setting("push_on", on)
		UIKit.set_toggle_visual(control, on, UIKit.PINK)
		AudioManager.play_click())
	return UIKit.make_settings_row("🔔", UIKit.PINK, "PUSH REMINDERS", "Local reminder preference only. No external push service or account.", control)

func _category_level_row() -> Control:
	var btn := UIKit.make_game_secondary("VIEW", "", 22)
	btn.name = "CategoryLevelsButton"
	btn.custom_minimum_size = Vector2(200, 104)
	btn.pressed.connect(func(): AudioManager.play_open(); _open_category_panel())
	return UIKit.make_settings_row(UIKit.ICON_BADGE, UIKit.GOLD, "CATEGORY LEVELS", "View your level in each category (Simile, Metaphor, Personification, Mastery).", btn)

func _reset_row() -> Control:
	var btn := UIKit.make_button("RESET", "red", 22)
	btn.name = "ResetSettingsButton"
	btn.custom_minimum_size = Vector2(200, 104)
	btn.pressed.connect(func(): AudioManager.play_open(); _open_reset_confirm())
	return UIKit.make_settings_row("⟲", UIKit.RED, "RESET SETTINGS", "Restore audio, display and text defaults. Your progress and profile are kept.", btn)

func _open_reset_confirm() -> void:
	var overlay := Control.new()
	overlay.name = "ResetSettingsPanel"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(UIKit.make_dialog_dim(Color(0.03, 0.06, 0.12, 0.72)))
	var center := UIKit.make_dialog_center()
	overlay.add_child(center)
	var panel := UIKit.make_modal_panel(minf(760.0, get_viewport_rect().size.x - 120.0))
	center.add_child(panel)
	UIKit.animate_modal_enter(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	box.add_child(UIKit.make_display("RESET SETTINGS?", 32, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	box.add_child(UIKit.wrap_label("Audio, display mode and text size return to their defaults. Your profile, points and progress are not affected.", 20, UIKit.INK))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	var cancel := UIKit.make_game_secondary("CANCEL", "", 22)
	cancel.custom_minimum_size = Vector2(220, 104)
	cancel.pressed.connect(func():
		AudioManager.play_close()
		UIKit.animate_modal_exit(panel, func(): overlay.queue_free()))
	var reset := UIKit.make_button("RESET", "red", 24)
	reset.custom_minimum_size = Vector2(220, 104)
	reset.pressed.connect(func():
		SaveService.reset_settings()
		SaveService.apply_audio_settings()
		SaveService.apply_window_settings()
		UIKit.apply_settings()
		get_tree().reload_current_scene())
	row.add_child(cancel)
	row.add_child(reset)
	box.add_child(row)
	add_child(overlay)

func _reset_game_row() -> Control:
	var btn := UIKit.make_button("RESET GAME", "red", 22)
	btn.name = "ResetGameButton"
	btn.custom_minimum_size = Vector2(240, 104)
	btn.pressed.connect(func(): AudioManager.play_open(); _open_reset_game_confirm())
	return UIKit.make_settings_row("⟲", UIKit.RED, "RESET GAME", "Erase everything and start over like a new installation. All maps, badges, learning progress and rewards return to their original state. This action cannot be undone.", btn)

## Global reset confirmation. Cancelling changes nothing. Confirming runs
## the centralized SaveService.reset_entire_game() (fresh defaults flushed
## atomically to the save file), clears transient Flow navigation, then
## routes through the splash (the app entry point) so the player lands on
## the fresh welcome screen exactly as after a fresh install — no
## in-process screen keeps showing pre-reset progress.
func _open_reset_game_confirm() -> void:
	var overlay := Control.new()
	overlay.name = "ResetGamePanel"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(UIKit.make_dialog_dim(Color(0.03, 0.06, 0.12, 0.72)))
	var center := UIKit.make_dialog_center()
	overlay.add_child(center)
	var panel := UIKit.make_modal_panel(minf(820.0, get_viewport_rect().size.x - 120.0))
	center.add_child(panel)
	UIKit.animate_modal_enter(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	box.add_child(UIKit.make_display("RESET ENTIRE GAME?", 32, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	box.add_child(UIKit.wrap_label("Are you sure you want to reset your entire game? All maps, badges, achievements, learning progress, and saved rewards will return to their original state. This action cannot be undone.", 20, UIKit.INK))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	var cancel := UIKit.make_game_secondary("CANCEL", "", 22)
	cancel.name = "ResetGameCancelButton"
	cancel.custom_minimum_size = Vector2(220, 104)
	cancel.pressed.connect(func():
		AudioManager.play_close()
		UIKit.animate_modal_exit(panel, func(): overlay.queue_free()))
	var reset := UIKit.make_button("RESET GAME", "red", 24)
	reset.name = "ResetGameConfirmButton"
	reset.custom_minimum_size = Vector2(260, 104)
	reset.pressed.connect(func():
		SaveService.reset_entire_game()
		Flow.reset_transient()
		SaveService.apply_audio_settings()
		SaveService.apply_window_settings()
		UIKit.apply_settings()
		change_scene("res://scenes/splash/splash.tscn"))
	row.add_child(cancel)
	row.add_child(reset)
	box.add_child(row)
	add_child(overlay)

func _rank_row() -> Control:
	var row := _row("EXPLORER RANK", "Cosmetic title earned through play. Does not affect gameplay.")
	var pill := UIKit.make_pill(SaveService.rank().to_upper(), "next")
	row.add_child(pill)
	row.add_child(UIKit.make_label("  ", 18, UIKit.MUTED))
	return row.get_meta("card")

func _open_category_panel() -> void:
	var overlay := Control.new()
	overlay.name = "CategoryLevelsPanel"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(UIKit.make_dialog_dim(Color(0.03, 0.06, 0.12, 0.72)))
	var center := UIKit.make_dialog_center()
	overlay.add_child(center)
	var panel := UIKit.make_modal_panel(minf(860.0, get_viewport_rect().size.x - 120.0))
	center.add_child(panel)
	UIKit.animate_modal_enter(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(UIKit.make_display("CATEGORY LEVELS", 32, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	for entry in [["SIMILE", "simile", 30, UIKit.JUNGLE], ["METAPHOR", "metaphor", 30, UIKit.SKY], ["PERSONIFICATION", "personification", 30, UIKit.ORANGE], ["MASTERY", "mastery", 5, UIKit.GOLD]]:
		var cleared := Progress.cleared(String(entry[1]))
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 12)
		var n := UIKit.make_label(String(entry[0]), 20, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
		n.custom_minimum_size = Vector2(230, 0)
		r.add_child(n)
		r.add_child(UIKit.make_progress_bar(cleared, int(entry[2]), entry[3] as Color, 22))
		r.add_child(UIKit.make_label("%d / %d" % [cleared, int(entry[2])], 18, UIKit.NAVY))
		box.add_child(r)
	var close := UIKit.make_game_secondary("CLOSE", "", 22)
	close.custom_minimum_size = Vector2(220, 104)
	close.pressed.connect(func():
		AudioManager.play_close()
		UIKit.animate_modal_exit(panel, func(): overlay.queue_free()))
	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	crow.add_child(close)
	box.add_child(crow)
	add_child(overlay)
