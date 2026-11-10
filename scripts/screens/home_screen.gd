class_name HomeScreen
extends FigulexoraScreen
## Home — Phase 6 premium redesign ("one professionally designed game").
##
## Composition: full-bleed daytime-jungle art (the new intro backdrop), top HUD
## with compass brand lockup + player profile pill + settings medallion, a
## large live 3D explorer (approved rig, hero framing) on the left, and a
## right-aligned mode column: eyebrow, outlined headline, SOLO / GROUP cards,
## and a visually distinct but balanced CONTINUE ADVENTURE. A compact
## compass-series icon dock floats along the bottom.
##
## Client contracts preserved:
##   SoloButton, GroupButton, ContinueButton, SettingsButton, HowToButton,
##   BadgesButton, ProgressButton, BagButton, HomeRoot, ModePanelWrap,
##   BottomBarWrap, ExplorerArt. Flow/SaveService calls and routes are
##   identical to the previous implementation.

const ICON_SOLO := "res://assets/art/ui/icon_solo.svg"
const ICON_GROUP := "res://assets/art/ui/icon_group.svg"
const ICON_HOWTO := "res://assets/art/ui/icon_howto.svg"
const ICON_BADGE := "res://assets/art/ui/icon_badge.svg"
const ICON_PROGRESS := "res://assets/art/ui/icon_progress.svg"
const ICON_BAG := "res://assets/art/ui/icon_bag.svg"

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_intro_welcome.svg")
	# Gentle top grade so the HUD wordmark reads against the sky.
	var gt := Gradient.new()
	gt.set_color(0, Color(0.02, 0.10, 0.22, 0.52))
	gt.set_color(1, Color(0.02, 0.10, 0.22, 0.0))
	var tt := GradientTexture2D.new()
	tt.gradient = gt
	tt.width = 8
	tt.height = 256
	var top_grade := TextureRect.new()
	top_grade.name = "TopGrade"
	top_grade.texture = tt
	top_grade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	top_grade.stretch_mode = TextureRect.STRETCH_SCALE
	top_grade.set_anchors_preset(Control.PRESET_FULL_RECT)
	top_grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_grade)
	move_child(top_grade, 1)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var m := safe_margins()

	var root := MarginContainer.new()
	root.name = "HomeRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", m.left + 44)
	root.add_theme_constant_override("margin_right", m.right + 44)
	root.add_theme_constant_override("margin_top", m.top + 10)
	root.add_theme_constant_override("margin_bottom", m.bottom + 14)
	add_child(root)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	root.add_child(column)

	column.add_child(_build_top_bar())

	var center := HBoxContainer.new()
	center.name = "CenterRow"
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("separation", 28)
	column.add_child(center)
	center.add_child(_build_hero())
	center.add_child(_build_mode_panel())
	column.add_child(_build_dock())

