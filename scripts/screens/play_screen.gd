class_name PlayScreen
extends FigulexoraScreen
## S34 PLAY (2D refactor) — timed session challenges.
## Rules (DOCX, client-authorized): first-try awards points; wrong answers never cost points.
## Wrong answers show "Try again!" with a hint; retries are unlimited (no unsupported
## 3-attempt cap). Hearts are a PDF-inspired HUD visual only and must not contradict
## documented gameplay mechanics (no game-over block on retries). Interpretation
## documented in POST_AUDIT_IMPLEMENTATION_REPORT.md.

const START_HEARTS := 3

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
var _hearts := START_HEARTS
var _session_correct := 0
var _points_at_start := 0

var _card: QuestionCard
var _timer: TimerRing
var _timer_value: Label
var _level_chip: PanelContainer
var _points_chip: PanelContainer
var _hearts_chip: PanelContainer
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
var _pending_retry := false
var _feedback_overlay: Control

func _ready() -> void:
	super()
	_sess = Flow.session()
	if _sess.is_empty():
		Flow.set_session(1)
		_sess = Flow.session()
	_questions = Content.session_questions(_sess)
	_session_was_complete = SaveService.session_complete(_sess)
	_points_at_start = SaveService.active_points()
	_hearts = START_HEARTS
	SaveService.set_session_hearts(_hearts)
	Flow.session_hearts_left = _hearts
	Flow.session_correct = 0
	Flow.session_points_start = _points_at_start
	# PLAY is gated behind LEARN + EXPLORE for the three figure missions (back-compat).
	# Mastery is exempt.
	if String(_sess.get("figure", "")) != "mastery":
		var sid := String(_sess.get("id", ""))
		if not (SaveService.session_learned(sid) and SaveService.session_explored(sid)):
			change_scene("res://scenes/session_hub/session_hub.tscn")
			return
	_build_background()
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_build_ui()
	_card.answered.connect(_on_answered)
	var start := _start_index()
	_show_question(start)

