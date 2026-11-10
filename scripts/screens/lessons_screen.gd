class_name LessonsScreen
extends FigulexoraScreen
## MINI LESSON INTRODUCTION ? 6 illustrated stages (PDF p4 reference, client-aligned layout).
## Preserves approved educational content/flow: NEXT advances, SKIP confirms then opens map.
## intro_seen only on final START or confirmed SKIP; crash_story_seen never set here.

const PAGES := [
	{
		"kicker": "WELCOME, EXPLORER!", "title": "ARE YOU READY?", "accent": "#2E8BD0",
		"body": "Welcome, Explorer! Are you ready to help the survivors find their way home?",
		"example": "", "remember": "Tap NEXT to begin your language adventure.",
		"button": "YES", "font": 40,
	},
	{
		"kicker": "GREAT! LET'S START", "title": "BEGIN THE JOURNEY", "accent": "#3FA34D",
		"body": "Great! Let's start the journey and help the survivors find their way home!",
		"example": "", "remember": "Three figures of speech guard the path: simile, metaphor and personification.",
		"button": "START", "font": 40,
	},
	{
		"kicker": "FIGURE OF SPEECH 1 OF 3", "title": "SIMILE", "subtitle": "Walk to Survive",
		"accent": "#3FA34D",
		"body": "What is a Simile? A simile is a figure of speech that compares two things using the words \"like\" or \"as.\"",
		"example": "Her smile is like the sun.",
		"remember": "A simile uses the words \"like\" or \"as\" to compare two things that are different but share something in common.",
		"button": "NEXT", "font": 40,
	},
	{
		"kicker": "FIGURE OF SPEECH 2 OF 3", "title": "METAPHOR", "subtitle": "Direct Comparison",
		"accent": "#2E8BD0",
		"body": "What is a Metaphor? A metaphor compares two things directly, without using \"like\" or \"as.\" It says that one thing is another.",
		"example": "Her heart is a stone.",
		"remember": "A metaphor makes a strong comparison by saying one thing is another.",
		"button": "NEXT", "font": 40,
	},
	{
		"kicker": "FIGURE OF SPEECH 3 OF 3", "title": "PERSONIFICATION", "subtitle": "Human Qualities",
		"accent": "#F28C28",
		"body": "What is Personification? Personification is when we give human qualities to animals, objects, or things.",
		"example": "The wind whispered through the trees.",
		"remember": "Personification helps us make our writing more interesting and creative by giving non-living things human qualities.",
		"button": "NEXT", "font": 40,
	},
	{
		"kicker": "PUT YOUR KNOWLEDGE TO THE TEST", "title": "READY FOR THE ADVENTURE?", "accent": "#FFC93C",
		"body": "Now that you know what a Simile, Metaphor, and Personification is, it's time to put your knowledge to the test!",
		"example": "", "remember": "The Tagongon plane crash survivors are counting on you, Explorer!",
		"button": "START", "font": 46,
	},
]

