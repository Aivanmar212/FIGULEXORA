class_name UIKit
extends RefCounted
## FIGULEXORA shared UI kit — premium blue/yellow Y2K adventure styling.
## Palette sampled from the client PDF (cream parchment, navy, sky blue,
## jungle green, orange, gold, wood browns).

const CREAM := Color("#F7EED4")
const CREAM_DEEP := Color("#EFE0B8")
const PARCHMENT_EDGE := Color("#C9A85C")
const WOOD_DARK := Color("#4A2C14")
const WOOD_MID := Color("#8A5A2B")
const WOOD_LIGHT := Color("#B07B3F")
const NAVY := Color("#17357F")
const NAVY_LIGHT := Color("#2B4FA2")
const SKY := Color("#2E8BD0")
const SKY_LIGHT := Color("#8FC8EE")
const JUNGLE := Color("#3FA34D")
const JUNGLE_DEEP := Color("#237347")
const ORANGE := Color("#F28C28")
const GOLD := Color("#FFC93C")
const PINK := Color("#E2488C")
const RED := Color("#D93B32")
const INK := Color("#2A2418")
const MUTED := Color("#6E5B3E")
const LOCKED := Color("#8D8D86")

static func display_font() -> Font:
	var t = ThemeBootstrap.display_font
	return t if t != null else ThemeDB.fallback_font

static func body_font() -> Font:
	var t = ThemeBootstrap.body_font
	return t if t != null else ThemeDB.fallback_font

## ------------------------------------------------------------------ styles
static func style_parchment(radius: int = 24, border_width: int = 6) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = CREAM
	box.border_color = WOOD_DARK
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 28
	box.content_margin_right = 28
	box.content_margin_top = 20
	box.content_margin_bottom = 20
	box.shadow_color = Color(0.12, 0.07, 0.02, 0.55)
	box.shadow_size = 18
	box.shadow_offset = Vector2(0, 10)
	return box

static func style_wood(radius: int = 20, border_width: int = 6) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = WOOD_MID
	box.border_color = WOOD_DARK
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 26
	box.content_margin_right = 26
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	box.shadow_color = Color(0, 0, 0, 0.5)
	box.shadow_size = 12
	box.shadow_offset = Vector2(0, 7)
	return box

static func style_primary(kind: String = "orange") -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	match kind:
		"orange":
			box.bg_color = ORANGE
			box.border_color = Color("#A85E12")
		"blue":
			box.bg_color = SKY
			box.border_color = NAVY
		"navy":
			box.bg_color = NAVY_LIGHT
			box.border_color = NAVY
		"green":
			box.bg_color = JUNGLE
			box.border_color = JUNGLE_DEEP
		"gold":
			box.bg_color = GOLD
			box.border_color = Color("#B8860B")
		"red":
			box.bg_color = RED
			box.border_color = Color("#8E231C")
		"pink":
			box.bg_color = PINK
			box.border_color = Color("#9E2F60")
		"wood":
			box.bg_color = WOOD_MID
			box.border_color = WOOD_DARK
		"ghost":
			box.bg_color = Color(1, 1, 1, 0.14)
			box.border_color = Color(1, 1, 1, 0.55)
		_:
			box.bg_color = ORANGE
			box.border_color = Color("#A85E12")
	box.border_width_bottom = 6
	box.border_width_top = 2
	box.border_width_left = 4
	box.border_width_right = 4
	box.set_corner_radius_all(18)
	box.content_margin_left = 28
	box.content_margin_right = 28
	box.content_margin_top = 14
	box.content_margin_bottom = 16
	box.shadow_color = Color(0, 0, 0, 0.34)
	box.shadow_size = 11
	box.shadow_offset = Vector2(0, 6)
	return box

## ------------------------------------------------------------------ text
static func apply_font(control: Control, display: bool) -> void:
	var font := display_font() if display else body_font()
	if font != null:
		control.add_theme_font_override("font", font)

