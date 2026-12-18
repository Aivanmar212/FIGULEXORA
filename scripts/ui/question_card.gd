class_name QuestionCard
extends VBoxContainer
## Reusable answer widget for the four DOCX question types:
##   mcq (A/B/C), typed (one answer), typed2 (two compared things),
##   arrange (tap tiles into a sentence).
## Emits `answered(correct)` and never awards anything itself.
## The parent decides about timers, points, retries and save writes.

signal answered(correct: bool)

var q: Dictionary = {}
var _locked := false
var _mcq_buttons: Array[Button] = []
var _field: LineEdit = null
var _bank: HFlowContainer = null
var _tray: HFlowContainer = null
var _ordered: Array = []
var _tiles: Array = []
var _check: Button = null

func configure(question: Dictionary) -> void:
	q = question
	_locked = false
	for child in get_children():
		remove_child(child)
		child.queue_free()
	# Drop references to widgets that were just freed so a later retry can never
	# touch a stale object (this used to crash on the second question).
	_mcq_buttons.clear()
	_field = null
	_bank = null
	_tray = null
	_check = null
	_ordered.clear()
	add_theme_constant_override("separation", 18)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if q.has("prompt"):
		var prompt := UIKit.wrap_label(String(q.get("prompt", "")), 34, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
		prompt.custom_minimum_size = Vector2(0, 0)
		prompt.add_theme_constant_override("line_spacing", 8)
		prompt.add_theme_color_override("font_color", UIKit.NAVY)
		add_child(prompt)
	match String(q.get("type", "")):
		"mcq":
			_build_mcq()
		"typed", "typed2":
			_build_typed()
		"arrange":
			_build_arrange()
		_:
			add_child(UIKit.make_label("Unsupported question type: %s" % String(q.get("type", "")), 24, UIKit.RED))

func lock() -> void:
	_locked = true
	for b in _mcq_buttons:
		b.disabled = true
	if _field:
		_field.editable = false
	if _check:
		_check.disabled = true

## Reset only the interactive state after a wrong answer/timeout.
func reset_for_retry() -> void:
	_locked = false
	for b in _mcq_buttons:
		b.disabled = false
		b.add_theme_stylebox_override("normal", UIKit.style_primary("blue"))
		b.add_theme_stylebox_override("hover", UIKit.style_primary("blue"))
		if b.has_meta("letter_badge"):
			pass
	if _field:
		_field.editable = true
		_field.text = ""
		_field.grab_focus.call_deferred()
	if _check:
		_check.disabled = false
	_rebuild_bank()

func _build_mcq() -> void:
	_mcq_buttons.clear()
	var choices: Array = q.get("choices", [])
	var letters := ["A", "B", "C", "D", "E"]
	var accent_order := [UIKit.SKY, UIKit.JUNGLE, UIKit.PINK, UIKit.ORANGE, UIKit.BLUE]
	for i in range(choices.size()):
		var b := Button.new()
		b.name = "Choice%d" % i
		b.text = "   %s.   %s" % [letters[i] if i < letters.size() else str(i + 1), String(choices[i])]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 120)
		b.add_theme_font_size_override("font_size", UIKit.scaled_font_size(28))
		UIKit.apply_font(b, false)
		var accent: Color = accent_order[i % accent_order.size()]
		b.add_theme_stylebox_override("normal", _choice_style(UIKit.WHITE, UIKit.NAVY, UIKit.INK))
		b.add_theme_stylebox_override("hover", _choice_style(UIKit.WHITE, accent, UIKit.NAVY))
		b.add_theme_stylebox_override("focus", _choice_style(UIKit.WHITE, accent, UIKit.NAVY))
		b.add_theme_stylebox_override("pressed", _choice_style(UIKit.CREAM_SOFT, accent.darkened(0.18), UIKit.NAVY))
		b.add_theme_color_override("font_color", UIKit.INK)
		b.add_theme_color_override("font_hover_color", UIKit.NAVY)
		b.add_theme_color_override("font_pressed_color", UIKit.NAVY)
		b.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.0))
		b.add_theme_constant_override("outline_size", 0)
		b.add_theme_font_size_override("font_size", UIKit.scaled_font_size(28))
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		UIKit.add_press_animation(b)
		UIKit.add_hover_lift(b)
		b.pressed.connect(_on_mcq.bind(i))
		add_child(b)
		_mcq_buttons.append(b)

