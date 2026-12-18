class_name ExploreScreen
extends FigulexoraScreen
## S29–S32 EXPLORE — six data-driven activities from data/sessions.json:
##   hotspot, hotspot_classify, hotspot_personification, match, passage, sort.
## Completing every item marks the session EXPLORE stage done.

var _sess: Dictionary = {}
var _ex: Dictionary = {}
var _mode := ""
var _items: Array = []
var _content: VBoxContainer
var _progress_chip: PanelContainer
var _selected_id := ""
var _picked_signal := ""
var _picked_type := ""
var _picked_action := ""
var _picked_things: Array = []
var _picked_thing := ""
var _match_left := ""
var _sort_index := 0
var _sort_clue := false
var _done: Dictionary = {}
var _opened: Dictionary = {}
var _classify_done: Dictionary = {}
var _sort_done: Dictionary = {}
var _finished := false

func _ready() -> void:
	super()
	_sess = Flow.session()
	if _sess.is_empty():
		Flow.set_session(1)
		_sess = Flow.session()
	_ex = _sess.get("explore", {})
	_mode = String(_ex.get("mode", "hotspot"))
	_items = _ex.get("items", [])
	if _mode == "match":
		_items = _ex.get("pairs", [])
	var env := String(_sess.get("environment", "jungle"))
	var d := Diorama.new()
	d.kind = env
	add_child(d)
	move_child(d, 0)
	add_scrim(0.58)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_build_shell()
	_refresh()

func _build_shell() -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 26)
	margin.add_theme_constant_override("margin_right", m.right + 26)
	margin.add_theme_constant_override("margin_top", m.top + 8)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 8)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	margin.add_child(column)

	var header := PanelContainer.new()
	var hst := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.82)
	hst.content_margin_left = 14
	hst.content_margin_right = 14
	hst.content_margin_top = 8
	hst.content_margin_bottom = 8
	header.add_theme_stylebox_override("panel", hst)
	column.add_child(header)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	header.add_child(top)
	var back := UIKit.make_medallion("‹", UIKit.NAVY_DEEP, 74.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 48)
	back.pressed.connect(func():
		AudioManager.play_close()
		var target := Flow.return_scene if Flow.return_scene != "" else "res://scenes/session_hub/session_hub.tscn"
		Flow.return_scene = ""
		change_scene(target))
	top.add_child(back)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	titles.add_theme_constant_override("separation", -4)
	top.add_child(titles)
	var title := UIKit.make_display("EXPLORE · SESSION %d" % int(_sess.get("number", 1)), 32, UIKit.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	title.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.14, 0.45))
	title.add_theme_constant_override("outline_size", 6)
	titles.add_child(title)
	titles.add_child(UIKit.make_label(String(_ex.get("title", "")), 18, Color(1, 1, 1, 0.80), HORIZONTAL_ALIGNMENT_LEFT))
	_progress_chip = UIKit.make_stat_chip_dark("0 / 0", UIKit.YELLOW, 20)
	top.add_child(_progress_chip)
	var hint_btn := UIKit.make_medallion("?", UIKit.SKY, 70.0)
	hint_btn.name = "HintButton"
	hint_btn.pressed.connect(func(): AudioManager.play_click(); show_toast(String(_ex.get("hint", "Look closely, Explorer!")), UIKit.SKY, 4.0))
	top.add_child(hint_btn)

	var instruction_panel := PanelContainer.new()
	var ist := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.74)
	ist.content_margin_left = 20
	ist.content_margin_right = 20
	ist.content_margin_top = 8
	ist.content_margin_bottom = 8
	instruction_panel.add_theme_stylebox_override("panel", ist)
	instruction_panel.add_child(UIKit.wrap_label(String(_ex.get("instruction", "")), 20, UIKit.WHITE))
	column.add_child(instruction_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 10)
	scroll.add_child(_content)

func _refresh() -> void:
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	match _mode:
		"match":
			_refresh_match()
		"passage":
			_refresh_passage()
		"sort":
			_refresh_sort()
		"hotspot_classify":
			_refresh_hotspot(true)
		"hotspot_personification":
			_refresh_personification()
		_:
			_refresh_hotspot(false)
	_update_progress()
	_fix_choice_contrast.call_deferred()

