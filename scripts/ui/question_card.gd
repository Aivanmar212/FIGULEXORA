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
	add_theme_constant_override("separation", 12)
	if q.has("prompt"):
		var prompt := UIKit.wrap_label(String(q.get("prompt", "")), 32, UIKit.INK)
		prompt.custom_minimum_size = Vector2(0, 0)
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
	for i in range(choices.size()):
		var b := Button.new()
		b.name = "Choice%d" % i
		b.text = "%s   %s" % [letters[i] if i < letters.size() else str(i + 1), String(choices[i])]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 82)
		b.add_theme_font_size_override("font_size", 26)
		UIKit.apply_font(b, false)
		b.add_theme_stylebox_override("normal", UIKit.style_primary("blue"))
		b.add_theme_stylebox_override("hover", UIKit.style_primary("blue"))
		b.pressed.connect(_on_mcq.bind(i))
		add_child(b)
		_mcq_buttons.append(b)

func _on_mcq(index: int) -> void:
	if _locked:
		return
	_locked = true
	var correct := Content.check_mcq(q, index)
	for i in range(_mcq_buttons.size()):
		if i == int(q.get("correct_answer", -1)):
			_mcq_buttons[i].add_theme_stylebox_override("normal", UIKit.style_primary("green"))
		elif i == index:
			_mcq_buttons[i].add_theme_stylebox_override("normal", UIKit.style_primary("red"))
		_mcq_buttons[i].disabled = true
	if correct:
		AudioManager.play_correct()
	else:
		AudioManager.play_wrong()
	answered.emit(correct)

func _build_typed() -> void:
	var is_two := String(q.get("type", "")) == "typed2"
	var hint := UIKit.make_label(
		"Write both things, e.g. “river and mirror”." if is_two else "Type your answer, then press ENTER.",
		21, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT)
	add_child(hint)
	_field = LineEdit.new()
	_field.name = "TypedAnswer"
	_field.placeholder_text = "Type here…"
	_field.max_length = 120
	_field.add_theme_font_size_override("font_size", 30)
	_field.add_theme_color_override("font_color", UIKit.INK)
	_field.add_theme_color_override("font_placeholder_color", UIKit.PARCHMENT_EDGE)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FFFDF2")
	style.border_color = UIKit.WOOD_DARK
	style.set_border_width_all(4)
	style.set_corner_radius_all(12)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	_field.add_theme_stylebox_override("normal", style)
	var focus := style.duplicate() as StyleBoxFlat
	focus.border_color = UIKit.GOLD
	_field.add_theme_stylebox_override("focus", focus)
	_field.custom_minimum_size = Vector2(0, 78)
	_field.text_submitted.connect(func(_t): _submit_typed())
	add_child(_field)
	var submit := UIKit.make_button("SUBMIT ANSWER", "orange", 26)
	submit.name = "SubmitTyped"
	submit.custom_minimum_size = Vector2(0, 72)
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
	add_child(UIKit.make_label("Tap the word tiles in the correct order. Tap a tile in the tray to remove it.", 20, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
	var tray_panel := PanelContainer.new()
	var tstyle := StyleBoxFlat.new()
	tstyle.bg_color = Color("#E8D5A3")
	tstyle.border_color = UIKit.WOOD_MID
	tstyle.set_border_width_all(3)
	tstyle.set_corner_radius_all(12)
	tstyle.content_margin_left = 14
	tstyle.content_margin_right = 14
	tstyle.content_margin_top = 10
	tstyle.content_margin_bottom = 10
	tray_panel.add_theme_stylebox_override("panel", tstyle)
	_tray = HFlowContainer.new()
	_tray.name = "AnswerTray"
	_tray.add_theme_constant_override("h_separation", 8)
	_tray.add_theme_constant_override("v_separation", 8)
	_tray.custom_minimum_size = Vector2(0, 86)
	tray_panel.add_child(_tray)
	add_child(tray_panel)
	var bank_panel := PanelContainer.new()
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = Color("#FFF6DC")
	bstyle.border_color = UIKit.PARCHMENT_EDGE
	bstyle.set_border_width_all(3)
	bstyle.set_corner_radius_all(12)
	bstyle.content_margin_left = 14
	bstyle.content_margin_right = 14
	bstyle.content_margin_top = 10
	bstyle.content_margin_bottom = 10
	bank_panel.add_theme_stylebox_override("panel", bstyle)
	_bank = HFlowContainer.new()
	_bank.name = "WordBank"
	_bank.add_theme_constant_override("h_separation", 8)
	_bank.add_theme_constant_override("v_separation", 8)
	_bank.custom_minimum_size = Vector2(0, 86)
	bank_panel.add_child(_bank)
	add_child(bank_panel)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	add_child(actions)
	var clear := UIKit.make_button("CLEAR", "blue", 24)
	clear.custom_minimum_size = Vector2(180, 68)
	clear.pressed.connect(func():
		AudioManager.play_click()
		_ordered.clear()
		_rebuild_bank())
	actions.add_child(clear)
	_check = UIKit.make_button("CHECK SENTENCE", "orange", 26)
	_check.name = "CheckArrange"
	_check.custom_minimum_size = Vector2(0, 68)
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
		b.pressed.connect(func():
			AudioManager.play_click()
			_ordered.remove_at(i)
			_rebuild_bank())
		_tray.add_child(b)

func _tile_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(maxf(90.0, 20.0 + text.length() * 13.0), 58)
	b.add_theme_font_size_override("font_size", 22)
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
