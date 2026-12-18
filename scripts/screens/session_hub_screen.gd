class_name SessionHubScreen
extends FigulexoraScreen
## SESSION HUB — LEARN -> EXPLORE -> SIMULATE -> PLAY for one session band.
## A live 3D diorama of the session environment sits behind a modern HUD.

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
	var grade := UIKit.make_sky_gradient(Color(0.03, 0.10, 0.24, 0.55), Color(0.03, 0.10, 0.24, 0.10))
	add_child(grade)
	move_child(grade, 1)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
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
	margin.add_theme_constant_override("margin_left", m.left + 30)
	margin.add_theme_constant_override("margin_right", m.right + 30)
	margin.add_theme_constant_override("margin_top", m.top + 16)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 16)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)

	# ---------------------------------------------------------------- top bar
	var top_bar := PanelContainer.new()
	var tstyle := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.80)
	tstyle.content_margin_top = 10
	tstyle.content_margin_bottom = 10
	tstyle.content_margin_left = 18
	tstyle.content_margin_right = 18
	tstyle.border_color = Color(1, 1, 1, 0.16)
	top_bar.add_theme_stylebox_override("panel", tstyle)
	column.add_child(top_bar)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	top_bar.add_child(top)
	var back := UIKit.make_medallion("‹", UIKit.NAVY_DEEP, 78.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 50)
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/mission_map/mission_map.tscn"))
	top.add_child(back)

	var title_col := VBoxContainer.new()
	title_col.alignment = BoxContainer.ALIGNMENT_CENTER
	title_col.add_theme_constant_override("separation", -2)
	top.add_child(title_col)
	var title := "SESSION %d · %s" % [int(_sess.get("number", 1)), String(_sess.get("figure_title", "")).to_upper()]
	title_col.add_child(UIKit.make_display(title, 32, UIKit.WHITE, HORIZONTAL_ALIGNMENT_LEFT))
	title_col.add_child(UIKit.make_label(String(_sess.get("title", "")), 20, Color(1, 1, 1, 0.76), HORIZONTAL_ALIGNMENT_LEFT))

	top.add_child(UIKit.make_spacer_h())
	top.add_child(UIKit.make_chip("LEVELS %d–%d" % [int(_sess.get("level_start", 1)), int(_sess.get("level_end", 10))], UIKit.SKY, 20))
	top.add_child(UIKit.make_chip("%d / %d CLEARED" % [SaveService.session_cleared_count(_sess), Content.session_questions(_sess).size()], UIKit.YELLOW, 20))
	if SaveService.mode() == "group":
		top.add_child(UIKit.make_chip("TURN · %s" % SaveService.active_player_name().to_upper(), UIKit.PINK, 20))
	var close_btn := UIKit.make_medallion("✕", UIKit.RED, 78.0)
	close_btn.name = "WorldMapButton"
	close_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	top.add_child(close_btn)

	# ---------------------------------------------------------------- competency
	var competency := String(_sess.get("competency", ""))
	if competency != "":
		var comp_card := PanelContainer.new()
		var cstyle := UIKit.style_glass(UIKit.RADIUS_SM, Color(0.03, 0.09, 0.20), 0.55)
		cstyle.content_margin_left = 22
		cstyle.content_margin_right = 22
		cstyle.content_margin_top = 10
		cstyle.content_margin_bottom = 10
		cstyle.border_color = Color(UIKit.YELLOW.r, UIKit.YELLOW.g, UIKit.YELLOW.b, 0.45)
		comp_card.add_theme_stylebox_override("panel", cstyle)
		column.add_child(comp_card)
		var crow := HBoxContainer.new()
		crow.add_theme_constant_override("separation", 12)
		comp_card.add_child(crow)
		var dot := PanelContainer.new()
		var dstyle := StyleBoxFlat.new()
		dstyle.bg_color = UIKit.YELLOW
		dstyle.set_corner_radius_all(999)
		dstyle.content_margin_left = 4
		dstyle.content_margin_right = 4
		dstyle.content_margin_top = 4
		dstyle.content_margin_bottom = 4
		dot.add_theme_stylebox_override("panel", dstyle)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		crow.add_child(dot)
		var comp := UIKit.wrap_label(competency, 20, Color(1, 1, 1, 0.88))
		comp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		crow.add_child(comp)

	# ---------------------------------------------------------------- stage grid
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 20)
	center.add_child(grid)

	var explore_data: Dictionary = _sess.get("explore", {})
	var explore_desc := String(explore_data.get("instruction", "Explore the scene and find the figures of speech."))
	_cards["learn"] = _stage_card(grid, "learn", "1", "LEARN", "Read the briefing, the lesson and the worked examples.", UIKit.ICON_LEARN, UIKit.SKY, "OPEN BRIEFING", func(): _open("res://scenes/learn/learn.tscn"))
	_cards["explore"] = _stage_card(grid, "explore", "2", "EXPLORE", explore_desc, UIKit.ICON_EXPLORE, UIKit.JUNGLE, "EXPLORE THE SCENE", func(): _open("res://scenes/explore/explore.tscn"))
	_cards["simulate"] = _stage_card(grid, "simulate", "3", "SIMULATE", "Untimed practice. No points, no pressure, no mission progress.", UIKit.ICON_SIMULATE, Color("#8B5CC7"), "PRACTICE FREELY", func(): _open("res://scenes/simulate/simulate.tscn"))
	_cards["play"] = _stage_card(grid, "play", "4", "PLAY", "Timed challenges. First-try answers earn points. Unlimited retries.", UIKit.ICON_PLAY, UIKit.ORANGE, "START PLAY", func(): _open("res://scenes/play/play.tscn"))

	# ---------------------------------------------------------------- dock
	var bar := PanelContainer.new()
	var style := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.82)
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	bar.add_theme_stylebox_override("panel", style)
	column.add_child(bar)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	bar.add_child(row)
	var prog := UIKit.make_plank_button("MY PROGRESS", "≡", 21)
	prog.name = "ProgressButton"
	prog.custom_minimum_size = Vector2(250, 104)
	prog.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = "res://scenes/session_hub/session_hub.tscn"
		change_scene("res://scenes/progress/progress.tscn"))
	row.add_child(prog)
	var bag := UIKit.make_plank_button("EXPLORER BAG", "🎒", 21)
	bag.name = "BagButton"
	bag.custom_minimum_size = Vector2(250, 104)
	bag.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = "res://scenes/session_hub/session_hub.tscn"
		change_scene("res://scenes/bag/bag.tscn"))
	row.add_child(bag)
	var badges := UIKit.make_plank_button("MY BADGES", "★", 21)
	badges.name = "BadgesButton"
	badges.custom_minimum_size = Vector2(230, 104)
	badges.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = "res://scenes/session_hub/session_hub.tscn"
		change_scene("res://scenes/badges/badges.tscn"))
	row.add_child(badges)
	row.add_child(UIKit.make_spacer_h())
	if SaveService.session_complete(_sess):
		var ending := UIKit.make_button("VIEW SESSION ENDING", "orange", 24)
		ending.name = "ViewEndingButton"
		ending.custom_minimum_size = Vector2(350, 104)
		ending.pressed.connect(func(): AudioManager.play_select(); change_scene("res://scenes/session_end/session_end.tscn"))
		row.add_child(ending)
	else:
		row.add_child(UIKit.make_chip("STAGE %d / 4" % _stage_count(), UIKit.YELLOW, 21))

