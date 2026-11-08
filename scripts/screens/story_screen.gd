class_name StoryScreen
extends FigulexoraScreen
## STORY INTRO — verbatim client copy (DOCX §S1 / PDF p5). YES! continues to the lessons.

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_map_jungle.svg")
	add_scrim(0.30)
	AudioManager.play_open()
	var m := safe_margins()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 44)
	margin.add_theme_constant_override("margin_right", m.right + 44)
	margin.add_theme_constant_override("margin_top", m.top + 18)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 18)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	var title := UIKit.make_outlined("THE GREAT TAGONGON\nLANGUAGE ADVENTURE", 58, UIKit.GOLD, Color("#2A1808"))
	title.add_theme_constant_override("outline_size", 9)
	column.add_child(title)
	var subtitle := UIKit.make_label("A Journey Home Through Figures of Speech", 27, Color("#FFF6DC"))
	subtitle.add_theme_color_override("font_outline_color", Color("#2A1808"))
	subtitle.add_theme_constant_override("outline_size", 4)
	column.add_child(subtitle)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var panel := UIKit.make_parchment()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var banner := PanelContainer.new()
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = UIKit.SKY
	bstyle.border_color = UIKit.NAVY
	bstyle.set_border_width_all(4)
	bstyle.set_corner_radius_all(14)
	bstyle.content_margin_left = 18
	bstyle.content_margin_right = 18
	bstyle.content_margin_top = 8
	bstyle.content_margin_bottom = 8
	banner.add_theme_stylebox_override("panel", bstyle)
	var banner_label := UIKit.make_label("THE PLANE CRASH — START OF THE ADVENTURE", 28, Color("#FFFDF2"))
	banner.add_child(banner_label)
	box.add_child(banner)
	box.add_child(UIKit.make_label("STORY", 26, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
	var story := UIKit.wrap_label("Welcome, Explorer! You and your classmates are part of a mission to help the survivors of a plane crash. The plane, carrying a group of adventurers, crashed in the beautiful area of Tagongon, Surigao del Sur. The survivors are safe, but they are stranded in an unknown part of Tagongon. The aircraft is badly damaged, and the path back home is not easy. Your role is to help the survivors get home by completing the missions and challenges along the way. Each mission will test your knowledge about figures of speech. The better you understand and use them, the closer you will be to helping the survivors reach safely.", 24, UIKit.INK)
	box.add_child(story)
	var mission := UIKit.wrap_label("Your Mission: Help the survivors complete the missions and find their way home.", 26, UIKit.NAVY)
	box.add_child(mission)
	scroll.add_child(panel)

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 30)
	column.add_child(bottom)
	bottom.add_child(UIKit.make_label("Are you ready to begin?", 32, Color("#FFF3D6")))
	var yes_btn := UIKit.make_button("YES!", "orange", 44)
	yes_btn.name = "YesButton"
	yes_btn.custom_minimum_size = Vector2(280, 100)
	yes_btn.pressed.connect(_on_yes)
	bottom.add_child(yes_btn)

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
