class_name LearnScreen
extends FigulexoraScreen
## S28 LEARN — session briefing, mini lesson, worked examples, reminder.
## All copy comes verbatim from data/sessions.json (client DOCX).
## Finishing the last page marks the session briefing as read.

var _sess: Dictionary = {}
var _pages: Array = []
var _page := 0
var _panel: PanelContainer
var _body_host: VBoxContainer
var _next: Button
var _prev: Button
var _counter: PanelContainer
var _dots: HBoxContainer

func _ready() -> void:
	super()
	_sess = Flow.session()
	if _sess.is_empty():
		Flow.set_session(1)
		_sess = Flow.session()
	var env := String(_sess.get("environment", "jungle"))
	var d := Diorama.new()
	d.kind = env
	add_child(d)
	move_child(d, 0)
	add_scrim(0.62)
	AudioManager.play_open()
	_build_pages()
	_build_ui()
	_show_page(0)

func _build_pages() -> void:
	var learn: Dictionary = _sess.get("learn", {})
	_pages.clear()
	var intro: Array = learn.get("intro", [])
	for paragraph in intro:
		_pages.append({"kind": "intro", "text": String(paragraph)})
	_pages.append({"kind": "lesson", "text": String(learn.get("lesson", ""))})
	var examples: Array = learn.get("examples", [])
	if not examples.is_empty():
		_pages.append({"kind": "examples", "items": examples})
	_pages.append({"kind": "reminder", "text": String(learn.get("reminder", ""))})

func _build_ui() -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 40)
	margin.add_theme_constant_override("margin_right", m.right + 40)
	margin.add_theme_constant_override("margin_top", m.top + 10)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 10)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	column.add_child(top)
	var back := UIKit.make_medallion("‹", UIKit.WOOD_LIGHT, 78.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 54)
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/session_hub/session_hub.tscn"))
	top.add_child(back)
	var sign := UIKit.make_wood_sign("LEARN · SESSION %d" % int(_sess.get("number", 1)), String(_sess.get("figure_title", "")), 36)
	sign.custom_minimum_size = Vector2(660, 0)
	top.add_child(sign)
	top.add_child(UIKit.make_spacer_h())
	_dots = HBoxContainer.new()
	_dots.alignment = BoxContainer.ALIGNMENT_CENTER
	_dots.add_theme_constant_override("separation", 8)
	top.add_child(_dots)
	_counter = UIKit.make_chip("1 / %d" % _pages.size(), UIKit.GOLD, 20)
	top.add_child(_counter)

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(center)
	_panel = UIKit.make_parchment()
	_panel.custom_minimum_size = Vector2(1380, 700)
	center.add_child(_panel)
	_body_host = VBoxContainer.new()
	_body_host.add_theme_constant_override("separation", 10)
	_body_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel.add_child(_body_host)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 22)
	column.add_child(foot)
	_prev = UIKit.make_button("BACK", "blue", 28)
	_prev.name = "PrevButton"
	_prev.custom_minimum_size = Vector2(240, 82)
	_prev.pressed.connect(_on_prev)
	foot.add_child(_prev)
	_next = UIKit.make_button("NEXT", "orange", 30)
	_next.name = "NextButton"
	_next.custom_minimum_size = Vector2(320, 88)
	_next.pressed.connect(_on_next)
	foot.add_child(_next)
	_rebuild_dots()

func _rebuild_dots() -> void:
	for child in _dots.get_children():
		child.queue_free()
	for i in range(_pages.size()):
		var dot := PanelContainer.new()
		var ds := StyleBoxFlat.new()
		ds.set_corner_radius_all(999)
		ds.set_border_width_all(2)
		ds.border_color = UIKit.WOOD_DARK
		ds.bg_color = UIKit.GOLD if i == _page else Color("#6B4220")
		ds.content_margin_left = 7
		ds.content_margin_right = 7
		ds.content_margin_top = 7
		ds.content_margin_bottom = 7
		dot.add_theme_stylebox_override("panel", ds)
		_dots.add_child(dot)

