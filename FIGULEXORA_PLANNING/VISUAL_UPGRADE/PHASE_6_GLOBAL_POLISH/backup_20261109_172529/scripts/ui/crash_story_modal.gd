class_name CrashStoryModal
extends Control
## Reusable Plane Crash story modal overlay (client DOCX §S1 / PDF p5).
## Use over World Map: dim background blocks map interaction; World Map remains visible.
## Emits confirmed/closed. Does NOT change scenes; caller decides post-confirm navigation.

signal confirmed
signal closed

var _from_crash_site := false
var _crash_intro_pending := false

func configure(from_crash_site: bool, crash_intro_pending: bool) -> void:
	_from_crash_site = from_crash_site
	_crash_intro_pending = crash_intro_pending

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	name = "CrashStoryModal"

	var dim := ColorRect.new()
	dim.name = "ModalDim"
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.06, 0.14, 0.70)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := PanelContainer.new()
	panel.name = "StoryModalPanel"
	# Mobile-first: fit 1080p landscape phones and narrow tablets (was 1300 wide)
	panel.custom_minimum_size = Vector2(1100, 680)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# Responsive: cap to 92% of viewport width on small screens
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var pst := UIKit.style_cream(UIKit.RADIUS_XL)
	pst.shadow_color = UIKit.OFFSET_SHADOW
	pst.shadow_size = 0
	pst.shadow_offset = Vector2(16, 16)
	pst.content_margin_left = 30
	pst.content_margin_right = 30
	pst.content_margin_top = 22
	pst.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", pst)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(panel)
	# Entrance animation (0.22s) — no gameplay delay
	panel.modulate.a = 0.0
	panel.position.y += 20
	panel.scale = Vector2(0.96, 0.96)
	panel.pivot_offset = Vector2(550, 340)
	var tw_enter := panel.create_tween()
	tw_enter.set_parallel(true)
	tw_enter.tween_property(panel, "modulate:a", 1.0, 0.22)
	tw_enter.tween_property(panel, "position:y", panel.position.y - 20, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw_enter.tween_property(panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	dim.modulate.a = 0.0
	var tw_dim := panel.create_tween()
	tw_dim.tween_property(dim, "modulate:a", 1.0, 0.22)

	var root := HBoxContainer.new()
	root.add_theme_constant_override("separation", 16)
	panel.add_child(root)

	# Optional existing artwork in a gold frame (premium presentation).
	var art_path := "res://assets/art/characters/explorer_hero.svg"
	if ResourceLoader.exists(art_path):
		var art_frame := UIKit.make_icon_frame(art_path, 240.0)
		art_frame.name = "StoryArt"
		art_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		root.add_child(art_frame)

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 8)
	root.add_child(column)

	var title := UIKit.make_display("THE GREAT TAGONGON LANGUAGE ADVENTURE", 40, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_color_override("font_shadow_color", Color(0.12, 0.23, 0.37, 0.16))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	column.add_child(title)
	var subtitle := UIKit.make_label("A Journey Home Through Figures of Speech", 21, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	column.add_child(subtitle)

	var scroll := ScrollContainer.new()
	scroll.name = "StoryScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	scroll.add_child(content)

	var banner := PanelContainer.new()
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = UIKit.GOLD
	bstyle.border_color = UIKit.NAVY
	bstyle.set_border_width_all(3)
	bstyle.set_corner_radius_all(UIKit.RADIUS_MD)
	bstyle.content_margin_left = 20
	bstyle.content_margin_right = 20
	bstyle.content_margin_top = 10
	bstyle.content_margin_bottom = 10
	bstyle.shadow_color = Color(0.12, 0.23, 0.37, 0.18)
	bstyle.shadow_size = 10
	bstyle.shadow_offset = Vector2(0, 4)
	banner.add_theme_stylebox_override("panel", bstyle)
	banner.add_child(UIKit.make_display("★  THE PLANE CRASH — START OF THE ADVENTURE", 22, UIKit.NAVY_DEEP))
	content.add_child(banner)
	content.add_child(UIKit.make_eyebrow("STORY"))
	var story := UIKit.wrap_label("Welcome, Explorer! You and your classmates are part of a mission to help the survivors of a plane crash. The plane, carrying a group of adventurers, crashed in the beautiful area of Tagongon, Surigao del Sur. The survivors are safe, but they are stranded in an unknown part of Tagongon. The aircraft is badly damaged, and the path back home is not easy. Your role is to help the survivors get home by completing the missions and challenges along the way. Each mission will test your knowledge about figures of speech. The better you understand and use them, the closer you will be to helping the survivors reach safely.", 24, UIKit.INK)
	content.add_child(story)
	content.add_child(UIKit.wrap_label("Your Mission: Help the survivors complete the missions and find their way home.", 25, UIKit.NAVY))
	content.add_child(UIKit.wrap_label("Are you ready to begin?", 25, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER))

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 18)
	column.add_child(bottom)
	# Premium hierarchy: YES! is the tall primary (104px), BACK is quieter (88px)
	var back_btn := UIKit.make_game_secondary("BACK", "", 24)
	back_btn.name = "BackButton"
	back_btn.custom_minimum_size = Vector2(220, 88)
	back_btn.pressed.connect(_on_back)
	bottom.add_child(back_btn)
	var yes_btn := UIKit.make_game_primary("YES!", "", 42)
	yes_btn.name = "YesButton"
	yes_btn.custom_minimum_size = Vector2(320, 104)
	yes_btn.pressed.connect(_on_yes)
	bottom.add_child(yes_btn)

func _on_back() -> void:
	AudioManager.play_close()
	closed.emit()

func _on_yes() -> void:
	AudioManager.play_select()
	# Mark crash story seen only on confirmation; keep intro states separate.
	if _from_crash_site or _crash_intro_pending:
		Flow.from_crash_site = false
		Flow.crash_intro_pending = false
		SaveService.set_crash_story_seen(true)
		Flow.figure = "simile"
		Flow.set_session(1)
		Flow.entry_level = 0
		Flow.return_scene = "res://scenes/world_map/world_map.tscn"
	confirmed.emit()
