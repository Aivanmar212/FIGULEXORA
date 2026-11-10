class_name MiniLessonScreen
extends FigulexoraScreen
## Mini Lesson (client flow): shown before gameplay for a selected figure.
## Parameter: Flow.figure = "simile" | "metaphor" | "personification" | "mastery".
## All copy is loaded from Content (data-driven). NEXT routes to gameplay.

var _figure := "simile"

func _ready() -> void:
	super()
	_figure = Flow.figure if Flow.figure != "" else "simile"
	if _figure not in ["simile", "metaphor", "personification", "mastery"]:
		_figure = "simile"
	var env := Content.figure_environment(_figure)
	add_backdrop("res://assets/art/backgrounds/bg_map_%s.svg" % env)
	add_scrim(0.24)
	AudioManager.play_open()
	_build_ui()

func _build_ui() -> void:
	var lesson: Dictionary = Content.figure_lesson(_figure)
	var title := String(lesson.get("title", Content.figure_title(_figure)))
	var definition := String(lesson.get("definition", ""))
	var example := String(lesson.get("example", ""))
	var reminder := String(lesson.get("reminder", ""))
	var accent := Content.figure_color(_figure)

	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 36)
	margin.add_theme_constant_override("margin_right", m.right + 36)
	margin.add_theme_constant_override("margin_top", m.top + 14)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 14)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var header := PanelContainer.new()
	var hst := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.82)
	hst.content_margin_left = 14
	hst.content_margin_right = 14
	hst.content_margin_top = 8
	hst.content_margin_bottom = 8
	header.add_theme_stylebox_override("panel", hst)
	root.add_child(header)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	header.add_child(top)
	var back := UIKit.make_medallion("<", UIKit.NAVY_DEEP, 78.0)
	back.name = "BackButton"
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	top.add_child(back)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	titles.add_theme_constant_override("separation", -4)
	top.add_child(titles)
	var tt := UIKit.make_display("MINI LESSON", 30, UIKit.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	tt.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.14, 0.45))
	tt.add_theme_constant_override("outline_size", 6)
	titles.add_child(tt)
	titles.add_child(UIKit.make_label(Content.figure_title(_figure), 18, Color(1, 1, 1, 0.80), HORIZONTAL_ALIGNMENT_LEFT))
	top.add_child(UIKit.make_stat_chip_dark("★ %d" % SaveService.active_points(), UIKit.YELLOW, 18))

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(center)
	var card := _make_lesson_card(accent)
	card.custom_minimum_size = Vector2(1280, 0)
	center.add_child(card)
	var box: VBoxContainer = card.get_node("Box")
	(box.get_node("Kicker") as Label).text = "BEFORE YOU PLAY"
	(box.get_node("Title") as Label).text = title
	(box.get_node("Title") as Label).add_theme_color_override("font_color", accent)
	(box.get_node("Definition") as Label).text = definition
	var ex_panel := box.get_node("ExampleBox") as PanelContainer
	ex_panel.visible = example != ""
	(ex_panel.get_node("ExampleVBox/Example") as Label).text = example
	var rem := box.get_node("Reminder") as Label
	rem.text = reminder
	rem.visible = reminder != ""

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 16)
	root.add_child(actions)
	var next_btn := UIKit.make_button("NEXT", "orange", 38)
	next_btn.name = "NextButton"
	next_btn.custom_minimum_size = Vector2(420, 104)
	next_btn.pressed.connect(_on_next)
	actions.add_child(next_btn)

func _make_lesson_card(accent: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	var st := UIKit.style_card(UIKit.RADIUS_LG, accent)
	st.content_margin_left = 36
	st.content_margin_right = 36
	st.content_margin_top = 26
	st.content_margin_bottom = 26
	panel.add_theme_stylebox_override("panel", st)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var kicker := UIKit.make_eyebrow("")
	kicker.name = "Kicker"
	box.add_child(kicker)
	var title := UIKit.make_display("", 48, accent)
	title.name = "Title"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(title)
	var defn := UIKit.wrap_label("", 30, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	defn.name = "Definition"
	box.add_child(defn)
	var ex_box := PanelContainer.new()
	ex_box.name = "ExampleBox"
	var est := StyleBoxFlat.new()
	est.bg_color = Color("#F1F7FF")
	est.set_corner_radius_all(16)
	est.content_margin_left = 20
	est.content_margin_right = 20
	est.content_margin_top = 10
	est.content_margin_bottom = 10
	ex_box.add_theme_stylebox_override("panel", est)
	var ev := VBoxContainer.new()
	ev.name = "ExampleVBox"
	ev.add_theme_constant_override("separation", 4)
	ex_box.add_child(ev)
	ev.add_child(UIKit.make_eyebrow("EXAMPLE", UIKit.BLUE))
	var ex := UIKit.make_label("", 32, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	ex.name = "Example"
	ex.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ev.add_child(ex)
	box.add_child(ex_box)
	box.add_child(UIKit.make_eyebrow("REMEMBER"))
	var rem := UIKit.wrap_label("", 24, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER)
	rem.name = "Reminder"
	box.add_child(rem)
	return panel

func _on_next() -> void:
	AudioManager.play_select()
	_start_gameplay()

func _start_gameplay() -> void:
	var sess: Dictionary = Content.next_session_for_figure(_figure)
	if sess.is_empty():
		change_scene("res://scenes/world_map/world_map.tscn")
		return
	Flow.figure = String(sess.get("figure", _figure))
	Flow.set_session(int(sess.get("number", 1)))
	Flow.entry_level = 0
	# Do not force LEARN/EXPLORE completion flags here (audit F1): the learner
	# must complete the intended session requirements through the Session Hub.
	if String(sess.get("figure", "")) == "mastery":
		change_scene("res://scenes/mastery/mastery.tscn")
		return
	Flow.return_scene = "res://scenes/world_map/world_map.tscn"
	change_scene("res://scenes/session_hub/session_hub.tscn")