static func make_label(text: String, font_size: int = 30, color: Color = INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = align
	apply_font(label, false)
	return label

static func make_display(text: String, font_size: int = 40, color: Color = NAVY, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := make_label(text, font_size, color, align)
	apply_font(label, true)
	return label

static func make_outlined(text: String, font_size: int, fill: Color, outline: Color, align := HORIZONTAL_ALIGNMENT_CENTER, display := true) -> Label:
	var label := make_display(text, font_size, fill, align) if display else make_label(text, font_size, fill, align)
	label.add_theme_color_override("font_outline_color", outline)
	label.add_theme_constant_override("outline_size", maxi(4, int(font_size / 7.0)))
	return label

static func wrap_label(text: String, font_size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := make_label(text, font_size, color, align)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

## ------------------------------------------------------------------ surfaces
static func make_parchment() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style_parchment())
	return panel

static func make_wood_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style_wood())
	return panel

static func make_scrim(alpha: float = 0.42, tint := Color(0.03, 0.06, 0.12)) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = Color(tint.r, tint.g, tint.b, alpha)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

static func make_chip(text: String, accent: Color = GOLD, font_size: int = 26) -> PanelContainer:
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.07, 0.09, 0.12, 0.84)
	box.border_color = accent
	box.set_border_width_all(3)
	box.set_corner_radius_all(999)
	box.content_margin_left = 20
	box.content_margin_right = 20
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", box)
	var label := make_label(text, font_size, Color("#FFF3D6"))
	panel.add_child(label)
	return panel

static func make_pill(text: String, kind: String = "collected") -> PanelContainer:
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	match kind:
		"collected": box.bg_color = JUNGLE
		"next": box.bg_color = GOLD
		"locked": box.bg_color = LOCKED
		_: box.bg_color = SKY
	box.border_color = WOOD_DARK
	box.set_border_width_all(3)
	box.set_corner_radius_all(999)
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 2
	box.content_margin_bottom = 2
	panel.add_theme_stylebox_override("panel", box)
	var label := make_label(text, 20, Color("#FFFDF2") if kind != "next" else WOOD_DARK)
	apply_font(label, true)
	panel.add_child(label)
	return panel

## ------------------------------------------------------------------ buttons
static func make_button(text: String, kind: String = "orange", font_size: int = 34) -> Button:
	var button := Button.new()
	button.text = text
	var normal := style_primary(kind)
	var hover := style_primary(kind)
	hover.bg_color = hover.bg_color.lightened(0.07)
	hover.shadow_size = 13
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	var pressed_box := style_primary(kind)
	pressed_box.bg_color = pressed_box.bg_color.darkened(0.16)
	pressed_box.shadow_size = 4
	pressed_box.shadow_offset = Vector2(0, 2)
	pressed_box.content_margin_top = 16
	pressed_box.content_margin_bottom = 12
	button.add_theme_stylebox_override("pressed", pressed_box)
	var disabled_box := style_primary("ghost")
	disabled_box.bg_color = Color(0.46, 0.45, 0.42, 0.85)
	disabled_box.border_color = Color(0.35, 0.34, 0.32, 0.9)
	disabled_box.shadow_size = 2
	button.add_theme_stylebox_override("disabled", disabled_box)
	var is_light := kind == "gold"
	button.add_theme_color_override("font_color", WOOD_DARK if is_light else Color("#FFF7E6"))
	button.add_theme_color_override("font_hover_color", WOOD_DARK if is_light else Color.WHITE)
	button.add_theme_color_override("font_pressed_color", WOOD_DARK if is_light else Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color("#D8D2C8"))
	button.add_theme_color_override("font_outline_color", WOOD_DARK)
	button.add_theme_constant_override("outline_size", 5)
	button.add_theme_font_size_override("font_size", font_size)
	apply_font(button, true)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return button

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
	var pressed := style.duplicate() as StyleBoxFlat
	pressed.bg_color = WOOD_MID.darkened(0.15)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#FFF3D6"))
	button.add_theme_font_size_override("font_size", int(size * 0.42))
	apply_font(button, true)
	button.custom_minimum_size = Vector2(size, size)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return button

static func make_plank_button(text: String, icon_text: String = "", font_size: int = 26) -> Button:
	var button := Button.new()
	var full := (icon_text + "   " + text) if icon_text != "" else text
	button.text = full
	var normal := style_wood(14, 5)
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = WOOD_MID.darkened(0.2)
	pressed.border_color = GOLD
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#FFF3D6"))
	button.add_theme_color_override("font_outline_color", WOOD_DARK)
	button.add_theme_constant_override("outline_size", 4)
	button.add_theme_font_size_override("font_size", font_size)
	apply_font(button, true)
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return button

