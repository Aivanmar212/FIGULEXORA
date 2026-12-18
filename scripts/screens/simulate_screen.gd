class_name SimulateScreen
extends FigulexoraScreen
## SIMULATE — untimed practice. No points, no timer, no mission progress.
## DOCX (client-authorized): 5 random questions from the session pool, one per
## level using that level's question type. Wrong answers give a hint and allow
## unlimited retries.

var _sess: Dictionary = {}
var _questions: Array = []
var _index := 0
var _card: QuestionCard
var _hint_label: Label
var _progress: Label
var _feedback: PanelContainer
var _feedback_overlay: Control
var _feedback_title: Label
var _feedback_body: Label
var _feedback_button: Button
var _answered_correct := false
var _started := false

func _ready() -> void:
	super()
	_sess = Flow.session()
	if _sess.is_empty():
		Flow.set_session(1)
		_sess = Flow.session()
	_questions = Content.simulate_questions(_sess)
	var env := String(_sess.get("environment", "jungle"))
	var d := Diorama.new()
	d.kind = env
	add_child(d)
	move_child(d, 0)
	add_scrim(0.68)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_build_ui()
	_show_question(0)

func _build_ui() -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 32)
	margin.add_theme_constant_override("margin_right", m.right + 32)
	margin.add_theme_constant_override("margin_top", m.top + 16)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 18)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)

	# ---------------------------------------------------------------- top bar
	var top_bar := PanelContainer.new()
	var tstyle := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.80)
	tstyle.content_margin_top = 10
	tstyle.content_margin_bottom = 10
	top_bar.add_theme_stylebox_override("panel", tstyle)
	column.add_child(top_bar)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	top_bar.add_child(top)
	var back := UIKit.make_medallion("‹", UIKit.NAVY_DEEP, 78.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 50)
	back.pressed.connect(_leave)
	top.add_child(back)
	var title_col := VBoxContainer.new()
	title_col.alignment = BoxContainer.ALIGNMENT_CENTER
	title_col.add_theme_constant_override("separation", -2)
	top.add_child(title_col)
	title_col.add_child(UIKit.make_display("SIMULATE · SESSION %d" % int(_sess.get("number", 1)), 32, UIKit.WHITE, HORIZONTAL_ALIGNMENT_LEFT))
	title_col.add_child(UIKit.make_label("PRACTICE WITHOUT PRESSURE", 20, UIKit.YELLOW, HORIZONTAL_ALIGNMENT_LEFT))
	top.add_child(UIKit.make_spacer_h())
	top.add_child(UIKit.make_chip("NO TIMER · NO POINTS", UIKit.JUNGLE, 20))
	var close_btn := UIKit.make_medallion("✕", UIKit.RED, 78.0)
	close_btn.pressed.connect(_leave)
	top.add_child(close_btn)

	# ---------------------------------------------------------------- content
	var main := HBoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 20)
	column.add_child(main)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(center)
	var panel := UIKit.make_game_card(Color("transparent"), UIKit.RADIUS_LG)
	var pstyle := UIKit.style_card(UIKit.RADIUS_LG)
	pstyle.content_margin_left = 44
	pstyle.content_margin_right = 44
	pstyle.content_margin_top = 30
	pstyle.content_margin_bottom = 30
	pstyle.shadow_color = Color(0.02, 0.08, 0.16, 0.30)
	pstyle.shadow_size = 22
	pstyle.shadow_offset = Vector2(0, 10)
	panel.add_theme_stylebox_override("panel", pstyle)
	panel.custom_minimum_size = Vector2(1080, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	box.add_child(head)
	_progress = UIKit.make_label("", 22, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	head.add_child(_progress)
	head.add_child(UIKit.make_spacer_h())
	head.add_child(UIKit.make_pill("PRACTICE", "next"))
	box.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))
	_card = QuestionCard.new()
	_card.name = "PracticeCard"
	box.add_child(_card)
	_card.answered.connect(_on_answered)

	# ---------------------------------------------------------------- support rail
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(320, 0)
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	side.add_theme_constant_override("separation", 14)
	main.add_child(side)

	var info := UIKit.make_glass_panel(0.82)
	side.add_child(info)
	var icol := VBoxContainer.new()
	icol.add_theme_constant_override("separation", 8)
	info.add_child(icol)
	icol.add_child(UIKit.make_label("PRACTICE MODE", 16, Color(1, 1, 1, 0.60)))
	icol.add_child(UIKit.make_label("Take your time.\nMistakes are part of\nlearning — try again\nas often as you like.", 20, Color(1, 1, 1, 0.92)))
	icol.add_child(UIKit.make_divider(Color(1, 1, 1, 0.18), 2))
	icol.add_child(UIKit.make_label("★  0 POINTS AWARDED", 17, UIKit.YELLOW))

	var hint_card := UIKit.make_glass_panel(0.82)
	side.add_child(hint_card)
	var hcol := VBoxContainer.new()
	hcol.add_theme_constant_override("separation", 8)
	hint_card.add_child(hcol)
	hcol.add_child(UIKit.make_label("NEED A HAND?", 16, Color(1, 1, 1, 0.60)))
	_hint_label = UIKit.wrap_label("Tap HINT whenever you want a clue. No penalty!", 19, Color(1, 1, 1, 0.92))
	hcol.add_child(_hint_label)

	# ---------------------------------------------------------------- footer
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 14)
	column.add_child(foot)
	foot.add_child(UIKit.make_spacer_h())
	var hint := UIKit.make_button("HINT", "gold", 24)
	hint.name = "HintButton"
	hint.custom_minimum_size = Vector2(220, 104)
	hint.pressed.connect(func():
		AudioManager.play_click()
		_hint_label.text = "HINT: " + String(_questions[_index].get("hint", "Read the sentence carefully.")))
	foot.add_child(hint)
	var skip := UIKit.make_button("SKIP FOR NOW", "blue", 24)
	skip.name = "SkipButton"
	skip.custom_minimum_size = Vector2(280, 104)
	skip.pressed.connect(func():
		AudioManager.play_click()
		_show_question((_index + 1) % _questions.size()))
	foot.add_child(skip)

	# ---------------------------------------------------------------- feedback
	_feedback_overlay = Control.new()
	_feedback_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_feedback_overlay.visible = false
	_feedback_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := UIKit.make_dialog_dim()
	_feedback_overlay.add_child(dim)
	var fcenter := UIKit.make_dialog_center()
	_feedback_overlay.add_child(fcenter)
	_feedback = UIKit.make_game_card(UIKit.JUNGLE, UIKit.RADIUS_LG)
	_feedback.custom_minimum_size = Vector2(minf(840.0, get_viewport_rect().size.x - 120.0), 0)
	_feedback.name = "SimulateFeedback"
	fcenter.add_child(_feedback)
	var fbox := VBoxContainer.new()
	fbox.alignment = BoxContainer.ALIGNMENT_CENTER
	fbox.add_theme_constant_override("separation", 16)
	_feedback.add_child(fbox)
	_feedback_title = UIKit.make_display("", 44, UIKit.JUNGLE)
	fbox.add_child(_feedback_title)
	_feedback_body = UIKit.wrap_label("", 24, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	fbox.add_child(_feedback_body)
	_feedback_button = UIKit.make_button("TRY AGAIN", "orange", 28)
	_feedback_button.custom_minimum_size = Vector2(380, 108)
	_feedback_button.pressed.connect(_on_feedback_button)
	fbox.add_child(_feedback_button)
	add_child(_feedback_overlay)

func _leave() -> void:
	AudioManager.play_close()
	var target := Flow.return_scene if Flow.return_scene != "" else "res://scenes/session_hub/session_hub.tscn"
	Flow.return_scene = ""
	change_scene(target)

func _show_question(index: int) -> void:
	if _questions.is_empty():
		return
	_index = clampi(index, 0, _questions.size() - 1)
	_answered_correct = false
	var q: Dictionary = _questions[_index]
	_progress.text = "PRACTICE %d / %d  ·  LEVEL %d" % [_index + 1, _questions.size(), int(q.get("level", _index + 1))]
	_hint_label.text = "Tap HINT whenever you want a clue. No penalty!"
	_card.configure(q)
	_feedback_overlay.visible = false

func _on_answered(correct: bool) -> void:
	_answered_correct = correct
	var q: Dictionary = _questions[_index]
	if correct:
		_feedback_title.text = "Correct!"
		_feedback_title.add_theme_color_override("font_color", UIKit.JUNGLE)
		_feedback_body.text = String(q.get("explanation", ""))
		_feedback_button.text = "NEXT" if _index < _questions.size() - 1 else "FINISH PRACTICE"
	else:
		_feedback_title.text = "Not quite — try again!"
		_feedback_title.add_theme_color_override("font_color", UIKit.ORANGE)
		_feedback_body.text = "HINT: " + String(q.get("hint", "Read the sentence carefully."))
		_feedback_button.text = "TRY AGAIN"
	_feedback_overlay.visible = true
	UIKit.animate_modal_enter(_feedback)

func _on_feedback_button() -> void:
	if _answered_correct:
		AudioManager.play_click()
		if _index < _questions.size() - 1:
			_show_question(_index + 1)
		else:
			_finish_practice()
		return
	AudioManager.play_click()
	_feedback_overlay.visible = false
	_card.reset_for_retry()

func _finish_practice() -> void:
	AudioManager.play_complete()
	SaveService.mark_simulated(String(_sess.get("id", "")))
	_feedback_title.text = "PRACTICE COMPLETE!"
	_feedback_title.add_theme_color_override("font_color", UIKit.JUNGLE)
	_feedback_body.text = "No points were awarded here — this was practice. Ready for the timed PLAY challenges?"
	_feedback_button.text = "BACK TO HUB"
	_feedback_button.pressed.disconnect(_on_feedback_button)
	_feedback_button.pressed.connect(func():
		AudioManager.play_select()
		change_scene("res://scenes/session_hub/session_hub.tscn"))
	_feedback_overlay.visible = true
