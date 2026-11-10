extends FigulexoraScreen
## Story Intro (cinematic 3D, client flow): narrative bridge driven by Flow.story_intro_id.
## Preserves routing contracts and data-driven content.

var _story_id := ""
var _next_scene := "res://scenes/world_map/world_map.tscn"

func _ready() -> void:
	super()
	_story_id = Flow.story_intro_id if Flow.story_intro_id != "" else "plane_crash"
	_next_scene = Flow.story_next_scene if Flow.story_next_scene != "" else "res://scenes/world_map/world_map.tscn"
	var data: Dictionary = Content.story_intro(_story_id)
	var bg := String(data.get("background", "res://assets/art/backgrounds/bg_map_jungle.svg"))
	var v2 := bg.replace(".svg", "_v2.svg")
	if ResourceLoader.exists(v2):
		bg = v2
	elif not ResourceLoader.exists(bg):
		bg = "res://assets/art/backgrounds/bg_map_jungle.svg"
	add_backdrop(bg)
	add_scrim(0.60)
	AudioManager.play_open()
	_build_ui(data)

func _build_ui(data: Dictionary) -> void:
	var m := safe_margins()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var head := VBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.anchor_left = 0.0; head.anchor_top = 0.0; head.anchor_right = 0.70; head.anchor_bottom = 0.0
	head.offset_left = m.left + 24; head.offset_top = m.top + 14
	head.offset_right = -12; head.offset_bottom = m.top + 116
	head.add_theme_constant_override("separation", 4)
	root.add_child(head)
	head.add_child(UIKit.make_stat_chip_dark("STORY", UIKit.YELLOW, 16))
	var title := UIKit.make_outlined(String(data.get("title", "STORY")), 46, UIKit.WHITE, Color(0.02, 0.08, 0.18))
	title.add_theme_constant_override("outline_size", 10)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_child(title)

	var vp := get_viewport_rect().size
	var hero_h := clampf(vp.y * 0.64, 300.0, 580.0)
	var hero_w := clampf(hero_h * 0.68, 220.0, 420.0)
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
		stage.call("play_state", "presenting")

	var panel_w := clampf(vp.x * 0.56, 520.0, 980.0)
	var panel_h := clampf(vp.y * 0.58, 300.0, 540.0)
	var panel := UIKit.make_card(Color("transparent"), UIKit.RADIUS_LG)
	panel.anchor_left = 1.0; panel.anchor_top = 1.0; panel.anchor_right = 1.0; panel.anchor_bottom = 1.0
	panel.offset_left = -(m.right + panel_w)
	panel.offset_right = -m.right
	panel.offset_top = -(m.bottom + panel_h)
	panel.offset_bottom = -m.bottom
	var pst: StyleBoxFlat = panel.get_theme_stylebox("panel") as StyleBoxFlat
	if pst:
		pst = pst.duplicate()
		pst.bg_color = Color(1.0, 0.992, 0.965, 0.96)
		pst.content_margin_left = 26; pst.content_margin_right = 26
		pst.content_margin_top = 18; pst.content_margin_bottom = 16
		panel.add_theme_stylebox_override("panel", pst)
	root.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 12)
	scroll.add_child(v)
	v.add_child(UIKit.wrap_label(String(data.get("body", "")), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))

	var btn_text := String(data.get("button", "NEXT"))
	var btn := UIKit.make_button(btn_text, "orange", 32)
	btn.name = "StoryNextButton"
	btn.custom_minimum_size = Vector2(420, 96)
	btn.pressed.connect(_on_next)
	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_child(btn)
	col.add_child(btn_row)

func _on_next() -> void:
	AudioManager.play_select()
	_apply_story_flags()
	var next := _next_scene
	Flow.clear_story_route()
	if next == "" or not ResourceLoader.exists(next):
		next = "res://scenes/world_map/world_map.tscn"
	change_scene(next)

func _apply_story_flags() -> void:
	match _story_id:
		"plane_crash":
			SaveService.set_crash_story_seen(true)
		"map_damaged", "car_breakdown", "final_congrats":
			pass
