class_name PlayScreen
extends FigulexoraScreen
## S34 PLAY — timed session challenges (10 levels; Mastery 5).
## Rules (client DOCX + Phase-3 decisions):
##   * MCQ 10 s, typed/typed2/arrange 30 s, Mastery 10 s (D-12)
##   * unlimited retries, no hearts, wrong answers never cost points
##   * only a first-try correct awards the question's points
##   * completing a cleared level never pays twice (SaveService guard)
##   * group mode: local pass-and-play, individual scores

var _sess: Dictionary = {}
var _questions: Array = []
var _index := 0
var _time_left := 10.0
var _time_limit := 10.0
var _timer_running := false
var _first_try_clean := true
var _question_attempts := 0
var _session_was_complete := false
var _finished := false

var _card: QuestionCard
var _timer: TimerRing
var _timer_value: Label
var _level_chip: PanelContainer
var _points_chip: PanelContainer
var _turn_chip: PanelContainer
var _type_chip: PanelContainer
var _progress_bar: ProgressBar
var _progress_label: Label
var _dots: HBoxContainer
var _feedback: PanelContainer
var _feedback_title: Label
var _feedback_body: Label
var _feedback_button: Button
var _feedback_secondary: Button
var _pending_next := -1
var _pending_end := false

func _ready() -> void:
	super()
	_sess = Flow.session()
	if _sess.is_empty():
		Flow.set_session(1)
		_sess = Flow.session()
	_questions = Content.session_questions(_sess)
	_session_was_complete = SaveService.session_complete(_sess)
	# PLAY is gated behind LEARN + EXPLORE for the three figure missions.
	# The Mastery cockpit is itself the gate for session 10, so it is exempt.
	if String(_sess.get("figure", "")) != "mastery":
		var sid := String(_sess.get("id", ""))
		if not (SaveService.session_learned(sid) and SaveService.session_explored(sid)):
			change_scene("res://scenes/session_hub/session_hub.tscn")
			return
	var env := String(_sess.get("environment", "jungle"))
	var d := Diorama.new()
	d.kind = env
	add_child(d)
	move_child(d, 0)
	add_scrim(0.62)
	AudioManager.play_open()
	_build_ui()
	_card.answered.connect(_on_answered)
	var start := _start_index()
	_show_question(start)

func _start_index() -> int:
	if _questions.is_empty():
		return 0
	if Flow.entry_level > 0:
		for i in range(_questions.size()):
			if int(_questions[i].get("level", 0)) >= Flow.entry_level:
				return i
	for i in range(_questions.size()):
		if not SaveService.is_cleared(String(_questions[i].get("question_id", ""))):
			return i
	return 0

