class_name SessionHubScreen
extends FigulexoraScreen
## S27 SESSION HUB — LEARN -> EXPLORE -> SIMULATE -> PLAY for one session band.
## A live 3D diorama of the session environment sits behind the parchment UI.

var _sess: Dictionary = {}
var _cards: Dictionary = {}

func _ready() -> void:
	super()
	_sess = Flow.session()
	if _sess.is_empty():
		Flow.set_session(1)
		_sess = Flow.session()
	var env := String(_sess.get("environment", "jungle"))
	_add_diorama(env)
	add_scrim(0.52)
	AudioManager.play_open()
	_build_ui()

func _add_diorama(env: String) -> void:
	var d := Diorama.new()
	d.kind = env
	add_child(d)
	move_child(d, 0)

func _build_ui() -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 24)
	margin.add_theme_constant_override("margin_right", m.right + 24)
	margin.add_theme_constant_override("margin_top", m.top + 8)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 8)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	# ---- top bar ----
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	column.add_child(top)
	var back := UIKit.make_medallion("‹", UIKit.WOOD_LIGHT, 78.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 54)
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/mission_map/mission_map.tscn"))
	top.add_child(back)
	var title := "SESSION %d · %s" % [int(_sess.get("number", 1)), String(_sess.get("figure_title", ""))]
	var sign := UIKit.make_wood_sign(title, String(_sess.get("title", "")), 36)
	sign.custom_minimum_size = Vector2(660, 0)
	top.add_child(sign)
	top.add_child(UIKit.make_spacer_h())
	var info := VBoxContainer.new()
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 4)
	top.add_child(info)
	info.add_child(UIKit.make_chip("LEVELS %d–%d" % [int(_sess.get("level_start", 1)), int(_sess.get("level_end", 10))], UIKit.SKY, 20))
	info.add_child(UIKit.make_chip("%d / %d CLEARED" % [SaveService.session_cleared_count(_sess), Content.session_questions(_sess).size()], UIKit.GOLD, 20))
	var close_btn := UIKit.make_medallion("✕", UIKit.RED, 78.0)
	close_btn.name = "WorldMapButton"
	close_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	top.add_child(close_btn)

	# ---- competency + pass-and-play ----
	var meta := HBoxContainer.new()
	meta.add_theme_constant_override("separation", 14)
	column.add_child(meta)
	var competency := UIKit.wrap_label(String(_sess.get("competency", "")), 21, Color("#FFF3D6"))
	competency.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	competency.add_theme_color_override("font_outline_color", Color("#2A2418"))
	competency.add_theme_constant_override("outline_size", 3)
	meta.add_child(competency)
	if SaveService.mode() == "group":
		meta.add_child(UIKit.make_chip("PASS TO: %s" % SaveService.active_player_name().to_upper(), UIKit.PINK, 20))

	# ---- four stage cards ----
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(center)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 18)
	center.add_child(grid)

	_cards["learn"] = _stage_card(grid, "learn", "LEARN", "Read the briefing, the lesson and the worked examples.", "BOOK", UIKit.SKY, "OPEN BRIEFING", func(): _open("res://scenes/learn/learn.tscn"))
	var explore_data: Dictionary = _sess.get("explore", {})
	var explore_desc := String(explore_data.get("instruction", "Explore the scene and find the figures of speech."))
	_cards["explore"] = _stage_card(grid, "explore", "EXPLORE", explore_desc, "SEARCH", UIKit.JUNGLE, "EXPLORE THE SCENE", func(): _open("res://scenes/explore/explore.tscn"))
	_cards["simulate"] = _stage_card(grid, "simulate", "SIMULATE", "Untimed practice. No points, no pressure, no mission progress.", "LAB", Color("#8B5CC7"), "PRACTICE FREELY", func(): _open("res://scenes/simulate/simulate.tscn"))
	_cards["play"] = _stage_card(grid, "play", "PLAY", "Timed challenges. First-try answers earn points. Unlimited retries.", "TARGET", UIKit.ORANGE, "START PLAY", func(): _open("res://scenes/play/play.tscn"))

	# ---- bottom nav ----
	var bar := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#5C3A1E")
	style.border_color = Color("#2F1D0D")
	style.set_border_width_all(5)
	style.set_corner_radius_all(18)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	bar.add_theme_stylebox_override("panel", style)
	column.add_child(bar)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	bar.add_child(row)
	var prog := UIKit.make_plank_button("MY PROGRESS", "≡", 22)
	prog.name = "ProgressButton"
	prog.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/progress/progress.tscn"))
	row.add_child(prog)
	var bag := UIKit.make_plank_button("EXPLORER BAG", "+", 22)
	bag.name = "BagButton"
	bag.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/bag/bag.tscn"))
	row.add_child(bag)
	var badges := UIKit.make_plank_button("MY BADGES", "★", 22)
	badges.name = "BadgesButton"
	badges.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/badges/badges.tscn"))
	row.add_child(badges)
	row.add_child(UIKit.make_spacer_h())
	if SaveService.session_complete(_sess) and not SaveService.ending_seen(String(_sess.get("id", ""))):
		var ending := UIKit.make_button("VIEW SESSION ENDING", "gold", 24)
		ending.name = "ViewEndingButton"
		ending.pressed.connect(func(): AudioManager.play_select(); change_scene("res://scenes/session_end/session_end.tscn"))
		row.add_child(ending)
	else:
		row.add_child(UIKit.make_chip("STAGE %d / 4" % _stage_count(), UIKit.GOLD, 20))