func _stage_card(grid: GridContainer, key: String, step: String, title: String, desc: String, glyph: String, accent: Color, cta: String, action: Callable) -> PanelContainer:
	var card := UIKit.make_ribbon_card(accent, UIKit.RADIUS_LG)
	card.custom_minimum_size = Vector2(690, 284)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	card.add_child(box)
	box.add_theme_constant_override("separation", 10)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	box.add_child(header)

	var medal_wrap := Control.new()
	medal_wrap.custom_minimum_size = Vector2(84, 84)
	medal_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(medal_wrap)
	var medal := PanelContainer.new()
	medal.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mstyle := StyleBoxFlat.new()
	mstyle.bg_color = accent
	mstyle.border_color = UIKit.NAVY
	mstyle.set_border_width_all(4)
	mstyle.set_corner_radius_all(UIKit.RADIUS_MD + 4)
	mstyle.anti_aliasing = true
	mstyle.shadow_color = Color(accent.r, accent.g, accent.b, 0.45)
	mstyle.shadow_size = 14
	mstyle.shadow_offset = Vector2(0, 6)
	medal.add_theme_stylebox_override("panel", mstyle)
	medal_wrap.add_child(medal)
	var glyph_lbl := UIKit.make_label(glyph, 32, UIKit.WHITE)
	glyph_lbl.add_theme_color_override("font_outline_color", accent.darkened(0.35))
	glyph_lbl.add_theme_constant_override("outline_size", 4)
	medal.add_child(glyph_lbl)

	var htext := VBoxContainer.new()
	htext.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	htext.add_theme_constant_override("separation", 0)
	header.add_child(htext)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 10)
	htext.add_child(title_row)
	var num := UIKit.make_label(step, 22, accent.darkened(0.1))
	title_row.add_child(num)
	title_row.add_child(UIKit.make_display(title, 36, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	htext.add_child(UIKit.wrap_label(desc, 20, UIKit.MUTED))
	header.add_child(_stage_pill(key))

	# Locked PLAY must not look like a live CTA: use the muted kind so the card
	# state and its button agree.
	var locked_play := key == "play" and not _play_ready()
	var button := UIKit.make_game_primary(cta, "", 24) if not locked_play else UIKit.make_game_secondary(cta, "", 22)
	button.custom_minimum_size = Vector2(0, 104)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.name = "Stage_" + key
	if locked_play:
		button.disabled = false # keep enabled so _open shows the lock toast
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
	if SaveService.is_testing_unlock_active():
		return true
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

func _open(path: String) -> void:
	if path.ends_with("play.tscn") and not _play_ready():
		AudioManager.play_wrong()
		show_toast("Open LEARN and EXPLORE first, Explorer — then PLAY unlocks.", UIKit.ORANGE)
		return
	if path.ends_with("play.tscn") or path.ends_with("learn.tscn") or path.ends_with("explore.tscn") or path.ends_with("simulate.tscn"):
		Flow.return_scene = "res://scenes/session_hub/session_hub.tscn"
	change_scene(path)