var _page := 0
var _panel: PanelContainer
var _kicker: Label
var _title: Label
var _subtitle: Label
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
var _skip_panel: PanelContainer
var _explorer: TextureRect

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_map_jungle_v2.svg" if ResourceLoader.exists("res://assets/art/backgrounds/bg_map_jungle_v2.svg") else "res://assets/art/backgrounds/bg_map_jungle.svg")
	add_scrim(0.30)
	AudioManager.play_open()
	AudioManager.play_context("adventure")

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	var m := safe_margins()
	margin.add_theme_constant_override("margin_left", m.left + 28)
	margin.add_theme_constant_override("margin_right", m.right + 28)
	margin.add_theme_constant_override("margin_top", m.top + 10)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 10)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)

	var header := PanelContainer.new()
	var hst := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.82)
	hst.content_margin_left = 18
	hst.content_margin_right = 18
	hst.content_margin_top = 10
	hst.content_margin_bottom = 10
	hst.border_color = Color(1, 1, 1, 0.16)
	header.add_theme_stylebox_override("panel", hst)
	root.add_child(header)
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 14)
	header.add_child(top)
	_page_chip = UIKit.make_stat_chip_dark("1 / %d" % PAGES.size(), UIKit.YELLOW, 20)
	_page_chip.name = "PageIndicator"
	_page_label = _page_chip.get_child(0) as Label
	top.add_child(_page_chip)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	titles.add_theme_constant_override("separation", -4)
	top.add_child(titles)
	var t := UIKit.make_display("MINI LESSON", 30, UIKit.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	t.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.14, 0.45))
	t.add_theme_constant_override("outline_size", 6)
	titles.add_child(t)
	titles.add_child(UIKit.make_label("Introduction", 18, Color(1, 1, 1, 0.78), HORIZONTAL_ALIGNMENT_LEFT))
	_skip_button = UIKit.make_button("SKIP", "light", 20)
	_skip_button.name = "SkipButton"
	_skip_button.custom_minimum_size = Vector2(160, 68)
	_skip_button.pressed.connect(_on_skip_pressed)
	top.add_child(_skip_button)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 18)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(content)

	# Explorer character (live 3D rig + SVG fallback, animated per stage).
	var left := VBoxContainer.new()
	left.alignment = BoxContainer.ALIGNMENT_END
	left.custom_minimum_size = Vector2(300, 0)
	left.size_flags_stretch_ratio = 0.55
	content.add_child(left)
	left.add_child(_vspacer())
	_explorer = TextureRect.new()
	_explorer.texture = load("res://assets/art/characters/explorer_hero.svg")
	_explorer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_explorer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_explorer.custom_minimum_size = Vector2(280, 430)
	_explorer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_explorer.name = "LessonExplorerArt"
	left.add_child(_explorer)
	UIKit.bind_svg_idle(_explorer)
	var stage_view := UIKit.make_stage_viewport(SaveService.survivor(), Vector2(512, 640))
	stage_view.name = "LessonStageView"
	stage_view.custom_minimum_size = Vector2(280, 430)
	stage_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(stage_view)
	var lesson_stage := stage_view.get_node("StageViewport/CharacterStage")
	if lesson_stage.has_method("set_spin"):
		lesson_stage.call("set_spin", false)
	_explorer.visible = false
	set_meta("lesson_stage", lesson_stage)

	# Illustrated speech/lesson card.
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.45
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 8)
	content.add_child(right)

	_panel = _make_speech_card()
	var card_scroll := ScrollContainer.new()
	card_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card_scroll.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card_scroll.custom_minimum_size = Vector2(0, 400)
	right.add_child(card_scroll)
	card_scroll.add_child(_panel)
	var box: VBoxContainer = _panel.get_node("Box")
	_kicker = box.get_node("Kicker")
	_title = box.get_node("Title")
	_subtitle = box.get_node("Subtitle")
	_body = box.get_node("Body")
	_example_box = box.get_node("ExampleBox")
	_example = _example_box.get_node("ExampleVBox/Example")
	_remember = box.get_node("Remember")

	_progress = HBoxContainer.new()
	_progress.alignment = BoxContainer.ALIGNMENT_CENTER
	_progress.add_theme_constant_override("separation", 10)
	for i in range(PAGES.size()):
		var dot := PanelContainer.new()
		dot.add_theme_stylebox_override("panel", _dot_style(false))
		dot.name = "Dot%d" % i
		_progress.add_child(dot)
	right.add_child(_progress)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 16)
	right.add_child(actions)
	_button = UIKit.make_button("NEXT", "orange", 38)
	_button.name = "NextButton"
	_button.custom_minimum_size = Vector2(420, 104)
	_button.pressed.connect(_on_next)
	actions.add_child(_button)

	_build_skip_confirm()
	var start_page := 0
	if not SaveService.intro_seen():
		start_page = clampi(SaveService.intro_lesson_page(), 0, PAGES.size() - 1)
	_show_page(start_page)

