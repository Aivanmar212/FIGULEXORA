class_name SettingsScreen
extends FigulexoraScreen
## Settings — client rows (PDF p2) + ratified decisions:
##   MUSIC (on/off + volume), SOUND FX (on/off + volume), HOT STYLE (Default/Colored),
##   FONT SIZE (3 steps), EDT CATEGORY LEVEL (per-category levels viewer),
##   ADVENTURER RANK (Safe/Beginner/Intermediate/Mastery — cosmetic title only).
## All settings persist immediately via SaveService and apply to audio buses.

var _rows: Dictionary = {}

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	add_scrim(0.45)
	AudioManager.play_open()
	var m := safe_margins()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 32)
	margin.add_theme_constant_override("margin_right", m.right + 32)
	margin.add_theme_constant_override("margin_top", m.top + 16)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 16)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	# top bar: title + X
	var top := HBoxContainer.new()
	column.add_child(top)
	top.add_child(UIKit.make_label("SETTINGS", 54, UIKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var close_btn := UIKit.make_medallion("✕", UIKit.RED, 96.0)
	close_btn.name = "CloseButton"
	close_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/home/home.tscn"))
	top.add_child(close_btn)

	# panel
	var panel := UIKit.make_parchment()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(panel)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 10)
	panel.add_child(list)

	list.add_child(_toggle_row("MUSIC", "Music and adventure ambience.", "music_on", UIKit.SKY))
	list.add_child(_volume_row("Music volume", "music_vol", UIKit.SKY))
	list.add_child(_toggle_row("SOUND FX", "Buttons, correct/wrong chimes, fanfares.", "sfx_on", UIKit.JUNGLE))
	list.add_child(_volume_row("Sound FX volume", "sfx_vol", UIKit.JUNGLE))
	list.add_child(_hot_style_row())
	list.add_child(_font_size_row())
	list.add_child(_category_levels_row())
	list.add_child(_rank_row())

	# footer hint
	var foot := UIKit.make_label("Progress saves on this device. No account, no internet.", 19, Color("#DFF3FF", 0.75))
	column.add_child(foot)

func _row_base(title: String, caption: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_theme_constant_override("separation", 0)
	row.add_child(box)
	var t := UIKit.make_label(title, 30, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT)
	box.add_child(t)
	var c := UIKit.make_label(caption, 18, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(c)
	return row

func _toggle(on: bool) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(170, 84)
	b.toggle_mode = true
	b.button_pressed = on
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(999)
	style.set_border_width_all(4)
	style.border_color = UIKit.WOOD_DARK
	style.content_margin_left = 18
	style.content_margin_right = 18
	b.add_theme_stylebox_override("normal", _toggle_style(true))
	b.add_theme_stylebox_override("pressed", _toggle_style(true))
	b.add_theme_stylebox_override("hover", _toggle_style(true))
	b.text = "ON" if on else "OFF"
	return b

func _toggle_style(enabled: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.set_corner_radius_all(999)
	s.set_border_width_all(4)
	s.border_color = UIKit.WOOD_DARK
	s.bg_color = UIKit.JUNGLE if enabled else Color("#B8B8B0")
	s.content_margin_left = 10
	s.content_margin_right = 10
	return s

func _refresh_toggle(button: Button, on: bool) -> void:
	button.text = "ON" if on else "OFF"
	button.add_theme_stylebox_override("normal", _toggle_style(on))
	button.add_theme_stylebox_override("pressed", _toggle_style(on))

func _toggle_row(title: String, caption: String, key: String, _accent: Color) -> HBoxContainer:
	var row := _row_base(title, caption)
	var toggle := Button.new()
	var on := bool(SaveService.setting(key))
	toggle.name = "Toggle_" + key
	toggle.custom_minimum_size = Vector2(170, 84)
	toggle.toggle_mode = true
	toggle.button_pressed = on
	toggle.text = "ON" if on else "OFF"
	toggle.add_theme_font_size_override("font_size", 32)
	toggle.add_theme_color_override("font_color", Color("#FFFDF2"))
	toggle.add_theme_stylebox_override("normal", _toggle_style(on))
	toggle.add_theme_stylebox_override("hover", _toggle_style(on))
	toggle.add_theme_stylebox_override("pressed", _toggle_style(on))
	toggle.toggled.connect(func(pressed: bool):
		SaveService.set_setting(key, pressed)
		AudioManager.play_click()
		SaveService.apply_audio_settings()
		_refresh_toggle(toggle, pressed))
	row.add_child(toggle)
	return row

func _volume_row(title: String, key: String, _accent: Color) -> HBoxContainer:
	var row := _row_base(title.to_upper(), "Slide right for louder.")
	var slider := HSlider.new()
	slider.name = "Volume_" + key
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(SaveService.setting(key))
	slider.custom_minimum_size = Vector2(360, 56)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(func(v: float):
		SaveService.set_setting(key, v)
		SaveService.apply_audio_settings())
	slider.drag_ended.connect(func(_value_changed: bool): AudioManager.play_click())
	row.add_child(slider)
	return row

func _hot_style_row() -> HBoxContainer:
	var row := _row_base("HOT STYLE", "Default = classic blue/yellow. Colored = category-accented panels.")
	var current := SaveService.hot_style()
	var button := UIKit.make_button("DEFAULT" if current == "default" else "COLORED", "blue", 28)
	button.name = "HotStyleButton"
	button.custom_minimum_size = Vector2(220, 84)
	button.pressed.connect(func():
		var new_style := "colored" if SaveService.hot_style() == "default" else "default"
		SaveService.set_setting("hot_style", new_style)
		button.text = "DEFAULT" if new_style == "default" else "COLORED"
		AudioManager.play_click())
	row.add_child(button)
	return row

func _font_size_row() -> HBoxContainer:
	var row := _row_base("FONT SIZE", "Small · Normal · Large. Larger text for younger readers.")
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	var labels := ["SMALL", "NORMAL", "LARGE"]
	for step in range(3):
		var b := Button.new()
		b.name = "FontStep%d" % step
		b.text = labels[step]
		b.custom_minimum_size = Vector2(120, 84)
		b.toggle_mode = true
		b.button_pressed = SaveService.font_step() == step
		b.add_theme_font_size_override("font_size", 22)
		var proc := func(font_step: int):
			return func():
				SaveService.set_setting("font_step", font_step)
				AudioManager.play_click()
				for child in box.get_children():
					if child is Button:
						child.button_pressed = int(String(child.name).replace("FontStep", "")) == font_step
		b.pressed.connect(proc.call(step))
		box.add_child(b)
	row.add_child(box)
	return row

func _category_levels_row() -> HBoxContainer:
	var row := _row_base("EDT CATEGORY LEVEL", "Your level in each figure of speech. Finishes unlock the next mission.")
	var button := UIKit.make_button("VIEW", "green", 28)
	button.name = "CategoryLevelsButton"
	button.custom_minimum_size = Vector2(220, 84)
	button.pressed.connect(func(): AudioManager.play_open(); _open_category_panel())
	row.add_child(button)
	return row

func _open_category_panel() -> void:
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.name = "CategoryLevelsPanel"
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := UIKit.make_parchment()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -470
	panel.offset_top = -280
	panel.offset_right = 470
	panel.offset_bottom = 280
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(UIKit.make_label("CATEGORY LEVELS", 38, UIKit.NAVY))
	# Live per-figure ledgers from the M3 save schema.
	for entry in [["SIMILE", "simile", 30, UIKit.JUNGLE], ["METAPHOR", "metaphor", 30, UIKit.SKY], ["PERSONIFICATION", "personification", 30, UIKit.ORANGE], ["MASTERY", "mastery", 5, UIKit.GOLD]]:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 14)
		var name := UIKit.make_label(String(entry[0]), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
		name.custom_minimum_size = Vector2(240, 0)
		line.add_child(name)
		var cleared := Progress.cleared(String(entry[1]))
		line.add_child(UIKit.make_progress_bar(cleared, int(entry[2]), entry[3] as Color))
		line.add_child(UIKit.make_label("%d / %d" % [cleared, int(entry[2])], 22, UIKit.NAVY, HORIZONTAL_ALIGNMENT_RIGHT))
		box.add_child(line)
	box.add_child(UIKit.make_label("Category levels mirror your live save.", 19, UIKit.INK))
	var close := UIKit.make_button("GOT IT!", "green", 30)
	close.pressed.connect(func(): AudioManager.play_close(); overlay.queue_free())
	box.add_child(close)
	add_child(overlay)

func _rank_row() -> HBoxContainer:
	var row := _row_base("ADVENTURER RANK", "Safe · Beginner · Intermediate · Mastery. A title only — never changes questions, timers or retries.")
	var current := SaveService.rank()
	var button := UIKit.make_button(current.to_upper(), "green", 28)
	button.name = "RankButton"
	button.custom_minimum_size = Vector2(240, 84)
	var ranks := ["Safe", "Beginner", "Intermediate", "Mastery"]
	button.pressed.connect(func():
		var idx := ranks.find(SaveService.rank())
		var next: String = ranks[(idx + 1) % ranks.size()]
		SaveService.set_setting("rank", next)
		button.text = next.to_upper()
		AudioManager.play_click())
	row.add_child(button)
	return row
