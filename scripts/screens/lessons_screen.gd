class_name LessonsScreen
extends FigulexoraScreen
## MINI LESSONS — client chain (PDF p4): Simile → Metaphor → Personification → final START.
## Copy is verbatim from the DOCX/PDF reference; one template, four pages.

const PAGES := [
	{
		"kicker": "GREAT! LET'S START", "title": "WELCOME TO THE TRAIL", "accent": "#3FA34D",
		"body": "Great! Let's start the journey and help the survivors find their way home!",
		"example": "", "remember": "Three figures of speech guard the path: simile, metaphor and personification.",
		"button": "BEGIN", "font": 36,
	},
	{
		"kicker": "FIGURE OF SPEECH 1 OF 3", "title": "SIMILE — WALK TO SURVIVE", "accent": "#3FA34D",
		"body": "What is a Simile? A simile is a figure of speech that compares two things using the words \"like\" or \"as.\"",
		"example": "Her smile is like the sun.",
		"remember": "A simile uses the words \"like\" or \"as\" to compare two things that are different but share something in common.",
		"button": "NEXT", "font": 40,
	},
	{
		"kicker": "FIGURE OF SPEECH 2 OF 3", "title": "METAPHOR — DIRECT COMPARISON", "accent": "#2E8BD0",
		"body": "What is a Metaphor? A metaphor compares two things directly, without using \"like\" or \"as.\" It says that one thing is another.",
		"example": "Her heart is a stone.",
		"remember": "A metaphor makes a strong comparison by saying one thing is another.",
		"button": "NEXT", "font": 40,
	},
	{
		"kicker": "FIGURE OF SPEECH 3 OF 3", "title": "PERSONIFICATION — HUMAN QUALITIES", "accent": "#F28C28",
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
var _progress: HBoxContainer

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
	margin.add_theme_constant_override("margin_top", m.top + 18)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 18)
	add_child(margin)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	column.add_child(_vspacer())

	_panel = UIKit.make_parchment()
	_panel.custom_minimum_size = Vector2(1240, 0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	_panel.add_child(box)
	_kicker = Label.new()
	_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kicker.add_theme_font_size_override("font_size", 20)
	_kicker.add_theme_color_override("font_color", UIKit.WOOD_MID)
	box.add_child(_kicker)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	estyle.content_margin_top = 12
	estyle.content_margin_bottom = 12
	_example_box.add_theme_stylebox_override("panel", estyle)
	var example_label_box := VBoxContainer.new()
	var caption := UIKit.make_label("EXAMPLE", 18, UIKit.WOOD_MID)
	example_label_box.add_child(caption)
	_example = UIKit.make_label("", 34, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	example_label_box.add_child(_example)
	_example_box.add_child(example_label_box)
	box.add_child(_example_box)
	_remember = UIKit.wrap_label("", 22, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER)
	var remember_label := UIKit.make_label("REMEMBER", 18, UIKit.WOOD_MID)
	box.add_child(remember_label)
	box.add_child(_remember)
	column.add_child(_panel)

	_progress = HBoxContainer.new()
	_progress.alignment = BoxContainer.ALIGNMENT_CENTER
	_progress.add_theme_constant_override("separation", 12)
	for i in range(PAGES.size()):
		var dot := PanelContainer.new()
		var dstyle := StyleBoxFlat.new()
		dstyle.set_corner_radius_all(9999)
		dstyle.set_border_width_all(2)
		dstyle.border_color = UIKit.WOOD_DARK
		dstyle.content_margin_left = 8
		dstyle.content_margin_right = 8
		dstyle.content_margin_top = 8
		dstyle.content_margin_bottom = 8
		dot.add_theme_stylebox_override("panel", dstyle)
		dot.name = "Dot%d" % i
		_progress.add_child(dot)
	column.add_child(_progress)

	_button = UIKit.make_button("BEGIN", "orange", 40)
	_button.custom_minimum_size = Vector2(420, 110)
	_button.pressed.connect(_on_next)
	column.add_child(_button)
	column.add_child(_vspacer())

	var start_page := 0
	if not SaveService.intro_seen():
		start_page = clampi(SaveService.intro_lesson_page(), 0, PAGES.size() - 1)
	_show_page(start_page)

func _show_page(index: int) -> void:
	_page = clampi(index, 0, PAGES.size() - 1)
	if not SaveService.intro_seen():
		SaveService.set_intro_lesson_page(_page)
	var page: Dictionary = PAGES[index]
	_kicker.text = String(page["kicker"])
	_title.text = String(page["title"])
	_body.text = String(page["body"])
	var example_text := String(page["example"])
	_example_box.visible = example_text != ""
	_example.text = example_text
	_remember.text = String(page["remember"])
	_button.text = String(page["button"])
	_button.add_theme_font_size_override("font_size", int(page["font"]))
	for i in range(_progress.get_child_count()):
		var dot := _progress.get_child(i) as PanelContainer
		var dstyle := StyleBoxFlat.new()
		dstyle.set_corner_radius_all(9999)
		dstyle.set_border_width_all(2)
		dstyle.border_color = UIKit.WOOD_DARK
		dstyle.content_margin_left = 8
		dstyle.content_margin_right = 8
		dstyle.content_margin_top = 8
		dstyle.content_margin_bottom = 8
		dstyle.bg_color = UIKit.GOLD if i == index else Color("#6B4220")
		dot.add_theme_stylebox_override("panel", dstyle)

func _on_next() -> void:
	AudioManager.play_click()
	if _page < PAGES.size() - 1:
		_show_page(_page + 1)
		return
	# Introductory mini-lessons complete. Only after final START.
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

func _vspacer(ratio: float = 1.0) -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
