class_name HowToScreen
extends FigulexoraScreen
## HOW TO PLAY — journal panel with the client's seven steps (PDF p3) + flow summary.

const STEPS := [
	{"n": "1", "title": "Choose a Game Mode", "body": "SOLO to learn at your own pace, or GROUP to pass-and-play with 2–4 friends — everyone gets a name and their own score."},
	{"n": "2", "title": "Choose the Survivor", "body": "Pick one of the eight survivors — Adrian, Ruby, Kai, Aivan, Dimple, Flor, Kate or Marie."},
	{"n": "3", "title": "Opt for the Adventure", "body": "Follow the story of the Tagongon crash. Your journey home runs through Simile, Metaphor and Personification."},
	{"n": "4", "title": "Walk the Paths", "body": "Explore the Jungle Trail, the Tagbina River and the Repair Yard. Tap objects to find figure-of-speech clues."},
	{"n": "5", "title": "Complete the Mission", "body": "Answer questions in the 30-second challenges. Wrong answers never cost you — try again as many times as you need."},
	{"n": "6", "title": "Learn and Have Fun!!", "body": "Practice untimed in SIMULATE, then take on the timed PLAY. Correct answers on the first try earn the most stars."},
	{"n": "7", "title": "Find the Way Home", "body": "Clear Simile, Metaphor and Personification, fix the torn map in Mastery, and guide the survivors home."},
]

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	add_scrim(0.42)
	AudioManager.play_open()
	var m := safe_margins()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 30)
	margin.add_theme_constant_override("margin_right", m.right + 30)
	margin.add_theme_constant_override("margin_top", m.top + 14)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 14)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	margin.add_child(column)

	var top := HBoxContainer.new()
	column.add_child(top)
	top.add_child(UIKit.make_label("HOW TO PLAY", 52, UIKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT))
	top.add_child(_hspacer())
	var back := UIKit.make_medallion("←", UIKit.WOOD_LIGHT, 96.0)
	back.name = "BackButton"
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/home/home.tscn"))
	top.add_child(back)

	var welcome := UIKit.make_label("Welcome, Explorer! Seven steps stand between you and home.", 26, Color("#FFF3D6"), HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(welcome)
	var tagline := UIKit.make_label("Learn the language, help the survivors, and find the way home.", 22, Color("#DFF3FF"), HORIZONTAL_ALIGNMENT_CENTER)
	column.add_child(tagline)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for step in STEPS:
		list.add_child(_step_card(step))

func _step_card(step: Dictionary) -> PanelContainer:
	var card := UIKit.make_parchment()
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	card.add_child(box)
	var bubble := PanelContainer.new()
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = UIKit.SKY
	bstyle.border_color = UIKit.NAVY
	bstyle.set_border_width_all(4)
	bstyle.set_corner_radius_all(999)
	bstyle.content_margin_left = 14
	bstyle.content_margin_right = 14
	bstyle.content_margin_top = 8
	bstyle.content_margin_bottom = 8
	bubble.add_theme_stylebox_override("panel", bstyle)
	var n := UIKit.make_label(String(step["n"]), 46, Color("#FFFDF2"))
	bubble.add_child(n)
	box.add_child(bubble)
	var text := VBoxContainer.new()
	text.add_theme_constant_override("separation", 2)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(text)
	text.add_child(UIKit.make_label(String(step["title"]), 30, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	var body := UIKit.wrap_label(String(step["body"]), 21, UIKit.INK)
	text.add_child(body)
	return card

func _hspacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
