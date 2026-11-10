class_name HomeScreen
extends FigulexoraScreen
## Home: the adventure's front door. Hero character on the left, mode selection
## on the right, utility dock along the bottom. Client contracts preserved:
## SoloButton, GroupButton, ContinueButton, SettingsButton, HowToButton,
## BadgesButton, ProgressButton, BagButton.

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	# Light cream scrim keeps the candy UI readable without darkening the art.
	var light_grade := UIKit.make_sky_gradient(Color(1, 1, 1, 0.18), Color(1, 1, 1, 0.0))
	add_child(light_grade)
	move_child(light_grade, 1)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var m := safe_margins()

	var root := MarginContainer.new()
	root.name = "HomeRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", m.left + 36)
	root.add_theme_constant_override("margin_right", m.right + 36)
	root.add_theme_constant_override("margin_top", m.top + 22)
	root.add_theme_constant_override("margin_bottom", m.bottom + 20)
	add_child(root)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	root.add_child(column)

	column.add_child(_build_top_bar())
	column.add_child(_build_center())
	column.add_child(_build_dock())

func _build_top_bar() -> Control:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 110)
	row.add_theme_constant_override("separation", 12)

	# Brand lockup
	var mark := PanelContainer.new()
	var mstyle := StyleBoxFlat.new()
	mstyle.bg_color = UIKit.YELLOW
	mstyle.border_color = UIKit.NAVY
	mstyle.set_border_width_all(4)
	mstyle.set_corner_radius_all(UIKit.RADIUS_MD)
	mstyle.anti_aliasing = true
	mstyle.content_margin_left = 20
	mstyle.content_margin_right = 20
	mstyle.content_margin_top = 8
	mstyle.content_margin_bottom = 8
	mstyle.shadow_color = Color(0.12, 0.23, 0.37, 0.28)
	mstyle.shadow_size = 10
	mstyle.shadow_offset = Vector2(0, 5)
	mark.add_theme_stylebox_override("panel", mstyle)
	var mark_label := UIKit.make_display("F", 46, UIKit.NAVY)
	mark.add_child(mark_label)
	row.add_child(mark)

	var brand_col := VBoxContainer.new()
	brand_col.alignment = BoxContainer.ALIGNMENT_CENTER
	brand_col.add_theme_constant_override("separation", -4)
	row.add_child(brand_col)
	var wordmark := UIKit.make_display("FIGULEXORA", 44, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT)
	brand_col.add_child(wordmark)
	var tagline := UIKit.make_label("THE GREAT LANGUAGE ADVENTURE", 15, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	brand_col.add_child(tagline)

	row.add_child(UIKit.make_spacer_h())

	# Player chip — cream card so it reads as part of the candy system.
	var profile := PanelContainer.new()
	var pstyle := UIKit.style_card(999)
	pstyle.content_margin_left = 12
	pstyle.content_margin_right = 22
	pstyle.content_margin_top = 8
	pstyle.content_margin_bottom = 8
	profile.add_theme_stylebox_override("panel", pstyle)
	profile.custom_minimum_size = Vector2(250, 0)
	row.add_child(profile)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 12)
	profile.add_child(prow)
	var avatar := PanelContainer.new()
	var astyle := StyleBoxFlat.new()
	astyle.bg_color = UIKit.CREAM
	astyle.set_corner_radius_all(999)
	astyle.set_border_width_all(3)
	astyle.border_color = UIKit.NAVY
	avatar.add_theme_stylebox_override("panel", astyle)
	var initial := UIKit.make_display(SaveService.active_player_name().substr(0, 1).to_upper(), 28, UIKit.NAVY)
	initial.custom_minimum_size = Vector2(44, 44)
	initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avatar.add_child(initial)
	prow.add_child(avatar)
	var ptext := VBoxContainer.new()
	ptext.alignment = BoxContainer.ALIGNMENT_CENTER
	ptext.custom_minimum_size = Vector2(170, 0)
	ptext.add_theme_constant_override("separation", -4)
	prow.add_child(ptext)
	ptext.add_child(UIKit.make_label(SaveService.active_player_name().to_upper(), 17, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	ptext.add_child(UIKit.make_label("★ %d" % SaveService.active_points(), 15, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))

	var gear := UIKit.make_medallion("⚙", UIKit.NAVY, 70.0)
	gear.name = "SettingsButton"
	gear.tooltip_text = "Settings"
	gear.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = "res://scenes/home/home.tscn"
		change_scene("res://scenes/settings/settings.tscn"))
	row.add_child(gear)
	return row

func _build_center() -> Control:
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 30)

	# ---------------------------------------------------------- hero (premium pedestal)
	var hero_holder := Control.new()
	hero_holder.custom_minimum_size = Vector2(640, 0)
	hero_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(hero_holder)
	# Soft glow disc behind the explorer (radial white bloom).
	var glow := TextureRect.new()
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 0.42))
	gr.set_color(1, Color(1, 1, 1, 0.0))
	var rt := GradientTexture2D.new()
	rt.gradient = gr
	rt.width = 256
	rt.height = 256
	rt.fill = GradientTexture2D.FILL_RADIAL
	rt.fill_from = Vector2(0.5, 0.5)
	rt.fill_to = Vector2(1.0, 1.0)
	glow.texture = rt
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.set_anchors_preset(Control.PRESET_CENTER)
	glow.offset_left = -290
	glow.offset_right = 290
	glow.offset_top = -300
	glow.offset_bottom = 300
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_holder.add_child(glow)
	# Premium: explorer presented full-body over the glow (no empty frame).
	# A gold ring pedestal behind would double-frame the subject; glow only.
	var explorer := TextureRect.new()
	explorer.name = "ExplorerArt"
	explorer.texture = load("res://assets/art/characters/explorer_hero.svg")
	explorer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	explorer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	explorer.set_anchors_preset(Control.PRESET_FULL_RECT)
	explorer.offset_left = 40
	explorer.offset_right = -40
	explorer.offset_top = 10
	explorer.offset_bottom = -6
	explorer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_holder.add_child(explorer)
	# Soft living idle (scale breathing; no layout-position tweening).
	UIKit.bind_svg_idle(explorer)
	explorer.modulate.a = 0.0
	var fade := create_tween()
	fade.tween_property(explorer, "modulate:a", 1.0, 0.5)

	# ---------------------------------------------------------- mode panel — cream hero
	var wrap := UIKit.make_cream_panel(Vector2.ZERO, 14.0)
	wrap.name = "ModePanelWrap"
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(wrap)
	var panel := UIKit.cream_inner(wrap)
	var pstyle := panel.get_theme_stylebox("panel") as StyleBoxFlat
	pstyle.content_margin_left = 34
	pstyle.content_margin_right = 34
	pstyle.content_margin_top = 30
	pstyle.content_margin_bottom = 30

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(col)

	var eyebrow := UIKit.make_label("WELCOME, EXPLORER!", 22, UIKit.BLUE_DEEP, HORIZONTAL_ALIGNMENT_LEFT)
	col.add_child(eyebrow)
	col.add_child(UIKit.make_display("How would you like to play today?", 38, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	var mode_chips := HBoxContainer.new()
	mode_chips.alignment = BoxContainer.ALIGNMENT_BEGIN
	mode_chips.add_theme_constant_override("separation", 10)
	col.add_child(mode_chips)
	mode_chips.add_child(UIKit.make_stat_chip("★ SOLO", UIKit.BLUE, 18))
	mode_chips.add_child(UIKit.make_stat_chip("❤  GROUP", UIKit.PINK, 18))

	var solo := _make_mode_card(
		"SOLO",
		"Play on your own and learn at your own pace.",
		"🧭", UIKit.BLUE, UIKit.SKY_LIGHT)
	solo.name = "SoloButton"
	solo.pressed.connect(func(): _start_mode("solo"))
	col.add_child(solo)

	var group := _make_mode_card(
		"GROUP",
		"Pass-and-play with 2–4 friends.",
		"👥", UIKit.PINK, UIKit.Y2K_YELLOW)
	group.name = "GroupButton"
	group.pressed.connect(func(): _start_mode("group"))
	col.add_child(group)

	if SaveService.has_profile() or SaveService.intro_seen() or SaveService.intro_lesson_page() > 0:
		var resume := UIKit.make_button("CONTINUE ADVENTURE", "orange", 30)
		resume.name = "ContinueButton"
		resume.custom_minimum_size = Vector2(0, 96)
		resume.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		resume.pressed.connect(_on_continue)
		col.add_child(resume)
	return row

func _make_mode_card(title: String, subtitle: String, glyph: String, accent: Color, tint: Color) -> Button:
	var button := Button.new()
	button.text = ""
	button.custom_minimum_size = Vector2(0, 128)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color.WHITE
	normal.border_color = UIKit.NAVY
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(UIKit.RADIUS_LG)
	normal.anti_aliasing = true
	normal.shadow_color = Color(0.12, 0.23, 0.37, 0.20)
	normal.shadow_size = 14
	normal.shadow_offset = Vector2(0, 6)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.border_color = accent
	hover.set_border_width_all(5)
	hover.shadow_size = 20
	hover.shadow_offset = Vector2(0, 8)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = UIKit.CREAM_SOFT
	pressed.shadow_size = 5
	pressed.shadow_offset = Vector2(0, 2)
	button.add_theme_stylebox_override("pressed", pressed)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	button.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)

	var tile := PanelContainer.new()
	tile.custom_minimum_size = Vector2(88, 88)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tstyle := StyleBoxFlat.new()
	tstyle.bg_color = accent
	tstyle.set_corner_radius_all(UIKit.RADIUS_MD)
	tstyle.anti_aliasing = true
	tstyle.shadow_color = Color(accent.r, accent.g, accent.b, 0.35)
	tstyle.shadow_size = 10
	tstyle.shadow_offset = Vector2(0, 4)
	tile.add_theme_stylebox_override("panel", tstyle)
	var icon := UIKit.make_label(glyph, 44, UIKit.WHITE)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(icon)
	row.add_child(tile)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.alignment = BoxContainer.ALIGNMENT_CENTER
	text_col.add_theme_constant_override("separation", 0)
	text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(text_col)
	var t := UIKit.make_display(title, 42, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.add_child(t)
	var s := UIKit.make_label(subtitle, 20, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.add_child(s)

	var chevron := UIKit.make_display("›", 54, Color("#B9C9E0"))
	chevron.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(chevron)
	return button

func _build_dock() -> Control:
	var wrap := UIKit.make_cream_panel(Vector2(0, 112), 8.0)
	wrap.name = "BottomBarWrap"
	var dock := UIKit.cream_inner(wrap)
	var dstyle := dock.get_theme_stylebox("panel") as StyleBoxFlat
	dstyle.content_margin_left = 14
	dstyle.content_margin_right = 14
	dstyle.content_margin_top = 10
	dstyle.content_margin_bottom = 10
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	dock.add_child(bar)
	_add_dock_button(bar, "HowToButton", "HOW TO PLAY", "?", func():
		Flow.return_scene = "res://scenes/home/home.tscn"
		change_scene("res://scenes/how_to/how_to.tscn"))
	_add_dock_button(bar, "BadgesButton", "MY BADGES", "★", func():
		Flow.return_scene = "res://scenes/home/home.tscn"
		change_scene("res://scenes/badges/badges.tscn"))
	_add_dock_button(bar, "ProgressButton", "MY PROGRESS", "≡", func():
		Flow.return_scene = "res://scenes/home/home.tscn"
		change_scene("res://scenes/progress/progress.tscn"))
	_add_dock_button(bar, "BagButton", "EXPLORER BAG", "🎒", func():
		Flow.return_scene = "res://scenes/home/home.tscn"
		change_scene("res://scenes/bag/bag.tscn"))
	return wrap

func _add_dock_button(bar: HBoxContainer, node_name: String, text: String, icon: String, action: Callable) -> void:
	var btn := UIKit.make_plank_button(text, icon, 22)
	btn.name = node_name
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 84)
	btn.pressed.connect(func(): AudioManager.play_click(); action.call())
	bar.add_child(btn)

func _start_mode(mode: String) -> void:
	AudioManager.play_select()
	Flow.play_mode = mode
	SaveService.set_identity(SaveService.player_name(), SaveService.survivor(), mode)
	if mode != "group":
		SaveService.clear_group()
	# Route to survivor selection with mode context (SaveService/Flow).
	change_scene("res://scenes/survivor/survivor.tscn")

func _on_continue() -> void:
	AudioManager.play_select()
	if SaveService.intro_seen():
		change_scene("res://scenes/world_map/world_map.tscn")
	elif SaveService.intro_lesson_page() > 0 or (not SaveService.intro_seen() and SaveService.has_profile()):
		change_scene("res://scenes/lessons/lessons.tscn")
	else:
		change_scene("res://scenes/world_map/world_map.tscn")