## Circular map node (number + state ring). Returns a Button so it is fully
## keyboard/touch accessible and can be smoke-tested by name.
static func make_node_disc(label_text: String, state: String, accent: Color, size: float = 108.0) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(size, size)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := StyleBoxFlat.new()
	match state:
		"cleared":
			normal.bg_color = JUNGLE
			normal.border_color = Color("#FFF3D6")
		"next":
			normal.bg_color = accent if accent.a > 0.0 else GOLD
			normal.border_color = GOLD
		"open":
			normal.bg_color = accent if accent.a > 0.0 else WOOD_MID
			normal.border_color = Color("#FFF3D6")
		_:
			normal.bg_color = Color("#747068")
			normal.border_color = Color("#4E4B45")
	normal.set_border_width_all(6)
	if state == "next":
		normal.set_border_width_all(7)
	normal.set_corner_radius_all(9999)
	normal.shadow_color = Color(0, 0, 0, 0.42)
	normal.shadow_size = 12
	normal.shadow_offset = Vector2(0, 6)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = hover.bg_color.lightened(0.07)
	for state_name in ["normal", "focus", "disabled"]:
		button.add_theme_stylebox_override(state_name, normal)
	button.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = normal.bg_color.darkened(0.14)
	pressed.shadow_size = 5
	pressed.shadow_offset = Vector2(0, 2)
	button.add_theme_stylebox_override("pressed", pressed)
	var use_dark_text := state == "next" and normal.bg_color.get_luminance() > 0.52
	button.add_theme_color_override("font_color", WOOD_DARK if use_dark_text else Color("#FFF7E6"))
	button.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.3))
	button.add_theme_constant_override("outline_size", 5)
	button.add_theme_font_size_override("font_size", int(size * 0.34))
	apply_font(button, true)
	return button

## ------------------------------------------------------------------ misc
static func make_progress_bar(value: int, max_value: int, fill: Color, height: float = 40.0) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = float(max_value)
	bar.value = float(clampi(value, 0, max_value))
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.15, 0.12, 0.06, 0.9)
	bg.set_corner_radius_all(999)
	bg.set_border_width_all(3)
	bg.border_color = WOOD_DARK
	bar.add_theme_stylebox_override("background", bg)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.set_corner_radius_all(999)
	bar.add_theme_stylebox_override("fill", fg)
	bar.custom_minimum_size = Vector2(0, height)
	return bar

static func make_wood_sign(title: String, subtitle: String = "", font_size: int = 46) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := style_wood(18, 6)
	style.content_margin_left = 34
	style.content_margin_right = 34
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	panel.add_child(box)
	var title_label := make_outlined(title, font_size, GOLD, WOOD_DARK)
	box.add_child(title_label)
	if subtitle != "":
		box.add_child(make_label(subtitle, maxi(14, int(font_size * 0.36)), Color("#FFEBC2")))
	return panel

static func make_spacer_h() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func make_spacer_v(ratio: float = 1.0) -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

## Card with icon circle + title + description + optional status pill.
static func make_item_card(title: String, description: String, glyph: String, accent: Color, pill_text: String = "", pill_kind: String = "") -> PanelContainer:
	var card := make_parchment()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var medal := PanelContainer.new()
	var mstyle := StyleBoxFlat.new()
	mstyle.bg_color = accent
	mstyle.border_color = WOOD_DARK
	mstyle.set_border_width_all(4)
	mstyle.set_corner_radius_all(16)
	mstyle.content_margin_left = 12
	mstyle.content_margin_right = 12
	mstyle.content_margin_top = 12
	mstyle.content_margin_bottom = 12
	medal.add_theme_stylebox_override("panel", mstyle)
	var glyph_label := make_display(glyph, 34, Color("#FFFDF2"))
	medal.add_child(glyph_label)
	row.add_child(medal)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 0)
	row.add_child(text)
	text.add_child(make_display(title, 26, NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	text.add_child(wrap_label(description, 19, INK))
	if pill_text != "":
		row.add_child(make_pill(pill_text, pill_kind if pill_kind != "" else "collected"))
	return card
