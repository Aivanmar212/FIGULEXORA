class_name StoryIntroScreen
extends FigulexoraScreen
## Story Intro (2D, client flow): narrative bridge driven by Flow.story_intro_id.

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
	add_scrim(0.56)
	AudioManager.play_open()
	_build_ui(data)

func _build_ui(data: Dictionary) -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 64)
	margin.add_theme_constant_override("margin_right", m.right + 64)
	margin.add_theme_constant_override("margin_top", m.top + 22)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 20)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)

	var chip_row := HBoxContainer.new()
	chip_row.add_child(UIKit.make_stat_chip_dark("STORY", UIKit.YELLOW, 16))
	column.add_child(chip_row)

	var head := UIKit.make_outlined(String(data.get("title", "STORY")), 50, UIKit.WHITE, Color(0.02, 0.08, 0.18))
	head.add_theme_constant_override("outline_size", 12)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	column.add_child(head)

	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 20)
	column.add_child(row)

	var art_col := VBoxContainer.new()
	art_col.custom_minimum_size = Vector2(340, 0)
	art_col.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(art_col)
	if ResourceLoader.exists("res://assets/art/characters/explorer_hero.svg"):
		var hero := TextureRect.new()
		hero.texture = load("res://assets/art/characters/explorer_hero.svg")
		hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hero.custom_minimum_size = Vector2(0, 420)
		hero.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_col.add_child(hero)
		art_col.add_child(UIKit.make_label("YOUR GUIDE", 15, Color(1, 1, 1, 0.72)))

	var panel := UIKit.make_card(Color("transparent"), UIKit.RADIUS_LG)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 14)
	scroll.add_child(v)
	v.add_child(UIKit.wrap_label(String(data.get("body", "")), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))

	var btn_text := String(data.get("button", "NEXT"))
	var btn := UIKit.make_button(btn_text, "orange", 34)
	btn.name = "StoryNextButton"
	btn.custom_minimum_size = Vector2(520, 104)
	btn.pressed.connect(_on_next)
	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	btn_row.add_child(btn)
	column.add_child(btn_row)

func _on_next() -> void:
	AudioManager.play_select()
	_apply_story_flags()
	var next := _next_scene
	# Consume routing state to prevent ghost story screens.
	Flow.clear_story_route()
	if next == "" or not ResourceLoader.exists(next):
		next = "res://scenes/world_map/world_map.tscn"
	change_scene(next)

func _apply_story_flags() -> void:
	match _story_id:
		"plane_crash":
			# Crash story is distinct from the six-page Mini Lesson Introduction.
			# Do NOT mark intro_seen here: fresh players still get the intro via
			# WorldMap's guard / Home CONTINUE (audit F5).
			SaveService.set_crash_story_seen(true)
		"map_damaged", "car_breakdown", "final_congrats":
			pass
