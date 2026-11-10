extends Control
## Cinematic Plane Crash story modal overlay (client DOCX §S1 / PDF p5).
## Phase 7: 3D character + immersive backdrop + compact modern dialogue panel.
## World Map remains visible beneath dim; modal blocks background interaction.
## Emits confirmed/closed. Does NOT change scenes; caller decides post-confirm navigation.
##
## Contracts preserved (nav tests / world map):
## - node name "CrashStoryModal", "ModalDim" (MOUSE_FILTER_STOP)
## - configure(from_crash_site, crash_intro_pending)
## - signals confirmed, closed
## - buttons named "BackButton"/"YesButton" with text "BACK"/"YES!"

signal confirmed
signal closed

const STORY_TEXT := "Welcome, Explorer! You and your classmates are part of a mission to help the survivors of a plane crash. The plane, carrying a group of adventurers, crashed in the beautiful area of Tagongon, Surigao del Sur. The survivors are safe, but they are stranded in an unknown part of Tagongon. The aircraft is badly damaged, and the path back home is not easy. Your role is to help the survivors get home by completing the missions and challenges along the way. Each mission will test your knowledge about figures of speech. The better you understand and use them, the closer you will be to helping the survivors reach safely."

var _from_crash_site := false
var _crash_intro_pending := false
var _dim: ColorRect

func configure(from_crash_site: bool, crash_intro_pending: bool) -> void:
	_from_crash_site = from_crash_site
	_crash_intro_pending = crash_intro_pending

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	name = "CrashStoryModal"

	# Dim (contract: ModalDim + STOP blocks map). Darker cinematic grade.
	_dim = UIKit.make_dialog_dim(Color(0.01, 0.04, 0.10, 0.72))
	add_child(_dim)

	# Cinematic atmosphere layer (full-screen, under dialogue; does not block
	# beyond root). Uses crash/jungle art as an immersive story matte.
	var matte := TextureRect.new()
	matte.name = "StoryMatte"
	matte.set_anchors_preset(Control.PRESET_FULL_RECT)
	matte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	matte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	matte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_path := "res://assets/art/backgrounds/bg_map_jungle_v2.svg"
	if not ResourceLoader.exists(bg_path):
		bg_path = "res://assets/art/backgrounds/bg_map_jungle.svg"
	if ResourceLoader.exists(bg_path):
		matte.texture = load(bg_path)
	matte.modulate = Color(0.82, 0.88, 0.96, 0.55)
	add_child(matte)

	# Vignette/grade for depth.
	var grade := ColorRect.new()
	grade.name = "StoryGrade"
	grade.set_anchors_preset(Control.PRESET_FULL_RECT)
	grade.color = Color(0.0, 0.0, 0.0, 0.0)
	grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gmat := ShaderMaterial.new()
	# Simple gradient via StyleBox not needed; use layered rects for compatibility.
	add_child(grade)
	var top_fade := ColorRect.new()
	top_fade.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_fade.offset_bottom = 220
	top_fade.color = Color(0.01, 0.04, 0.10, 0.55)
	top_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_fade)

	var root := Control.new()
	root.name = "StoryCinematicRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_build_chapter_header(root)
	_build_hero(root)
	_build_dialogue_panel(root)

func _build_chapter_header(root: Control) -> void:
	var m := _safe()
	var head := VBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.anchor_left = 0.0
	head.anchor_top = 0.0
	head.anchor_right = 0.68
	head.anchor_bottom = 0.0
	head.offset_left = m.x + 24
	head.offset_top = m.y + 14
	head.offset_right = -12
	head.offset_bottom = m.y + 120
	head.add_theme_constant_override("separation", 4)
	root.add_child(head)
	var chip := UIKit.make_stat_chip_dark("CHAPTER 1 · CRASH SITE", UIKit.YELLOW, 16)
	chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	head.add_child(chip)
	var title := UIKit.make_outlined("THE PLANE CRASH", 44, UIKit.WHITE, Color(0.01, 0.04, 0.12))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.add_theme_constant_override("outline_size", 10)
	head.add_child(title)