func _build_top_bar() -> Control:
	var row := HBoxContainer.new()
	row.name = "TopBar"
	row.custom_minimum_size = Vector2(0, 100)
	row.add_theme_constant_override("separation", 16)

	# Brand lockup — same compass + wordmark as the intro.
	var brand := UIKit.make_brand_lockup(true, 82.0, 15)
	brand.name = "HomeBrand"
	brand.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(brand)

	row.add_child(UIKit.make_spacer_h())

	# Player profile pill (cream, navy rim — readable on the sky).
	var profile := PanelContainer.new()
	profile.name = "ProfileChip"
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color("#FFFDF5")
	pstyle.border_color = UIKit.NAVY
	pstyle.set_border_width_all(3)
	pstyle.set_corner_radius_all(999)
	pstyle.anti_aliasing = true
	pstyle.content_margin_left = 10
	pstyle.content_margin_right = 24
	pstyle.content_margin_top = 8
	pstyle.content_margin_bottom = 8
	pstyle.shadow_color = Color(0.04, 0.14, 0.26, 0.32)
	pstyle.shadow_size = 14
	pstyle.shadow_offset = Vector2(0, 6)
	profile.add_theme_stylebox_override("panel", pstyle)
	profile.custom_minimum_size = Vector2(240, 0)
	profile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(profile)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 10)
	profile.add_child(prow)
	var avatar := PanelContainer.new()
	var astyle := StyleBoxFlat.new()
	astyle.bg_color = UIKit.GOLD
	astyle.set_corner_radius_all(999)
	astyle.set_border_width_all(3)
	astyle.border_color = UIKit.NAVY
	astyle.anti_aliasing = true
	avatar.add_theme_stylebox_override("panel", astyle)
	avatar.custom_minimum_size = Vector2(56, 56)
	avatar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prow.add_child(avatar)
	var initial := UIKit.make_display(SaveService.active_player_name().substr(0, 1).to_upper(), 28, UIKit.NAVY)
	initial.custom_minimum_size = Vector2(56, 56)
	initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avatar.add_child(initial)
	var ptext := VBoxContainer.new()
	ptext.alignment = BoxContainer.ALIGNMENT_CENTER
	ptext.custom_minimum_size = Vector2(150, 0)
	ptext.add_theme_constant_override("separation", -2)
	prow.add_child(ptext)
	ptext.add_child(UIKit.make_label(SaveService.active_player_name().to_upper(), 17, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	ptext.add_child(UIKit.make_label("★ %d PTS" % SaveService.active_points(), 13, Color("#B87A00"), HORIZONTAL_ALIGNMENT_LEFT))

	var gear := UIKit.make_medallion("⚙", UIKit.NAVY, 84.0)
	gear.name = "SettingsButton"
	gear.tooltip_text = "Settings"
	gear.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gear.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = "res://scenes/home/home.tscn"
		change_scene("res://scenes/settings/settings.tscn"))
	row.add_child(gear)
	return row

func _build_hero() -> Control:
	var holder := Control.new()
	holder.name = "ExplorerArt"
	holder.custom_minimum_size = Vector2(700, 0)
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Live 3D explorer — approved rig, larger chest-up framing for Home.
	var hero := UIKit.make_intro_hero(SaveService.survivor(), Vector2(680, 800))
	hero.set_anchors_preset(Control.PRESET_CENTER)
	hero.offset_left = -340
	hero.offset_right = 340
	hero.offset_top = -400
	hero.offset_bottom = 400
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(hero)
	var stage: Node = hero.get_meta("stage", null)
	if stage != null and stage.has_method("set_spin"):
		stage.call("set_spin", false)
	if stage != null and stage.has_method("set_home_framing"):
		stage.call("set_home_framing")
	elif stage != null and stage.has_method("set_landscape_framing"):
		stage.call("set_landscape_framing")
	# Quiet idle; no attention-seeking gesture on the home hub.
	return holder

func _build_mode_panel() -> Control:
	var col := VBoxContainer.new()
	col.name = "ModePanelWrap"
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 6)

	var returning := SaveService.has_profile() or SaveService.intro_seen() or SaveService.intro_lesson_page() > 0
	var eyebrow := UIKit.make_stat_chip_dark("★  " + ("WELCOME BACK, EXPLORER!" if returning else "WELCOME, EXPLORER!"), UIKit.YELLOW, 16)
	eyebrow.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(eyebrow)
	col.add_child(UIKit.make_outlined("How would you\nlike to play?", 40, Color("#FFFFFF"), UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))

	var solo := _make_mode_card(
		"SOLO",
		"Learn at your own pace, Explorer.",
		ICON_SOLO, UIKit.BLUE)
	solo.name = "SoloButton"
	solo.pressed.connect(func(): _start_mode("solo"))
	col.add_child(solo)

	var group := _make_mode_card(
		"GROUP",
		"Pass-and-play with 2–4 friends.",
		ICON_GROUP, UIKit.PINK)
	group.name = "GroupButton"
	group.pressed.connect(func(): _start_mode("group"))
	col.add_child(group)

	if returning:
		var resume := UIKit.make_game_primary("CONTINUE ADVENTURE  →", "", 28)
		resume.name = "ContinueButton"
		resume.custom_minimum_size = Vector2(580, 112)
		resume.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		resume.pressed.connect(_on_continue)
		resume.tooltip_text = "Jump back in where you left off"
		col.add_child(resume)
	return col

