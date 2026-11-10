class_name MissionMapScreen
extends FigulexoraScreen
## S18/S20/S22 MISSION MAP — 10 numbered nodes per session band.
## The client shows three 10-level bands per figure; tabs switch bands and
## unlock in order. Node tap opens that band's Session Hub.

const NODE_LAYOUT := {
	"jungle": [
		Vector2(0.155, 0.835), Vector2(0.225, 0.755), Vector2(0.295, 0.800),
		Vector2(0.365, 0.700), Vector2(0.435, 0.735), Vector2(0.500, 0.620),
		Vector2(0.560, 0.655), Vector2(0.615, 0.540), Vector2(0.660, 0.450),
		Vector2(0.630, 0.320),
	],
	"river": [
		Vector2(0.135, 0.575), Vector2(0.235, 0.505), Vector2(0.335, 0.590),
		Vector2(0.435, 0.520), Vector2(0.535, 0.605), Vector2(0.635, 0.525),
		Vector2(0.735, 0.600), Vector2(0.835, 0.520), Vector2(0.300, 0.675),
		Vector2(0.700, 0.690),
	],
	"repair": [
		Vector2(0.130, 0.850), Vector2(0.220, 0.780), Vector2(0.310, 0.865),
		Vector2(0.400, 0.790), Vector2(0.490, 0.870), Vector2(0.580, 0.795),
		Vector2(0.670, 0.865), Vector2(0.760, 0.790), Vector2(0.845, 0.855),
		Vector2(0.905, 0.755),
	],
}

var _figure := "simile"
var _sessions: Array = []
var _band := 0
var _stage: Control
var _nodes_layer: Control
var _tabs: HBoxContainer
var _info: Label
var _band_chip: PanelContainer

func _ready() -> void:
	super()
	_figure = Flow.figure
	if _figure == "mastery":
		_figure = "personification"
	var env := Content.figure_environment(_figure)
	var bg_v2 := "res://assets/art/backgrounds/bg_map_%s_v2.svg" % env
	if ResourceLoader.exists(bg_v2):
		add_backdrop(bg_v2)
	else:
		add_backdrop("res://assets/art/backgrounds/bg_map_%s.svg" % env)
	var grade := UIKit.make_sky_gradient(Color(0.02, 0.10, 0.16, 0.55), Color(0.02, 0.10, 0.16, 0.10))
	add_child(grade)
	move_child(grade, 1)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_sessions = Content.sessions_for_figure(_figure)
	# open on the first unfinished session
	_band = 0
	for i in range(_sessions.size()):
		if not SaveService.session_complete(_sessions[i]):
			_band = i
			break
	_build_top()
	_build_stage()
	_build_tabs()
	_build_footer()
	_refresh()

func _build_top() -> void:
	var m := safe_margins()
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = m.left + 18
	bar.offset_right = -m.right - 18
	bar.offset_top = m.top + 12
	bar.offset_bottom = m.top + 118
	var style := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.80)
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.border_color = Color(1, 1, 1, 0.16)
	bar.add_theme_stylebox_override("panel", style)
	add_child(bar)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 16)
	bar.add_child(top_row)

	var back := UIKit.make_medallion("‹", UIKit.NAVY_DEEP, 78.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 50)
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	top_row.add_child(back)

	var title := ""
	match _figure:
		"simile": title = "JUNGLE MISSION"
		"metaphor": title = "RIVER HUNT"
		"personification": title = "REPAIR MISSION"
	title = title if title != "" else Content.figure_title(_figure).to_upper() + " MISSION"
	var title_col := VBoxContainer.new()
	title_col.alignment = BoxContainer.ALIGNMENT_CENTER
	title_col.add_theme_constant_override("separation", -2)
	top_row.add_child(title_col)
	title_col.add_child(UIKit.make_display(title, 32, UIKit.WHITE, HORIZONTAL_ALIGNMENT_LEFT))
	title_col.add_child(UIKit.make_label("%s · %s" % [Content.figure_title(_figure).to_upper(), Content.figure_area(_figure)], 20, UIKit.YELLOW, HORIZONTAL_ALIGNMENT_LEFT))
	top_row.add_child(UIKit.make_spacer_h())

	var done := Progress.mission_complete(_figure)
	var chip_text := "MISSION COMPLETE" if done else "%d / %d CLEARED" % [Progress.cleared(_figure), Progress.total(_figure)]
	_band_chip = UIKit.make_chip(chip_text, UIKit.JUNGLE if done else UIKit.SKY, 20)
	top_row.add_child(_band_chip)
	top_row.add_child(UIKit.make_stat_chip_dark("★ %d" % SaveService.active_points(), UIKit.YELLOW, 20))

