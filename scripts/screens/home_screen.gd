class_name HomeScreen
extends FigulexoraScreen
## FIGULEXORA Home — client composition (PDF p2/p3):
##   gear (top-left) · FIGULEXORA sign (top-center) · red X (top-right)
##   explorer art (left) · SOLO / GROUP planks (right of art)
##   bottom plank bar: HOW TO PLAY | MY BADGES | MY PROGRESS | EXPLORER BAG

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	add_scrim(0.16)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var m := safe_margins()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 16)
	margin.add_theme_constant_override("margin_right", m.right + 16)
	margin.add_theme_constant_override("margin_top", m.top + 8)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 10)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	# ---------- top row ----------
	var top := HBoxContainer.new()
	column.add_child(top)
	var gear := UIKit.make_medallion("⚙", UIKit.GOLD, 104.0)
	gear.name = "SettingsButton"
	gear.tooltip_text = "Settings"
	gear.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/settings/settings.tscn"))
	top.add_child(gear)
	top.add_child(_hspacer())

	# central sign wordmark
	var sign := UIKit.make_parchment()
	var sign_style := UIKit.style_parchment(18, 8)
	sign_style.bg_color = Color("#6B4220")
	sign_style.border_color = Color("#3B2410")
	sign.add_theme_stylebox_override("panel", sign_style)
	sign.custom_minimum_size = Vector2(760, 118)
	var sign_box := VBoxContainer.new()
	sign_box.alignment = BoxContainer.ALIGNMENT_CENTER
	sign_box.add_theme_constant_override("separation", 0)
	sign.add_child(sign_box)
	var brand := UIKit.make_label("FIGULEXORA", 82, Color("#FFD54A"))
	brand.add_theme_constant_override("outline_size", 10)
	brand.add_theme_color_override("font_outline_color", Color("#3B2410"))
	sign_box.add_child(brand)
	var brand_sub := UIKit.make_label("THE GREAT LANGUAGE ADVENTURE", 17, Color("#FFF3D6"))
	sign_box.add_child(brand_sub)
	top.add_child(sign)
	top.add_child(_hspacer())

	var close_btn := UIKit.make_medallion("✕", UIKit.RED, 104.0)
	close_btn.name = "ExitButton"
	close_btn.tooltip_text = "Quit"
	close_btn.add_theme_font_size_override("font_size", 56)
	close_btn.pressed.connect(_open_exit_confirm)
	top.add_child(close_btn)

	# ---------- middle: explorer art + play CTAs ----------
	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_theme_constant_override("separation", 12)
	column.add_child(middle)
	var explorer := TextureRect.new()
	explorer.texture = load("res://assets/art/characters/explorer_hero.svg")
	explorer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	explorer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	explorer.custom_minimum_size = Vector2(480, 0)
	explorer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	middle.add_child(explorer)

	var ctas := VBoxContainer.new()
	ctas.alignment = BoxContainer.ALIGNMENT_CENTER
	ctas.add_theme_constant_override("separation", 26)
	middle.add_child(ctas)
	var cta_spacer := _vspacer()
	ctas.add_child(cta_spacer)
	var solo := _make_mode_button("SOLO", "Play on your own and learn at your own pace.", "#3FA34D")
	solo.name = "SoloButton"
	solo.pressed.connect(func():
		AudioManager.play_select()
		SaveService.set_identity(SaveService.player_name(), SaveService.survivor(), "solo")
		SaveService.clear_group()
		change_scene("res://scenes/survivor/survivor.tscn"))
	ctas.add_child(solo)
	var group := _make_mode_button("GROUP", "Pass-and-play with 2–4 friends.", "#2E8BD0")
	group.name = "GroupButton"
	group.pressed.connect(func():
		AudioManager.play_select()
		SaveService.set_identity(SaveService.player_name(), SaveService.survivor(), "group")
		change_scene("res://scenes/survivor/survivor.tscn"))
	ctas.add_child(group)
	ctas.add_child(_vspacer(1.6))

	# ---------- resume bar ----------
	if SaveService.intro_seen():
		var resume_row := HBoxContainer.new()
		resume_row.alignment = BoxContainer.ALIGNMENT_CENTER
		resume_row.add_theme_constant_override("separation", 14)
		column.add_child(resume_row)
		var next_region := Progress.next_region()
		var resume_label := "CONTINUE ADVENTURE"
		if next_region == "home":
			resume_label = "GO HOME - FINALE"
		elif next_region != "":
			resume_label = "CONTINUE - %s" % Content.figure_title(next_region)
		var resume := UIKit.make_button(resume_label, "green", 26)
		resume.name = "ContinueButton"
		resume.custom_minimum_size = Vector2(620, 78)
		resume.pressed.connect(func(): AudioManager.play_select(); change_scene("res://scenes/world_map/world_map.tscn"))
		resume_row.add_child(resume)
	elif SaveService.intro_lesson_page() > 0 or (not SaveService.intro_seen() and SaveService.has_profile()):
		# Abandoned in-progress intro: resume lessons.
		var resume_row := HBoxContainer.new()
		resume_row.alignment = BoxContainer.ALIGNMENT_CENTER
		resume_row.add_theme_constant_override("separation", 14)
		column.add_child(resume_row)
		var resume := UIKit.make_button("CONTINUE LESSONS", "green", 26)
		resume.name = "ContinueButton"
		resume.custom_minimum_size = Vector2(620, 78)
		resume.pressed.connect(func(): AudioManager.play_select(); change_scene("res://scenes/lessons/lessons.tscn"))
		resume_row.add_child(resume)

	# ---------- bottom plank bar ----------
	var plank := PanelContainer.new()
	var plank_style := StyleBoxFlat.new()
	plank_style.bg_color = Color("#5C3A1E")
	plank_style.border_color = Color("#2F1D0D")
	plank_style.set_border_width_all(6)
	plank_style.corner_radius_top_left = 22
	plank_style.corner_radius_top_right = 22
	plank_style.corner_radius_bottom_left = 22
	plank_style.corner_radius_bottom_right = 22
	plank_style.content_margin_left = 22
	plank_style.content_margin_right = 22
	plank_style.content_margin_top = 14
	plank_style.content_margin_bottom = 14
	plank.add_theme_stylebox_override("panel", plank_style)
	column.add_child(plank)
	var bar := HBoxContainer.new()
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 26)
	plank.add_child(bar)
	var how := UIKit.make_plank_button("HOW TO PLAY", "?", 26)
	how.name = "HowToButton"
	how.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/how_to/how_to.tscn"))
	bar.add_child(how)
	var badges := UIKit.make_plank_button("MY BADGES", "★", 26)
	badges.name = "BadgesButton"
	badges.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/badges/badges.tscn"))
	bar.add_child(badges)
	var progress := UIKit.make_plank_button("MY PROGRESS", "≡", 26)
	progress.name = "ProgressButton"
	progress.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/progress/progress.tscn"))
	bar.add_child(progress)
	var bag := UIKit.make_plank_button("EXPLORER BAG", "+", 26)
	bag.name = "BagButton"
	bag.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/bag/bag.tscn"))
	bar.add_child(bag)

	# group roster chip (only when a group run is saved)
	var players := SaveService.group_players()
	if SaveService.mode() == "group" and players.size() > 0:
		var names := PackedStringArray()
		for p in players:
			names.append(String(p.get("name", "?")))
		var chip := UIKit.make_chip("GROUP RUN — " + " · ".join(names), UIKit.SKY)
		chip.name = "GroupRosterChip"
		chip.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		add_child(chip)

