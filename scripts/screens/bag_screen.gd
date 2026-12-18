class_name BagScreen
extends FigulexoraScreen
## Explorer Bag (2D, client flow): grid layout, grouped items, locked grayed out.

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_fantasy_page.svg")
	add_scrim(0.40)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var content := build_page("EXPLORER BAG", "Everything you have gathered so far", _on_back)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	var root_list := VBoxContainer.new()
	root_list.add_theme_constant_override("separation", 14)
	root_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(root_list)

	var items: Array = GameData.bag_items()
	var groups: Dictionary = {}
	var order: Array = []
	for item in items:
		var g := String(item.get("group", "ITEMS"))
		if not groups.has(g):
			groups[g] = []
			order.append(g)
		groups[g].append(item)

	for g in order:
		root_list.add_child(UIKit.make_section_header(g.to_upper(), UIKit.GOLD))
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 16)
		grid.add_theme_constant_override("v_separation", 16)
		root_list.add_child(grid)
		for item in groups[g]:
			grid.add_child(_item_card(item))

	var collected := 0
	for item in items:
		if String(item.get("status", "")) == "collected":
			collected += 1
	content.add_child(UIKit.make_label("Items collected: %d / %d" % [collected, items.size()], 20, Color(1, 1, 1, 0.85)))

func _item_card(item: Dictionary) -> PanelContainer:
	var status := String(item.get("status", "locked"))
	var locked := status == "locked"
	var accent := UIKit.JUNGLE if status == "collected" else (UIKit.GOLD if status == "next" else UIKit.LOCKED)
	var panel := UIKit.make_game_card(accent if not locked else Color("transparent"), UIKit.RADIUS_MD)
	panel.custom_minimum_size = Vector2(0, 116)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)

	var swatch := PanelContainer.new()
	swatch.custom_minimum_size = Vector2(68, 68)
	swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color(accent.r, accent.g, accent.b, 0.16) if not locked else Color("#EEF2F8")
	ss.set_corner_radius_all(UIKit.RADIUS_SM)
	ss.anti_aliasing = true
	swatch.add_theme_stylebox_override("panel", ss)
	swatch.add_child(UIKit.make_label("✓" if status == "collected" else ("★" if status == "next" else "🔒"), 28, accent))
	row.add_child(swatch)

	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override("separation", 2)
	row.add_child(text)
	text.add_child(UIKit.make_display(String(item.get("name", "")), 24, UIKit.NAVY if not locked else UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	text.add_child(UIKit.wrap_label(String(item.get("desc", "")), 18, UIKit.INK if not locked else UIKit.MUTED))
	row.add_child(UIKit.make_pill(status.to_upper(), "collected" if status == "collected" else ("next" if status == "next" else "locked")))
	return panel

func _on_back() -> void:
	AudioManager.play_close()
	var target := Flow.return_scene if Flow.return_scene != "" else "res://scenes/home/home.tscn"
	Flow.return_scene = ""
	change_scene(target)
