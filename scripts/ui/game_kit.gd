class_name GameKit
extends RefCounted
## FIGULEXORA — Global 2D illustrated design system (Phase B).
##
## One visual language, built from project-authored painted assets:
##   assets/art/ui2d/btn_*.png            coloured game button plates (+ _pressed)
##   assets/art/ui2d/panel_parchment.png  parchment panel
##   assets/art/ui2d/panel_wood.png       carved wood panel
##   assets/art/ui2d/disc_*.png           painted circular icon buttons
##   assets/art/ui2d/bg_adventure.png     sunrise cove backdrop
##
## Plain Buttons/Panels made here carry the illustrated look everywhere, so
## screens stop reinventing Candy/Flat/StyleBoxFlat styles locally.

const UI := "res://assets/art/ui2d/"
const MAPUI := "res://assets/art/world_map/ui/"

const PANEL_PARCHMENT := UI + "panel_parchment.png"
const PANEL_WOOD := UI + "panel_wood.png"
const BG_ADVENTURE := UI + "bg_adventure.png"

# 9-slice margins tuned to the generated art (corner glyph zone stays crisp).
const BTN_MARGIN_X := 110.0
const BTN_MARGIN_TOP := 64.0
const BTN_MARGIN_BOTTOM := 92.0
const PANEL_MARGIN := 52.0

const BTN_COLORS := ["green", "blue", "orange", "gold", "red", "brown", "gray"]

# ---------------------------------------------------------------- styles
static func style_paint(path: String, margin_left := 0.0, margin_top := 0.0,
		margin_right := 0.0, margin_bottom := 0.0) -> StyleBoxTexture:
	var st := StyleBoxTexture.new()
	st.texture = load(path)
	st.texture_margin_left = margin_left
	st.texture_margin_right = margin_right
	st.texture_margin_top = margin_top
	st.texture_margin_bottom = margin_bottom
	return st

static func panel_style(kind := "parchment") -> StyleBoxTexture:
	var path := PANEL_WOOD if kind == "wood" else PANEL_PARCHMENT
	return style_paint(path, PANEL_MARGIN, PANEL_MARGIN, PANEL_MARGIN, PANEL_MARGIN)

## Small parchment chip (same plate the map's landmark labels use).
static func chip_style() -> StyleBoxTexture:
	return style_paint(MAPUI + "label_plate.png", 30.0, 12.0, 30.0, 12.0)

static func button_style(color_kind := "green", pressed := false) -> StyleBoxTexture:
	var suffix := "_pressed" if pressed else ""
	return style_paint(UI + "btn_%s%s.png" % [color_kind, suffix],
		BTN_MARGIN_X, BTN_MARGIN_TOP, BTN_MARGIN_X, BTN_MARGIN_BOTTOM)

static func disc_texture(name := "bag") -> Texture2D:
	return load(UI + "disc_%s.png" % name)

## Small helper: load a texture into a TextureRect at the given size.
static func icon(path: String, size: float) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(size, size)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

## Soft elliptical ground shadow for characters and landmarks.
static func radial_shadow(width: float, height: float, strength := 0.5) -> TextureRect:
	var tr := TextureRect.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.0, 0.0, 0.0, strength))
	g.set_color(0.72, Color(0.0, 0.0, 0.0, strength * 0.55))
	g.set_color(1.0, Color(0.0, 0.0, 0.0, 0.0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 128
	t.fill = GradientTexture2D.FILL_RADIAL
	tr.texture = t
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.custom_minimum_size = Vector2(width, height)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

# ---------------------------------------------------------------- panels
static func panel(kind := "parchment", name := "Panel") -> PanelContainer:
	var p := PanelContainer.new()
	p.name = name
	p.add_theme_stylebox_override("panel", panel_style(kind))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	return p

# ---------------------------------------------------------------- buttons
## Painted game button. kind ∈ green|blue|orange|gold|red|brown|gray.
## Interaction states: normal -> pressed (art) -> disabled (gray + modulate);
## press gives a 0.92 squash; enabled hover gives a gentle lift.
static func button(text: String, color_kind := "green", height := 112,
			font_size := 30, min_width := 0) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.custom_minimum_size = Vector2(min_width, maxf(float(height), UIKit.TOUCH_MIN))
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_override("font", load("res://assets/fonts/Baloo2-Variable.ttf"))
	b.add_theme_font_size_override("font_size", UIKit.scaled_font_size(font_size))
	b.add_theme_color_override("font_color", Color("#FFF8DC"))
	b.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	b.add_theme_color_override("font_pressed_color", Color("#FFE9AE"))
	b.add_theme_color_override("font_outline_color", Color("#3B2410"))
	b.add_theme_constant_override("outline_size", 5)
	b.add_theme_constant_override("h_separation", 10)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_stylebox_override("normal", button_style(color_kind, false))
	b.add_theme_stylebox_override("hover", button_style(color_kind, false))
	b.add_theme_stylebox_override("pressed", button_style(color_kind, true))
	b.add_theme_stylebox_override("disabled", button_style("gray", false))
	b.add_theme_stylebox_override("focus", button_style(color_kind, false))
	_animate_press(b)
	return b

static func _animate_press(b: Control) -> void:
	b.pressed.connect(func():
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2(0.92, 0.92), 0.07).set_trans(Tween.TRANS_SINE)
		tw.tween_property(b, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))

## Painted circular icon button (wood ring + coloured face + cream glyph).
static func icon_disc_button(icon_name := "bag", size := 116.0, tooltip := "") -> TextureButton:
	var b := TextureButton.new()
	b.name = "Icon_" + icon_name
	b.texture_normal = disc_texture(icon_name)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = Vector2(size, size)
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = tooltip
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b

## Painted disc as a labelled dock button (wood ring disc + display caption).
static func dock_button(icon_name: String, caption: String, text_width := 150.0) -> Button:
	var b := Button.new()
	b.name = "DockButton_" + icon_name
	b.text = ""
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(text_width, 128)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(col)
	var disc := TextureRect.new()
	disc.name = "Disc"
	disc.texture = disc_texture(icon_name)
	disc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	disc.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	disc.custom_minimum_size = Vector2(84, 84)
	disc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(disc)
	var cap_label := UIKit.make_display(caption, 12, Color("#FFF3CE"), HORIZONTAL_ALIGNMENT_CENTER)
	cap_label.name = "Caption"
	cap_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap_label.add_theme_color_override("font_outline_color", Color("#3B2410"))
	cap_label.add_theme_constant_override("outline_size", 4)
	col.add_child(cap_label)
	b.set_meta("dock_icon", icon_name)
	return b

## Simple full-width painted progress chip (n / total style) on parchment.
static func hud_chip(text: String, accent := "gold") -> PanelContainer:
	var p := panel("parchment", "HudChip")
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(box)
	var star := TextureRect.new()
	star.texture = load(MAPUI + "icon_star.png")
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	star.custom_minimum_size = Vector2(30, 30)
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(star)
	var lbl := UIKit.make_display(text, 20, Color("#3B2410"), HORIZONTAL_ALIGNMENT_CENTER)
	lbl.add_theme_color_override("font_outline_color", Color("#FFF6D8"))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(lbl)
	return p