func _stage_card(grid: GridContainer, key: String, title: String, desc: String, glyph: String, accent: Color, cta: String, action: Callable) -> PanelContainer:
	var card := UIKit.make_parchment()
	card.custom_minimum_size = Vector2(560, 250)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)
	var medal := PanelContainer.new()
	var mstyle := StyleBoxFlat.new()
	mstyle.bg_color = accent
	mstyle.border_color = UIKit.WOOD_DARK
	mstyle.set_border_width_all(4)
	mstyle.set_corner_radius_all(14)
	mstyle.content_margin_left = 12
	mstyle.content_margin_right = 12
	mstyle.content_margin_top = 8
	mstyle.content_margin_bottom = 8
	medal.add_theme_stylebox_override("panel", mstyle)
	var gl := UIKit.make_display(glyph, 22, Color("#FFFDF2"))
	medal.add_child(gl)
	header.add_child(medal)
	var htext := VBoxContainer.new()
	htext.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	htext.add_theme_constant_override("separation", 0)
	header.add_child(htext)
	htext.add_child(UIKit.make_display(title, 34, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	htext.add_child(UIKit.wrap_label(desc, 19, UIKit.INK))
	header.add_child(_stage_pill(key))
	var button := UIKit.make_button(cta, _button_kind(key), 24)
	button.custom_minimum_size = Vector2(0, 66)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.name = "Stage_" + key
	button.pressed.connect(func():
		AudioManager.play_select()
		action.call())
	box.add_child(button)
	grid.add_child(card)
	return card

func _stage_pill(key: String) -> PanelContainer:
	var done := false
	var label_text := "NEXT"
	match key:
		"learn":
			done = SaveService.session_learned(String(_sess.get("id", "")))
			label_text = "READ" if done else "START"
		"explore":
			done = SaveService.session_explored(String(_sess.get("id", "")))
			label_text = "EXPLORED" if done else "START"
		"simulate":
			done = SaveService.session_simulated(String(_sess.get("id", "")))
			label_text = "PRACTISED" if done else "OPTIONAL"
		"play":
			done = SaveService.session_complete(_sess)
			label_text = "COMPLETE" if done else "10 LEVELS"
	if done:
		return UIKit.make_pill(label_text, "collected")
	if key == "play" and not _play_ready():
		return UIKit.make_pill("LOCKED", "locked")
	return UIKit.make_pill(label_text, "next")

func _play_ready() -> bool:
	var sid := String(_sess.get("id", ""))
	return SaveService.session_learned(sid) and SaveService.session_explored(sid)

func _stage_count() -> int:
	var sid := String(_sess.get("id", ""))
	var n := 0
	if SaveService.session_learned(sid):
		n += 1
	if SaveService.session_explored(sid):
		n += 1
	if SaveService.session_simulated(sid):
		n += 1
	if SaveService.session_complete(_sess):
		n += 1
	return n

func _button_kind(key: String) -> String:
	match key:
		"learn": return "blue"
		"explore": return "green"
		"simulate": return "gold"
		_: return "orange"

func _open(path: String) -> void:
	if path.ends_with("play.tscn") and not _play_ready():
		AudioManager.play_wrong()
		show_toast("Open LEARN and EXPLORE first, Explorer — then PLAY unlocks.", UIKit.ORANGE)
		return
	change_scene(path)