## Direct-styled option buttons don't inherit a font colour. Pick ink or cream
## from the actual face luminance so every choice stays readable in every state.
func _fix_choice_contrast() -> void:
	if not is_instance_valid(_content):
		return
	for node in _content.find_children("*", "Button", true, false):
		var b := node as Button
		if b == null:
			continue
		var st := b.get_theme_stylebox("normal") as StyleBoxFlat
		if st == null or st.bg_color.a < 0.3:
			continue
		var col := UIKit.INK if st.bg_color.get_luminance() > 0.55 else UIKit.WHITE
		b.add_theme_color_override("font_color", col)
		b.add_theme_color_override("font_hover_color", col)
		b.add_theme_color_override("font_pressed_color", col)
		b.add_theme_color_override("font_focus_color", col)
		b.add_theme_color_override("font_disabled_color", col)

func _update_progress() -> void:
	var done := _done_count()
	var total := _total_count()
	if _progress_chip:
		_progress_chip.get_child(0).text = "%d / %d" % [done, total]

func _done_count() -> int:
	match _mode:
		"match":
			var n := 0
			for p in _items:
				if _done.has(String(p.get("statement", ""))):
					n += 1
			return n
		"passage":
			var e: Array = _ex.get("expressions", [])
			var c: Array = _ex.get("classify", [])
			return _opened.size() + _classify_done.size()
		"sort":
			return _sort_done.size()
		_:
			var n := 0
			for item in _items:
				if _done.has(String(item.get("id", ""))):
					n += 1
			return n

func _total_count() -> int:
	match _mode:
		"match":
			return _items.size()
		"passage":
			return _ex.get("expressions", []).size() + _ex.get("classify", []).size()
		"sort":
			return _items.size()
		_:
			return _items.size()

func _maybe_complete() -> void:
	if _finished or _done_count() < _total_count() or _total_count() == 0:
		return
	_finished = true
	AudioManager.play_complete()
	# Unified dialog recipe: STOP dim + cream panel + entrance pop.
	var dim := UIKit.make_dialog_dim(Color(0, 0, 0, 0.60))
	dim.name = "ExploreCompleteDim"
	add_child(dim)
	var center := UIKit.make_dialog_center()
	add_child(center)
	var panel := UIKit.make_dialog_panel(minf(840.0, get_viewport_rect().size.x - 120.0), UIKit.RADIUS_LG)
	panel.name = "ExploreComplete"
	center.add_child(panel)
	UIKit.animate_modal_enter(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	box.add_child(UIKit.make_label("EXPLORATION COMPLETE!", 38, UIKit.JUNGLE))
	box.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))
	box.add_child(UIKit.wrap_label("You found every figure of speech in this scene. The survivors are one step closer to home.", 23, UIKit.INK))
	var finish := UIKit.make_button("BACK TO SESSION HUB", "green", 26)
	finish.name = "FinishExploreButton"
	finish.custom_minimum_size = Vector2(420, 108)
	finish.pressed.connect(func():
		AudioManager.play_select()
		SaveService.mark_explored(String(_sess.get("id", "")))
		change_scene("res://scenes/session_hub/session_hub.tscn"))
	box.add_child(finish)

