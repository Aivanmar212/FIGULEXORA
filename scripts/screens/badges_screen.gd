class_name BadgesScreen
extends FigulexoraScreen
## My Badges (2D, client flow): 5 badges in a grid; locked grayed out.

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_fantasy_page.svg")
	add_scrim(0.40)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var content := build_page("MY BADGES", "Collect them all on your journey", _on_back)

	var badges: Array = GameData.badges()
	var earned_count := 0
	for b in badges:
		if SaveService.badge_earned(String(b.get("id", ""))):
			earned_count += 1
	var chip_row := HBoxContainer.new()
	chip_row.add_child(UIKit.make_stat_chip("BADGES EARNED  %d / %d" % [earned_count, badges.size()], UIKit.GOLD, 20))
	chip_row.add_child(UIKit.make_spacer_h())
	content.add_child(chip_row)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 20)
	center.add_child(grid)

	for badge in badges:
		grid.add_child(_badge_card(badge))

func _badge_card(badge: Dictionary) -> PanelContainer:
	var bid := String(badge.get("id", ""))
	var earned := SaveService.badge_earned(bid)
	var accent := Color(String(badge.get("color", "#8E8E8E"))) if earned else Color("#B9AE97")
	var panel := UIKit.make_game_card(accent if earned else Color("transparent"), UIKit.RADIUS_LG)
	panel.custom_minimum_size = Vector2(430, 250)
	# Locked cards keep full text contrast; only the medal + pill read as locked.
	if not earned:
		var locked_style := panel.get_theme_stylebox("panel") as StyleBoxFlat
		locked_style.bg_color = Color("#F1E9D8")
		locked_style.border_color = Color(0.79, 0.70, 0.53, 0.55)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var medal := PanelContainer.new()
	medal.custom_minimum_size = Vector2(84, 84)
	var ms := StyleBoxFlat.new()
	ms.bg_color = accent if earned else Color("#EDF1F7")
	ms.set_corner_radius_all(999)
	ms.anti_aliasing = true
	ms.shadow_color = Color(0.05, 0.12, 0.25, 0.18)
	ms.shadow_size = 10
	ms.shadow_offset = Vector2(0, 4)
	medal.add_theme_stylebox_override("panel", ms)
	medal.add_child(UIKit.make_label("★" if earned else "🔒", 40, Color("#FFFDF2") if earned else UIKit.LOCKED))
	var mrow := CenterContainer.new()
	mrow.add_child(medal)
	box.add_child(mrow)

	box.add_child(UIKit.make_display(String(badge.get("name", "")), 26, UIKit.NAVY if earned else Color("#4F5560")))
	box.add_child(UIKit.wrap_label(String(badge.get("condition", "")), 18, UIKit.INK if earned else Color("#5D5A52"), HORIZONTAL_ALIGNMENT_CENTER))
	var status := UIKit.make_pill("EARNED" if earned else "LOCKED", "collected" if earned else "locked")
	var srow := CenterContainer.new()
	srow.add_child(status)
	box.add_child(srow)
	return panel

func _on_back() -> void:
	AudioManager.play_close()
	var target := Flow.return_scene if Flow.return_scene != "" else "res://scenes/home/home.tscn"
	Flow.return_scene = ""
	change_scene(target)
