class_name UIKit
extends RefCounted
## Shared UI building blocks for the FIGULEXORA prototype.
## Colors sampled from the PDF art direction (cream/navy/jungle/gold).

const CREAM := Color("#F5E9C8")
const PARCHMENT_EDGE := Color("#C9B478")
const WOOD_DARK := Color("#5C3A1E")
const WOOD_MID := Color("#8A5A2B")
const WOOD_LIGHT := Color("#B07B3F")
const NAVY := Color("#1F3A93")
const SKY := Color("#2E8BD0")
const JUNGLE := Color("#3FA34D")
const ORANGE := Color("#F28C28")
const GOLD := Color("#FFC93C")
const RED := Color("#E2483C")
const INK := Color("#2A2418")

static func style_parchment(radius: int = 22, border_width: int = 6) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = CREAM
	box.border_color = WOOD_DARK
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 28
	box.content_margin_right = 28
	box.content_margin_top = 20
	box.content_margin_bottom = 20
	box.shadow_color = Color(0.16, 0.1, 0.04, 0.55)
	box.shadow_size = 16
	box.shadow_offset = Vector2(0, 10)
	return box

static func style_primary(kind: String = "orange") -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	match kind:
		"orange":
			box.bg_color = ORANGE
			box.border_color = WOOD_DARK
		"blue":
			box.bg_color = SKY
			box.border_color = NAVY
		"green":
			box.bg_color = JUNGLE
			box.border_color = WOOD_DARK
		_:
			box.bg_color = ORANGE
			box.border_color = WOOD_DARK
	box.set_border_width_all(5)
	box.set_corner_radius_all(18)
	box.content_margin_left = 26
	box.content_margin_right = 26
	box.content_margin_top = 14
	box.content_margin_bottom = 14
	box.shadow_color = Color(0, 0, 0, 0.45)
	box.shadow_size = 10
	box.shadow_offset = Vector2(0, 6)
	return box

static func make_button(text: String, kind: String = "orange", font_size: int = 34) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_stylebox_override("normal", style_primary(kind))
	button.add_theme_stylebox_override("hover", style_primary(kind))
	var pressed_box := style_primary(kind)
	pressed_box.bg_color = pressed_box.bg_color.darkened(0.18)
	button.add_theme_stylebox_override("pressed", pressed_box)
	var disabled_box := style_primary("green")
	disabled_box.bg_color = Color(0.5, 0.5, 0.5)
	button.add_theme_stylebox_override("disabled", disabled_box)
	button.add_theme_color_override("font_color", Color("#FFF7E6"))
	button.add_theme_color_override("font_outline_color", WOOD_DARK)
	button.add_theme_constant_override("outline_size", 6)
	button.add_theme_font_size_override("font_size", font_size)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return button

static func make_label(text: String, font_size: int = 30, color: Color = INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = align
	return label

static func make_chip(text: String, accent: Color = GOLD) -> PanelContainer:
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.09, 0.1, 0.08, 0.82)
	box.border_color = accent
	box.set_border_width_all(3)
	box.set_corner_radius_all(999)
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", box)
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color("#FFE98A"))
	panel.add_child(label)
	return panel

static func make_parchment() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style_parchment())
	return panel
