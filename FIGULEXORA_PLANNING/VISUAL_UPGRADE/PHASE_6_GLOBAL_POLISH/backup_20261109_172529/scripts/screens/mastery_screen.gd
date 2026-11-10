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
	add_backdrop("res://assets/art/backgrounds/bg_mastery_v2.svg" if ResourceLoader.exists("res://assets/art/backgrounds/bg_mastery_v2.svg") else "res://assets/art/backgrounds/bg_mastery.svg")
	add_scrim(0.55)
	AudioManager.play_open()
	AudioManager.play_context("mastery")
	_build()
	_animate_next()

func _build() -> void:
	var questions: Array = Content.mastery_questions()
	var m := safe_margins()
	var done := Progress.cleared("mastery")

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 30)
	margin.add_theme_constant_override("margin_right", m.right + 30)
	margin.add_theme_constant_override("margin_top", m.top + 14)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 14)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)

	# ---- glass HUD ----
	var header := PanelContainer.new()
	var hst := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.82)
	hst.content_margin_left = 14
	hst.content_margin_right = 14
	hst.content_margin_top = 8
	hst.content_margin_bottom = 8
	header.add_theme_stylebox_override("panel", hst)
	column.add_child(header)
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 16)
	header.add_child(hrow)
	var close_btn := UIKit.make_medallion("✕", UIKit.RED, 78.0)
	close_btn.name = "WorldMapButton"
	close_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	hrow.add_child(close_btn)
	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation", -4)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	hrow.add_child(titles)
	var t := UIKit.make_display("MASTERY LEVEL", 36, UIKit.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	t.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.14, 0.45))
	t.add_theme_constant_override("outline_size", 6)
	titles.add_child(t)
	titles.add_child(UIKit.make_label("Fix the torn map · Final challenge", 21, Color(1, 1, 1, 0.78), HORIZONTAL_ALIGNMENT_LEFT))
	hrow.add_child(UIKit.make_stat_chip_dark("%d / 5 MAP PIECES REPAIRED" % done, UIKit.YELLOW if done < 5 else UIKit.JUNGLE, 18))

	# ---- briefing row ----
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	column.add_child(body)

	var brief_card := UIKit.make_card(UIKit.GOLD, UIKit.RADIUS_LG)
	brief_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brief_card.size_flags_stretch_ratio = 1.0
	body.add_child(brief_card)
	var bv := HBoxContainer.new()
	bv.add_theme_constant_override("separation", 18)
	brief_card.add_child(bv)
	var explorer := TextureRect.new()
	explorer.texture = load("res://assets/art/characters/explorer_hero.svg")
	explorer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	explorer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	explorer.custom_minimum_size = Vector2(180, 200)
	explorer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	explorer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bv.add_child(explorer)
	var bt := VBoxContainer.new()
	bt.add_theme_constant_override("separation", 6)
	bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bt.alignment = BoxContainer.ALIGNMENT_CENTER
	bv.add_child(bt)
	bt.add_child(UIKit.make_eyebrow("THE HELICOPTER IS READY"))
	bt.add_child(UIKit.make_display("But the map is torn!", 34, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	bt.add_child(UIKit.wrap_label("It must be fixed before the survivors can find the way home. Repair all five pieces.", 21, UIKit.INK))

	var mission := UIKit.make_card(UIKit.BLUE, UIKit.RADIUS_LG)
	mission.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mission.size_flags_stretch_ratio = 1.15
	body.add_child(mission)
	var fbox := VBoxContainer.new()
	fbox.add_theme_constant_override("separation", 8)
	fbox.add_theme_constant_override("margin_left", 0)
	mission.add_child(fbox)
	fbox.add_child(UIKit.make_eyebrow("FINAL MISSION"))
	fbox.add_child(UIKit.wrap_label("Answer correctly to fix each torn map piece. All five pieces use Simile, Metaphor and Personification. Each piece gives you 10 seconds.", 20, UIKit.INK))
	var legend := HBoxContainer.new()
	legend.add_theme_constant_override("separation", 6)
	legend.add_child(UIKit.make_stat_chip("SIMILE", UIKit.JUNGLE, 16))
	legend.add_child(UIKit.make_stat_chip("METAPHOR", UIKit.SKY, 16))
	legend.add_child(UIKit.make_stat_chip("PERSONIFICATION", UIKit.ORANGE, 16))
	fbox.add_child(legend)
	var brief_row := HBoxContainer.new()
	brief_row.add_theme_constant_override("separation", 10)
	fbox.add_child(brief_row)
	var brief := UIKit.make_button("BRIEFING", "light", 22)
	brief.name = "BriefingButton"
	brief.custom_minimum_size = Vector2(0, 88)
	brief.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brief.pressed.connect(func():
		AudioManager.play_select()
		Flow.set_session(10)
		Flow.return_scene = "res://scenes/mastery/mastery.tscn"
		change_scene("res://scenes/learn/learn.tscn"))
	brief_row.add_child(brief)
	var sort_btn := UIKit.make_button("SORT THE PIECES", "blue", 22)
	sort_btn.name = "SortButton"
	sort_btn.custom_minimum_size = Vector2(0, 88)
	sort_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sort_btn.pressed.connect(func():
		AudioManager.play_select()
		Flow.set_session(10)
		Flow.return_scene = "res://scenes/mastery/mastery.tscn"
		change_scene("res://scenes/explore/explore.tscn"))
	brief_row.add_child(sort_btn)

	# ---- five pieces ----
	var card_row := HBoxContainer.new()
	card_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_row.add_theme_constant_override("separation", 14)
	column.add_child(card_row)
	for i in range(questions.size()):
		card_row.add_child(_level_card(i, questions[i]))

	if done >= 5:
		var next := UIKit.make_button("NEXT  →  FINALE", "orange", 26)
		next.name = "FinaleButton"
		next.custom_minimum_size = Vector2(0, 92)
		next.pressed.connect(func(): AudioManager.play_select(); change_scene("res://scenes/finale/finale.tscn"))
		column.add_child(next)

func _level_card(index: int, q: Dictionary) -> Control:
	var figure: String = CARD_FIGURES[index] if index < CARD_FIGURES.size() else "simile"
	var accent := Content.figure_color(figure)
	var cleared := SaveService.is_cleared(String(q.get("question_id", "")))
	var unlocked := SaveService.level_unlocked("mastery", int(q.get("level", index + 1)))
	var state := "cleared" if cleared else ("next" if unlocked else "locked")

	var panel := UIKit.make_card(accent if unlocked else Color("#F1F5FB"), UIKit.RADIUS_LG)
	panel.custom_minimum_size = Vector2(0, 250)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.name = "MasteryCard%d" % (index + 1)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)

	var number := PanelContainer.new()
	number.custom_minimum_size = Vector2(58, 58)
	number.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var nstyle := StyleBoxFlat.new()
	nstyle.bg_color = accent if unlocked else Color("#DFE6F1")
	nstyle.set_corner_radius_all(999)
	nstyle.anti_aliasing = true
	number.add_theme_stylebox_override("panel", nstyle)
	number.add_child(UIKit.make_display(str(index + 1), 26, UIKit.WHITE if unlocked else UIKit.LOCKED))
	box.add_child(number)
	box.add_child(UIKit.make_display(Content.figure_title(figure), 23, UIKit.NAVY if unlocked else UIKit.MUTED))
	box.add_child(UIKit.wrap_label("Choose the correct answer.", 18, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))

	var status := "LOCKED"
	if cleared:
		status = "REPAIRED"
	elif unlocked:
		status = "START  ·  +%d ★" % int(q.get("points", 25))
	# Premium: unlocked status stays a light chip so it never competes with OPEN.
	if unlocked and not cleared:
		box.add_child(UIKit.make_stat_chip(status, accent, 18))
	else:
		box.add_child(UIKit.make_pill(status, "collected" if cleared else ("next" if unlocked else "locked")))

	if not unlocked:
		box.add_child(UIKit.make_label("Repair the previous piece first.", 16, UIKit.MUTED))
	else:
		var tap := UIKit.make_button("OPEN", "green" if cleared else "orange", 22)
		tap.custom_minimum_size = Vector2(0, 88)
		tap.name = "OpenPiece%d" % (index + 1)
		tap.pressed.connect(func(): _open_piece(q, unlocked))
		box.add_child(tap)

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
	Flow.return_scene = "res://scenes/mastery/mastery.tscn"
	change_scene("res://scenes/play/play.tscn")

func _animate_next() -> void:
	var next := SaveService.next_level("mastery")
	if next < 1:
		return
	var panel = _cards.get(next - 1)
	if panel is PanelContainer:
		var tween := create_tween().set_loops()
		tween.tween_property(panel, "modulate", Color(1.06, 1.06, 1.0, 1.0), 0.8)
		tween.tween_property(panel, "modulate", Color.WHITE, 0.8)
