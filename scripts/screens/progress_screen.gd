class_name ProgressScreen
extends FigulexoraScreen
## MY PROGRESS — real metrics from the save (landscape 2-column composition).
## Per-figure 30/30/30/5 ledgers arrive with the Phase-4 schema; until then the
## figure bars read 0/30 and say so honestly; summary stats (points/accuracy/streak)
## are fully live.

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
	margin.add_theme_constant_override("margin_top", m.top + 14)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 14)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	var top := HBoxContainer.new()
	column.add_child(top)
	top.add_child(UIKit.make_label("MY PROGRESS", 52, UIKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT))
	top.add_child(_hspacer())
	var back := UIKit.make_medallion("←", UIKit.WOOD_LIGHT, 96.0)
	back.name = "BackButton"
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/home/home.tscn"))
	top.add_child(back)

	var two_col := HBoxContainer.new()
	two_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	two_col.add_theme_constant_override("separation", 22)
	column.add_child(two_col)

	# ---- left column: adventure progress ----
	var left := UIKit.make_parchment()
	left.custom_minimum_size = Vector2(760, 0)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var left_box := VBoxContainer.new()
	left_box.add_theme_constant_override("separation", 10)
	left.add_child(left_box)
	left_box.add_child(UIKit.make_label("ADVENTURE PROGRESS", 32, UIKit.NAVY))
	for entry in [["SIMILE — Tagongon Jungle Trail", 0, 30, UIKit.JUNGLE],
				  ["METAPHOR — Tagbina River", 0, 30, UIKit.SKY],
				  ["PERSONIFICATION — Repair Yard", 0, 30, UIKit.ORANGE],
				  ["MASTERY — The Torn Map", 0, 5, UIKit.GOLD]]:
		left_box.add_child(UIKit.wrap_label(String(entry[0]), 22, UIKit.INK))
		left_box.add_child(UIKit.make_progress_bar(int(entry[1]), int(entry[2]), entry[3] as Color))
	left_box.add_child(UIKit.make_label("Figure totals sync with your save in Phase 4 — shown here honestly as 0/total.", 18, UIKit.INK))
	two_col.add_child(left)

	# ---- right column: quick summary ----
	var right := UIKit.make_parchment()
	right.custom_minimum_size = Vector2(620, 0)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var right_box := VBoxContainer.new()
	right_box.add_theme_constant_override("separation", 14)
	right.add_child(right_box)
	right_box.add_child(UIKit.make_label("QUICK SUMMARY", 32, UIKit.NAVY))
	var p := SaveService.progress_summary()
	var answered := int(p["answered"])
	var correct := int(p["correct"])
	var wrong := int(p["wrong"])
	var accuracy := 0
	if answered > 0:
		accuracy = int(round(100.0 * float(correct) / float(answered)))
	for line in [["Points", str(int(p["points"]))],
				["Correct answers", str(correct)],
				["Wrong answers", str(wrong)],
				["Accuracy", "%d%%" % accuracy],
				["Best streak", str(int(p["best_streak"]))]]:
		var row := HBoxContainer.new()
		var name := UIKit.make_label(String(line[0]), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name)
		row.add_child(UIKit.make_label(String(line[1]), 26, UIKit.NAVY, HORIZONTAL_ALIGNMENT_RIGHT))
		right_box.add_child(row)
	right_box.add_child(UIKit.wrap_label("Wrong answers never cost points. Practice makes perfect — every try teaches something.", 20, UIKit.INK))
	two_col.add_child(right)

	var footer := UIKit.make_label("Detailed feedback (attempts per level) arrives with Phase 4 content.", 19, Color("#DFF3FF", 0.75))
	column.add_child(footer)

func _hspacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