func _build_stage() -> void:
	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	move_child(_stage, 2)
	_nodes_layer = Control.new()
	_nodes_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_nodes_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_nodes_layer)

func _build_tabs() -> void:
	var bar := PanelContainer.new()
	var style := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.80)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	style.border_color = Color(1, 1, 1, 0.16)
	bar.add_theme_stylebox_override("panel", style)
	bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	bar.offset_left = -650
	bar.offset_right = 650
	bar.offset_top = 130
	bar.offset_bottom = 214
	add_child(bar)
	_tabs = HBoxContainer.new()
	_tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	_tabs.add_theme_constant_override("separation", 8)
	bar.add_child(_tabs)
	for i in range(_sessions.size()):
		var sess: Dictionary = _sessions[i]
		var unlocked := Progress.session_unlocked(sess)
		var done := SaveService.session_complete(sess)
		var active := i == _band
		var label := "BAND %d · LEVELS %d–%d" % [i + 1, int(sess.get("level_start", 0)), int(sess.get("level_end", 0))]
		var button := Button.new()
		button.text = label
		button.name = "Band%d" % (i + 1)
		button.custom_minimum_size = Vector2(390, 66)
		button.add_theme_font_size_override("font_size", 20)
		UIKit.apply_font(button, true)
		button.add_theme_stylebox_override("normal", _tab_style(active, done, unlocked))
		button.add_theme_stylebox_override("hover", _tab_style(true, done, unlocked))
		button.add_theme_stylebox_override("focus", _tab_style(active, done, unlocked))
		button.add_theme_stylebox_override("pressed", _tab_style(true, done, unlocked))
		var text_color := UIKit.NAVY if active else (UIKit.WHITE if unlocked else Color(1, 1, 1, 0.45))
		button.add_theme_color_override("font_color", text_color)
		button.add_theme_color_override("font_hover_color", UIKit.NAVY if unlocked else Color(1, 1, 1, 0.6))
		button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_on_band.bind(i))
		if not unlocked:
			button.disabled = true
		_tabs.add_child(button)