func _choice_style(bg: Color, border: Color, _text: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(4)
	# Candy depth: thick bottom lip + navy offset shadow.
	box.border_width_bottom = 8
	box.set_corner_radius_all(UIKit.RADIUS_MD + 4)
	box.anti_aliasing = true
	box.content_margin_left = 30
	box.content_margin_right = 26
	box.content_margin_top = 18
	box.content_margin_bottom = 24
	box.shadow_color = Color(0.10, 0.18, 0.32, 0.20)
	box.shadow_size = 14
	box.shadow_offset = Vector2(0, 6)
	return box

func _on_mcq(index: int) -> void:
	if _locked:
		return
	_locked = true
	var correct := Content.check_mcq(q, index)
	# Animated highlight (visual only — logic unchanged).
	if correct:
		var cbtn := _mcq_buttons[index]
		cbtn.pivot_offset = cbtn.size * 0.5 if cbtn.size != Vector2.ZERO else Vector2(200, 50)
		var btw := create_tween()
		btw.tween_property(cbtn, "scale", Vector2(1.04, 1.04), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		btw.tween_property(cbtn, "scale", Vector2.ONE, 0.14)
	else:
		var wbtn := _mcq_buttons[index]
		wbtn.pivot_offset = wbtn.size * 0.5 if wbtn.size != Vector2.ZERO else Vector2(200, 50)
		var stw := create_tween()
		stw.tween_property(wbtn, "rotation", 0.03, 0.06)
		stw.tween_property(wbtn, "rotation", -0.03, 0.06)
		stw.tween_property(wbtn, "rotation", 0.0, 0.06)
	for i in range(_mcq_buttons.size()):
		if i == int(q.get("correct_answer", -1)):
			_mcq_buttons[i].add_theme_stylebox_override("normal", _answer_state_style(UIKit.JUNGLE))
			_mcq_buttons[i].add_theme_stylebox_override("disabled", _answer_state_style(UIKit.JUNGLE))
			_mcq_buttons[i].add_theme_color_override("font_disabled_color", UIKit.WHITE)
		elif i == index:
			_mcq_buttons[i].add_theme_stylebox_override("normal", _answer_state_style(UIKit.RED))
			_mcq_buttons[i].add_theme_stylebox_override("disabled", _answer_state_style(UIKit.RED))
			_mcq_buttons[i].add_theme_color_override("font_disabled_color", UIKit.WHITE)
		else:
			_mcq_buttons[i].add_theme_stylebox_override("disabled", _choice_style(Color("#F1F5FB"), Color("#E1E9F5"), UIKit.MUTED))
			_mcq_buttons[i].add_theme_color_override("font_disabled_color", UIKit.MUTED)
		_mcq_buttons[i].disabled = true
	if correct:
		AudioManager.play_correct()
	else:
		AudioManager.play_wrong()
	answered.emit(correct)

func _answer_state_style(bg: Color) -> StyleBoxFlat:
	var box := _choice_style(bg, bg.darkened(0.16), UIKit.WHITE)
	box.shadow_size = 4
	return box

func _build_typed() -> void:
	var is_two := String(q.get("type", "")) == "typed2"
	var hint := UIKit.make_label(
		"Write both things, e.g. “river and mirror”." if is_two else "Type your answer, then press ENTER.",
		21, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	add_child(hint)
	_field = UIKit.make_input("Type here…", 32)
	_field.name = "TypedAnswer"
	_field.max_length = 120
	_field.text_submitted.connect(func(_t): _submit_typed())
	add_child(_field)
	var submit := UIKit.make_button("SUBMIT ANSWER", "orange", 28)
	submit.name = "SubmitTyped"
	submit.custom_minimum_size = Vector2(320, 108)
	submit.size_flags_horizontal = Control.SIZE_SHRINK_END
	submit.pressed.connect(_submit_typed)
	add_child(submit)
	_field.grab_focus.call_deferred()

func _submit_typed() -> void:
	if _locked or _field == null:
		return
	var text := _field.text.strip_edges()
	if text == "":
		AudioManager.play_wrong()
		return
	_locked = true
	_field.editable = false
	var correct := Content.check_typed(q, text)
	if correct:
		AudioManager.play_correct()
	else:
		AudioManager.play_wrong()
	answered.emit(correct)

func _build_arrange() -> void:
	add_child(UIKit.make_label("Tap the word tiles in the correct order. Tap a tile in the tray to remove it.", 20, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	var tray_panel := PanelContainer.new()
	var tstyle := StyleBoxFlat.new()
	tstyle.bg_color = Color("#EAF2FF")
	tstyle.border_color = Color("#C9DCF7")
	tstyle.set_border_width_all(2)
	tstyle.set_corner_radius_all(UIKit.RADIUS_MD)
	tstyle.content_margin_left = 16
	tstyle.content_margin_right = 16
	tstyle.content_margin_top = 12
	tstyle.content_margin_bottom = 12
	tray_panel.add_theme_stylebox_override("panel", tstyle)
	_tray = HFlowContainer.new()
	_tray.name = "AnswerTray"
	_tray.add_theme_constant_override("h_separation", 10)
	_tray.add_theme_constant_override("v_separation", 10)
	_tray.custom_minimum_size = Vector2(0, 112)
	tray_panel.add_child(_tray)
	add_child(tray_panel)
	var bank_panel := PanelContainer.new()
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = Color("#FFFFFF")
	bstyle.border_color = Color("#DCE6F5")
	bstyle.set_border_width_all(2)
	bstyle.set_corner_radius_all(UIKit.RADIUS_MD)
	bstyle.content_margin_left = 16
	bstyle.content_margin_right = 16
	bstyle.content_margin_top = 12
	bstyle.content_margin_bottom = 12
	bank_panel.add_theme_stylebox_override("panel", bstyle)
	_bank = HFlowContainer.new()
	_bank.name = "WordBank"
	_bank.add_theme_constant_override("h_separation", 10)
	_bank.add_theme_constant_override("v_separation", 10)
	_bank.custom_minimum_size = Vector2(0, 112)
	bank_panel.add_child(_bank)
	add_child(bank_panel)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	add_child(actions)
	var clear := UIKit.make_button("CLEAR", "blue", 24)
	clear.custom_minimum_size = Vector2(200, 104)
	clear.pressed.connect(func():
		AudioManager.play_click()
		_ordered.clear()
		_rebuild_bank())
	actions.add_child(clear)
	_check = UIKit.make_button("CHECK SENTENCE", "orange", 26)
	_check.name = "CheckArrange"
	_check.custom_minimum_size = Vector2(0, 104)
	_check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_check.pressed.connect(_check_arrange)
	actions.add_child(_check)
	_rebuild_bank()

func _rebuild_bank() -> void:
	if _bank == null or _tray == null:
		return
	for child in _bank.get_children():
		child.queue_free()
	for child in _tray.get_children():
		child.queue_free()
	_tiles = Content.display_tiles(q)
	for tile in _tiles:
		var text := String(tile)
		if _ordered.has(text):
			continue
		var b := _tile_button(text)
		b.pressed.connect(func():
			AudioManager.play_click()
			_ordered.append(text)
			_rebuild_bank())
		_bank.add_child(b)
	for i in range(_ordered.size()):
		var text := String(_ordered[i])
		var b := _tile_button(text)
		b.add_theme_stylebox_override("normal", UIKit.style_primary("green"))
		b.add_theme_stylebox_override("hover", UIKit.style_primary("green"))
		b.pressed.connect(func():
			AudioManager.play_click()
			_ordered.remove_at(i)
			_rebuild_bank())
		_tray.add_child(b)

func _tile_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(maxf(110.0, 28.0 + text.length() * 16.0), 88)
	b.add_theme_font_size_override("font_size", UIKit.scaled_font_size(23))
	UIKit.apply_font(b, false)
	b.add_theme_stylebox_override("normal", UIKit.style_primary("gold"))
	b.add_theme_stylebox_override("hover", UIKit.style_primary("gold"))
	return b

func _check_arrange() -> void:
	if _locked:
		return
	if _ordered.size() != _tiles.size():
		AudioManager.play_wrong()
		return
	_locked = true
	var correct := Content.check_arrange(q, _ordered)
	if correct:
		AudioManager.play_correct()
	else:
		AudioManager.play_wrong()
	answered.emit(correct)
