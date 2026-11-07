class_name MasteryScreen
extends FigulexoraScreen
## S24 MASTERY COCKPIT (2-D, PDF p6 panel 3) — five map pieces, one per challenge.
## The five cards run the Mastery session (all 10 s timers, 25 pts each).
## Card figure labels follow the actual DOCX items (L4 is personification in the
## source answer even though the PDF mockup paints L4 green; source content wins).

const CARD_FIGURES := ["simile", "metaphor", "personification", "personification", "metaphor"]

var _cards: Dictionary = {}

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_mastery.svg")
	add_scrim(0.06)
	AudioManager.play_open()
	AudioManager.play_context("mastery")
	_build()
	_animate_next()

func _build() -> void:
	var sess: Dictionary = Content.session(10)
	var questions: Array = Content.mastery_questions()
	var m := safe_margins()

	# ---- top-left: wooden sign ----
	var sign := UIKit.make_wood_sign("MASTERY LEVEL", "FIX THE TORN MAP", 34)
	sign.set_anchors_preset(Control.PRESET_TOP_LEFT)
	sign.offset_left = m.left + 26
	sign.offset_top = m.top + 10
	sign.offset_right = m.left + 420
	sign.offset_bottom = m.top + 120
	add_child(sign)
	var compass := UIKit.make_chip("✧ COMPASS  N", UIKit.WOOD_LIGHT, 18)
	compass.set_anchors_preset(Control.PRESET_TOP_LEFT)
	compass.offset_left = m.left + 26
	compass.offset_top = m.top + 128
	add_child(compass)

	# ---- back / world map ----
	var close_btn := UIKit.make_medallion("✕", UIKit.RED, 70.0)
	close_btn.name = "WorldMapButton"
	close_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close_btn.offset_left = -m.right - 92
	close_btn.offset_right = -m.right - 22
	close_btn.offset_top = m.top + 12
	close_btn.offset_bottom = m.top + 82
	close_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	add_child(close_btn)

	# ---- top-centre parchment note ----
	var note := UIKit.make_parchment()
	note.set_anchors_preset(Control.PRESET_CENTER_TOP)
	note.offset_left = -360
	note.offset_right = 360
	note.offset_top = m.top + 8
	note.offset_bottom = m.top + 170
	add_child(note)
	var nbox := VBoxContainer.new()
	nbox.add_theme_constant_override("separation", 2)
	note.add_child(nbox)
	nbox.add_child(UIKit.make_label("THE HELICOPTER IS READY!", 24, UIKit.NAVY))
	nbox.add_child(UIKit.wrap_label("But the map is damaged! It must be fixed before the survivors can find the way home. Repair all five pieces.", 21, UIKit.INK))

	# ---- top-right final mission ----
	var mission := UIKit.make_parchment()
	mission.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	mission.offset_left = -m.right - 560
	mission.offset_right = -m.right - 104
	mission.offset_top = m.top + 92
	mission.offset_bottom = m.top + 368
	add_child(mission)
	var fbox := VBoxContainer.new()
	fbox.add_theme_constant_override("separation", 4)
	mission.add_child(fbox)
	fbox.add_child(UIKit.make_label("FINAL MISSION", 28, UIKit.NAVY))
	fbox.add_child(UIKit.wrap_label("Answer correctly to fix each torn map piece. All five pieces use Simile, Metaphor and Personification. Each piece gives you 10 seconds.", 20, UIKit.INK))
	var legend := HBoxContainer.new()
	legend.add_theme_constant_override("separation", 6)
	legend.add_child(UIKit.make_chip("● SIMILE", UIKit.JUNGLE, 15))
	legend.add_child(UIKit.make_chip("● METAPHOR", UIKit.SKY, 15))
	legend.add_child(UIKit.make_chip("● PERSONIFICATION", UIKit.ORANGE, 15))
	fbox.add_child(legend)
	var brief_row := HBoxContainer.new()
	brief_row.add_theme_constant_override("separation", 8)
	fbox.add_child(brief_row)
	var brief := UIKit.make_button("BRIEFING", "blue", 19)
	brief.name = "BriefingButton"
	brief.custom_minimum_size = Vector2(200, 54)
	brief.pressed.connect(func():
		AudioManager.play_select()
		Flow.set_session(10)
		change_scene("res://scenes/learn/learn.tscn"))
	brief_row.add_child(brief)
	var sort_btn := UIKit.make_button("SORT THE PIECES", "green", 19)
	sort_btn.name = "SortButton"
	sort_btn.custom_minimum_size = Vector2(260, 54)
	sort_btn.pressed.connect(func():
		AudioManager.play_select()
		Flow.set_session(10)
		change_scene("res://scenes/explore/explore.tscn"))
	brief_row.add_child(sort_btn)

	# ---- explorer + speech bubble (left) ----
	var explorer := TextureRect.new()
	explorer.texture = load("res://assets/art/characters/explorer_hero.svg")
	explorer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	explorer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	explorer.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	explorer.offset_left = m.left + 6
	explorer.offset_top = -580
	explorer.offset_right = m.left + 330
	explorer.offset_bottom = -250
	explorer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(explorer)
	var bubble := UIKit.make_chip("“Let's fix the map!”", UIKit.GOLD, 22)
	bubble.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	bubble.offset_left = m.left + 30
	bubble.offset_top = -600
	bubble.offset_right = m.left + 390
	bubble.offset_bottom = -548
	add_child(bubble)

	# ---- five level cards ----
	var card_row := HBoxContainer.new()
	card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	card_row.add_theme_constant_override("separation", 14)
	card_row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	card_row.offset_left = -880
	card_row.offset_right = 880
	card_row.offset_top = -330
	card_row.offset_bottom = -28
	add_child(card_row)
	for i in range(questions.size()):
		card_row.add_child(_level_card(i, questions[i]))

	# ---- footer status ----
	var done := Progress.cleared("mastery")
	var chip := UIKit.make_chip("%d / %d MAP PIECES REPAIRED" % [done, 5], UIKit.GOLD if done < 5 else UIKit.JUNGLE, 20)
	chip.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	chip.offset_left = -m.right - 470
	chip.offset_right = -m.right - 120
	chip.offset_top = -380
	chip.offset_bottom = -338
	add_child(chip)
	if done >= 5:
		var next := UIKit.make_button("NEXT", "gold", 24)
		next.name = "FinaleButton"
		next.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		next.offset_left = -m.right - 350
		next.offset_right = -m.right - 110
		next.offset_top = -430
		next.offset_bottom = -354
		next.pressed.connect(func(): AudioManager.play_select(); change_scene("res://scenes/finale/finale.tscn"))
		add_child(next)

