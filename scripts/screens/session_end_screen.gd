class_name SessionEndScreen
extends FigulexoraScreen
## S35 SESSION END — fires exactly once per session after PLAY completion.
## Copy is the client session ending (sessions.json), with mission-complete
## banners and the next-session hand-off.

var _sess: Dictionary = {}

func _ready() -> void:
	super()
	_sess = Flow.session()
	if _sess.is_empty():
		Flow.set_session(1)
		_sess = Flow.session()
	add_backdrop("res://assets/art/backgrounds/bg_ending.svg")
	add_scrim(0.18)
	AudioManager.play_complete()
	SaveService.mark_ending_seen(String(_sess.get("id", "")))
	_build()

func _build() -> void:
	var ending: Dictionary = _sess.get("ending", {})
	var figure := String(_sess.get("figure", ""))
	var mission_done := Progress.mission_complete(figure)

	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 90)
	margin.add_theme_constant_override("margin_right", m.right + 90)
	margin.add_theme_constant_override("margin_top", m.top + 24)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 24)
	add_child(margin)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	column.add_child(UIKit.make_spacer_v(0.4))

	var kicker := "SESSION %d COMPLETE" % int(_sess.get("number", 1))
	if mission_done:
		kicker = "%s MISSION COMPLETE!" % Content.figure_title(figure)
	var chip_row := HBoxContainer.new()
	chip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	chip_row.add_child(UIKit.make_chip(kicker, UIKit.GOLD, 22))
	column.add_child(chip_row)

	var title := UIKit.make_outlined(String(ending.get("title", "Great job, Explorer!")), 58, Color("#FFF3D6"), Color("#2A2418"))
	column.add_child(title)

	var panel := UIKit.make_parchment()
	panel.custom_minimum_size = Vector2(1320, 0)
	column.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 380)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	scroll.add_child(box)
	var lines: Array = ending.get("lines", [])
	for line in lines:
		box.add_child(UIKit.wrap_label(String(line), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))

	# mission badge banner
	if mission_done:
		var badge_text := _badge_text(figure)
		if badge_text != "":
			var badge_panel := PanelContainer.new()
			var bstyle := StyleBoxFlat.new()
			bstyle.bg_color = Color("#FFE9A8")
			bstyle.border_color = UIKit.GOLD
			bstyle.set_border_width_all(4)
			bstyle.set_corner_radius_all(14)
			bstyle.content_margin_left = 20
			bstyle.content_margin_right = 20
			bstyle.content_margin_top = 10
			bstyle.content_margin_bottom = 10
			badge_panel.add_theme_stylebox_override("panel", bstyle)
			badge_panel.add_child(UIKit.make_label("★ " + badge_text, 26, UIKit.WOOD_DARK))
			column.add_child(badge_panel)

	column.add_child(UIKit.make_spacer_v(0.6))

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 20)
	column.add_child(actions)
	var map := UIKit.make_button("MISSION MAP", "blue", 28)
	map.name = "MissionMapButton"
	map.custom_minimum_size = Vector2(280, 92)
	map.pressed.connect(func():
		AudioManager.play_close()
		change_scene("res://scenes/mission_map/mission_map.tscn"))
	actions.add_child(map)
	var primary := UIKit.make_button(String(ending.get("next_label", "CONTINUE")), "orange", 32)
	primary.name = "NextButton"
	primary.custom_minimum_size = Vector2(560, 100)
	primary.pressed.connect(_on_next)
	actions.add_child(primary)

func _badge_text(figure: String) -> String:
	match figure:
		"simile":
			return "Jungle Trail Explorer badge earned!"
		"metaphor":
			return "River Routine Explorer badge earned!"
		"personification":
			if Progress.mission_complete("simile") and Progress.mission_complete("metaphor"):
				return "Map Master badge earned!"
			return "Personification mission complete!"
		"mastery":
			return "Journey Home Hero badge earned!"
	return ""

func _on_next() -> void:
	AudioManager.play_select()
	var ending: Dictionary = _sess.get("ending", {})
	var next_id := String(ending.get("next_session", ""))
	if next_id == "":
		change_scene("res://scenes/finale/finale.tscn")
		return
	var next_sess: Dictionary = Content.session_by_id(next_id)
	if next_sess.is_empty():
		change_scene("res://scenes/world_map/world_map.tscn")
		return
	var figure := String(next_sess.get("figure", ""))
	if String(_sess.get("figure", "")) == figure:
		Flow.set_session(int(next_sess.get("number", 1)))
		Flow.entry_level = 0
		change_scene("res://scenes/session_hub/session_hub.tscn")
		return
	Flow.figure = figure
	Flow.entry_level = 0
	if figure == "mastery":
		change_scene("res://scenes/mastery/mastery.tscn")
	else:
		change_scene("res://scenes/mission_map/mission_map.tscn")