## ---------------------------------------------------------------- hotspot
func _refresh_hotspot(classify: bool) -> void:
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 18)
	_content.add_child(cols)

	var left := UIKit.make_game_card(UIKit.SKY, UIKit.RADIUS_LG)
	left.custom_minimum_size = Vector2(320, 0)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.95
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	left.add_child(grid)
	for item in _items:
		var id := String(item.get("id", ""))
		var done := _done.has(id)
		var b := Button.new()
		b.text = ("★ " if done else "• ") + String(item.get("label", id))
		b.name = "Item_" + id
		b.custom_minimum_size = Vector2(270, 108)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 26)
		UIKit.apply_font(b, true)
		b.add_theme_stylebox_override("normal", UIKit.style_primary("green" if done else ("blue" if id == _selected_id else "gold")))
		b.add_theme_stylebox_override("hover", UIKit.style_primary("green" if done else "blue"))
		b.add_theme_stylebox_override("pressed", UIKit.style_primary("blue"))
		b.pressed.connect(func():
			AudioManager.play_click()
			_selected_id = id
			_picked_signal = ""
			_picked_type = ""
			_picked_things.clear()
			_refresh())
		grid.add_child(b)
	cols.add_child(left)

	var right := UIKit.make_game_card(UIKit.YELLOW, UIKit.RADIUS_LG)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.1
	var box := VBoxContainer.new(); right.add_child(box)
	box.add_theme_constant_override("separation", 12)
	cols.add_child(right)
	var item := _selected_item()
	if item.is_empty():
		box.add_child(UIKit.make_label("Tap an object to begin.", 30, UIKit.NAVY))
		box.add_child(UIKit.wrap_label("Each object hides a figure of speech. Find the clue words and the two things being compared.", 22, UIKit.INK))
		return
	box.add_child(UIKit.make_chip(String(item.get("label", "")).to_upper(), UIKit.ORANGE, 20))
	box.add_child(UIKit.wrap_label("“%s”" % String(item.get("sentence", "")), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
	if classify:
		box.add_child(UIKit.make_label("STEP 1 — Is it a simile or a metaphor?", 22, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
		var type_row := HBoxContainer.new()
		type_row.add_theme_constant_override("separation", 12)
		for option in ["simile", "metaphor"]:
			var tb := Button.new()
			tb.text = option.to_upper()
			tb.custom_minimum_size = Vector2(180, 104)
			tb.add_theme_font_size_override("font_size", 24)
			UIKit.apply_font(tb, true)
			tb.add_theme_stylebox_override("normal", UIKit.style_primary("green" if _picked_type == option else "blue"))
			tb.pressed.connect(func():
				AudioManager.play_select()
				_picked_type = option
				_refresh())
			type_row.add_child(tb)
		box.add_child(type_row)
	else:
		box.add_child(UIKit.make_label("STEP 1 — Which signal word joins the comparison?", 22, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
		var sig_row := HBoxContainer.new()
		sig_row.add_theme_constant_override("separation", 12)
		for option in ["like", "as"]:
			var sb := Button.new()
			sb.text = option.to_upper()
			sb.custom_minimum_size = Vector2(150, 104)
			sb.add_theme_font_size_override("font_size", 26)
			UIKit.apply_font(sb, true)
			sb.add_theme_stylebox_override("normal", UIKit.style_primary("green" if _picked_signal == option else "blue"))
			sb.pressed.connect(func():
				AudioManager.play_select()
				_picked_signal = option
				_refresh())
			sig_row.add_child(sb)
		box.add_child(sig_row)
	box.add_child(UIKit.make_label("STEP 2 — Tap the two things being compared.", 22, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
	var chip_row := HBoxContainer.new()
	chip_row.add_theme_constant_override("separation", 12)
	for chip_text in item.get("chips", []):
		var ctext := String(chip_text)
		var cb := Button.new()
		cb.text = ctext
		cb.custom_minimum_size = Vector2(170, 104)
		cb.add_theme_font_size_override("font_size", 22)
		UIKit.apply_font(cb, false)
		cb.add_theme_stylebox_override("normal", UIKit.style_primary("green" if _picked_things.has(ctext) else "gold"))
		cb.pressed.connect(func():
			AudioManager.play_select()
			if _picked_things.has(ctext):
				_picked_things.erase(ctext)
			elif _picked_things.size() < 2:
				_picked_things.append(ctext)
			_refresh())
		chip_row.add_child(cb)
	box.add_child(chip_row)
	var check := UIKit.make_button("CHECK", "orange", 26)
	check.name = "CheckHotspot"
	check.custom_minimum_size = Vector2(260, 104)
	check.pressed.connect(func(): _check_hotspot(classify))
	box.add_child(check)

func _check_hotspot(classify: bool) -> void:
	var item := _selected_item()
	if item.is_empty():
		return
	var id := String(item.get("id", ""))
	var signal_ok := classify or _picked_signal == String(item.get("signal", ""))
	var type_ok := true
	if classify:
		type_ok = _picked_type == String(item.get("type", ""))
	var wanted: Array = item.get("things", [])
	var picked_ok := _picked_things.size() == 2
	if picked_ok:
		for thing in wanted:
			var found := false
			for picked in _picked_things:
				if Content.normalize(String(picked)) == Content.normalize(String(thing)):
					found = true
			if not found:
				picked_ok = false
	if signal_ok and type_ok and picked_ok:
		AudioManager.play_correct()
		_done[id] = true
		show_toast("Correct! %s" % String(item.get("sentence", "")), UIKit.JUNGLE, 2.6)
		_selected_id = ""
		_picked_things.clear()
		_refresh()
		_maybe_complete()
	else:
		AudioManager.play_wrong()
		show_toast("Not quite. Re-read the sentence and look for the clue words.", UIKit.ORANGE)
		_picked_things.clear()
		_refresh()

## ---------------------------------------------------- personification
func _refresh_personification() -> void:
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 18)
	_content.add_child(cols)
	var left := UIKit.make_game_card(UIKit.SKY, UIKit.RADIUS_LG)
	left.custom_minimum_size = Vector2(320, 0)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.95
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	left.add_child(grid)
	for item in _items:
		var id := String(item.get("id", ""))
		var done := _done.has(id)
		var b := Button.new()
		b.text = ("★ " if done else "• ") + String(item.get("label", id))
		b.custom_minimum_size = Vector2(270, 108)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 26)
		UIKit.apply_font(b, true)
		b.add_theme_stylebox_override("normal", UIKit.style_primary("green" if done else ("blue" if id == _selected_id else "gold")))
		b.add_theme_stylebox_override("pressed", UIKit.style_primary("blue"))
		b.pressed.connect(func():
			AudioManager.play_click()
			_selected_id = id
			_picked_action = ""
			_picked_thing = ""
			_refresh())
		grid.add_child(b)
	cols.add_child(left)

	var right := UIKit.make_game_card(UIKit.YELLOW, UIKit.RADIUS_LG)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.1
	var box := VBoxContainer.new(); right.add_child(box)
	box.add_theme_constant_override("separation", 12)
	cols.add_child(right)
	var item := _selected_item()
	if item.is_empty():
		box.add_child(UIKit.make_label("Tap a repair-yard object.", 30, UIKit.NAVY))
		box.add_child(UIKit.wrap_label("Find the human action hidden in its sentence, then tap the non-human thing that performs it.", 22, UIKit.INK))
		return
	box.add_child(UIKit.make_chip(String(item.get("label", "")).to_upper(), UIKit.ORANGE, 20))
	box.add_child(UIKit.wrap_label("“%s”" % String(item.get("sentence", "")), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
	box.add_child(UIKit.make_label("STEP 1 — Tap the human action.", 22, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	for option in item.get("options", []):
		var otext := String(option)
		var ob := Button.new()
		ob.text = otext
		ob.custom_minimum_size = Vector2(180, 104)
		ob.add_theme_font_size_override("font_size", 22)
		UIKit.apply_font(ob, false)
		ob.add_theme_stylebox_override("normal", UIKit.style_primary("green" if _picked_action == otext else "blue"))
		ob.pressed.connect(func():
			AudioManager.play_select()
			_picked_action = otext
			_refresh())
		actions.add_child(ob)
	box.add_child(actions)
	box.add_child(UIKit.make_label("STEP 2 — Tap the non-human thing that is given the action.", 22, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
	var things := HBoxContainer.new()
	things.add_theme_constant_override("separation", 12)
	for candidate in _thing_candidates(item):
		var ctext := String(candidate)
		var cb := Button.new()
		cb.text = ctext
		cb.custom_minimum_size = Vector2(190, 104)
		cb.add_theme_font_size_override("font_size", 22)
		UIKit.apply_font(cb, false)
		cb.add_theme_stylebox_override("normal", UIKit.style_primary("green" if _picked_thing == ctext else "gold"))
		cb.pressed.connect(func():
			AudioManager.play_select()
			_picked_thing = ctext
			_refresh())
		things.add_child(cb)
	box.add_child(things)
	var check := UIKit.make_button("CHECK", "orange", 26)
	check.custom_minimum_size = Vector2(260, 104)
	check.pressed.connect(_check_personification)
	box.add_child(check)

func _thing_candidates(item: Dictionary) -> Array:
	var out: Array = [String(item.get("thing", ""))]
	for other in _items:
		if out.size() >= 3:
			break
		var cand := String(other.get("thing", other.get("label", "")))
		if cand != "" and not out.has(cand):
			out.append(cand)
	while out.size() < 3:
		out.append("toolbox")
	return out

func _check_personification() -> void:
	var item := _selected_item()
	if item.is_empty():
		return
	var id := String(item.get("id", ""))
	var action_ok := Content.normalize(_picked_action) == Content.normalize(String(item.get("action", "")))
	var thing_ok := Content.normalize(_picked_thing) == Content.normalize(String(item.get("thing", "")))
	if action_ok and thing_ok:
		AudioManager.play_correct()
		_done[id] = true
		show_toast("Correct! “%s” gives a human action to %s." % [String(item.get("sentence", "")), String(item.get("thing", ""))], UIKit.JUNGLE, 2.8)
		_selected_id = ""
		_refresh()
		_maybe_complete()
	else:
		AudioManager.play_wrong()
		show_toast("Try again — the action must be something a person can do.", UIKit.ORANGE)
		_refresh()

## ---------------------------------------------------------------- match
func _refresh_match() -> void:
	var instruction := UIKit.make_label("Tap a sentence, then tap its meaning.", 22, Color("#FFF3D6"))
	_content.add_child(instruction)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 26)
	_content.add_child(cols)
	var left := UIKit.make_game_card(UIKit.SKY, UIKit.RADIUS_LG)
	left.custom_minimum_size = Vector2(320, 0)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lbox := VBoxContainer.new(); left.add_child(lbox)
	lbox.add_theme_constant_override("separation", 10)
	lbox.add_child(UIKit.make_label("SENTENCE", 22, UIKit.WOOD_MID))
	cols.add_child(left)
	var right := UIKit.make_game_card(UIKit.YELLOW, UIKit.RADIUS_LG)
	right.custom_minimum_size = Vector2(320, 0)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rbox := VBoxContainer.new(); right.add_child(rbox)
	rbox.add_theme_constant_override("separation", 8)
	rbox.add_child(UIKit.make_label("MEANING", 22, UIKit.WOOD_MID))
	cols.add_child(right)
	var meanings: Array = []
	for pair in _items:
		meanings.append(String(pair.get("meaning", "")))
	var shuffled := _shuffle_stable(meanings, "match")
	for pair in _items:
		var statement := String(pair.get("statement", ""))
		var done := _done.has(statement)
		var sb := Button.new()
		sb.text = statement
		sb.custom_minimum_size = Vector2(0, 104)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		sb.add_theme_font_size_override("font_size", 23)
		UIKit.apply_font(sb, false)
		sb.add_theme_stylebox_override("normal", UIKit.style_primary("green" if done else ("blue" if _match_left == statement else "gold")))
		sb.disabled = done
		sb.pressed.connect(func():
			AudioManager.play_click()
			_match_left = statement
			_refresh())
		lbox.add_child(sb)
	for meaning in shuffled:
		var mtext := String(meaning)
		var owner := _statement_for_meaning(mtext)
		var done := _done.has(owner)
		var mb := Button.new()
		mb.text = mtext
		mb.custom_minimum_size = Vector2(0, 104)
		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		mb.add_theme_font_size_override("font_size", 23)
		UIKit.apply_font(mb, false)
		mb.add_theme_stylebox_override("normal", UIKit.style_primary("green" if done else "blue"))
		mb.disabled = done
		mb.pressed.connect(func(): _on_match_pick(mtext))
		rbox.add_child(mb)

func _on_match_pick(meaning: String) -> void:
	if _match_left == "":
		show_toast("Pick a sentence first, then its meaning.", UIKit.SKY)
		return
	var owner := _statement_for_meaning(meaning)
	if owner == _match_left:
		AudioManager.play_correct()
		_done[owner] = true
		_match_left = ""
		_refresh()
		_maybe_complete()
	else:
		AudioManager.play_wrong()
		show_toast("Not that one — read the sentence again.", UIKit.ORANGE)
		_match_left = ""
		_refresh()

func _statement_for_meaning(meaning: String) -> String:
	for pair in _items:
		if String(pair.get("meaning", "")) == meaning:
			return String(pair.get("statement", ""))
	return ""

## ---------------------------------------------------------------- passage
func _refresh_passage() -> void:
	var panel := UIKit.make_parchment()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var passage := String(_ex.get("passage", ""))
	var expressions: Array = _ex.get("expressions", [])
	var colored := passage
	for expr in expressions:
		var text := String(expr.get("text", ""))
		if text != "":
			colored = colored.replace(text, "[b][color=#C46A00]%s[/color][/b]" % text)
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.text = colored
	rt.fit_content = true
	rt.custom_minimum_size = Vector2(0, 190)
	rt.add_theme_font_override("normal_font", UIKit.body_font())
	rt.add_theme_font_override("bold_font", UIKit.body_font())
	rt.add_theme_font_size_override("normal_font_size", 28)
	rt.add_theme_font_size_override("bold_font_size", 28)
	rt.add_theme_color_override("default_color", UIKit.INK)
	box.add_child(rt)
	box.add_child(UIKit.make_label("Tap each highlighted expression to open its three-step analysis.", 20, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	for i in range(expressions.size()):
		var expr: Dictionary = expressions[i]
		var text := String(expr.get("text", ""))
		var opened := _opened.has(text)
		var b := Button.new()
		b.text = ("✓ " if opened else "") + text
		b.custom_minimum_size = Vector2(0, 104)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 22)
		UIKit.apply_font(b, false)
		b.add_theme_stylebox_override("normal", UIKit.style_primary("green" if opened else "gold"))
		b.pressed.connect(func(): _open_expression(expr))
		row.add_child(b)
	_content.add_child(panel)

	var classify: Array = _ex.get("classify", [])
	if not classify.is_empty():
		var cpanel := UIKit.make_parchment()
		var cbox := VBoxContainer.new()
		cbox.add_theme_constant_override("separation", 8)
		cpanel.add_child(cbox)
		cbox.add_child(UIKit.make_label("CLASSIFY IT — figure of speech or literal statement?", 24, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
		for i in range(classify.size()):
			var entry: Dictionary = classify[i]
			var key := "c%d" % i
			var row2 := HBoxContainer.new()
			row2.add_theme_constant_override("separation", 10)
			var sentence := UIKit.wrap_label("“%s”" % String(entry.get("sentence", "")), 23, UIKit.INK)
			sentence.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row2.add_child(sentence)
			if _classify_done.has(key):
				row2.add_child(UIKit.make_pill("CLASSIFIED", "collected"))
			else:
				var figure_label := Content.figure_title(String(_sess.get("figure", "")))
				for option in [figure_label, "LITERAL"]:
					var ob := Button.new()
					ob.text = option
					ob.custom_minimum_size = Vector2(180, 104)
					ob.add_theme_font_size_override("font_size", 22)
					UIKit.apply_font(ob, true)
					ob.add_theme_stylebox_override("normal", UIKit.style_primary("blue"))
					ob.pressed.connect(func(): _check_classify(key, entry, option))
					row2.add_child(ob)
			cbox.add_child(row2)
		_content.add_child(cpanel)
	_update_progress()
	_maybe_complete()

func _open_expression(expr: Dictionary) -> void:
	AudioManager.play_click()
	var text := String(expr.get("text", ""))
	_opened[text] = true
	var overlay := Control.new()
	overlay.name = "ExpressionPanel"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(UIKit.make_dialog_dim(Color(0, 0, 0, 0.60)))
	var center := UIKit.make_dialog_center()
	overlay.add_child(center)
	var panel := UIKit.make_dialog_panel(minf(880.0, get_viewport_rect().size.x - 120.0), UIKit.RADIUS_LG)
	center.add_child(panel)
	UIKit.animate_modal_enter(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UIKit.make_label("THREE-STEP ANALYSIS", 30, UIKit.NAVY))
	box.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))
	box.add_child(UIKit.wrap_label("“%s”" % text, 30, UIKit.INK))
	box.add_child(UIKit.make_label("THINGS COMPARED", 19, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	box.add_child(UIKit.wrap_label(String(expr.get("things", "")), 23, UIKit.INK))
	box.add_child(UIKit.make_label("SHARED QUALITY", 19, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	box.add_child(UIKit.wrap_label(String(expr.get("quality", "")), 23, UIKit.INK))
	box.add_child(UIKit.make_label("WHAT IT MEANS", 19, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	box.add_child(UIKit.wrap_label(String(expr.get("meaning", "")), 23, UIKit.INK))
	var close := UIKit.make_button("GOT IT!", "green", 26)
	close.custom_minimum_size = Vector2(300, 104)
	close.pressed.connect(func(): AudioManager.play_close(); overlay.queue_free(); _refresh())
	box.add_child(close)
	add_child(overlay)

func _check_classify(key: String, entry: Dictionary, option: String) -> void:
	var figure := String(_sess.get("figure", "simile"))
	var truth := false
	match figure:
		"simile":
			truth = bool(entry.get("is_simile", false))
		"metaphor":
			truth = bool(entry.get("is_metaphor", false))
		"personification":
			truth = bool(entry.get("is_personification", false))
	var wants_figure := option != "LITERAL"
	if wants_figure == truth:
		AudioManager.play_correct()
		_classify_done[key] = true
		show_toast(String(entry.get("explanation", "Correct!")), UIKit.JUNGLE, 3.0)
	else:
		AudioManager.play_wrong()
		show_toast("Look again: is something being compared or given human qualities?", UIKit.ORANGE)
	_refresh()

## ---------------------------------------------------------------- sort
func _refresh_sort() -> void:
	if _sort_index >= _items.size():
		return
	var item: Dictionary = _items[_sort_index]
	var panel := UIKit.make_parchment()
	panel.custom_minimum_size = Vector2(0, 360)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	box.add_child(UIKit.make_chip("MAP PIECE %d OF %d" % [_sort_index + 1, _items.size()], UIKit.GOLD, 20))
	box.add_child(UIKit.wrap_label("“%s”" % String(item.get("sentence", "")), 40, UIKit.INK))
	if not _sort_clue:
		box.add_child(UIKit.make_label("Which figure of speech is it?", 24, UIKit.WOOD_MID))
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 14)
		for figure in ["simile", "metaphor", "personification"]:
			var b := Button.new()
			b.text = Content.figure_title(figure)
			b.custom_minimum_size = Vector2(280, 104)
			b.add_theme_font_size_override("font_size", 24)
			UIKit.apply_font(b, true)
			var accent := Content.figure_color(figure)
			var sb := StyleBoxFlat.new()
			sb.bg_color = accent
			sb.border_color = UIKit.WOOD_DARK
			sb.set_border_width_all(4)
			sb.set_corner_radius_all(16)
			b.add_theme_stylebox_override("normal", sb)
			b.add_theme_stylebox_override("hover", sb)
			b.pressed.connect(func(): _check_sort_figure(figure))
			row.add_child(b)
		box.add_child(row)
	else:
		box.add_child(UIKit.make_label("Correct! Now tap the clue that helped you.", 24, UIKit.JUNGLE))
		var row2 := HBoxContainer.new()
		row2.alignment = BoxContainer.ALIGNMENT_CENTER
		row2.add_theme_constant_override("separation", 14)
		for clue in ["like/as", "is", "human action"]:
			var cb := Button.new()
			cb.text = clue
			cb.custom_minimum_size = Vector2(240, 104)
			cb.add_theme_font_size_override("font_size", 22)
			UIKit.apply_font(cb, true)
			cb.add_theme_stylebox_override("normal", UIKit.style_primary("gold"))
			cb.add_theme_stylebox_override("hover", UIKit.style_primary("gold"))
			cb.pressed.connect(func(): _check_sort_clue(clue))
			row2.add_child(cb)
		box.add_child(row2)
	_content.add_child(panel)

func _check_sort_figure(figure: String) -> void:
	var item: Dictionary = _items[_sort_index]
	if figure == String(item.get("type", "")):
		AudioManager.play_correct()
		_sort_clue = true
		_refresh()
	else:
		AudioManager.play_wrong()
		show_toast("Not quite — check the clue words and the human actions.", UIKit.ORANGE)

func _check_sort_clue(clue: String) -> void:
	var item: Dictionary = _items[_sort_index]
	if Content.normalize(clue) == Content.normalize(String(item.get("clue", ""))):
		AudioManager.play_correct()
		_sort_done[_sort_index] = true
		_sort_index += 1
		_sort_clue = false
		_refresh()
		_maybe_complete()
	else:
		AudioManager.play_wrong()
		show_toast("That clue belongs to another figure. Try one more time.", UIKit.ORANGE)

## ---------------------------------------------------------------- utils
func _selected_item() -> Dictionary:
	for item in _items:
		if String(item.get("id", "")) == _selected_id:
			return item
	return {}

func _shuffle_stable(values: Array, salt: String) -> Array:
	var seed_value := 17
	for i in range(salt.length()):
		seed_value = (seed_value * 31 + salt.unicode_at(i)) & 0x7fffffff
	var out := values.duplicate()
	for i in range(out.size() - 1, 0, -1):
		seed_value = (seed_value * 1103515245 + 12345) & 0x7fffffff
		var j := seed_value % (i + 1)
		var tmp = out[i]
		out[i] = out[j]
		out[j] = tmp
	return out
