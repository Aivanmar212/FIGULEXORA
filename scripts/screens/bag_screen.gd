class_name BagScreen
extends FigulexoraScreen
## EXPLORER BAG — the 12 items visible in the PDF (sections: ADVENTURE TOOLS /
## LANGUAGE CARDS / JOURNEY ITEMS). Statuses are derived from the save where real;
## items gated by Phase-4 progress show their honest locked/next state.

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
	top.add_child(UIKit.make_label("EXPLORER BAG", 52, UIKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT))
	top.add_child(_hspacer())
	var back := UIKit.make_medallion("←", UIKit.WOOD_LIGHT, 96.0)
	back.name = "BackButton"
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/home/home.tscn"))
	top.add_child(back)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 10)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var current_group := ""
	for item in GameData.bag_items():
		if String(item["group"]) != current_group:
			current_group = String(item["group"])
			list.add_child(UIKit.make_label(current_group, 28, Color("#FFF3D6"), HORIZONTAL_ALIGNMENT_LEFT))
		list.add_child(_item_card(item))
	var collected := 0
	for item in GameData.bag_items():
		if String(item["status"]) == "collected":
			collected += 1
	var footer := UIKit.make_label("Items collected: %d / %d · unlocks sync with progress in Phase 4." % [collected, GameData.bag_items().size()], 20, Color("#DFF3FF", 0.75))
	column.add_child(footer)

func _item_card(item: Dictionary) -> PanelContainer:
	var card := UIKit.make_parchment()
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	card.add_child(box)
	var status := String(item["status"])
	var status_style := status
	var swatch := PanelContainer.new()
	var sstyle := StyleBoxFlat.new()
	match status:
		"collected": sstyle.bg_color = UIKit.JUNGLE
		"next": sstyle.bg_color = UIKit.GOLD
		_: sstyle.bg_color = Color("#8E8E8E")
	sstyle.border_color = UIKit.WOOD_DARK
	sstyle.set_border_width_all(5)
	sstyle.set_corner_radius_all(16)
	sstyle.content_margin_left = 16
	sstyle.content_margin_right = 16
	sstyle.content_margin_top = 16
	sstyle.content_margin_bottom = 16
	swatch.add_theme_stylebox_override("panel", sstyle)
	var glyph := UIKit.make_label("✓" if status == "collected" else ("★" if status == "next" else "🔒"), 40, Color("#FFFDF2"))
	swatch.add_child(glyph)
	box.add_child(swatch)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 2)
	box.add_child(text)
	text.add_child(UIKit.make_label(String(item["name"]), 28, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	text.add_child(UIKit.wrap_label(String(item["desc"]), 19, UIKit.INK))
	var pill := UIKit.make_label(status.to_upper(), 21, UIKit.JUNGLE if status == "collected" else (Color("#B0700B") if status == "next" else UIKit.INK))
	box.add_child(pill)
	return card

func _hspacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