func _build_background() -> void:
	# Task 28: 3D diorama behind the question card (subtle orbit). Fallback to 2D backdrop.
	var env := String(_sess.get("environment", "jungle"))
	var vp_wrap := SubViewportContainer.new()
	vp_wrap.name = "Play3DViewport"
	vp_wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	vp_wrap.stretch = true
	vp_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vp_wrap)
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp_wrap.add_child(vp)
	var dscript := load("res://scripts/world/diorama.gd")
	if dscript:
		var d := Node3D.new()
		d.set_script(dscript)
		d.set("kind", env)
		d.set("orbit", true)
		vp.add_child(d)
	else:
		var path2d := "res://assets/art/backgrounds/bg_map_%s.svg" % env
		if not ResourceLoader.exists(path2d):
			path2d = "res://assets/art/backgrounds/bg_world_map.svg"
		add_backdrop(path2d)
	add_scrim(0.52)
	var grade := ColorRect.new()
	grade.color = Color(0.04, 0.10, 0.22, 0.30)
	grade.set_anchors_preset(Control.PRESET_FULL_RECT)
	grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(grade)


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
	margin.add_theme_constant_override("margin_left", m.left + 26)
	margin.add_theme_constant_override("margin_right", m.right + 26)
	margin.add_theme_constant_override("margin_top", m.top + 14)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 18)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)

	# ---------------------------------------------------------- top HUD bar
	var hud := PanelContainer.new()
	hud.name = "PlayHUD"
	var hud_style := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.80)
	hud_style.content_margin_top = 10
	hud_style.content_margin_bottom = 10
	hud.add_theme_stylebox_override("panel", hud_style)
	column.add_child(hud)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	hud.add_child(top)
	var back := UIKit.make_medallion("‹", UIKit.WHITE, 78.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 50)
	back.pressed.connect(_leave)
	top.add_child(back)

	var title_box := VBoxContainer.new()
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	title_box.add_theme_constant_override("separation", -2)
	top.add_child(title_box)
	var sess_title := String(_sess.get("title", "Challenge"))
	title_box.add_child(UIKit.make_display(sess_title.to_upper(), 30, UIKit.WHITE, HORIZONTAL_ALIGNMENT_LEFT))
	var sub := UIKit.make_label("%s · %d challenges" % [String(_sess.get("figure_title", "")).to_upper(), _questions.size()], 19, Color(1, 1, 1, 0.72), HORIZONTAL_ALIGNMENT_LEFT)
	title_box.add_child(sub)

	_level_chip = UIKit.make_chip("LEVEL 1", UIKit.SKY, 20)
	top.add_child(_level_chip)
	_type_chip = UIKit.make_chip("CHALLENGE", UIKit.AQUA, 20)
	top.add_child(_type_chip)
	top.add_child(UIKit.make_spacer_h())

	# Hearts + Points (visibly updating)
	_hearts_chip = UIKit.make_stat_chip_dark(_hearts_text(), UIKit.RED, 22)
	_hearts_chip.name = "HeartsChip"
	top.add_child(_hearts_chip)
	_points_chip = UIKit.make_stat_chip_dark("★ %d" % SaveService.active_points(), UIKit.YELLOW, 22)
	_points_chip.name = "PointsChip"
	top.add_child(_points_chip)
	if SaveService.mode() == "group":
		_turn_chip = UIKit.make_stat_chip_dark("TURN · %s" % SaveService.active_player_name().to_upper(), UIKit.PINK, 20)
		top.add_child(_turn_chip)
	var leave := UIKit.make_medallion("✕", UIKit.RED, 78.0)
	leave.name = "CloseButton"
	leave.pressed.connect(_leave)
	top.add_child(leave)

	# ---------------------------------------------------------- progress strip
	var progress_row := HBoxContainer.new()
	progress_row.add_theme_constant_override("separation", 14)
	column.add_child(progress_row)
	_dots = HBoxContainer.new()
	_dots.add_theme_constant_override("separation", 7)
	progress_row.add_child(_dots)
	progress_row.add_child(UIKit.make_spacer_h())
	_progress_label = UIKit.make_label("", 19, Color(1, 1, 1, 0.85))
	progress_row.add_child(_progress_label)

	# ---------------------------------------------------------- content
	var main := HBoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 22)
	column.add_child(main)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(center)
	var card_panel: PanelContainer = UIKit.make_game_card(UIKit.GOLD, UIKit.RADIUS_LG)
	card_panel.name = "QuestionArea"
	card_panel.custom_minimum_size = Vector2(1060, 0)
	card_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card_style := UIKit.style_card(UIKit.RADIUS_LG, UIKit.GOLD)
	card_style.content_margin_left = 44
	card_style.content_margin_right = 44
	card_style.content_margin_top = 34
	card_style.content_margin_bottom = 34
	card_style.shadow_color = Color(0.02, 0.08, 0.16, 0.30)
	card_style.shadow_size = 22
	card_style.shadow_offset = Vector2(0, 10)
	card_panel.add_theme_stylebox_override("panel", card_style)
	center.add_child(card_panel)
	var card_scroll := ScrollContainer.new()
	card_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_scroll.custom_minimum_size = Vector2(0, 470)
	card_panel.add_child(card_scroll)
	_card = QuestionCard.new()
	_card.name = "QuestionCard"
	_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_scroll.add_child(_card)

	# ---------------------------------------------------------- support rail
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(300, 0)
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	side.add_theme_constant_override("separation", 14)
	main.add_child(side)

	var timer_card := UIKit.make_glass_panel(0.82)
	timer_card.name = "TimerCard"
	side.add_child(timer_card)
	var tcol := VBoxContainer.new()
	tcol.alignment = BoxContainer.ALIGNMENT_CENTER
	tcol.add_theme_constant_override("separation", 4)
	timer_card.add_child(tcol)
	_timer = TimerRing.new()
	_timer.custom_minimum_size = Vector2(180, 180)
	_timer.name = "TimerRing"
	var timer_row := CenterContainer.new()
	timer_row.add_child(_timer)
	tcol.add_child(timer_row)
	_timer_value = UIKit.make_label("", 19, Color(1, 1, 1, 0.82))
	tcol.add_child(_timer_value)

	var progress_card := UIKit.make_glass_panel(0.82)
	side.add_child(progress_card)
	var pcol := VBoxContainer.new()
	pcol.add_theme_constant_override("separation", 8)
	progress_card.add_child(pcol)
	pcol.add_child(UIKit.make_label("SESSION PROGRESS", 16, Color(1, 1, 1, 0.65)))
	_progress_bar = UIKit.make_progress_bar(0, maxi(1, _questions.size()), UIKit.JUNGLE, 26)
	pcol.add_child(_progress_bar)

	var tip := UIKit.make_glass_panel(0.82)
	side.add_child(tip)
	var tip_col := VBoxContainer.new()
	tip_col.add_theme_constant_override("separation", 6)
	tip.add_child(tip_col)
	tip_col.add_child(UIKit.make_label("★  FIRST TRY EARNS POINTS", 16, Color(1, 1, 1, 0.72)))
	tip_col.add_child(UIKit.make_label("+10 ★ per challenge\nRetries are unlimited\nPoints are never taken away", 18, Color(1, 1, 1, 0.92)))

	_build_feedback()

