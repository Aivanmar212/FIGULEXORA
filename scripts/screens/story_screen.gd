extends FigulexoraScreen
## STORY INTRO — cinematic 3D presentation (client copy preserved, DOCX §S1 / PDF p5).
## Contracts preserved: BackButton/YesButton names+text, crash-intro flow/save semantics.

func _ready() -> void:
	super()
	# Cinematic jungle/crash atmosphere
	var bg := "res://assets/art/backgrounds/bg_map_jungle_v2.svg"
	if not ResourceLoader.exists(bg):
		bg = "res://assets/art/backgrounds/bg_map_jungle.svg"
	add_backdrop(bg)
	add_scrim(0.62)
	AudioManager.play_open()
	AudioManager.play_context("story")
	var m := safe_margins()

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Header
	var head := VBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.anchor_left = 0.0; head.anchor_top = 0.0; head.anchor_right = 0.72; head.anchor_bottom = 0.0
	head.offset_left = m.left + 24; head.offset_top = m.top + 14
	head.offset_right = -12; head.offset_bottom = m.top + 132
	head.add_theme_constant_override("separation", 4)
	root.add_child(head)
	head.add_child(UIKit.make_stat_chip_dark("CHAPTER 1 · CRASH SITE", UIKit.YELLOW, 16))
	var title := UIKit.make_outlined("THE PLANE CRASH — START OF THE ADVENTURE", 42, UIKit.WHITE, Color(0.01, 0.04, 0.12))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_constant_override("outline_size", 10)
	head.add_child(title)

	# 3D guide character (immersive, prominent)
	var vp := get_viewport_rect().size
	var hero_h := clampf(vp.y * 0.66, 320.0, 600.0)
	var hero_w := clampf(hero_h * 0.70, 240.0, 440.0)
	var hero := UIKit.make_intro_hero(SaveService.survivor(), Vector2(hero_w, hero_h))
	hero.name = "StoryHero"
	hero.anchor_left = 0.0; hero.anchor_top = 1.0; hero.anchor_right = 0.0; hero.anchor_bottom = 1.0
	hero.offset_left = m.left + 6.0
	hero.offset_top = -(m.bottom + hero_h + 6.0)
	hero.offset_right = m.left + 6.0 + hero_w
	hero.offset_bottom = -(m.bottom + 6.0)
	root.add_child(hero)
	var stage: Node = hero.get_meta("stage", null)
	if stage != null and stage.has_method("set_spin"):
		stage.call("set_spin", false)
	if stage != null and stage.has_method("play_state"):
		stage.call("play_state", "explaining")

	# Compact cinematic dialogue panel (not a giant flat white block)
	var panel_w := clampf(vp.x * 0.56, 520.0, 980.0)
	var panel_h := clampf(vp.y * 0.60, 320.0, 560.0)
	var panel := PanelContainer.new()
	panel.name = "StoryPanel"
	panel.anchor_left = 1.0; panel.anchor_top = 1.0; panel.anchor_right = 1.0; panel.anchor_bottom = 1.0
	panel.offset_left = -(m.right + panel_w)
	panel.offset_right = -m.right
	panel.offset_top = -(m.bottom + panel_h)
	panel.offset_bottom = -m.bottom
	var st := UIKit.style_card(UIKit.RADIUS_LG)
	st.bg_color = Color(1.0, 0.992, 0.965, 0.96)
	st.border_color = Color(0.12, 0.23, 0.37, 0.20)
	st.set_border_width_all(3)
	st.shadow_color = Color(0.02, 0.07, 0.15, 0.40)
	st.shadow_size = 26
	st.shadow_offset = Vector2(0, 12)
	st.content_margin_left = 26; st.content_margin_right = 26
	st.content_margin_top = 18; st.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", st)
	root.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)

	column.add_child(UIKit.make_eyebrow("STORY"))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	scroll.add_child(box)
	var story := UIKit.wrap_label("Welcome, Explorer! You and your classmates are part of a mission to help the survivors of a plane crash. The plane, carrying a group of adventurers, crashed in the beautiful area of Tagongon, Surigao del Sur. The survivors are safe, but they are stranded in an unknown part of Tagongon. The aircraft is badly damaged, and the path back home is not easy. Your role is to help the survivors get home by completing the missions and challenges along the way. Each mission will test your knowledge about figures of speech. The better you understand and use them, the closer you will be to helping the survivors reach safely.", 22, UIKit.INK)
	box.add_child(story)
	var mission := UIKit.wrap_label("Your Mission: Help the survivors complete the missions and find their way home.", 23, UIKit.BLUE_DEEP)
	box.add_child(mission)

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 18)
	column.add_child(bottom)
	bottom.add_child(UIKit.make_label("Are you ready to begin?", 26, UIKit.NAVY))
	var back_btn := UIKit.make_button("BACK", "light", 24)
	back_btn.name = "BackButton"
	back_btn.custom_minimum_size = Vector2(190, 88)
	back_btn.visible = Flow.from_crash_site or Flow.crash_intro_pending
	back_btn.pressed.connect(_on_back)
	bottom.add_child(back_btn)
	var yes_btn := UIKit.make_button("YES!", "orange", 34)
	yes_btn.name = "YesButton"
	yes_btn.custom_minimum_size = Vector2(280, 96)
	yes_btn.pressed.connect(_on_yes)
	bottom.add_child(yes_btn)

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
		change_scene("res://scenes/mission_map/mission_map.tscn")
		return
	# Direct/legacy access: show Main Adventure Map.
	change_scene("res://scenes/world_map/world_map.tscn")