func _build_ui() -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 24)
	margin.add_theme_constant_override("margin_right", m.right + 24)
	margin.add_theme_constant_override("margin_top", m.top + 6)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 6)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	margin.add_child(column)

	# ---- top bar ----
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	column.add_child(top)
	var back := UIKit.make_medallion("‹", UIKit.WOOD_LIGHT, 70.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 46)
	back.pressed.connect(_leave)
	top.add_child(back)
	var sign := UIKit.make_wood_sign("PLAY · SESSION %d" % int(_sess.get("number", 1)), String(_sess.get("figure_title", "")), 30)
	sign.custom_minimum_size = Vector2(560, 0)
	top.add_child(sign)
	_level_chip = UIKit.make_chip("LEVEL 1", UIKit.SKY, 18)
	top.add_child(_level_chip)
	_type_chip = UIKit.make_chip("MULTIPLE CHOICE", UIKit.WOOD_LIGHT, 18)
	top.add_child(_type_chip)
	top.add_child(UIKit.make_spacer_h())
	if SaveService.mode() == "group":
		_turn_chip = UIKit.make_chip("TURN: %s" % SaveService.active_player_name().to_upper(), UIKit.PINK, 18)
		top.add_child(_turn_chip)
	_points_chip = UIKit.make_chip("★ %d" % SaveService.active_points(), UIKit.GOLD, 18)
	top.add_child(_points_chip)
	var leave := UIKit.make_medallion("✕", UIKit.RED, 70.0)
	leave.name = "CloseButton"
	leave.pressed.connect(_leave)
	top.add_child(leave)

	# ---- progress dots ----
	var progress_row := HBoxContainer.new()
	progress_row.add_theme_constant_override("separation", 5)
	column.add_child(progress_row)
	_dots = HBoxContainer.new()
	_dots.add_theme_constant_override("separation", 5)
	progress_row.add_child(_dots)
	progress_row.add_child(UIKit.make_spacer_h())
	_progress_label = UIKit.make_label("", 18, Color("#FFEBC2"))
	progress_row.add_child(_progress_label)

	# ---- main area ----
	var main := HBoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 16)
	column.add_child(main)

	var card_panel := UIKit.make_parchment()
	card_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card_scroll := ScrollContainer.new()
	card_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card_panel.add_child(card_scroll)
	_card = QuestionCard.new()
	_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_scroll.add_child(_card)
	main.add_child(card_panel)

	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(360, 0)
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	side.add_theme_constant_override("separation", 8)
	main.add_child(side)
	_timer = TimerRing.new()
	_timer.custom_minimum_size = Vector2(176, 176)
	_timer.name = "TimerRing"
	var timer_row := HBoxContainer.new()
	timer_row.alignment = BoxContainer.ALIGNMENT_CENTER
	timer_row.add_child(_timer)
	side.add_child(timer_row)
	_timer_value = UIKit.make_label("", 18, Color("#FFEBC2"))
	side.add_child(_timer_value)
	var rules := UIKit.make_parchment()
	var rstyle := UIKit.style_parchment(18, 4)
	rstyle.bg_color = Color("#FFF6DC")
	rules.add_theme_stylebox_override("panel", rstyle)
	var rbox := VBoxContainer.new()
	rbox.add_theme_constant_override("separation", 6)
	rules.add_child(rbox)
	rbox.add_child(UIKit.make_label("FIRST TRY EARNS POINTS", 19, UIKit.NAVY))
	rbox.add_child(UIKit.make_label("+%d ★ per challenge" % int(_questions[0].get("points", 10)) if not _questions.is_empty() else "+10 ★", 22, UIKit.GOLD.darkened(0.25)))
	rbox.add_child(UIKit.wrap_label("Wrong? Unlimited retries. Points are never taken away.", 18, UIKit.INK))
	side.add_child(rules)
	var hint := UIKit.make_button("SHOW HINT", "gold", 22)
	hint.name = "HintButton"
	hint.custom_minimum_size = Vector2(0, 64)
	hint.pressed.connect(_show_hint)
	side.add_child(hint)
	_progress_bar = UIKit.make_progress_bar(0, _questions.size(), UIKit.JUNGLE, 24)
	side.add_child(_progress_bar)

	# ---- feedback overlay ----
	_feedback = UIKit.make_parchment()
	_feedback.set_anchors_preset(Control.PRESET_CENTER)
	_feedback.offset_left = -460
	_feedback.offset_right = 460
	_feedback.offset_top = -250
	_feedback.offset_bottom = 250
	_feedback.visible = false
	_feedback.name = "FeedbackPanel"
	var fbox := VBoxContainer.new()
	fbox.alignment = BoxContainer.ALIGNMENT_CENTER
	fbox.add_theme_constant_override("separation", 12)
	_feedback.add_child(fbox)
	_feedback_title = UIKit.make_label("", 46, UIKit.JUNGLE)
	fbox.add_child(_feedback_title)
	_feedback_body = UIKit.wrap_label("", 24, UIKit.INK)
	fbox.add_child(_feedback_body)
	var frow := HBoxContainer.new()
	frow.alignment = BoxContainer.ALIGNMENT_CENTER
	frow.add_theme_constant_override("separation", 14)
	fbox.add_child(frow)
	_feedback_secondary = UIKit.make_button("LEAVE", "blue", 24)
	_feedback_secondary.custom_minimum_size = Vector2(220, 80)
	_feedback_secondary.pressed.connect(_leave)
	frow.add_child(_feedback_secondary)
	_feedback_button = UIKit.make_button("TRY AGAIN", "orange", 28)
	_feedback_button.name = "FeedbackButton"
	_feedback_button.custom_minimum_size = Vector2(360, 88)
	_feedback_button.pressed.connect(_on_feedback_button)
	frow.add_child(_feedback_button)
	add_child(_feedback)