func _build_feedback() -> void:
	# Full-screen feedback overlay with a calm, modern card.
	var overlay := Control.new()
	overlay.name = "FeedbackOverlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := UIKit.make_dialog_dim()
	overlay.add_child(dim)
	var center := UIKit.make_dialog_center()
	overlay.add_child(center)
	_feedback = UIKit.make_game_card(UIKit.JUNGLE, UIKit.RADIUS_LG)
	_feedback.custom_minimum_size = Vector2(minf(880.0, get_viewport_rect().size.x - 120.0), 0)
	_feedback.name = "FeedbackPanel"
	center.add_child(_feedback)
	var fbox := VBoxContainer.new()
	fbox.alignment = BoxContainer.ALIGNMENT_CENTER
	fbox.add_theme_constant_override("separation", 18)
	_feedback.add_child(fbox)
	_feedback_title = UIKit.make_display("", 50, UIKit.JUNGLE)
	_feedback_title.name = "FeedbackTitle"
	fbox.add_child(_feedback_title)
	var rule := UIKit.make_divider(Color("#EAF0F8"), 2)
	rule.custom_minimum_size = Vector2(140, 2)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fbox.add_child(rule)
	_feedback_body = UIKit.wrap_label("", 25, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_feedback_body.name = "FeedbackBody"
	fbox.add_child(_feedback_body)
	var frow := HBoxContainer.new()
	frow.alignment = BoxContainer.ALIGNMENT_CENTER
	frow.add_theme_constant_override("separation", 16)
	fbox.add_child(frow)
	_feedback_secondary = UIKit.make_button("LEAVE", "light", 24)
	_feedback_secondary.custom_minimum_size = Vector2(220, 92)
	_feedback_secondary.pressed.connect(_leave)
	frow.add_child(_feedback_secondary)
	_feedback_button = UIKit.make_button("TRY AGAIN", "orange", 28)
	_feedback_button.name = "FeedbackButton"
	_feedback_button.custom_minimum_size = Vector2(360, 92)
	_feedback_button.pressed.connect(_on_feedback_button)
	frow.add_child(_feedback_button)
	add_child(overlay)
	_feedback_overlay = overlay

func _hearts_text() -> String:
	return "♥ %d" % maxi(0, _hearts)

func _show_feedback(open: bool) -> void:
	_feedback.visible = open
	if _feedback_overlay and is_instance_valid(_feedback_overlay):
		_feedback_overlay.visible = open
		if open:
			UIKit.animate_modal_enter(_feedback)

func _show_question(index: int) -> void:
	_show_feedback(false)
	_pending_retry = false
	if _questions.is_empty():
		_finish_session()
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
	var level_n := int(q.get("level", _index + 1))
	var level_end := int(_sess.get("level_end", _questions.size()))
	_level_chip.get_child(0).text = "LEVEL %d OF %d" % [level_n, level_end]
	_timer.set_value(1.0, _time_left)
	_timer_value.text = "%s · %d s" % [_type_name(String(q.get("type", ""))), int(_time_limit)]
	_refresh_hud()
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

func _on_answered(correct: bool) -> void:
	_timer_running = false
	var q: Dictionary = _questions[_index]
	if correct:
		_on_correct(q)
	else:
		_question_attempts += 1
		_first_try_clean = false
		_hearts = maxi(0, _hearts - 1)
		SaveService.set_session_hearts(_hearts)
		SaveService.mark_wrong(String(q.get("question_id", "")))
		_refresh_hud()
		_show_wrong(q, "Not quite, Explorer!")

func _on_time_up() -> void:
	_timer_running = false
	var q: Dictionary = _questions[_index]
	_question_attempts += 1
	_first_try_clean = false
	_hearts = maxi(0, _hearts - 1)
	SaveService.set_session_hearts(_hearts)
	SaveService.mark_timeout(String(q.get("question_id", "")))
	_refresh_hud()
	_show_wrong(q, "Time's up!")

func _show_wrong(q: Dictionary, title: String) -> void:
	var hint := String(q.get("hint", "Read the sentence carefully and try again."))
	var encourage := "You can do it, Explorer! Use the hint and try again."
	var body := "%s\n\nHINT: %s" % [encourage, hint]
	_feedback_button.text = "TRY AGAIN"
	_pending_retry = true
	_pending_next = -1
	_pending_end = false
	_feedback_title.text = title
	_feedback_title.add_theme_color_override("font_color", UIKit.ORANGE)
	_feedback_body.text = body
	_feedback_secondary.text = "LEAVE"
	_show_feedback(true)
	AudioManager.play_wrong()

func _on_correct(q: Dictionary) -> void:
	var elapsed := _time_limit - _time_left
	var result := SaveService.complete_level(q, _first_try_clean, elapsed)
	var awarded := int(result.get("awarded", 0))
	_session_correct += 1
	_refresh_hud()
	_refresh_progress()
	var heading := "Correct!"
	if awarded > 0:
		heading = "Correct!  +%d ★" % awarded
	elif not bool(result.get("first_clear", false)):
		heading = "Correct again!"
	_feedback_title.text = heading
	_feedback_title.add_theme_color_override("font_color", UIKit.JUNGLE)
	var body := String(q.get("explanation", "Great job, Explorer!"))
	if awarded == 0 and not bool(result.get("first_clear", false)):
		body += "\n\nThis challenge was already cleared, so no extra points are awarded."
	elif awarded == 0:
		body += "\n\nPoints are awarded on a first-try answer — your progress is saved!"
	_feedback_body.text = body
	_feedback_secondary.text = "LEAVE"
	var more := _index < _questions.size() - 1
	# Always play through the session in order; Session End shows when the run finishes.
	# (Previously-complete sessions still replay questions but award no extra points.)
	if more:
		_feedback_button.text = "CONTINUE"
		_pending_next = _index + 1
		_pending_end = false
	else:
		_feedback_button.text = "FINISH"
		_pending_next = -1
		_pending_end = true
	_pending_retry = false
	_show_feedback(true)
	AudioManager.play_correct()

func _on_feedback_button() -> void:
	AudioManager.play_click()
	if _pending_retry:
		_show_feedback(false)
		# Refill heart display for continued attempts (PDF-inspired visual; non-blocking).
		if _hearts <= 0:
			_hearts = START_HEARTS
			SaveService.set_session_hearts(_hearts)
			_refresh_hud()
		_time_limit = Content.time_limit(_questions[_index])
		_time_left = _time_limit
		_timer_running = true
		_card.reset_for_retry()
		return
	_show_feedback(false)
	_pending_retry = false
	if _pending_next == -2:
		_finish_session()
		return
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
	_finish_session()

func _show_pass_overlay(next_index: int) -> void:
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.name = "PassOverlay"
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := UIKit.make_dialog_dim(Color(0.03, 0.07, 0.15, 0.78))
	overlay.add_child(dim)
	var center := UIKit.make_dialog_center()
	overlay.add_child(center)
	var panel := UIKit.make_card(UIKit.PINK, UIKit.RADIUS_LG)
	panel.custom_minimum_size = Vector2(minf(820.0, get_viewport_rect().size.x - 120.0), 0)
	center.add_child(panel)
	UIKit.animate_modal_enter(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	box.add_child(UIKit.make_label("PASS THE DEVICE", 24, UIKit.MUTED))
	box.add_child(UIKit.make_display(SaveService.active_player_name().to_upper(), 58, UIKit.NAVY))
	box.add_child(UIKit.make_label("It's your turn, Explorer!", 24, UIKit.INK))
	var go := UIKit.make_wooden_button("I'M READY", 30)
	go.custom_minimum_size = Vector2(320, 88)
	go.pressed.connect(func():
		AudioManager.play_select()
		overlay.queue_free()
		_show_question(next_index))
	box.add_child(go)
	add_child(overlay)


func _show_game_over() -> void:
	if _finished:
		return
	_timer_running = false
	_card.lock()
	_feedback_title.text = "Game Over"
	_feedback_title.add_theme_color_override("font_color", UIKit.RED)
	_feedback_body.text = "You ran out of hearts. Take a breath and try again — your progress is saved!"
	_feedback_button.text = "CONTINUE"
	_feedback_secondary.text = "LEAVE"
	_show_feedback(true)
	SaveService.set_session_hearts(START_HEARTS)
	_hearts = START_HEARTS
	Flow.session_hearts_left = 0
	_pending_next = -2 # sentinel: game over -> finish session
	_pending_end = false
	_pending_retry = false

func _finish_session() -> void:
	if _finished:
		return
	_finished = true
	_timer_running = false
	SaveService.set_session_hearts(maxi(0, _hearts))
	Flow.session_hearts_left = maxi(0, _hearts)
	Flow.session_correct = _session_correct
	Flow.session_points_start = _points_at_start
	var sid := String(_sess.get("id", ""))
	if sid != "":
		SaveService.mark_ending_seen(sid)
	AudioManager.play_complete()
	change_scene("res://scenes/session_end/session_end.tscn")

func _refresh_hud() -> void:
	if _points_chip and _points_chip.get_child_count() > 0:
		(_points_chip.get_child(0) as Label).text = "★ %d" % SaveService.active_points()
		_points_chip.pivot_offset = _points_chip.size * 0.5 if _points_chip.size != Vector2.ZERO else Vector2(60, 20)
		var tw := create_tween()
		tw.tween_property(_points_chip, "scale", Vector2(1.10, 1.10), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_points_chip, "scale", Vector2.ONE, 0.16)
	if _hearts_chip and _hearts_chip.get_child_count() > 0:
		(_hearts_chip.get_child(0) as Label).text = _hearts_text()
	Flow.session_hearts_left = maxi(0, _hearts)

func _refresh_turn() -> void:
	if _turn_chip and _turn_chip.get_child_count() > 0:
		(_turn_chip.get_child(0) as Label).text = "TURN: %s" % SaveService.active_player_name().to_upper()

func _refresh_progress() -> void:
	var done := 0
	# Animate newly-cleared dots: pop the just-cleared dot (i == _index when cleared).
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
		ds.set_border_width_all(0)
		if cleared:
			ds.bg_color = UIKit.JUNGLE
		elif i == _index:
			ds.bg_color = UIKit.YELLOW
		else:
			ds.bg_color = Color(1, 1, 1, 0.30)
		var pad := 6 if i != _index else 8
		ds.content_margin_left = pad
		ds.content_margin_right = pad
		ds.content_margin_top = pad
		ds.content_margin_bottom = pad
		dot.add_theme_stylebox_override("panel", ds)
		_dots.add_child(dot)
	_progress_bar.max_value = maxf(1.0, float(_questions.size()))
	# Smooth fill: tween value instead of snapping (visual only).
	var tw := create_tween()
	tw.tween_property(_progress_bar, "value", float(done), 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_progress_label.text = "%d / %d CLEARED" % [done, _questions.size()]

func _leave() -> void:
	AudioManager.play_close()
	Flow.entry_level = 0
	Flow.session_hearts_left = maxi(0, _hearts)
	Flow.session_correct = _session_correct
	var target := Flow.return_scene if Flow.return_scene != "" else "res://scenes/session_hub/session_hub.tscn"
	Flow.return_scene = ""
	change_scene(target)
