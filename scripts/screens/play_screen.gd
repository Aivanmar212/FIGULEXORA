class_name PlayScreen
extends FigulexoraScreen
## FIGULEXORA — one representative PLAY question (Simile, Level 1).
## Source: DOCX Session 1, LEVEL 1 (verbatim). 10-second timer, unlimited retries,
## first-try correct awards 10 points; wrong answers never cost points.
const QUESTION := "The children ran through the farm path like fast deer. What two things are being compared?"
const OPTIONS := ["Children and deer", "Deer and trees", "Children and farms"]
const CORRECT_INDEX := 0
const EXPLANATION := "The children and deer are compared because the children run fast like deer."
const TIME_LIMIT := 10.0

var _time_left := TIME_LIMIT
var _locked := false
var _attempts := 0
var _timer_running := true
var _answered_first_try := true

var _question_label: Label
var _timer: TimerRing
var _answer_buttons: Array[Button] = []
var _feedback: PanelContainer
var _feedback_heading: Label
var _feedback_body: Label
var _feedback_button: Button
var _points_chip: PanelContainer

func _ready() -> void:
	super()
	add_backdrop_gradient()
	add_scrim(0.10)
	_build_ui()
	AudioManager.play_open()

func add_backdrop_gradient() -> void:
	var top := ColorRect.new()
	top.color = Color("#0E2E26")
	top.set_anchors_preset(Control.PRESET_FULL_RECT)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)

func _build_ui() -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 16)
	margin.add_theme_constant_override("margin_right", m.right + 16)
	margin.add_theme_constant_override("margin_top", m.top + 12)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 12)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)

	# --- top bar ---
	var top := HBoxContainer.new()
	column.add_child(top)
	var mission := UIKit.make_label("SIMILE  ·  LEVEL 1 OF 10", 30, UIKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	top.add_child(mission)
	top.add_child(_spacer_h())
	_points_chip = UIKit.make_chip("POINTS  ☆  %d" % SaveService.active_points(), UIKit.GOLD)
	top.add_child(_points_chip)

	# --- center row: question card + answers ---
	var center := HBoxContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("separation", 26)
	column.add_child(center)

	var card := UIKit.make_parchment()
	card.custom_minimum_size = Vector2(760, 0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card_box := VBoxContainer.new()
	card_box.alignment = BoxContainer.ALIGNMENT_CENTER
	card_box.add_theme_constant_override("separation", 20)
	card.add_child(card_box)
	card_box.add_child(UIKit.make_label("WHAT TWO THINGS ARE COMPARED?", 26, UIKit.SKY, HORIZONTAL_ALIGNMENT_CENTER))
	_question_label = UIKit.make_label(QUESTION, 40, UIKit.INK)
	_question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_box.add_child(_question_label)
	card_box.add_child(UIKit.make_label("Like / as — that's a simile.", 24, UIKit.WOOD_MID))
	center.add_child(card)

	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(620, 0)
	side.add_theme_constant_override("separation", 14)
	center.add_child(side)

	var timer_row := HBoxContainer.new()
	timer_row.alignment = BoxContainer.ALIGNMENT_CENTER
	side.add_child(timer_row)
	_timer = TimerRing.new()
	_timer.custom_minimum_size = Vector2(168, 168)
	_timer.name = "TimerRing"
	timer_row.add_child(_timer)

	for i in range(OPTIONS.size()):
		var letter: String = ["A", "B", "C"][i]
		var btn := Button.new()
		btn.name = "AnswerButton%s" % letter
		btn.text = "  %s   ·   %s" % [letter, OPTIONS[i]]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_stylebox_override("normal", UIKit.style_primary("blue"))
		btn.add_theme_stylebox_override("hover", UIKit.style_primary("blue"))
		btn.add_theme_stylebox_override("pressed", UIKit.style_primary("blue"))
		btn.add_theme_color_override("font_color", Color("#FFF7E6"))
		btn.add_theme_color_override("font_outline_color", UIKit.NAVY)
		btn.add_theme_constant_override("outline_size", 5)
		btn.add_theme_font_size_override("font_size", 30)
		btn.custom_minimum_size = Vector2(0, 96)
		btn.pressed.connect(_on_answer.bind(i))
		side.add_child(btn)
		_answer_buttons.append(btn)

	# --- feedback overlay (hidden) ---
	_feedback = UIKit.make_parchment()
	_feedback.set_anchors_preset(Control.PRESET_CENTER)
	_feedback.offset_left = -430
	_feedback.offset_top = -240
	_feedback.offset_right = 430
	_feedback.offset_bottom = 240
	_feedback.visible = false
	_feedback.name = "FeedbackPanel"
	var fbox := VBoxContainer.new()
	fbox.alignment = BoxContainer.ALIGNMENT_CENTER
	fbox.add_theme_constant_override("separation", 16)
	_feedback.add_child(fbox)
	_feedback_heading = UIKit.make_label("Correct!", 54, UIKit.JUNGLE)
	fbox.add_child(_feedback_heading)
	_feedback_body = UIKit.make_label(EXPLANATION, 28, UIKit.INK)
	_feedback_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fbox.add_child(_feedback_body)
	_feedback_button = UIKit.make_button("TRY AGAIN", "orange", 32)
	_feedback_button.custom_minimum_size = Vector2(360, 100)
	_feedback_button.pressed.connect(_on_feedback_button)
	fbox.add_child(_feedback_button)
	add_child(_feedback)

	# --- bottom hint bar ---
	var foot := HBoxContainer.new()
	column.add_child(foot)
	var back := Button.new()
	back.name = "BackToMapButton"
	back.text = "← Back to the map"
	back.flat = true
	back.add_theme_font_size_override("font_size", 22)
	back.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9, 0.75))
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world/world.tscn"))
	foot.add_child(back)
	foot.add_child(_spacer_h())
	foot.add_child(UIKit.make_label("Wrong answers never cost points — try again!", 22, Color("#DFF3FF", 0.75)))
	foot.add_child(_spacer_h())

