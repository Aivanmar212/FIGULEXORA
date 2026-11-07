class_name ProgressScreen
extends FigulexoraScreen
## MY PROGRESS — live metrics from the M3 save schema (landscape 2-column).
## Left: per-figure mission ledgers + the three 10-level session bands.
## Right: quick summary and the honest ANSWER RECORD (1st/2nd/3rd attempt).

const FIGURES := [
	["simile", "SIMILE — Tagongon Jungle Trail", Color("#3FA34D")],
	["metaphor", "METAPHOR — Tagbina River", Color("#2E8BD0")],
	["personification", "PERSONIFICATION — Repair Site", Color("#F28C28")],
	["mastery", "MASTERY — The Torn Map", Color("#FFC93C")],
]

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	add_scrim(0.42)
	AudioManager.play_open()
	var m := safe_margins()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 30)
	margin.add_theme_constant_override("margin_right", m.right + 30)
	margin.add_theme_constant_override("margin_top", m.top + 12)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 12)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	column.add_child(top)
	top.add_child(UIKit.make_label("MY PROGRESS", 50, UIKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT))
	top.add_child(UIKit.make_chip("%d / %d CHALLENGES" % [Progress.total_cleared(), Progress.total_questions()], UIKit.GOLD, 20))
	top.add_child(_hspacer())
	var back := UIKit.make_medallion("←", UIKit.WOOD_LIGHT, 88.0)
	back.name = "BackButton"
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/home/home.tscn"))
	top.add_child(back)

	var two_col := HBoxContainer.new()
	two_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	two_col.add_theme_constant_override("separation", 20)
	column.add_child(two_col)

	# ---- left column: adventure progress ----
	var left := UIKit.make_parchment()
	left.custom_minimum_size = Vector2(880, 0)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var left_box := VBoxContainer.new()
	left_box.add_theme_constant_override("separation", 6)
	left.add_child(left_box)
	left_box.add_child(UIKit.make_label("ADVENTURE PROGRESS", 30, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	for entry in FIGURES:
		var figure := String(entry[0])
		var title := String(entry[1])
		var accent: Color = entry[2]
		var cleared := Progress.cleared(figure)
		var total := Progress.total(figure)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var name_label := UIKit.make_label(title, 21, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		var state := Progress.region_state(figure)
		var tag := "COMPLETE" if state == "complete" else ("OPEN" if state == "open" else "LOCKED")
		row.add_child(UIKit.make_label("%d / %d · %s" % [cleared, total, tag], 20, accent if state != "locked" else UIKit.LOCKED, HORIZONTAL_ALIGNMENT_RIGHT))
		left_box.add_child(row)
		left_box.add_child(UIKit.make_progress_bar(cleared, total, accent if state != "locked" else UIKit.LOCKED, 26))
		if figure != "mastery":
			var bands := HBoxContainer.new()
			bands.add_theme_constant_override("separation", 10)
			for sess in Content.sessions_for_figure(figure):
				var band_done := 0
				for q in Content.session_questions(sess):
					if SaveService.is_cleared(String(q.get("question_id", ""))):
						band_done += 1
				bands.add_child(UIKit.make_chip("BAND %d · %d/10" % [int(sess.get("number", 1)) - (0 if figure == "simile" else (3 if figure == "metaphor" else 6)), band_done], accent, 16))
			left_box.add_child(bands)
	two_col.add_child(left)

	# ---- right column: summary + answer record ----
	var right := UIKit.make_parchment()
	right.custom_minimum_size = Vector2(660, 0)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var right_box := VBoxContainer.new()
	right_box.add_theme_constant_override("separation", 8)
	right.add_child(right_box)
	right_box.add_child(UIKit.make_label("QUICK SUMMARY", 30, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))

	var p := SaveService.progress_summary()
	var answered := int(p["answered"])
	var correct := int(p["correct"])
	var wrong := int(p["wrong"])
	var accuracy := 0
	if answered > 0:
		accuracy = int(round(100.0 * float(correct) / float(answered)))
	for line in [["Points", str(SaveService.active_points())],
				["Correct answers", str(correct)],
				["Wrong answers", str(wrong)],
				["Accuracy", "%d%%" % accuracy],
				["Best streak", str(int(p["best_streak"]))]]:
		var row := HBoxContainer.new()
		var label_name := UIKit.make_label(String(line[0]), 23, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
		label_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label_name)
		row.add_child(UIKit.make_label(String(line[1]), 25, UIKit.NAVY, HORIZONTAL_ALIGNMENT_RIGHT))
		right_box.add_child(row)

	right_box.add_child(UIKit.make_label("ANSWER RECORD", 26, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	var record := _merged_record()
	var record_rows := [
		["First try", int(record["first"]), UIKit.JUNGLE],
		["Second try", int(record["second"]), UIColorSky()],
		["Third try or later", int(record["third"]), UIKit.ORANGE],
		["Not yet solved", int(record["unresolved"]), UIKit.LOCKED],
	]
	for line in record_rows:
		var row2 := HBoxContainer.new()
		row2.add_theme_constant_override("separation", 10)
		var dot := UIKit.make_label("■", 24, line[2] as Color, HORIZONTAL_ALIGNMENT_LEFT)
		row2.add_child(dot)
		var text := UIKit.make_label(String(line[0]), 21, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row2.add_child(text)
		row2.add_child(UIKit.make_label(str(int(line[1])), 23, UIKit.NAVY, HORIZONTAL_ALIGNMENT_RIGHT))
		right_box.add_child(row2)
	right_box.add_child(UIKit.wrap_label("Wrong answers never cost points. Every retry is unlimited — the record simply shows how the journey went.", 18, UIKit.INK))
	right_box.add_child(UIKit.make_spacer_v())
	right_box.add_child(UIKit.make_chip("★ %d / 5 CHAPTERS COMPLETE" % Progress.chapter_stars(), UIKit.GOLD, 18))
	two_col.add_child(right)

	var footer := UIKit.make_label("Live save data · solo points are shared across the journey; in Group mode each player keeps their own score.", 18, Color("#DFF3FF", 0.8))
	column.add_child(footer)

func _merged_record() -> Dictionary:
	var out := {"first": 0, "second": 0, "third": 0, "unresolved": 0, "attempts": 0}
	for figure in ["simile", "metaphor", "personification", "mastery"]:
		var part := Progress.answer_record(figure)
		for key in out:
			out[key] = int(out[key]) + int(part.get(key, 0))
	return out

func UIColorSky() -> Color:
	return Color("#2E8BD0")

func _hspacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