func _make_mode_card(title: String, subtitle: String, icon_path: String, accent: Color) -> Button:
	var button := Button.new()
	button.text = ""
	button.custom_minimum_size = Vector2(580, 148)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#FFFDF5")
	normal.border_color = UIKit.NAVY
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(UIKit.RADIUS_LG)
	normal.anti_aliasing = true
	normal.shadow_color = Color(0.04, 0.16, 0.30, 0.34)
	normal.shadow_size = 16
	normal.shadow_offset = Vector2(0, 7)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.border_color = accent
	hover.set_border_width_all(5)
	hover.shadow_size = 22
	hover.shadow_offset = Vector2(0, 9)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#F5EDDC")
	pressed.shadow_size = 6
	pressed.shadow_offset = Vector2(0, 3)
	button.add_theme_stylebox_override("pressed", pressed)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	button.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)

	var tile := PanelContainer.new()
	tile.custom_minimum_size = Vector2(96, 96)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tile.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tstyle := StyleBoxFlat.new()
	tstyle.bg_color = accent
	tstyle.set_corner_radius_all(22)
	tstyle.anti_aliasing = true
	tstyle.shadow_color = Color(accent.r, accent.g, accent.b, 0.40)
	tstyle.shadow_size = 10
	tstyle.shadow_offset = Vector2(0, 4)
	tile.add_theme_stylebox_override("panel", tstyle)
	var icon := TextureRect.new()
	if ResourceLoader.exists(icon_path):
		icon.texture = load(icon_path)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(48, 48)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(icon)
	row.add_child(tile)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.alignment = BoxContainer.ALIGNMENT_CENTER
	text_col.add_theme_constant_override("separation", 2)
	text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(text_col)
	var t := UIKit.make_display(title, 27, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.add_child(t)
	var s := UIKit.wrap_label(subtitle, 16, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.add_child(s)

	var chevron := UIKit.make_display("›", 40, Color("#A9BCD6"))
	chevron.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chevron.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(chevron)

	UIKit.add_press_animation(button)
	UIKit.add_hover_lift(button)
	return button

func _build_dock() -> Control:
	var center := CenterContainer.new()
	center.name = "BottomBarWrap"
	center.custom_minimum_size = Vector2(0, 88)
	var bar := HBoxContainer.new()
	bar.name = "DockBar"
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 16)
	center.add_child(bar)
	_add_dock_button(bar, "HowToButton", "HOW TO PLAY", ICON_HOWTO, 200, func():
		Flow.return_scene = "res://scenes/home/home.tscn"
		change_scene("res://scenes/how_to/how_to.tscn"))
	_add_dock_button(bar, "BadgesButton", "MY BADGES", ICON_BADGE, 190, func():
		Flow.return_scene = "res://scenes/home/home.tscn"
		change_scene("res://scenes/badges/badges.tscn"))
	_add_dock_button(bar, "ProgressButton", "MY PROGRESS", ICON_PROGRESS, 200, func():
		Flow.return_scene = "res://scenes/home/home.tscn"
		change_scene("res://scenes/progress/progress.tscn"))
	_add_dock_button(bar, "BagButton", "EXPLORER BAG", ICON_BAG, 210, func():
		Flow.return_scene = "res://scenes/home/home.tscn"
		change_scene("res://scenes/bag/bag.tscn"))
	return center

func _add_dock_button(bar: HBoxContainer, node_name: String, text: String, icon_path: String, width: float, action: Callable) -> void:
	var btn := UIKit.make_nav_chip(icon_path, text, width)
	btn.name = node_name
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