func _show_question(index: int) -> void:
	_feedback.visible = false
	if _questions.is_empty():
		return
	_index = index
	if _index >= _questions.size():
		_finish_session()
		return
	var q: Dictionary = _questions[_index]
	_first_try_clean = true
	_question_attempts = 0
	_time_limit = Content.time_limit(q)
	_time_left = _time_limit
	_timer_running = true
	_card.configure(q)
	_type_chip.get_child(0).text = _type_name(String(q.get("type", "")))
	_level_chip.get_child(0).text = "LEVEL %d OF %d" % [int(q.get("level", _index + 1)), int(_sess.get("level_end", _index + 1))]
	_timer.set_value(1.0, _time_left)
	_timer_value.text = "%s TIMER · %d SECONDS" % [_type_name(String(q.get("type", ""))), int(_time_limit)]
	_refresh_points()
	_refresh_progress()
	AudioManager.play_open()

func _type_name(kind: String) -> String:
	match kind:
		"mcq": return "MULTIPLE CHOICE"
		"typed": return "TYPE THE ANSWER"
		"typed2": return "TWO THINGS"
		"arrange": return "ARRANGE THE SENTENCE"
	return kind.to_upper()

func _process(delta: float) -> void:
	if not _timer_running or _feedback.visible or _finished:
		return
	_time_left = maxf(0.0, _time_left - delta)
	_timer.set_value(_time_left / _time_limit, _time_left)
	_timer_value.text = "TIME LEFT · %d s" % int(ceilf(_time_left))
	if _time_left <= 0.0:
		_on_time_up()

func _show_hint() -> void:
	if _questions.is_empty():
		return
	AudioManager.play_click()
	var q: Dictionary = _questions[_index]
	show_toast("HINT: " + String(q.get("hint", "Read the sentence carefully.")), UIKit.SKY, 3.4)

func _on_answered(correct: bool) -> void:
	_timer_running = false
	var q: Dictionary = _questions[_index]
	if correct:
		_on_correct(q)
	else:
		_question_attempts += 1
		_first_try_clean = false
		SaveService.mark_wrong(String(q.get("question_id", "")))
		_refresh_points()
		_show_wrong(q, "Not quite, Explorer!")

func _on_time_up() -> void:
	_timer_running = false
	var q: Dictionary = _questions[_index]
	_question_attempts += 1
	_first_try_clean = false
	SaveService.mark_timeout(String(q.get("question_id", "")))
	_refresh_points()
	_show_wrong(q, "Time's up!")

func _show_wrong(q: Dictionary, title: String) -> void:
	var body := "HINT: " + String(q.get("hint", "Look at the sentence again."))
	if _question_attempts >= 2:
		body += "\n\nThe correct answer is: %s\n%s" % [
			Content.answer_text(q), String(q.get("explanation", ""))]
	body += "\n\nWrong answers never cost points. Try again!"
	_feedback_title.text = title
	_feedback_title.add_theme_color_override("font_color", UIKit.RED)
	_feedback_body.text = body
	_feedback_button.text = "TRY AGAIN"
	_feedback_secondary.text = "LEAVE"
	_pending_end = false
	_pending_next = -1
	_feedback.visible = true
	AudioManager.play_wrong()

func _on_correct(q: Dictionary) -> void:
	var elapsed := _time_limit - _time_left
	var result := SaveService.complete_level(q, _first_try_clean, elapsed)
	var awarded := int(result.get("awarded", 0))
	_refresh_points()
	_refresh_progress()
	var heading := "Correct!"
	if awarded > 0:
		heading = "Correct!  +%d ★" % awarded
	elif bool(result.get("first_clear", false)):
		heading = "Correct!"
	else:
		heading = "Correct again!"
	_feedback_title.text = heading
	_feedback_title.add_theme_color_override("font_color", UIKit.JUNGLE)
	var body := String(q.get("explanation", ""))
	if awarded == 0 and not bool(result.get("first_clear", false)):
		body += "\n\nThis challenge was already cleared, so no extra points are awarded."
	elif awarded == 0:
		body += "\n\nPoints are only awarded on a first-try answer — but your progress is saved!"
	_feedback_body.text = body
	_feedback_secondary.text = "LEAVE"
	var more := _index < _questions.size() - 1
	var complete := SaveService.session_complete(_sess)
	if more and not complete:
		_feedback_button.text = "CONTINUE"
		_pending_next = _index + 1
		_pending_end = false
	elif complete:
		_feedback_button.text = "SESSION COMPLETE"
		_pending_next = -1
		_pending_end = true
	else:
		_feedback_button.text = "CONTINUE"
		_pending_next = _index + 1
		_pending_end = false
	_feedback.visible = true
	AudioManager.play_correct()

