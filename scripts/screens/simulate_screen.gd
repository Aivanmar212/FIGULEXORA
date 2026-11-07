class_name SimulateScreen
extends FigulexoraScreen
## S33 SIMULATE — untimed practice. No points, no timer, no mission progress.
## Wrong answers give a hint and allow unlimited retries.

var _sess: Dictionary = {}
var _questions: Array = []
var _index := 0
var _card: QuestionCard
var _hint_label: Label
var _progress: Label
var _feedback: PanelContainer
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
	_questions = Content.session_questions(_sess)
	var env := String(_sess.get("environment", "jungle"))
	var d := Diorama.new()
	d.kind = env
	add_child(d)
	move_child(d, 0)
	add_scrim(0.62)
	AudioManager.play_open()
	_build_ui()
	_show_question(0)

func _build_ui() -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 26)
	margin.add_theme_constant_override("margin_right", m.right + 26)
	margin.add_theme_constant_override("margin_top", m.top + 8)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 8)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	column.add_child(top)
	var back := UIKit.make_medallion("‹", UIKit.WOOD_LIGHT, 74.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 50)
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/session_hub/session_hub.tscn"))
	top.add_child(back)
	var sign := UIKit.make_wood_sign("SIMULATE · SESSION %d" % int(_sess.get("number", 1)), "PRACTICE WITHOUT PRESSURE", 34)
	sign.custom_minimum_size = Vector2(700, 0)
	top.add_child(sign)
	top.add_child(UIKit.make_spacer_h())
	top.add_child(UIKit.make_chip("NO TIMER · NO POINTS", UIKit.JUNGLE, 20))
	top.add_child(UIKit.make_chip("★ 0 AWARDED", UIKit.WOOD_LIGHT, 20))
	var close_btn := UIKit.make_medallion("✕", UIKit.RED, 74.0)
	close_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/session_hub/session_hub.tscn"))
	top.add_child(close_btn)

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(center)
	var panel := UIKit.make_parchment()
	panel.custom_minimum_size = Vector2(1240, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	box.add_child(head)
	_progress = UIKit.make_label("", 24, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT)
	head.add_child(_progress)
	head.add_child(UIKit.make_spacer_h())
	head.add_child(UIKit.make_chip("FIGURE: %s" % Content.figure_title(String(_sess.get("figure", ""))), Content.figure_color(String(_sess.get("figure", ""))), 18))
	_card = QuestionCard.new()
	box.add_child(_card)
	_card.answered.connect(_on_answered)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 14)
	column.add_child(foot)
	_hint_label = UIKit.wrap_label("Need a hint? Tap HINT.", 22, Color("#FFEBC2"))
	_hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_label.add_theme_color_override("font_outline_color", Color("#2A2418"))
	_hint_label.add_theme_constant_override("outline_size", 3)
	foot.add_child(_hint_label)
	var hint := UIKit.make_button("HINT", "gold", 24)
	hint.name = "HintButton"
	hint.custom_minimum_size = Vector2(180, 72)
	hint.pressed.connect(func():
		AudioManager.play_click()
		_hint_label.text = "HINT: " + String(_questions[_index].get("hint", "Read the sentence carefully.")))
	foot.add_child(hint)
	var skip := UIKit.make_button("SKIP FOR NOW", "blue", 24)
	skip.name = "SkipButton"
	skip.custom_minimum_size = Vector2(240, 72)
	skip.pressed.connect(func():
		AudioManager.play_click()
		_show_question((_index + 1) % _questions.size()))
	foot.add_child(skip)

	# feedback overlay
	_feedback = UIKit.make_parchment()
	_feedback.set_anchors_preset(Control.PRESET_CENTER)
	_feedback.offset_left = -440
	_feedback.offset_right = 440
	_feedback.offset_top = -230
	_feedback.offset_bottom = 230
	_feedback.visible = false
	_feedback.name = "SimulateFeedback"
	var fbox := VBoxContainer.new()
	fbox.alignment = BoxContainer.ALIGNMENT_CENTER
	fbox.add_theme_constant_override("separation", 14)
	_feedback.add_child(fbox)
	_feedback_title = UIKit.make_label("", 40, UIKit.JUNGLE)
	fbox.add_child(_feedback_title)
	_feedback_body = UIKit.wrap_label("", 24, UIKit.INK)
	fbox.add_child(_feedback_body)
	_feedback_button = UIKit.make_button("TRY AGAIN", "orange", 28)
	_feedback_button.custom_minimum_size = Vector2(340, 84)
	_feedback_button.pressed.connect(_on_feedback_button)
	fbox.add_child(_feedback_button)
	add_child(_feedback)

func _show_question(index: int) -> void:
	if _questions.is_empty():
		return
	_index = clampi(index, 0, _questions.size() - 1)
	_answered_correct = false
	var q: Dictionary = _questions[_index]
	_progress.text = "PRACTICE %d / %d · LEVEL %d" % [_index + 1, _questions.size(), int(q.get("level", _index + 1))]
	_hint_label.text = "Need a hint? Tap HINT."
	_card.configure(q)
	_feedback.visible = false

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
		_feedback_title.add_theme_color_override("font_color", UIKit.RED)
		_feedback_body.text = "HINT: " + String(q.get("hint", "Read the sentence carefully."))
		_feedback_button.text = "TRY AGAIN"
	_feedback.visible = true

func _on_feedback_button() -> void:
	if _answered_correct:
		AudioManager.play_click()
		if _index < _questions.size() - 1:
			_show_question(_index + 1)
		else:
			_finish_practice()
		return
	AudioManager.play_click()
	_feedback.visible = false
	_card.reset_for_retry()

func _finish_practice() -> void:
	AudioManager.play_complete()
	SaveService.mark_simulated(String(_sess.get("id", "")))
	_feedback_title.text = "PRACTICE COMPLETE!"
	_feedback_title.add_theme_color_override("font_color", UIKit.JUNGLE)
	_feedback_body.text = "No points were awarded here — this was practice. Ready for the timed PLAY challenges?"
	_feedback_button.text = "STAY HERE"
	_feedback_button.pressed.disconnect(_on_feedback_button)
	_feedback_button.pressed.connect(func():
		AudioManager.play_select()
		change_scene("res://scenes/session_hub/session_hub.tscn"))
	_feedback.visible = true