func _make_mode_button(title: String, subtitle: String, accent: String) -> Button:
	var button := Button.new()
	var accent_c := Color(accent)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#7A4E23")
	style.border_color = accent_c
	style.border_width_bottom = 8
	style.border_width_top = 3
	style.border_width_left = 5
	style.border_width_right = 5
	style.set_corner_radius_all(22)
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 18
	style.content_margin_bottom = 20
	style.shadow_color = Color(0, 0, 0, 0.42)
	style.shadow_size = 14
	style.shadow_offset = Vector2(0, 8)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#8A5A2B")
	hover.border_color = accent_c.lightened(0.12)
	hover.shadow_size = 16
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	var pressed := style.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#5E3A18")
	pressed.border_color = Color("#FFD54A")
	pressed.shadow_size = 5
	pressed.shadow_offset = Vector2(0, 3)
	pressed.content_margin_top = 20
	pressed.content_margin_bottom = 18
	button.add_theme_stylebox_override("pressed", pressed)
	button.text = ""
	button.custom_minimum_size = Vector2(560, 154)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	button.add_child(box)
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	var t := UIKit.make_label(title, 58, accent_c.lightened(0.28))
	t.add_theme_constant_override("outline_size", 7)
	t.add_theme_color_override("font_outline_color", Color("#2A1808"))
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(t)
	var s := UIKit.make_label(subtitle, 20, Color("#FFF3D6"))
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(s)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return button

func _hspacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _vspacer(ratio: float = 1.0) -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _open_exit_confirm() -> void:
	AudioManager.play_close()
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.name = "ExitConfirm"
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := UIKit.make_parchment()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -340
	panel.offset_top = -150
	panel.offset_right = 340
	panel.offset_bottom = 150
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	box.add_child(UIKit.make_label("LEAVE FIGULEXORA?", 40, UIKit.NAVY))
	box.add_child(UIKit.make_label("Your progress is saved on this device.", 24, UIKit.INK))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	var stay := UIKit.make_button("STAY", "green", 30)
	stay.pressed.connect(func(): AudioManager.play_click(); overlay.queue_free())
	row.add_child(stay)
	var quit := UIKit.make_button("QUIT", "orange", 30)
	quit.pressed.connect(func(): get_tree().quit())
	row.add_child(quit)
	add_child(overlay)
