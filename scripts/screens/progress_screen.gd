class_name ProgressScreen
extends FigulexoraScreen
## My Progress (2D, client flow): overall progress plus per-figure breakdown.

const FIGURES := ["simile", "metaphor", "personification", "mastery"]

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_fantasy_page.svg")
	add_scrim(0.40)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var content := build_page("MY PROGRESS", "Track your adventure so far", _on_back)

	var two_col := HBoxContainer.new()
	two_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	two_col.add_theme_constant_override("separation", 16)
	content.add_child(two_col)

	# Left: overall
	var left := UIKit.make_ribbon_card(UIKit.JUNGLE, UIKit.RADIUS_LG)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.85
	two_col.add_child(left)
	var lv := VBoxContainer.new()
	left.add_child(lv)
	lv.add_theme_constant_override("separation", 12)
	lv.add_child(UIKit.make_eyebrow("OVERALL PROGRESS"))
	var total_cleared := Progress.total_cleared()
	var total_questions := maxi(1, Progress.total_questions())
	var overall_pct := int(round(100.0 * float(total_cleared) / float(total_questions)))
	var pct_row := HBoxContainer.new()
	pct_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lv.add_child(pct_row)
	var pct := UIKit.make_display("%d%%" % overall_pct, 72, UIKit.JUNGLE_DEEP)
	pct_row.add_child(pct)
	lv.add_child(UIKit.make_progress_bar(total_cleared, total_questions, UIKit.JUNGLE, 30))
	lv.add_child(UIKit.make_label("%d / %d CHALLENGES CLEARED" % [total_cleared, total_questions], 20, UIKit.MUTED))
	lv.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))
	lv.add_child(UIKit.make_stat_chip("★ %d POINTS" % SaveService.active_points(), UIKit.GOLD, 22))
	lv.add_child(UIKit.make_stat_chip("CHAPTERS  %d / 5" % Progress.chapter_stars(), UIKit.BLUE, 20))
	lv.add_child(UIKit.make_spacer_v())

	# Right: breakdown (scrolls independently)
	var right := UIKit.make_game_card(Color("transparent"), UIKit.RADIUS_LG)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.15
	two_col.add_child(right)
	var rscroll := ScrollContainer.new()
	rscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(rscroll)
	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.add_theme_constant_override("separation", 12)
	rscroll.add_child(rv)
	rv.add_child(UIKit.make_eyebrow("DETAILED BREAKDOWN"))
	for figure in FIGURES:
		var cleared := Progress.cleared(figure)
		var total := maxi(1, Progress.total(figure))
		var pctv := int(round(100.0 * float(cleared) / float(total)))
		var accent := Content.figure_color(figure)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var name_l := UIKit.make_display(Content.figure_title(figure), 22, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT)
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_l)
		row.add_child(UIKit.make_label("%d%%  (%d/%d)" % [pctv, cleared, total], 20, accent.darkened(0.1), HORIZONTAL_ALIGNMENT_RIGHT))
		rv.add_child(row)
		rv.add_child(UIKit.make_progress_bar(cleared, total, accent, 20))

	rv.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))
	rv.add_child(UIKit.make_eyebrow("BADGES"))
	for badge in GameData.badges():
		var earned := SaveService.badge_earned(String(badge.get("id", "")))
		var brow := HBoxContainer.new()
		brow.add_theme_constant_override("separation", 10)
		var mark := UIKit.make_label("★" if earned else "○", 22, UIKit.GOLD if earned else UIKit.LOCKED)
		mark.custom_minimum_size = Vector2(30, 0)
		brow.add_child(mark)
		var bname := UIKit.make_label(String(badge.get("name", "")), 20, UIKit.INK if earned else UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		bname.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		brow.add_child(bname)
		brow.add_child(UIKit.make_pill("EARNED" if earned else "LOCKED", "collected" if earned else "locked"))
		rv.add_child(brow)

	rv.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))
	rv.add_child(UIKit.make_eyebrow("ANSWER SCALE"))
	for figure in FIGURES:
		var rec: Dictionary = Progress.answer_record(figure)
		var rrow := HBoxContainer.new()
		rrow.add_theme_constant_override("separation", 8)
		var rl := UIKit.make_label(Content.figure_title(figure), 19, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
		rl.custom_minimum_size = Vector2(190, 0)
		rrow.add_child(rl)
		rrow.add_child(UIKit.make_label("1st:%d  2nd:%d  3rd:%d  Unresolved:%d" % [int(rec.get("first", 0)), int(rec.get("second", 0)), int(rec.get("third", 0)), int(rec.get("unresolved", 0))], 18, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
		rv.add_child(rrow)

func _on_back() -> void:
	AudioManager.play_close()
	var target := Flow.return_scene if Flow.return_scene != "" else "res://scenes/home/home.tscn"
	Flow.return_scene = ""
	change_scene(target)
