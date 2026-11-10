class_name StoryScreen
extends FigulexoraScreen
## STORY INTRO — verbatim client copy (DOCX §S1 / PDF p5). YES! continues to the lessons.

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_map_jungle.svg")
	add_scrim(0.58)
	AudioManager.play_open()
	var m := safe_margins()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 60)
	margin.add_theme_constant_override("margin_right", m.right + 60)
	margin.add_theme_constant_override("margin_top", m.top + 22)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 22)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)

	var crumb := HBoxContainer.new()
	crumb.add_theme_constant_override("separation", 10)
	crumb.add_child(UIKit.make_stat_chip_dark("CHAPTER 1", UIKit.YELLOW, 18))
	column.add_child(crumb)

	var title := UIKit.make_outlined("THE GREAT TAGONGON\nLANGUAGE ADVENTURE", 56, UIKit.WHITE, Color(0.02, 0.08, 0.18))
	title.add_theme_constant_override("outline_size", 12)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	column.add_child(title)
	var subtitle := UIKit.make_label("A Journey Home Through Figures of Speech", 26, UIKit.YELLOW, HORIZONTAL_ALIGNMENT_LEFT)
	column.add_child(subtitle)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var panel := UIKit.make_card(Color("transparent"), UIKit.RADIUS_LG)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var banner := PanelContainer.new()
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = Color("#FFF3D0")
	bstyle.set_corner_radius_all(UIKit.RADIUS_SM)
	bstyle.content_margin_left = 20
	bstyle.content_margin_right = 20
	bstyle.content_margin_top = 10
	bstyle.content_margin_bottom = 10
	banner.add_theme_stylebox_override("panel", bstyle)
	banner.add_child(UIKit.make_display("THE PLANE CRASH — START OF THE ADVENTURE", 24, UIColor_Brown()))
	box.add_child(banner)

	box.add_child(UIKit.make_eyebrow("STORY"))
	var story := UIKit.wrap_label("Welcome, Explorer! You and your classmates are part of a mission to help the survivors of a plane crash. The plane, carrying a group of adventurers, crashed in the beautiful area of Tagongon, Surigao del Sur. The survivors are safe, but they are stranded in an unknown part of Tagongon. The aircraft is badly damaged, and the path back home is not easy. Your role is to help the survivors get home by completing the missions and challenges along the way. Each mission will test your knowledge about figures of speech. The better you understand and use them, the closer you will be to helping the survivors reach safely.", 23, UIKit.INK)
	box.add_child(story)

	var mission_panel := PanelContainer.new()
	var mstyle := StyleBoxFlat.new()
	mstyle.bg_color = Color("#EAF2FF")
	mstyle.set_corner_radius_all(UIKit.RADIUS_SM)
	mstyle.content_margin_left = 20
	mstyle.content_margin_right = 20
	mstyle.content_margin_top = 12
	mstyle.content_margin_bottom = 12
	mission_panel.add_theme_stylebox_override("panel", mstyle)
	mission_panel.add_child(UIKit.wrap_label("Your Mission: Help the survivors complete the missions and find their way home.", 22, UIKit.BLUE_DEEP))
	box.add_child(mission_panel)

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 20)
	column.add_child(bottom)
	var back_btn := UIKit.make_button("BACK", "light", 24)
	back_btn.name = "BackButton"
	back_btn.custom_minimum_size = Vector2(190, 92)
	back_btn.visible = Flow.from_crash_site or Flow.crash_intro_pending
	back_btn.pressed.connect(_on_back)
	bottom.add_child(back_btn)
	bottom.add_child(UIKit.make_label("Are you ready to begin?", 28, UIKit.WHITE))
	var yes_btn := UIKit.make_button("YES!", "orange", 34)
	yes_btn.name = "YesButton"
	yes_btn.custom_minimum_size = Vector2(280, 96)
	yes_btn.pressed.connect(_on_yes)
	bottom.add_child(yes_btn)

func UIColor_Brown() -> Color:
	return Color("#8A5A12")

func _on_back() -> void:
	AudioManager.play_close()
	# Leave story without marking crash_story_seen; keep intro/lesson state intact.
	change_scene("res://scenes/world_map/world_map.tscn")

func _on_yes() -> void:
	AudioManager.play_select()
	# Crash Site Story (separate from Mini Lesson Introduction).
	# YES: mark crash story seen, preserve intro_seen, open SIMILE mission map.
	# Do not reopen introductory mini-lessons.
	if Flow.from_crash_site or Flow.crash_intro_pending:
		Flow.from_crash_site = false
		Flow.crash_intro_pending = false
		SaveService.set_crash_story_seen(true)
		Flow.figure = "simile"
		Flow.set_session(1)
		Flow.entry_level = 0
		Flow.return_scene = "res://scenes/world_map/world_map.tscn"
		# If intro was never completed/skipped (edge case), still route to SIMILE map
		# as specified for Crash Site Story YES; intro is gated before Main Adventure Map.
		change_scene("res://scenes/mission_map/mission_map.tscn")
		return
	# Direct/legacy access: show Main Adventure Map.
	change_scene("res://scenes/world_map/world_map.tscn")