func _show_page(index: int) -> void:
	_page = clampi(index, 0, _pages.size() - 1)
	var page: Dictionary = _pages[_page]
	for child in _body_host.get_children():
		_body_host.remove_child(child)
		child.queue_free()
	var kind := String(page.get("kind", "intro"))
	var learn: Dictionary = _sess.get("learn", {})
	var kicker := "BRIEFING"
	var accent := UIKit.SKY
	match kind:
		"lesson": kicker = "MINI LESSON"
		"examples": kicker = "WORKED EXAMPLES"
		"reminder": kicker = "REMEMBER"
		"intro": kicker = "BRIEFING"
	if kind == "reminder":
		accent = UIKit.JUNGLE
	elif kind == "examples":
		accent = UIKit.ORANGE
	var chip_row := HBoxContainer.new()
	chip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	chip_row.add_child(UIKit.make_chip(kicker, accent, 20))
	_body_host.add_child(chip_row)

	if kind == "intro" and _page == 0:
		_body_host.add_child(UIKit.make_display(String(learn.get("title", "")), 40, UIKit.NAVY))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body_host.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	scroll.add_child(content)

	match kind:
		"intro":
			var body := UIKit.wrap_label(String(page.get("text", "")), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
			content.add_child(body)
		"lesson":
			content.add_child(UIKit.make_display("WHAT YOU NEED TO KNOW", 28, UIKit.SKY, HORIZONTAL_ALIGNMENT_LEFT))
			content.add_child(UIKit.wrap_label(String(page.get("text", "")), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
		"examples":
			_add_examples(content, page.get("items", []))
		"reminder":
			var reminder := UIKit.wrap_label(String(page.get("text", "")), 34, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER)
			content.add_child(UIKit.make_spacer_v())
			content.add_child(reminder)
			content.add_child(UIKit.make_spacer_v())

	_prev.disabled = _page == 0
	var last := _page == _pages.size() - 1
	_next.text = "GOT IT!" if last else "NEXT"
	_next.add_theme_stylebox_override("normal", UIKit.style_primary("green" if last else "orange"))
	_next.add_theme_stylebox_override("hover", UIKit.style_primary("green" if last else "orange"))
	_counter.get_child(0).text = "%d / %d" % [_page + 1, _pages.size()]
	_rebuild_dots()

func _add_examples(host: VBoxContainer, examples: Array) -> void:
	for entry in examples:
		if not (entry is Dictionary):
			continue
		var card := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#EFE0B8")
		style.border_color = UIKit.WOOD_MID
		style.set_border_width_all(4)
		style.set_corner_radius_all(16)
		style.content_margin_left = 24
		style.content_margin_right = 24
		style.content_margin_top = 12
		style.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", style)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 4)
		card.add_child(box)
		box.add_child(UIKit.make_display("“%s”" % String(entry.get("sentence", "")), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
		var q := String(entry.get("question", ""))
		if q != "":
			box.add_child(UIKit.wrap_label(q, 21, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
		var answer := String(entry.get("answer", ""))
		if answer != "":
			box.add_child(UIKit.make_label("ANSWER: %s" % answer, 24, UIKit.JUNGLE, HORIZONTAL_ALIGNMENT_LEFT))
		if entry.has("comparison"):
			box.add_child(UIKit.make_label("COMPARED: %s" % String(entry.get("comparison", "")), 20, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
		host.add_child(card)

func _on_prev() -> void:
	if _page <= 0:
		return
	AudioManager.play_click()
	_show_page(_page - 1)

func _on_next() -> void:
	if _page < _pages.size() - 1:
		AudioManager.play_click()
		_show_page(_page + 1)
		return
	AudioManager.play_complete()
	SaveService.mark_learned(String(_sess.get("id", "")))
	change_scene("res://scenes/session_hub/session_hub.tscn")
