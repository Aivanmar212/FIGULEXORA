class_name BadgesScreen
extends FigulexoraScreen
## MY BADGES — the five badges (PDF names, ratified D-11). Earned/locked from the save.
## Every badge is evaluated from the live M3 save (missions, correct answers, mastery).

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
	top.add_child(UIKit.make_label("MY BADGES", 52, UIKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT))
	top.add_child(_hspacer())
	var back := UIKit.make_medallion("←", UIKit.WOOD_LIGHT, 96.0)
	back.name = "BackButton"
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/home/home.tscn"))
	top.add_child(back)

	var earned_count := 0
	for badge in GameData.badges():
		if SaveService.badge_earned(String(badge["id"])):
			earned_count += 1
	var medallion := UIKit.make_chip("BADGES EARNED:  %d / 5" % earned_count, UIKit.GOLD)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(medallion)
	column.add_child(row)
	column.add_child(UIKit.make_label("Help the survivors on their way home — each badge marks one step closer.", 23, Color("#FFF3D6")))

	var grid := HBoxContainer.new()
	grid.alignment = BoxContainer.ALIGNMENT_CENTER
	grid.add_theme_constant_override("separation", 18)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(grid)
	for badge in GameData.badges():
		grid.add_child(_badge_card(badge))

func _badge_card(badge: Dictionary) -> PanelContainer:
	var earned := SaveService.badge_earned(String(badge["id"]))
	var card := UIKit.make_parchment()
	card.custom_minimum_size = Vector2(310, 400)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)
	var medal := PanelContainer.new()
	var mstyle := StyleBoxFlat.new()
	mstyle.bg_color = Color(String(badge["color"])) if earned else Color("#8E8E8E")
	mstyle.border_color = UIKit.WOOD_DARK
	mstyle.set_border_width_all(6)
	mstyle.set_corner_radius_all(9999)
	mstyle.content_margin_left = 18
	mstyle.content_margin_right = 18
	mstyle.content_margin_top = 18
	mstyle.content_margin_bottom = 18
	medal.add_theme_stylebox_override("panel", mstyle)
	var glyph := UIKit.make_label("★" if earned else "🔒", 62, Color("#FFFDF2"))
	medal.add_child(glyph)
	var medal_row := HBoxContainer.new()
	medal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	medal_row.add_child(medal)
	box.add_child(medal_row)
	box.add_child(UIKit.make_label(String(badge["name"]), 30, UIKit.NAVY))
	var cond := UIKit.wrap_label(String(badge["condition"]), 19, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(cond)
	var pill := UIKit.make_label("EARNED!" if earned else "LOCKED", 22, UIKit.JUNGLE if earned else UIKit.INK)
	box.add_child(pill)
	return card

func _hspacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
