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

static func make_medallion(glyph: String, accent: Color = WOOD_LIGHT, size: float = 108.0) -> Button:
	var button := Button.new()
	button.text = glyph
	var style := StyleBoxFlat.new()
	style.bg_color = WOOD_MID
	style.border_color = accent
	style.set_border_width_all(6)
	style.set_corner_radius_all(9999)
	style.shadow_color = Color(0, 0, 0, 0.5)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 5)
	for state in ["normal", "hover"]:
		button.add_theme_stylebox_override(state, style)
	var pressed := StyleBoxFlat.new()
	pressed.bg_color = WOOD_MID.darkened(0.15)
	pressed.border_color = accent
	pressed.set_border_width_all(6)
	pressed.set_corner_radius_all(9999)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#FFF3D6"))
	button.add_theme_font_size_override("font_size", int(size * 0.42))
	button.custom_minimum_size = Vector2(size, size)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return button

static func make_plank_button(text: String, icon_text: String = "", font_size: int = 28) -> Button:
	var button := Button.new()
	var full := (icon_text + "  " + text) if icon_text != "" else text
	button.text = full
	var normal := StyleBoxFlat.new()
	normal.bg_color = WOOD_MID
	normal.border_color = WOOD_DARK
	normal.set_border_width_all(5)
	normal.set_corner_radius_all(14)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	normal.shadow_color = Color(0, 0, 0, 0.45)
	normal.shadow_size = 8
	normal.shadow_offset = Vector2(0, 6)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	var pressed := StyleBoxFlat.new()
	pressed.bg_color = WOOD_MID.darkened(0.18)
	pressed.border_color = GOLD
	pressed.set_border_width_all(5)
	pressed.set_corner_radius_all(14)
	pressed.content_margin_left = 18
	pressed.content_margin_right = 18
	pressed.content_margin_top = 10
	pressed.content_margin_bottom = 10
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#FFF3D6"))
	button.add_theme_color_override("font_outline_color", WOOD_DARK)
	button.add_theme_constant_override("outline_size", 4)
	button.add_theme_font_size_override("font_size", font_size)
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return button

static func make_progress_bar(value: int, max_value: int, fill: Color) -> Control:
	var bar := ProgressBar.new()
	bar.max_value = float(max_value)
	bar.value = float(clampi(value, 0, max_value))
	bar.show_percentage = true
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.15, 0.12, 0.06, 0.9)
	bg.set_corner_radius_all(999)
	bar.add_theme_stylebox_override("background", bg)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.set_corner_radius_all(999)
	bar.add_theme_stylebox_override("fill", fg)
	bar.add_theme_font_size_override("font_size", 22)
	bar.custom_minimum_size = Vector2(0, 44)
	return bar

static func wrap_label(text: String, font_size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := make_label(text, font_size, color, align)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label