func _level_card(index: int, q: Dictionary) -> Control:
	var figure: String = CARD_FIGURES[index] if index < CARD_FIGURES.size() else "simile"
	var accent := Content.figure_color(figure)
	var cleared := SaveService.is_cleared(String(q.get("question_id", "")))
	var unlocked := SaveService.level_unlocked("mastery", int(q.get("level", index + 1)))
	var state := "cleared" if cleared else ("next" if unlocked else "locked")

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(332, 292)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#F7EED4") if state != "locked" else Color("#C9C3B2")
	style.border_color = accent if state != "locked" else Color("#8D8D86")
	style.set_border_width_all(7)
	style.set_corner_radius_all(18)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 7)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	panel.name = "MasteryCard%d" % (index + 1)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var number := PanelContainer.new()
	var nstyle := StyleBoxFlat.new()
	nstyle.bg_color = accent if state != "locked" else Color("#8D8D86")
	nstyle.border_color = UIKit.WOOD_DARK
	nstyle.set_border_width_all(4)
	nstyle.set_corner_radius_all(9999)
	nstyle.content_margin_left = 14
	nstyle.content_margin_right = 14
	nstyle.content_margin_top = 6
	nstyle.content_margin_bottom = 6
	number.add_theme_stylebox_override("panel", nstyle)
	var num_row := HBoxContainer.new()
	num_row.alignment = BoxContainer.ALIGNMENT_CENTER
	num_row.add_child(number)
	number.add_child(UIKit.make_display(str(index + 1), 30, Color("#FFFDF2")))
	box.add_child(num_row)
	box.add_child(UIKit.make_display(Content.figure_title(figure), 26, UIKit.NAVY if state != "locked" else UIKit.INK))
	box.add_child(UIKit.wrap_label("Choose the correct answer.", 19, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER))
	var status := "LOCKED"
	if cleared:
		status = "REPAIRED"
	elif unlocked:
		status = "START  ·  +%d ★" % int(q.get("points", 25))
	var pill := PanelContainer.new()
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = UIKit.JUNGLE if cleared else (UIKit.GOLD if unlocked else Color("#B8B8B0"))
	pstyle.border_color = UIKit.WOOD_DARK
	pstyle.set_border_width_all(3)
	pstyle.set_corner_radius_all(999)
	pstyle.content_margin_left = 14
	pstyle.content_margin_right = 14
	pstyle.content_margin_top = 2
	pstyle.content_margin_bottom = 2
	pill.add_theme_stylebox_override("panel", pstyle)
	pill.add_child(UIKit.make_label(status, 17, Color("#FFFDF2") if not unlocked or cleared else UIKit.WOOD_DARK))
	box.add_child(pill)
	if not unlocked:
		box.add_child(UIKit.make_label("Repair the previous piece first.", 15, UIKit.INK))
	else:
		var tap := UIKit.make_button("OPEN", "green" if cleared else "orange", 20)
		tap.custom_minimum_size = Vector2(0, 52)
		tap.name = "OpenPiece%d" % (index + 1)
		tap.pressed.connect(func(): _open_piece(q, unlocked))
		box.add_child(tap)

	# full-card touch target (harmless for the OPEN button too)
	var overlay_btn := Button.new()
	overlay_btn.flat = true
	overlay_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	overlay_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	overlay_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	overlay_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(overlay_btn)
	_cards[index] = panel
	return panel

func _open_piece(q: Dictionary, unlocked: bool) -> void:
	if not unlocked:
		AudioManager.play_wrong()
		show_toast("Fix the previous map piece first, Explorer.", UIKit.ORANGE)
		return
	AudioManager.play_select()
	Flow.set_session(10)
	Flow.entry_level = int(q.get("level", 1))
	change_scene("res://scenes/play/play.tscn")

func _animate_next() -> void:
	var next := SaveService.next_level("mastery")
	if next < 1:
		return
	var panel = _cards.get(next - 1)
	if panel is PanelContainer:
		var tween := create_tween().set_loops()
		tween.tween_property(panel, "modulate", Color(1.08, 1.08, 1.0, 1.0), 0.8)
		tween.tween_property(panel, "modulate", Color.WHITE, 0.8)