func _on_feedback_button() -> void:
	if _feedback_button.text == "TRY AGAIN":
		AudioManager.play_click()
		_feedback.visible = false
		_time_limit = Content.time_limit(_questions[_index])
		_time_left = _time_limit
		_timer_running = true
		_card.reset_for_retry()
		return
	AudioManager.play_click()
	_feedback.visible = false
	if _pending_end:
		_finish_session()
		return
	if _pending_next >= 0:
		var next := _pending_next
		_pending_next = -1
		if SaveService.mode() == "group":
			SaveService.advance_active_player()
			_refresh_turn()
			_show_pass_overlay(next)
		else:
			_show_question(next)
		return
	_leave()

func _show_pass_overlay(next_index: int) -> void:
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.name = "PassOverlay"
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := UIKit.make_parchment()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -420
	panel.offset_right = 420
	panel.offset_top = -200
	panel.offset_bottom = 200
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(UIKit.make_label("PASS THE DEVICE", 30, UIKit.WOOD_MID))
	box.add_child(UIKit.make_display(SaveService.active_player_name().to_upper(), 54, UIKit.NAVY))
	box.add_child(UIKit.make_label("It's your turn, Explorer!", 24, UIKit.INK))
	var go := UIKit.make_button("I'M READY", "orange", 32)
	go.custom_minimum_size = Vector2(340, 92)
	go.pressed.connect(func():
		AudioManager.play_select()
		overlay.queue_free()
		_show_question(next_index))
	box.add_child(go)
	add_child(overlay)

func _finish_session() -> void:
	if _finished:
		return
	_finished = true
	_timer_running = false
	var sid := String(_sess.get("id", ""))
	if SaveService.session_complete(_sess) and not _session_was_complete:
		if not SaveService.ending_seen(sid):
			change_scene("res://scenes/session_end/session_end.tscn")
			return
	AudioManager.play_complete()
	change_scene("res://scenes/session_hub/session_hub.tscn")

func _refresh_points() -> void:
	if _points_chip:
		_points_chip.get_child(0).text = "★ %d" % SaveService.active_points()

func _refresh_turn() -> void:
	if _turn_chip:
		_turn_chip.get_child(0).text = "TURN: %s" % SaveService.active_player_name().to_upper()

func _refresh_progress() -> void:
	var done := 0
	for child in _dots.get_children():
		child.queue_free()
	for i in range(_questions.size()):
		var q: Dictionary = _questions[i]
		var cleared := SaveService.is_cleared(String(q.get("question_id", "")))
		if cleared:
			done += 1
		var dot := PanelContainer.new()
		var ds := StyleBoxFlat.new()
		ds.set_corner_radius_all(999)
		ds.set_border_width_all(2)
		ds.border_color = UIKit.WOOD_DARK
		if cleared:
			ds.bg_color = UIKit.JUNGLE
		elif i == _index:
			ds.bg_color = UIKit.GOLD
		else:
			ds.bg_color = Color("#8D8D86")
		ds.content_margin_left = 7
		ds.content_margin_right = 7
		ds.content_margin_top = 7
		ds.content_margin_bottom = 7
		dot.add_theme_stylebox_override("panel", ds)
		_dots.add_child(dot)
	_progress_bar.max_value = maxf(1.0, float(_questions.size()))
	_progress_bar.value = float(done)
	_progress_label.text = "%d / %d LEVELS CLEARED" % [done, _questions.size()]

func _leave() -> void:
	AudioManager.play_close()
	Flow.entry_level = 0
	change_scene("res://scenes/session_hub/session_hub.tscn")