func _tab_style(active: bool, done: bool, unlocked: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	if active:
		box.bg_color = UIKit.WHITE
	elif unlocked:
		box.bg_color = Color(1, 1, 1, 0.14)
	else:
		box.bg_color = Color(1, 1, 1, 0.05)
	if done and not active:
		box.bg_color = Color(UIKit.JUNGLE, 0.55)
	box.border_color = Color(1, 1, 1, 0.22)
	box.set_border_width_all(2 if active else 0)
	box.set_corner_radius_all(999)
	box.anti_aliasing = true
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	if active:
		box.shadow_color = Color(0.02, 0.06, 0.16, 0.22)
		box.shadow_size = 10
		box.shadow_offset = Vector2(0, 4)
	return box

func _on_band(index: int) -> void:
	var sess: Dictionary = _sessions[index]
	if not Progress.session_unlocked(sess):
		AudioManager.play_wrong()
		show_toast("Finish the previous band to unlock these levels.", UIKit.ORANGE)
		return
	AudioManager.play_click()
	_band = index
	_refresh()

func _refresh() -> void:
	for child in _nodes_layer.get_children():
		child.queue_free()
	if _band < 0 or _band >= _sessions.size():
		return
	var sess: Dictionary = _sessions[_band]
	var questions := Content.session_questions(sess)
	var env := Content.figure_environment(_figure)
	var points: Array = NODE_LAYOUT.get(env, NODE_LAYOUT["jungle"])
	# dotted path between nodes
	for i in range(points.size() - 1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		for step in range(1, 7):
			var t := float(step) / 7.0
			var p := a.lerp(b, t)
			var dot := PanelContainer.new()
			var ds := StyleBoxFlat.new()
			ds.bg_color = Color(1, 1, 1, 0.85)
			ds.set_corner_radius_all(999)
			ds.set_border_width_all(0)
			ds.shadow_color = Color(0.02, 0.08, 0.16, 0.22)
			ds.shadow_size = 6
			ds.shadow_offset = Vector2(0, 2)
			dot.add_theme_stylebox_override("panel", ds)
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			place_at(dot, p.x, p.y, 14, 14)
			_nodes_layer.add_child(dot)
	# nodes — larger hit area (108px) for thumb comfort; locked discs muted but tappable for feedback
	for i in range(questions.size()):
		var q: Dictionary = questions[i]
		var state := Progress.node_state(q)
		var accent := Content.figure_color(_figure)
		var disc_state := "locked"
		if state == "cleared":
			disc_state = "cleared"
		elif state == "next":
			disc_state = "next"
		var disc := UIKit.make_node_disc(str(i + 1), disc_state, accent, 108.0)
		disc.name = "Node%d" % (i + 1)
		var p: Vector2 = points[i % points.size()]
		place_at(disc, p.x, p.y, 108, 108)
		_nodes_layer.add_child(disc)
		disc.pressed.connect(_on_node.bind(q))
		# Locked nodes stay enabled for toast feedback (preserves _on_node lock handling)
		if disc.disabled and state == "locked":
			disc.disabled = false
		if state == "next":
			var tween := create_tween().set_loops()
			tween.tween_property(disc, "scale", Vector2(1.1, 1.1), 0.7).set_trans(Tween.TRANS_SINE)
			tween.tween_property(disc, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)
	# per-band info label
	var info_text := "%s · %d / %d cleared in this band" % [
		String(sess.get("title", "")),
		SaveService.session_cleared_count(sess),
		questions.size()]
	if _info:
		_info.queue_free()
	_info = UIKit.make_label(info_text, 22, UIKit.WHITE)
	_info.add_theme_color_override("font_outline_color", Color(0.02, 0.09, 0.18, 0.75))
	_info.add_theme_constant_override("outline_size", 6)
	_info.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_info.offset_left = -520
	_info.offset_right = 520
	_info.offset_top = 228
	_info.offset_bottom = 264
	add_child(_info)

func _on_node(q: Dictionary) -> void:
	var state := Progress.node_state(q)
	if state == "locked":
		AudioManager.play_wrong()
		show_toast("Clear the earlier levels first, Explorer.", UIKit.ORANGE)
		return
	AudioManager.play_select()
	Flow.set_session(int(q.get("session", 1)))
	Flow.entry_level = int(q.get("level", 1))
	change_scene("res://scenes/session_hub/session_hub.tscn")

func _build_footer() -> void:
	var m := safe_margins()
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = m.left + 18
	bar.offset_right = -m.right - 18
	bar.offset_top = -(m.bottom + 108)
	bar.offset_bottom = -(m.bottom + 16)
	var style := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.84)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	style.border_color = Color(1, 1, 1, 0.18)
	bar.add_theme_stylebox_override("panel", style)
	add_child(bar)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	bar.add_child(row)
	var map_btn := UIKit.make_button("WORLD MAP", "light", 24)
	map_btn.name = "WorldMapButton"
	map_btn.custom_minimum_size = Vector2(280, 84)
	map_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	row.add_child(map_btn)
	var hint := UIKit.make_label("Tap a numbered level to enter the session hub.", 21, Color(1, 1, 1, 0.85))
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(hint)
	var open := UIKit.make_button("OPEN SESSION HUB", "orange", 24)
	open.name = "OpenHubButton"
	open.custom_minimum_size = Vector2(340, 84)
	open.pressed.connect(_open_current_hub)
	row.add_child(open)

func _open_current_hub() -> void:
	if _band < 0 or _band >= _sessions.size():
		return
	var sess: Dictionary = _sessions[_band]
	AudioManager.play_select()
	Flow.set_session(int(sess.get("number", 1)))
	Flow.entry_level = 0
	change_scene("res://scenes/session_hub/session_hub.tscn")