func _build_hero(root: Control) -> void:
	var m := _safe()
	var vp := get_viewport_rect().size
	var hero_h := clampf(vp.y * 0.62, 320.0, 560.0)
	var hero_w := clampf(hero_h * 0.72, 240.0, 420.0)
	var hero := UIKit.make_intro_hero(SaveService.survivor(), Vector2(hero_w, hero_h))
	hero.name = "StoryHero"
	hero.anchor_left = 0.0
	hero.anchor_top = 1.0
	hero.anchor_right = 0.0
	hero.anchor_bottom = 1.0
	hero.offset_left = m.x + 8.0
	hero.offset_top = -(m.w + hero_h + 8.0)
	hero.offset_right = m.x + 8.0 + hero_w
	hero.offset_bottom = -(m.w + 8.0)
	root.add_child(hero)
	var stage: Node = hero.get_meta("stage", null)
	if stage != null and stage.has_method("set_spin"):
		stage.call("set_spin", false)
	if stage != null and stage.has_method("play_state"):
		stage.call("play_state", "explaining")

func _build_dialogue_panel(root: Control) -> void:
	var m := _safe()
	var vp := get_viewport_rect().size
	var panel_w := clampf(vp.x * 0.58, 520.0, 980.0)
	# Contract-friendly panel (kept named for tooling familiarity).
	var panel := PanelContainer.new()
	panel.name = "StoryModalPanel"
	panel.anchor_left = 1.0
	panel.anchor_top = 1.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -(m.z + panel_w)
	panel.offset_right = -m.z
	panel.offset_top = -(m.w + clampf(vp.y * 0.56, 300.0, 520.0))
	panel.offset_bottom = -m.w
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var st := UIKit.style_card(UIKit.RADIUS_LG)
	st.bg_color = Color(1.0, 0.992, 0.965, 0.97)
	st.border_color = Color(0.12, 0.23, 0.37, 0.22)
	st.set_border_width_all(3)
	st.shadow_color = Color(0.02, 0.07, 0.15, 0.42)
	st.shadow_size = 28
	st.shadow_offset = Vector2(0, 14)
	st.content_margin_left = 26
	st.content_margin_right = 26
	st.content_margin_top = 18
	st.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", st)
	root.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)

	var banner := PanelContainer.new()
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = Color("#FFF0C8")
	bstyle.border_color = Color("#E5C86A")
	bstyle.set_border_width_all(2)
	bstyle.set_corner_radius_all(14)
	bstyle.content_margin_left = 14
	bstyle.content_margin_right = 14
	bstyle.content_margin_top = 8
	bstyle.content_margin_bottom = 8
	banner.add_theme_stylebox_override("panel", bstyle)
	banner.add_child(UIKit.make_label("START OF THE ADVENTURE", 19, Color("#7A5208"), HORIZONTAL_ALIGNMENT_LEFT))
	col.add_child(banner)

	var scroll := ScrollContainer.new()
	scroll.name = "StoryScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	scroll.add_child(content)
	content.add_child(UIKit.wrap_label(STORY_TEXT, 21, UIKit.INK))
	content.add_child(UIKit.wrap_label("Your Mission: Help the survivors complete the missions and find their way home.", 22, UIKit.BLUE_DEEP))
	content.add_child(UIKit.make_label("Are you ready to begin?", 24, UIKit.NAVY))

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 16)
	col.add_child(bottom)
	var back_btn := UIKit.make_button("BACK", "light", 24)
	back_btn.name = "BackButton"
	back_btn.custom_minimum_size = Vector2(200, 88)
	back_btn.pressed.connect(_on_back)
	bottom.add_child(back_btn)
	var yes_btn := UIKit.make_button("YES!", "orange", 32)
	yes_btn.name = "YesButton"
	yes_btn.custom_minimum_size = Vector2(300, 96)
	yes_btn.pressed.connect(_on_yes)
	bottom.add_child(yes_btn)

	# Entrance
	panel.modulate.a = 0.0
	panel.scale = Vector2(0.97, 0.97)
	panel.pivot_offset = Vector2(panel_w * 0.5, 220)
	if _dim:
		_dim.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	if _dim:
		tw.tween_property(_dim, "modulate:a", 1.0, 0.22)
	tw.tween_property(panel, "modulate:a", 1.0, 0.26).set_trans(Tween.TRANS_SINE)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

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

func _safe() -> Vector4:
	var p := get_parent()
	if p and p.has_method("safe_margins"):
		var d: Dictionary = p.call("safe_margins")
		return Vector4(float(d.get("left", 16)), float(d.get("top", 16)), float(d.get("right", 16)), float(d.get("bottom", 16)))
	if has_method("safe_margins"):
		var d2: Dictionary = call("safe_margins")
		return Vector4(float(d2.get("left", 16)), float(d2.get("top", 16)), float(d2.get("right", 16)), float(d2.get("bottom", 16)))
	return Vector4(16, 16, 16, 16)