func _make_speech_card() -> PanelContainer:
	var panel := UIKit.make_game_card(Color("transparent"), UIKit.RADIUS_LG)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var st := UIKit.style_card(UIKit.RADIUS_LG)
	st.content_margin_left = 32
	st.content_margin_right = 32
	st.content_margin_top = 22
	st.content_margin_bottom = 22
	st.shadow_color = Color(0.02, 0.08, 0.16, 0.30)
	st.shadow_size = 22
	st.shadow_offset = Vector2(0, 10)
	panel.add_theme_stylebox_override("panel", st)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var kicker := Label.new()
	kicker.name = "Kicker"
	kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kicker.add_theme_font_size_override("font_size", 20)
	kicker.add_theme_color_override("font_color", UIKit.MUTED)
	box.add_child(kicker)
	var title := Label.new()
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", UIKit.NAVY)
	box.add_child(title)
	var subtitle := Label.new()
	subtitle.name = "Subtitle"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 24)
	subtitle.add_theme_color_override("font_color", UIKit.MUTED)
	box.add_child(subtitle)
	var body := UIKit.wrap_label("", 22, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	body.name = "Body"
	box.add_child(body)
	var example_box := PanelContainer.new()
	example_box.name = "ExampleBox"
	var estyle := StyleBoxFlat.new()
	estyle.bg_color = Color("#F1F7FF")
	estyle.set_corner_radius_all(18)
	estyle.content_margin_left = 20
	estyle.content_margin_right = 20
	estyle.content_margin_top = 10
	estyle.content_margin_bottom = 10
	example_box.add_theme_stylebox_override("panel", estyle)
	var ev := VBoxContainer.new()
	ev.name = "ExampleVBox"
	ev.add_theme_constant_override("separation", 4)
	example_box.add_child(ev)
	ev.add_child(UIKit.make_eyebrow("EXAMPLE", UIKit.BLUE))
	var ex := UIKit.make_label("", 28, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	ex.name = "Example"
	ex.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ev.add_child(ex)
	box.add_child(example_box)
	box.add_child(UIKit.make_eyebrow("REMEMBER"))
	var remember := UIKit.wrap_label("", 22, UIKit.BLUE_DEEP, HORIZONTAL_ALIGNMENT_CENTER)
	remember.name = "Remember"
	box.add_child(remember)
	return panel

func _dot_style(active: bool) -> StyleBoxFlat:
	var dstyle := StyleBoxFlat.new()
	dstyle.set_corner_radius_all(9999)
	dstyle.set_border_width_all(2)
	dstyle.border_color = Color(0, 0, 0, 0)
	dstyle.content_margin_left = 7
	dstyle.content_margin_right = 7
	dstyle.content_margin_top = 7
	dstyle.content_margin_bottom = 7
	dstyle.bg_color = UIKit.GOLD if active else Color("#DCE5F2")
	return dstyle

func _build_skip_confirm() -> void:
	_confirm_layer = CanvasLayer.new()
	_confirm_layer.name = "SkipConfirmLayer"
	_confirm_layer.layer = UIKit.LAYER_MODAL
	_confirm_layer.visible = false
	add_child(_confirm_layer)
	_confirm_layer.add_child(UIKit.make_dialog_dim())
	var center := UIKit.make_dialog_center()
	_confirm_layer.add_child(center)
	var panel := UIKit.make_dialog_panel(minf(760.0, get_viewport_rect().size.x - 120.0), UIKit.RADIUS_LG)
	_skip_panel = panel
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	box.add_child(UIKit.make_label("SKIP INTRODUCTION?", 32, UIKit.NAVY))
	box.add_child(UIKit.wrap_label("Skip the remaining mini lessons and go to the Main Adventure Map? You can still learn during the adventure.", 22, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	var cancel := UIKit.make_button("CONTINUE INTRO", "light", 23)
	cancel.name = "SkipCancelButton"
	cancel.custom_minimum_size = Vector2(280, 88)
	cancel.pressed.connect(_on_skip_cancel)
	row.add_child(cancel)
	var confirm := UIKit.make_button("SKIP INTRO", "orange", 23)
	confirm.name = "SkipConfirmButton"
	confirm.custom_minimum_size = Vector2(240, 88)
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
	_subtitle.text = String(page.get("subtitle", ""))
	_subtitle.visible = _subtitle.text != ""
	_body.text = String(page["body"])
	var example_text := String(page["example"])
	_example_box.visible = example_text != ""
	_example.text = example_text
	_remember.text = String(page["remember"])
	_button.text = String(page["button"])
	_button.add_theme_font_size_override("font_size", int(page["font"]))
	_skip_button.visible = true
	# Subtle stage accent on the card border.
	var st: StyleBoxFlat = (_panel.get_theme_stylebox("panel") as StyleBoxFlat).duplicate()
	st.border_color = Color(String(page.get("accent", "#1F3A93")))
	_panel.add_theme_stylebox_override("panel", st)
	for i in range(_progress.get_child_count()):
		var dot := _progress.get_child(i) as PanelContainer
		dot.add_theme_stylebox_override("panel", _dot_style(i == _page))
	# Mini-lesson motion: character + card enter per stage (content unchanged).
	var stage: Node = get_meta("lesson_stage") as Node
	if stage != null and stage.has_method("play_state"):
		match _page:
			0:
				stage.call("play_state", "greeting")
			1:
				stage.call("play_state", "waving")
			2, 3, 4:
				stage.call("play_state", "pointing")
			5:
				stage.call("play_state", "celebrating")
	if _explorer != null and _explorer.visible:
		UIKit.svg_point(_explorer)
	_panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_panel, "modulate:a", 1.0, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _example_box.visible:
		_example_box.modulate.a = 0.0
		var etw := create_tween()
		etw.tween_interval(0.18)
		etw.tween_property(_example_box, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_next() -> void:
	AudioManager.play_click()
	if _page < PAGES.size() - 1:
		_show_page(_page + 1)
		return
	_complete_intro_to_map()

func _on_skip_pressed() -> void:
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_confirm_layer.visible = true
	if _skip_panel != null:
		UIKit.animate_modal_enter(_skip_panel)

func _on_skip_cancel() -> void:
	AudioManager.play_close()
	_confirm_layer.visible = false

func _on_skip_confirm() -> void:
	AudioManager.play_select()
	_confirm_layer.visible = false
	SaveService.set_intro_seen(true)
	SaveService.set_intro_lesson_page(0)
	Flow.clear_crash_intro()
	Flow.figure = "simile"
	Flow.set_session(1)
	Flow.entry_level = 0
	Flow.from_crash_site = false
	change_scene("res://scenes/world_map/world_map.tscn")

func _complete_intro_to_map() -> void:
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