func _spacer_h() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _process(delta: float) -> void:
	if not _timer_running or _locked:
		return
	_time_left = maxf(0.0, _time_left - delta)
	_timer.set_value(_time_left / TIME_LIMIT, _time_left)
	if _time_left <= 0.0:
		_on_time_up()

func _on_answer(index: int) -> void:
	if _locked:
		return
	_locked = true
	_timer_running = false
	var correct := index == CORRECT_INDEX
	for i in range(_answer_buttons.size()):
		var btn := _answer_buttons[i]
		if i == CORRECT_INDEX:
			btn.add_theme_stylebox_override("normal", UIKit.style_primary("green"))
		elif i == index:
			var red := UIKit.style_primary("orange")
			red.bg_color = UIKit.RED
			btn.add_theme_stylebox_override("normal", red)
	if correct:
		var award := 10 if _answered_first_try else 0
		SaveService.record_answer(true, award)
		AudioManager.play_correct()
		_show_feedback("Correct! +%d ☆" % award, EXPLANATION, "CONTINUE", true)
	else:
		_attempts += 1
		_answered_first_try = false
		SaveService.record_answer(false, 0)
		AudioManager.play_wrong()
	_points_chip.get_child(0).text = "POINTS  ☆  %d" % SaveService.active_points()

func _on_time_up() -> void:
	if _locked:
		return
	_locked = true
	_attempts += 1
	_answered_first_try = false
	SaveService.record_answer(false, 0)
	AudioManager.play_wrong()
	_points_chip.get_child(0).text = "POINTS  ☆  %d" % SaveService.active_points()
	_show_feedback("Time's up! Try again!", "Hint: look for the word \"like\" or \"as\" — it is comparing two things.", "TRY AGAIN", false)

func _show_feedback(heading: String, body: String, button_text: String, was_correct: bool) -> void:
	_feedback_heading.text = heading
	_feedback_heading.add_theme_color_override("font_color", UIKit.JUNGLE if was_correct else UIKit.RED)
	_feedback_body.text = body
	_feedback_button.text = button_text
	_feedback.visible = true

func _on_feedback_button() -> void:
	var was_correct := _feedback_button.text == "CONTINUE"
	if was_correct:
		AudioManager.play_select()
		change_scene("res://scenes/world/world.tscn")
		return
	_locked = false
	_time_left = TIME_LIMIT
	_timer_running = true
	_timer.set_value(1.0, _time_left)
	for i in range(_answer_buttons.size()):
		var btn := _answer_buttons[i]
		btn.add_theme_stylebox_override("normal", UIKit.style_primary("blue"))
		btn.add_theme_stylebox_override("hover", UIKit.style_primary("blue"))
	AudioManager.play_click()
	_feedback.visible = false
