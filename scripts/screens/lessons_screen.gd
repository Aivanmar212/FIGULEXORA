class_name LessonsScreen
extends FigulexoraScreen
## MINI LESSON INTRODUCTION ? required client sequence (6 pages) before Main Adventure Map.
## Pages 1-2: intro/setup. Pages 3-5: SIMILE/METAPHOR/PERSONIFICATION (approved definitions/examples).
## NEXT advances; SKIP (with confirmation) completes intro presentation and opens map.
## SKIP/complete sets intro_seen only; never sets crash_story_seen; no rewards/progress.

const PAGES := [
	{
		"kicker": "WELCOME, EXPLORER!", "title": "ARE YOU READY?", "accent": "#2E8BD0",
		"body": "Welcome, Explorer! Are you ready to help the survivors find their way home?",
		"example": "", "remember": "You will learn about simile, metaphor, and personification.",
		"button": "NEXT", "font": 38,
	},
	{
		"kicker": "GREAT! LET'S START", "title": "BEGIN THE JOURNEY", "accent": "#3FA34D",
		"body": "Great! Let's start the journey and help the survivors find their way home!",
		"example": "", "remember": "Three figures of speech guard the path: simile, metaphor and personification.",
		"button": "NEXT", "font": 38,
	},
	{
		"kicker": "FIGURE OF SPEECH 1 OF 3", "title": "SIMILE - WALK TO SURVIVE", "accent": "#3FA34D",
		"body": "What is a Simile? A simile is a figure of speech that compares two things using the words \"like\" or \"as.\"",
		"example": "Her smile is like the sun.",
		"remember": "A simile uses the words \"like\" or \"as\" to compare two things that are different but share something in common.",
		"button": "NEXT", "font": 40,
	},
	{
		"kicker": "FIGURE OF SPEECH 2 OF 3", "title": "METAPHOR - DIRECT COMPARISON", "accent": "#2E8BD0",
		"body": "What is a Metaphor? A metaphor compares two things directly, without using \"like\" or \"as.\" It says that one thing is another.",
		"example": "Her heart is a stone.",
		"remember": "A metaphor makes a strong comparison by saying one thing is another.",
		"button": "NEXT", "font": 40,
	},
	{
		"kicker": "FIGURE OF SPEECH 3 OF 3", "title": "PERSONIFICATION - HUMAN QUALITIES", "accent": "#F28C28",
		"body": "What is Personification? Personification is when we give human qualities to animals, objects, or things.",
		"example": "The wind whispered through the trees.",
		"remember": "Personification helps us make our writing more interesting and creative by giving non-living things human qualities.",
		"button": "NEXT", "font": 40,
	},
	{
		"kicker": "THE TEST IS HUNGRY", "title": "PUT YOUR KNOWLEDGE TO THE TEST", "accent": "#FFC93C",
		"body": "Now that you know what a Simile, Metaphor, and Personification is, it's time to put your knowledge to the test!",
		"example": "", "remember": "The Tagongon plane crash survivors are counting on you, Explorer!",
		"button": "START", "font": 46,
	},
]

