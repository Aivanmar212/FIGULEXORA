class_name SettingsScreen
extends FigulexoraScreen
## Settings (2D): Native game menu — grouped AUDIO / DISPLAY / GAMEPLAY / NOTIFICATIONS.
## Uses premium toggle switches + compact sliders. Persists via SaveService (all keys preserved).

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	add_scrim(0.40)
	AudioManager.play_open()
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
	list.add_child(_sfx_toggle_row())
	list.add_child(_music_toggle_row())
	list.add_child(_sfx_volume_row())
	list.add_child(_music_volume_row())

	# ---- DISPLAY ----
	list.add_child(UIKit.make_section_header("DISPLAY  ✦", UIKit.SKY))
	list.add_child(_theme_row())
	list.add_child(_font_slider_row())

	# ---- GAMEPLAY ----
	list.add_child(UIKit.make_section_header("GAMEPLAY  🎯", UIKit.JUNGLE))
	list.add_child(_category_level_row())

	# ---- NOTIFICATIONS ----
	list.add_child(UIKit.make_section_header("NOTIFICATIONS  🔔", UIKit.PINK))
	list.add_child(_push_toggle_row())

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
	var card := UIKit.make_card(Color("transparent"), UIKit.RADIUS_MD)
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
	# Game toggle — blue pill ON, grey pill OFF; 160×72 thumb-safe.
	var btn := UIKit.make_toggle(on, UIKit.BLUE)
	btn.name = name_hint
	btn.custom_minimum_size = Vector2(160, 72)
	return btn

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

# Legacy combined volume row preserved for save compat (writes both keys)
func _volume_slider_row() -> Control:
	return _sfx_volume_row()

func _theme_row() -> Control:
	var current := SaveService.hot_style()
	var btn := UIKit.make_game_secondary("DEFAULT" if current == "default" else "COLORED", "", 22)
	btn.name = "ThemeButton"
	btn.custom_minimum_size = Vector2(220, 84)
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
	btn.custom_minimum_size = Vector2(180, 84)
	btn.pressed.connect(func(): AudioManager.play_open(); _open_category_panel())
	return UIKit.make_settings_row(UIKit.ICON_BADGE, UIKit.GOLD, "CATEGORY LEVELS", "View your level in each category (Simile, Metaphor, Personification, Mastery).", btn)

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
	var dim := UIKit.make_scrim(0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UIKit.make_modal_panel(860)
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
	close.custom_minimum_size = Vector2(200, 84)
	close.pressed.connect(func(): AudioManager.play_close(); overlay.queue_free())
	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	crow.add_child(close)
	box.add_child(crow)
	add_child(overlay)