var _page := 0
var _panel: PanelContainer
var _kicker: Label
var _title: Label
var _body: Label
var _example_box: PanelContainer
var _example: Label
var _remember: Label
var _button: Button
var _skip_button: Button
var _progress: HBoxContainer
var _page_label: Label
var _page_chip: PanelContainer
var _confirm_layer: CanvasLayer

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_splash.svg")
	add_scrim(0.5)
	AudioManager.play_open()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	var m := safe_margins()
	margin.add_theme_constant_override("margin_left", m.left + 44)
	margin.add_theme_constant_override("margin_right", m.right + 44)
	margin.add_theme_constant_override("margin_top", m.top + 14)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 14)
	add_child(margin)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(top)
	_page_chip = UIKit.make_chip("1 / %d" % PAGES.size(), UIKit.SKY, 22)
	_page_chip.name = "PageIndicator"
	_page_label = _page_chip.get_child(0) as Label
	top.add_child(_page_chip)
	top.add_child(_hspacer())
	_skip_button = UIKit.make_button("SKIP", "red", 24)
	_skip_button.name = "SkipButton"
	_skip_button.custom_minimum_size = Vector2(150, 64)
	_skip_button.pressed.connect(_on_skip_pressed)
	top.add_child(_skip_button)

	column.add_child(_vspacer(0.15))

	_panel = UIKit.make_parchment()
	_panel.custom_minimum_size = Vector2(1240, 0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	_panel.add_child(box)
	_kicker = Label.new()
	_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kicker.add_theme_font_size_override("font_size", 20)
	_kicker.add_theme_color_override("font_color", UIKit.WOOD_MID)
	box.add_child(_kicker)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.add_theme_font_size_override("font_size", 40)
	_title.add_theme_color_override("font_color", UIKit.NAVY)
	box.add_child(_title)
	_body = UIKit.wrap_label("", 26, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(_body)
	_example_box = PanelContainer.new()
	var estyle := StyleBoxFlat.new()
	estyle.bg_color = Color("#E8D5A3")
	estyle.border_color = UIKit.WOOD_MID
	estyle.set_border_width_all(3)
	estyle.set_corner_radius_all(14)
	estyle.content_margin_left = 22
	estyle.content_margin_right = 22
	estyle.content_margin_top = 10
	estyle.content_margin_bottom = 10
	_example_box.add_theme_stylebox_override("panel", estyle)
	var example_label_box := VBoxContainer.new()
	example_label_box.add_child(UIKit.make_label("EXAMPLE", 18, UIKit.WOOD_MID))
	_example = UIKit.make_label("", 34, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	example_label_box.add_child(_example)
	_example_box.add_child(example_label_box)
	box.add_child(_example_box)
	box.add_child(UIKit.make_label("REMEMBER", 18, UIKit.WOOD_MID))
	_remember = UIKit.wrap_label("", 22, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(_remember)
	column.add_child(_panel)

	_progress = HBoxContainer.new()
	_progress.alignment = BoxContainer.ALIGNMENT_CENTER
	_progress.add_theme_constant_override("separation", 10)
	for i in range(PAGES.size()):
		var dot := PanelContainer.new()
		var dstyle := StyleBoxFlat.new()
		dstyle.set_corner_radius_all(9999)
		dstyle.set_border_width_all(2)
		dstyle.border_color = UIKit.WOOD_DARK
		dstyle.content_margin_left = 7
		dstyle.content_margin_right = 7
		dstyle.content_margin_top = 7
		dstyle.content_margin_bottom = 7
		dot.add_theme_stylebox_override("panel", dstyle)
		dot.name = "Dot%d" % i
		_progress.add_child(dot)
	column.add_child(_progress)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 16)
	column.add_child(actions)
	_button = UIKit.make_button("NEXT", "orange", 38)
	_button.name = "NextButton"
	_button.custom_minimum_size = Vector2(420, 104)
	_button.pressed.connect(_on_next)
	actions.add_child(_button)
	column.add_child(_vspacer(0.2))

	_build_skip_confirm()

	var start_page := 0
	if not SaveService.intro_seen():
		start_page = clampi(SaveService.intro_lesson_page(), 0, PAGES.size() - 1)
	_show_page(start_page)

func _build_skip_confirm() -> void:
	_confirm_layer = CanvasLayer.new()
	_confirm_layer.name = "SkipConfirmLayer"
	_confirm_layer.visible = false
	add_child(_confirm_layer)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_layer.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm_layer.add_child(center)
	var panel := UIKit.make_parchment()
	panel.custom_minimum_size = Vector2(720, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	box.add_child(UIKit.make_label("SKIP INTRODUCTION?", 34, UIKit.NAVY))
	box.add_child(UIKit.wrap_label("Skip the remaining mini lessons and go to the Main Adventure Map? You can still learn during the adventure.", 22, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var cancel := UIKit.make_button("CONTINUE INTRO", "blue", 24)
	cancel.name = "SkipCancelButton"
	cancel.custom_minimum_size = Vector2(280, 84)
	cancel.pressed.connect(_on_skip_cancel)
	row.add_child(cancel)
	var confirm := UIKit.make_button("SKIP INTRO", "orange", 24)
	confirm.name = "SkipConfirmButton"
	confirm.custom_minimum_size = Vector2(240, 84)
	confirm.pressed.connect(_on_skip_confirm)
	row.add_child(confirm)

func _show_page(index: int) -> void:
	_page = clampi(index, 0, PAGES.size() - 1)
	if not SaveService.intro_seen():
		SaveService.set_intro_lesson_page(_page)
	var page: Dictionary = PAGES[_page]
	_page_label.text = "%d / %d" % [_page + 1, PAGES.size()]
	_kicker.text = String(page["kicker"])
	_title.text = String(page["title"])
	_body.text = String(page["body"])
	var example_text := String(page["example"])
	_example_box.visible = example_text != ""
	_example.text = example_text
	_remember.text = String(page["remember"])
	_button.text = String(page["button"])
	_button.add_theme_font_size_override("font_size", int(page["font"]))
	# SKIP remains visible during intro presentation.
	_skip_button.visible = true
	for i in range(_progress.get_child_count()):
		var dot := _progress.get_child(i) as PanelContainer
		var dstyle := StyleBoxFlat.new()
		dstyle.set_corner_radius_all(9999)
		dstyle.set_border_width_all(2)
		dstyle.border_color = UIKit.WOOD_DARK
		dstyle.content_margin_left = 7
		dstyle.content_margin_right = 7
		dstyle.content_margin_top = 7
		dstyle.content_margin_bottom = 7
		dstyle.bg_color = UIKit.GOLD if i == _page else Color("#6B4220")
		dot.add_theme_stylebox_override("panel", dstyle)

func _on_next() -> void:
	AudioManager.play_click()
	if _page < PAGES.size() - 1:
		_show_page(_page + 1)
		return
	_complete_intro_to_map()

func _on_skip_pressed() -> void:
	AudioManager.play_click()
	_confirm_layer.visible = true

func _on_skip_cancel() -> void:
	AudioManager.play_close()
	_confirm_layer.visible = false

func _on_skip_confirm() -> void:
	AudioManager.play_select()
	_confirm_layer.visible = false
	# SKIP completes/skips intro presentation only. No crash story, no rewards/progress.
	SaveService.set_intro_seen(true)
	SaveService.set_intro_lesson_page(0)
	Flow.clear_crash_intro()
	Flow.figure = "simile"
	Flow.set_session(1)
	Flow.entry_level = 0
	Flow.from_crash_site = false
	change_scene("res://scenes/world_map/world_map.tscn")

func _complete_intro_to_map() -> void:
	# Introductory mini-lessons complete. Only after final START/CONTINUE.
	# crash_story_seen is managed separately (Crash Site story screen) - do not conflate.
	SaveService.set_intro_seen(true)
	SaveService.set_intro_lesson_page(0)
	Flow.figure = "simile"
	Flow.session_index = 1
	Flow.entry_level = 0
	Flow.from_crash_site = false
	AudioManager.play_complete()
	if Flow.crash_intro_pending:
		Flow.crash_intro_pending = false
		change_scene("res://scenes/mission_map/mission_map.tscn")
		return
	# Home/Start Adventure -> Lessons -> Main Adventure Map
	change_scene("res://scenes/world_map/world_map.tscn")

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
