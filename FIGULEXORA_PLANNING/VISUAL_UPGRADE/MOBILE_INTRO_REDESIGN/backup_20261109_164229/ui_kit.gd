class_name UIKit
extends RefCounted
## FIGULEXORA REFERENCE-DRIVEN GAME DESIGN SYSTEM (Complete Redesign)
## Visual language translated from the approved intro/dialog reference:
## playful blue-and-white checkerboard, warm cream hero panels with hard
## offset shadows, rounded FIGULEXORA branding, stickers, and chunky
## candy confirmation buttons. Blue/Yellow Y2K identity is preserved.
## All factory names are preserved so every screen keeps compiling.

static var font_scale := 1.0
static var hot_style := "default"
static var _checker_tex: Texture2D = null

# ------------------------------------------------------------------ palette
# Brand core — reference-driven: checkerboard blues + warm cream + Y2K yellow.
# Checker A is the reference sky blue; Checker B is pure white.
const Y2K_BLUE := Color("#6FA8DC")
const Y2K_BLUE_DEEP := Color("#2F6BFF")
const Y2K_YELLOW := Color("#FFD23F")
const Y2K_CREAM := Color("#FFF3C0")
const Y2K_PINK := Color("#FF7AB6")
const Y2K_NAVY := Color("#1E3A5F")
const CHECKER_A := Color("#6FA8DC")
const CHECKER_B := Color("#FFFFFF")

# Semantic scale
const INK := Color("#1A2F5A")          # primary text on cream/white
const MUTED := Color("#5B6B8A")        # secondary text
const NAVY := Color("#1E3A5F")         # headings on light / branding
const NAVY_LIGHT := Color("#2F6BFF")
const NAVY_DEEP := Color("#14294D")
const BLUE := Color("#2F6BFF")
const BLUE_DEEP := Color("#1C4FD6")
const SKY := Color("#5AA7E0")
const SKY_LIGHT := Color("#A9D6E5")
const AQUA := Color("#2ED3C3")
const JUNGLE := Color("#5CB860")
const JUNGLE_DEEP := Color("#3D8B45")
const ORANGE := Color("#FF8A3D")
const GOLD := Color("#FFC53D")
const YELLOW := Color("#FFD23F")
const PINK := Color("#FF7AB6")
const RED := Color("#F04452")
const LOCKED := Color("#9AA7BD")

# Surfaces — cream is the hero surface; white is the content surface.
const CREAM := Color("#FFF3C0")
const CREAM_DEEP := Color("#FFE9A8")
const CREAM_SOFT := Color("#FFF9E3")
const PARCHMENT_EDGE := Color("#E8D9A8")
const WHITE := Color("#FFFFFF")
const SURFACE := Color("#FFFFFF")
const SURFACE_ALT := Color("#FFFDF5")
const GLASS := Color("#FFFFFF")
const OFFSET_SHADOW := Color("#1E3A5F")

# Legacy surface aliases (previously wood tones). They resolve to navy/cream
# so no screen looks like antique furniture or a generic dashboard.
const WOOD_DARK := Color("#1E3A5F")
const WOOD_MID := Color("#2C4E7E")
const WOOD_LIGHT := Color("#FFD23F")

# Android/touch comfort targets in the 1920x1080 design space.
const TOUCH_MIN := 88.0
const TOUCH_COMFORT := 104.0

const RADIUS_SM := 16
const RADIUS_MD := 24
const RADIUS_LG := 32
const RADIUS_XL := 40

# =====================================================================
# PREMIUM MOBILE GAME DESIGN SYSTEM (Final UI/UX Redesign)
# Mobile-first tokens: sizing hierarchy, spacing, motion, icon language.
# Design space remains 1920x1080 landscape with `expand`; all heights
# below are minima that guarantee thumb comfort on 5"-7" phones.
# =====================================================================
# Sizing hierarchy (importance > decoration)
const BTN_H_PRIMARY := 104.0     # START / CONTINUE / PLAY / YES! / FINISH
const BTN_H_SECONDARY := 88.0    # BACK / CANCEL / VIEW DETAILS
const BTN_H_COMPACT := 76.0      # NEEDS-HINT / small actions
const BTN_W_PRIMARY_MIN := 360.0
const BTN_W_SECONDARY_MIN := 240.0
const ICON_SM := 56.0            # inline (slider, chip)
const ICON_MD := 68.0            # HUD medallion
const ICON_LG := 84.0            # header back/close/settings
const ICON_TOUCH := 88.0         # minimum hit area (even if visual smaller)
# Spacing scale (8pt grid)
const SPACE_XS := 6.0
const SPACE_SM := 10.0
const SPACE_MD := 16.0
const SPACE_LG := 24.0
const SPACE_XL := 36.0
# Motion (seconds) — responsive, no long delays
const ANIM_FAST := 0.14
const ANIM_NORMAL := 0.22
const ANIM_SLOW := 0.36
const ANIM_PULSE := 1.1
# Consistent iconography (single family: bold geometric + emoji fallback)
# Glyphs are unicode-safe on Android; fill vs outline kept consistent.
const ICON_HOME := "⌂"
const ICON_SETTINGS := "⚙"
const ICON_LEARN := "📖"
const ICON_EXPLORE := "🧭"
const ICON_SIMULATE := "🔬"
const ICON_PLAY := "▶"
const ICON_MAP := "🗺"
const ICON_BADGE := "★"
const ICON_BAG := "🎒"
const ICON_SOUND := "🔊"
const ICON_MUSIC := "♪"
const ICON_BACK := "‹"
const ICON_CLOSE := "✕"
const ICON_CHECK := "✓"
const ICON_LOCK := "🔒"
const ICON_HINT := "?"

static func apply_settings() -> void:
	var step := 1
	step = int(SaveService.font_step())
	match step:
		0: font_scale = 0.85
		2: font_scale = 1.18
		_: font_scale = 1.0
	hot_style = String(SaveService.hot_style())

static func display_font() -> Font:
	var t = ThemeBootstrap.display_font
	return t if t != null else ThemeDB.fallback_font

static func body_font() -> Font:
	var t = ThemeBootstrap.body_font
	return t if t != null else ThemeDB.fallback_font

## ------------------------------------------------------------------ helpers
static func _gradient(from: Color, to: Color, vertical := true) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, from)
	g.set_color(1, to)
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 8
	tex.height = 256
	if vertical:
		tex.fill_from = Vector2(0.0, 0.0)
		tex.fill_to = Vector2(0.0, 1.0)
	else:
		tex.fill_from = Vector2(0.0, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
	return tex

static func _radial(from: Color, to: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, from)
	g.set_color(1, to)
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.45)
	tex.fill_to = Vector2(1.05, 1.0)
	return tex

## Soft vertical sky gradient used behind menus when no artwork is present.
static func make_sky_gradient(top: Color = Color("#8FD8FF"), bottom: Color = Color("#EAF7FF"), parent: Control = null) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = _gradient(top, bottom)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent:
		parent.add_child(rect)
		parent.move_child(rect, 0)
	return rect

## Radial light bloom, used to add depth to flat backgrounds.
static func make_glow(center := Color(1, 1, 1, 0.55), edge := Color(1, 1, 1, 0.0)) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = _radial(center, edge)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

## Playful blue-and-white checkerboard (reference bg). Cached full-res texture.
## Premium: softened cell edges (2 px AA blend) to kill moiré/alias at 960×540.
static func checker_texture(cell: int = 96) -> Texture2D:
	if _checker_tex != null:
		return _checker_tex
	var w := 1920
	var h := 1080
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		for x in range(w):
			var lx := posmod(x, cell)
			var ly := posmod(y, cell)
			var edge_d := mini(mini(lx, cell - 1 - lx), mini(ly, cell - 1 - ly))
			var cx := int(x / cell) % 2
			var cy := int(y / cell) % 2
			var base := CHECKER_A if (cx + cy) % 2 == 0 else CHECKER_B
			if edge_d == 0:
				var other := CHECKER_B if (cx + cy) % 2 == 0 else CHECKER_A
				base = base.lerp(other, 0.35)
			img.set_pixel(x, y, base)
	_checker_tex = ImageTexture.create_from_image(img)
	return _checker_tex

## Premium hero backdrop: checkerboard + soft sky wash + center glow + vignette.
## Call as first child of Splash/Welcome. Panel is added afterwards (on top).
static func make_hero_backdrop(parent: Control = null) -> Control:
	var root := Control.new()
	root.name = "HeroBackdrop"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var board := TextureRect.new()
	board.texture = checker_texture(96)
	board.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	board.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(board)
	# Sky wash: brighter top, warm bottom — baked as two gradient overlays.
	var wash_top := TextureRect.new()
	var g1 := Gradient.new()
	g1.set_color(0, Color(1, 1, 1, 0.16))
	g1.set_color(1, Color(1, 1, 1, 0.0))
	var t1 := GradientTexture2D.new()
	t1.gradient = g1
	t1.width = 8
	t1.height = 256
	t1.fill_from = Vector2(0, 0)
	t1.fill_to = Vector2(0, 0.55)
	wash_top.texture = t1
	wash_top.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash_top.stretch_mode = TextureRect.STRETCH_SCALE
	wash_top.set_anchors_preset(Control.PRESET_FULL_RECT)
	wash_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(wash_top)
	var wash_bot := TextureRect.new()
	var g2 := Gradient.new()
	g2.set_color(0, Color(1, 1, 1, 0.0))
	g2.set_color(1, Color(1, 0.98, 0.92, 0.14))
	var t2 := GradientTexture2D.new()
	t2.gradient = g2
	t2.width = 8
	t2.height = 256
	t2.fill_from = Vector2(0, 0.45)
	t2.fill_to = Vector2(0, 1)
	wash_bot.texture = t2
	wash_bot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash_bot.stretch_mode = TextureRect.STRETCH_SCALE
	wash_bot.set_anchors_preset(Control.PRESET_FULL_RECT)
	wash_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(wash_bot)
	# Center glow behind the panel (radial white bloom).
	var glow := TextureRect.new()
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 0.34))
	gr.set_color(1, Color(1, 1, 1, 0.0))
	var rt := GradientTexture2D.new()
	rt.gradient = gr
	rt.width = 256
	rt.height = 256
	rt.fill = GradientTexture2D.FILL_RADIAL
	rt.fill_from = Vector2(0.5, 0.5)
	rt.fill_to = Vector2(1.0, 1.0)
	glow.texture = rt
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.set_anchors_preset(Control.PRESET_CENTER)
	glow.offset_left = -620
	glow.offset_right = 620
	glow.offset_top = -420
	glow.offset_bottom = 420
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(glow)
	if parent:
		parent.add_child(root)
		parent.move_child(root, 0)
	return root

## Full-screen checkerboard background. Call as first child of a screen.
static func make_checkerboard(parent: Control = null, cell: int = 96) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = "Checkerboard"
	rect.texture = checker_texture(cell)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent:
		parent.add_child(rect)
		parent.move_child(rect, 0)
	return rect

## Warm cream hero style — the reference panel surface (premium layered depth).
static func style_cream(radius: int = RADIUS_XL) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = CREAM
	box.border_color = Color(0.12, 0.23, 0.37, 0.16)
	box.set_border_width_all(3)
	box.set_corner_radius_all(radius)
	box.anti_aliasing = true
	box.content_margin_left = 36
	box.content_margin_right = 36
	box.content_margin_top = 28
	box.content_margin_bottom = 28
	# Soft lift under the hard offset (offset card is separate).
	box.shadow_color = Color(0.12, 0.23, 0.37, 0.18)
	box.shadow_size = 20
	box.shadow_offset = Vector2(0, 10)
	return box

## Cream panel with the reference hard offset shadow (shadow card behind).
## Premium: offset card + soft shadow + inner highlight sheet (CREAM_SOFT inset).
## Returns a wrapper Control; the usable PanelContainer is named "CreamPanel".
static func make_cream_panel(min_size := Vector2.ZERO, shadow_offset := 16.0) -> Control:
	var wrap := Control.new()
	wrap.name = "CreamPanelWrap"
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if min_size != Vector2.ZERO:
		wrap.custom_minimum_size = min_size
	var shadow := PanelContainer.new()
	shadow.name = "OffsetShadow"
	var sstyle := StyleBoxFlat.new()
	sstyle.bg_color = OFFSET_SHADOW
	sstyle.set_corner_radius_all(RADIUS_XL)
	sstyle.anti_aliasing = true
	shadow.add_theme_stylebox_override("panel", sstyle)
	shadow.set_anchors_preset(Control.PRESET_FULL_RECT)
	shadow.offset_left = shadow_offset
	shadow.offset_top = shadow_offset
	shadow.offset_right = shadow_offset
	shadow.offset_bottom = shadow_offset
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(shadow)
	var panel := PanelContainer.new()
	panel.name = "CreamPanel"
	panel.add_theme_stylebox_override("panel", style_cream(RADIUS_XL))
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	wrap.add_child(panel)
	# Inner highlight sheet — sits behind content, gives the cream a lit edge.
	var hi := PanelContainer.new()
	hi.name = "CreamHighlight"
	var hstyle := StyleBoxFlat.new()
	hstyle.bg_color = CREAM_SOFT
	hstyle.set_corner_radius_all(RADIUS_XL - 10)
	hstyle.anti_aliasing = true
	hstyle.content_margin_left = 8
	hstyle.content_margin_right = 8
	hstyle.content_margin_top = 8
	hstyle.content_margin_bottom = 8
	hi.add_theme_stylebox_override("panel", hstyle)
	hi.set_anchors_preset(Control.PRESET_FULL_RECT)
	hi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(hi)
	return wrap

## Convenience: the PanelContainer inside a cream wrap.
static func cream_inner(wrap: Control) -> PanelContainer:
	return wrap.get_node("CreamPanel") as PanelContainer

## ------------------------------------------------------------------
## Phase 3 — character animation helpers.
## ------------------------------------------------------------------
## Builds a 3D character portrait viewport (rigged procedural idle + states).
## Returns the SubViewportContainer (caller sizes it). Stage is a child of the
## SubViewport; call its `play_state()` / `set_spin()` directly.
static func make_stage_viewport(survivor_id: String, view_size := Vector2(512, 512)) -> SubViewportContainer:
	var wrap := SubViewportContainer.new()
	wrap.stretch = true
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp := SubViewport.new()
	vp.name = "StageViewport"
	vp.size = Vector2i(int(view_size.x), int(view_size.y))
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	wrap.add_child(vp)
	var stage := Node3D.new()
	stage.name = "CharacterStage"
	stage.set_script(load("res://scripts/ui/character_stage_3d.gd"))
	vp.add_child(stage)
	stage.configure(survivor_id)
	return wrap

## Installs a live 3D character inside a gold icon frame (replacing the SVG
## art when the rig exists). Keeps the frame name so contracts hold.
## Returns the stage (or null when no rig -> SVG fallback kept visible).
static func install_stage_in_frame(frame: PanelContainer, survivor_id: String, size: float) -> Node:
	if survivor_id == "" or survivor_id == "explorer":
		survivor_id = "aivan"
	var has_rig := ResourceLoader.exists("res://assets/characters/3d/%s.fbx" % survivor_id) or ResourceLoader.exists("res://assets/characters/3d/%s.glb" % survivor_id)
	if not has_rig:
		return null
	for c in frame.get_children():
		if c is TextureRect:
			(c as TextureRect).visible = false
	var view := make_stage_viewport(survivor_id, Vector2(512, 512))
	view.custom_minimum_size = Vector2(size - 24, size - 24)
	frame.add_child(view)
	var stage := view.get_node("StageViewport/CharacterStage")
	return stage

## 2D fallback animator (SVG-only screens). Tween-only (scale/rotation/modulate)
## — never touches layout-owned positions.
static func bind_svg_idle(ctrl: Control) -> void:
	if ctrl.has_meta("_svg_idle"):
		return
	ctrl.set_meta("_svg_idle", true)
	ctrl.pivot_offset = ctrl.size * 0.5 if ctrl.size != Vector2.ZERO else Vector2(60, 60)
	var tw := ctrl.create_tween().set_loops()
	tw.tween_property(ctrl, "scale", Vector2(1.02, 1.02), 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(ctrl, "scale", Vector2.ONE, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

static func svg_wave(ctrl: Control) -> void:
	ctrl.pivot_offset = Vector2(ctrl.size.x * 0.85, ctrl.size.y * 0.5) if ctrl.size != Vector2.ZERO else Vector2(100, 60)
	var tw := ctrl.create_tween()
	tw.tween_property(ctrl, "rotation", 0.12, 0.16).set_trans(Tween.TRANS_SINE)
	tw.tween_property(ctrl, "rotation", -0.12, 0.20)
	tw.tween_property(ctrl, "rotation", 0.12, 0.20)
	tw.tween_property(ctrl, "rotation", 0.0, 0.16)

static func svg_celebrate(ctrl: Control) -> void:
	ctrl.pivot_offset = ctrl.size * 0.5 if ctrl.size != Vector2.ZERO else Vector2(60, 60)
	var tw := ctrl.create_tween()
	for i in range(2):
		tw.tween_property(ctrl, "scale", Vector2(1.06, 1.06), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(ctrl, "scale", Vector2.ONE, 0.16)
	tw.tween_property(ctrl, "rotation", 0.06, 0.10)
	tw.tween_property(ctrl, "rotation", 0.0, 0.14)

static func svg_react(ctrl: Control, correct: bool) -> void:
	ctrl.pivot_offset = ctrl.size * 0.5 if ctrl.size != Vector2.ZERO else Vector2(60, 60)
	var tw := ctrl.create_tween()
	if correct:
		tw.tween_property(ctrl, "scale", Vector2(1.08, 1.08), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(ctrl, "scale", Vector2.ONE, 0.16)
	else:
		tw.tween_property(ctrl, "rotation", 0.05, 0.07)
		tw.tween_property(ctrl, "rotation", -0.05, 0.07)
		tw.tween_property(ctrl, "rotation", 0.0, 0.07)

static func svg_point(ctrl: Control) -> void:
	ctrl.pivot_offset = ctrl.size * 0.5 if ctrl.size != Vector2.ZERO else Vector2(60, 60)
	var tw := ctrl.create_tween()
	tw.tween_property(ctrl, "rotation", -0.07, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "scale", Vector2(1.04, 1.04), 0.22)
	tw.tween_interval(0.45)
	tw.tween_property(ctrl, "rotation", 0.0, 0.22)
	tw.tween_property(ctrl, "scale", Vector2.ONE, 0.22)

## Rounded icon frame with gold border (reference app-icon treatment).
## Premium: navy under-rim + gold face + soft lift (layered depth).
static func make_icon_frame(tex_path: String, size: float = 420.0) -> PanelContainer:
	var frame := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FFF9E3")
	style.border_color = GOLD
	style.set_border_width_all(12)
	style.set_corner_radius_all(44)
	style.anti_aliasing = true
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	style.shadow_color = Color(0.12, 0.23, 0.37, 0.30)
	style.shadow_size = 22
	style.shadow_offset = Vector2(0, 12)
	frame.add_theme_stylebox_override("panel", style)
	frame.custom_minimum_size = Vector2(size, size)
	if ResourceLoader.exists(tex_path):
		var art := TextureRect.new()
		art.texture = load(tex_path)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(size - 24, size - 24)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(art)
	return frame

## Decorative sticker label (stars / sparkles / hearts) for hero composition.
## Premium: bold navy outline + soft drop shadow so glyphs read as stickers.
static func make_sticker(glyph: String, color: Color = PINK, font_size: int = 64, rotation: float = 0.0) -> Label:
	var label := Label.new()
	label.text = glyph
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.12, 0.23, 0.37, 0.75))
	label.add_theme_constant_override("outline_size", maxi(6, font_size / 8))
	label.add_theme_color_override("font_shadow_color", Color(0.12, 0.23, 0.37, 0.35))
	label.add_theme_constant_override("shadow_offset_x", 3)
	label.add_theme_constant_override("shadow_offset_y", 4)
	apply_font(label, true)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.rotation = rotation
	return label

## Branding title: large playful rounded wordmark with sticker depth + gold rule.
static func make_arch_title(text: String, font_size: int = 84, color: Color = NAVY) -> Control:
	var root := VBoxContainer.new()
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_theme_constant_override("separation", 4)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lbl := make_display(text, font_size, color)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Sticker depth: navy shadow cut.
	lbl.add_theme_color_override("font_shadow_color", Color(0.12, 0.23, 0.37, 0.22))
	lbl.add_theme_constant_override("shadow_offset_x", 3)
	lbl.add_theme_constant_override("shadow_offset_y", 5)
	root.add_child(lbl)
	var rule_center := CenterContainer.new()
	var rule := ColorRect.new()
	rule.color = GOLD
	rule.custom_minimum_size = Vector2(140, 10)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_center.add_child(rule)
	root.add_child(rule_center)
	return root

## ------------------------------------------------------------------ surfaces
## Game card: crisp white, generous radius, navy edge, deep soft elevation.
static func style_card(radius: int = RADIUS_LG, accent: Color = Color("transparent"), elevated := true) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = SURFACE
	if accent.a > 0.0:
		box.border_color = accent
		box.set_border_width_all(5)
	else:
		box.border_color = Color(0.12, 0.23, 0.37, 0.18)
		box.set_border_width_all(3)
	box.set_corner_radius_all(radius + 2)
	box.anti_aliasing = true
	box.content_margin_left = 28
	box.content_margin_right = 28
	box.content_margin_top = 24
	box.content_margin_bottom = 24
	if elevated:
		box.shadow_color = Color(0.10, 0.18, 0.32, 0.20)
		box.shadow_size = 26
		box.shadow_offset = Vector2(0, 13)
	return box

## Premium HUD glass: deep navy gradient-illusion (solid + bright top rim)
## + gold under-glow for 3D-HUD legibility. Used over 3D only.
static func style_glass(radius: int = RADIUS_MD, tint := Color(0.04, 0.10, 0.22), alpha := 0.72) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.08, 0.15, 0.28, alpha + 0.08)
	box.border_color = Color(0.10, 0.18, 0.32, 0.55)
	box.set_border_width_all(3)
	box.border_width_bottom = 6
	box.set_corner_radius_all(radius + 2)
	box.anti_aliasing = true
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	box.shadow_color = Color(0.05, 0.09, 0.20, 0.38)
	box.shadow_size = 24
	box.shadow_offset = Vector2(0, 12)
	return box

## Legacy name: parchment panels are now clean modern cards.
static func style_parchment(radius: int = RADIUS_LG, border_width: int = 2) -> StyleBoxFlat:
	return style_card(radius)

## Legacy name: wood panels are now deep navy glass panels.
static func style_wood(radius: int = RADIUS_MD, border_width: int = 2) -> StyleBoxFlat:
	return style_glass(radius)

static func style_scroll_panel(radius: int = RADIUS_MD, border_width: int = 2) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = SURFACE_ALT
	box.border_color = Color("#E6EEF9")
	box.set_border_width_all(2)
	box.set_corner_radius_all(radius)
	box.anti_aliasing = true
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 18
	box.content_margin_bottom = 18
	return box

static func make_parchment() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style_card())
	return panel

static func make_wood_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style_glass())
	return panel

static func make_card(accent: Color = Color("transparent"), radius: int = RADIUS_LG) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style_card(radius, accent))
	return panel

static func make_glass_panel(alpha := 0.72) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style_glass(RADIUS_MD, Color(0.04, 0.10, 0.22), alpha))
	return panel

static func make_scrim(alpha: float = 0.42, tint := Color(0.03, 0.06, 0.12)) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = Color(tint.r, tint.g, tint.b, alpha)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

static func make_scroll_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style_scroll_panel())
	return panel

## ------------------------------------------------------------------ text
static func apply_font(control: Control, display: bool) -> void:
	var font := display_font() if display else body_font()
	if font != null:
		control.add_theme_font_override("font", font)

static func make_label(text: String, font_size: int = 30, color: Color = INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", int(round(font_size * font_scale)))
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = align
	apply_font(label, false)
	return label

static func make_display(text: String, font_size: int = 40, color: Color = NAVY, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := make_label(text, font_size, color, align)
	apply_font(label, true)
	# Sticker depth: soft navy shadow cut under display type.
	label.add_theme_color_override("font_shadow_color", Color(0.12, 0.23, 0.37, 0.18))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 3)
	return label

static func make_outlined(text: String, font_size: int, fill: Color, outline: Color, align := HORIZONTAL_ALIGNMENT_CENTER, display := true) -> Label:
	var label := make_display(text, font_size, fill, align) if display else make_label(text, font_size, fill, align)
	label.add_theme_color_override("font_outline_color", outline)
	label.add_theme_constant_override("outline_size", maxi(4, int(font_size / 8.0)))
	return label

static func wrap_label(text: String, font_size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := make_label(text, font_size, color, align)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

static func make_eyebrow(text: String, color: Color = Color("#8FA3C4")) -> Label:
	var label := make_label(text.to_upper(), 22, color, HORIZONTAL_ALIGNMENT_LEFT)
	label.add_theme_constant_override("outline_size", 0)
	apply_font(label, true)
	return label

## ------------------------------------------------------------------ chips / pills
## Dark-surface statistic chip for HUD bars over artwork (premium rim + shadow).
static func make_stat_chip_dark(text: String, accent: Color, font_size: int = 22) -> PanelContainer:
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.05, 0.10, 0.20, 0.72)
	box.border_color = accent
	box.set_border_width_all(3)
	box.set_corner_radius_all(999)
	box.anti_aliasing = true
	box.content_margin_left = 20
	box.content_margin_right = 20
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	box.shadow_color = Color(0.02, 0.05, 0.12, 0.40)
	box.shadow_size = 10
	box.shadow_offset = Vector2(0, 4)
	panel.add_theme_stylebox_override("panel", box)
	var label := make_label(text, font_size, WHITE)
	apply_font(label, true)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	panel.add_child(label)
	return panel

static func make_chip(text: String, accent: Color = GOLD, font_size: int = 26) -> PanelContainer:
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.05, 0.10, 0.20, 0.64)
	box.border_color = accent
	box.set_border_width_all(3)
	box.set_corner_radius_all(999)
	box.anti_aliasing = true
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	box.shadow_color = Color(0.02, 0.05, 0.12, 0.32)
	box.shadow_size = 10
	box.shadow_offset = Vector2(0, 4)
	panel.add_theme_stylebox_override("panel", box)
	var label := make_label(text, font_size, Color("#FFFFFF"))
	apply_font(label, true)
	panel.add_child(label)
	return panel

## Bright solid chip for light surfaces (on-card statistics). Premium rim.
static func make_stat_chip(text: String, accent: Color = BLUE, font_size: int = 22) -> PanelContainer:
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(accent.r, accent.g, accent.b, 0.14)
	box.border_color = accent
	box.set_border_width_all(3)
	box.set_corner_radius_all(999)
	box.anti_aliasing = true
	box.content_margin_left = 20
	box.content_margin_right = 20
	box.content_margin_top = 7
	box.content_margin_bottom = 7
	box.shadow_color = Color(0.12, 0.23, 0.37, 0.14)
	box.shadow_size = 7
	box.shadow_offset = Vector2(0, 3)
	panel.add_theme_stylebox_override("panel", box)
	var label := make_label(text, font_size, accent.darkened(0.22))
	apply_font(label, true)
	panel.add_child(label)
	return panel

static func make_pill(text: String, kind: String = "collected") -> PanelContainer:
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	var accent := JUNGLE
	match kind:
		"collected": accent = JUNGLE
		"next": accent = YELLOW
		"locked": accent = LOCKED
		_: accent = SKY
	box.bg_color = accent.lightened(0.03)
	box.border_color = NAVY
	box.set_border_width_all(3)
	box.set_corner_radius_all(999)
	box.anti_aliasing = true
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 5
	box.content_margin_bottom = 5
	box.shadow_color = Color(0.12, 0.23, 0.37, 0.24)
	box.shadow_size = 8
	box.shadow_offset = Vector2(0, 4)
	panel.add_theme_stylebox_override("panel", box)
	var dark_text := accent.get_luminance() > 0.55
	var label := make_label(text, 20, INK if dark_text else WHITE)
	apply_font(label, true)
	if not dark_text:
		label.add_theme_color_override("font_outline_color", accent.darkened(0.35))
		label.add_theme_constant_override("outline_size", 4)
	panel.add_child(label)
	return panel

## ------------------------------------------------------------------ buttons
static func _accent_for(kind: String) -> Array:
	# returns [bg, lip, text] — candy family with dark navy outline.
	match kind:
		"orange": return [YELLOW, Color("#E0A400"), NAVY_DEEP]
		"gold": return [YELLOW, Color("#E0A400"), NAVY_DEEP]
		"yellow": return [YELLOW, Color("#E0A400"), NAVY_DEEP]
		"blue": return [Color("#5AA7E0"), Color("#2F6BFF"), WHITE]
		"navy": return [NAVY, NAVY_DEEP, WHITE]
		"green": return [JUNGLE, JUNGLE_DEEP, WHITE]
		"red": return [RED, Color("#C2273A"), WHITE]
		"pink": return [PINK, Color("#D93C82"), WHITE]
		"light": return [WHITE, Color("#D8E3F5"), NAVY]
		"cream": return [CREAM, CREAM_DEEP.darkened(0.18), NAVY]
		"wood": return [NAVY, NAVY_DEEP, WHITE]
		"ghost": return [Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.05), WHITE]
		_: return [YELLOW, Color("#E0A400"), NAVY_DEEP]

static func _button_style(kind: String, pressed := false) -> StyleBoxFlat:
	var pair := _accent_for(kind)
	var bg: Color = pair[0]
	var lip: Color = pair[1]
	if pressed:
		bg = bg.darkened(0.06)
	else:
		# Premium gloss: lift the face so the top reads lighter than the lip.
		bg = bg.lightened(0.04) if kind != "ghost" else bg
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	# Candy frame: full outline + thick bottom lip for 3D depth (premium 12 px).
	box.border_color = lip
	box.border_width_bottom = 12 if kind != "ghost" else 2
	if pressed:
		box.border_width_bottom = 5
	box.border_width_top = 4
	box.border_width_left = 4
	box.border_width_right = 4
	box.set_corner_radius_all(RADIUS_MD + 4)
	box.anti_aliasing = true
	box.content_margin_left = 34
	box.content_margin_right = 34
	box.content_margin_top = 14 if not pressed else 18
	box.content_margin_bottom = 22 if not pressed else 14
	if kind != "ghost":
		box.shadow_color = Color(0.12, 0.23, 0.37, 0.28 if not pressed else 0.12)
		box.shadow_size = 16 if not pressed else 5
		box.shadow_offset = Vector2(0, 8 if not pressed else 2)
	return box

static func style_primary(kind: String = "orange") -> StyleBoxFlat:
	return _button_style(kind)

## Outline shade for sticker-cutout button labels.
static func _outline_for(kind: String, bg: Color) -> Color:
	match kind:
		"orange", "gold", "yellow":
			return Color("#B07E00")
		"light", "cream":
			return Color("#C9D4E4")
		_:
			return bg.darkened(0.28)

static func make_button(text: String, kind: String = "orange", font_size: int = 34) -> Button:
	var button := Button.new()
	button.text = text
	var pair := _accent_for(kind)
	var normal := _button_style(kind)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", _button_style(kind))
	button.add_theme_stylebox_override("focus", _button_style(kind))
	button.add_theme_stylebox_override("pressed", _button_style(kind, true))

	var disabled_box := StyleBoxFlat.new()
	disabled_box.bg_color = Color("#DCE4F0")
	disabled_box.border_color = Color("#9AA7BD")
	disabled_box.border_width_bottom = 4
	disabled_box.border_width_top = 3
	disabled_box.border_width_left = 3
	disabled_box.border_width_right = 3
	disabled_box.set_corner_radius_all(RADIUS_MD + 4)
	disabled_box.content_margin_left = 34
	disabled_box.content_margin_right = 34
	disabled_box.content_margin_top = 14
	disabled_box.content_margin_bottom = 18
	button.add_theme_stylebox_override("disabled", disabled_box)

	var text_color: Color = pair[2]
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_color_override("font_focus_color", text_color)
	button.add_theme_color_override("font_disabled_color", Color("#8B99AD"))
	# Sticker-cutout label: darker outline + soft shadow.
	if kind != "ghost":
		button.add_theme_color_override("font_outline_color", _outline_for(kind, pair[0]))
		button.add_theme_constant_override("outline_size", maxi(4, font_size / 8))
		button.add_theme_color_override("font_shadow_color", Color(0.12, 0.23, 0.37, 0.22))
		button.add_theme_constant_override("shadow_offset_x", 2)
		button.add_theme_constant_override("shadow_offset_y", 3)
	button.add_theme_font_size_override("font_size", font_size)
	apply_font(button, true)
	button.custom_minimum_size.y = maxf(button.custom_minimum_size.y, TOUCH_MIN)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_press_animation(button)
	add_hover_lift(button)
	return button

## Hover lift: gentle 1.03 scale on enter, release on exit (pivot-centered).
static func add_hover_lift(btn: Control) -> void:
	if btn.has_meta("_hover_lift"):
		return
	btn.set_meta("_hover_lift", true)
	btn.mouse_entered.connect(func():
		if not is_instance_valid(btn):
			return
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(1.03, 1.03), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT))
	btn.mouse_exited.connect(func():
		if not is_instance_valid(btn):
			return
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2.ONE, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT))

## Gentle breathing pulse for hero primaries (OK! / START). Non-blocking.
static func add_pulse(btn: Control) -> void:
	if btn.has_meta("_pulse"):
		return
	btn.set_meta("_pulse", true)
	btn.pivot_offset = btn.size * 0.5
	var tw := btn.create_tween().set_loops()
	tw.tween_property(btn, "scale", Vector2(1.045, 1.045), 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(btn, "scale", Vector2.ONE, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

## Circular icon button used in HUD bars (back, settings, close).
## Premium candy: ivory face, navy 5 px rim, hard offset + soft lift, bold glyph.
static func make_medallion(glyph: String, accent: Color = BLUE, size: float = 108.0) -> Button:
	var button := Button.new()
	button.text = glyph
	var normal := StyleBoxFlat.new()
	normal.bg_color = CREAM_SOFT
	normal.border_color = NAVY
	normal.set_border_width_all(5)
	normal.set_corner_radius_all(999)
	normal.anti_aliasing = true
	normal.shadow_color = Color(0.12, 0.23, 0.37, 0.30)
	normal.shadow_size = 0
	normal.shadow_offset = Vector2(4, 6)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = WHITE
	hover.border_color = accent
	hover.shadow_offset = Vector2(2, 4)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = CREAM_DEEP
	pressed.shadow_offset = Vector2(1, 2)
	button.add_theme_stylebox_override("pressed", pressed)
	# Guard: a near-white accent would produce an invisible glyph on the cream face.
	var glyph_color := accent.darkened(0.12) if accent.get_luminance() < 0.82 else NAVY
	button.add_theme_color_override("font_color", glyph_color)
	button.add_theme_color_override("font_hover_color", glyph_color.darkened(0.10))
	button.add_theme_color_override("font_pressed_color", glyph_color.darkened(0.25))
	button.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.0))
	button.add_theme_constant_override("outline_size", 0)
	button.add_theme_font_size_override("font_size", int(size * 0.42))
	apply_font(button, true)
	button.custom_minimum_size = Vector2(size, size)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_press_animation(button)
	add_hover_lift(button)
	return button

## Bottom navigation / secondary action button — cream candy tile (premium).
static func make_plank_button(text: String, icon_text: String = "", font_size: int = 26) -> Button:
	var button := Button.new()
	var full := (icon_text + "   " + text) if icon_text != "" else text
	button.text = full
	var normal := StyleBoxFlat.new()
	normal.bg_color = CREAM_SOFT
	normal.border_color = NAVY
	normal.set_border_width_all(4)
	normal.border_width_bottom = 8
	normal.set_corner_radius_all(RADIUS_MD + 4)
	normal.anti_aliasing = true
	normal.content_margin_left = 20
	normal.content_margin_right = 20
	normal.content_margin_top = 10
	normal.content_margin_bottom = 15
	normal.shadow_color = Color(0.12, 0.23, 0.37, 0.22)
	normal.shadow_size = 10
	normal.shadow_offset = Vector2(0, 5)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = WHITE
	hover.shadow_offset = Vector2(0, 6)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = CREAM_DEEP
	pressed.border_width_bottom = 3
	pressed.shadow_size = 2
	pressed.shadow_offset = Vector2(0, 1)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", NAVY)
	button.add_theme_color_override("font_hover_color", NAVY)
	button.add_theme_color_override("font_pressed_color", NAVY)
	button.add_theme_color_override("font_disabled_color", LOCKED)
	button.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.0))
	button.add_theme_constant_override("outline_size", 0)
	button.add_theme_font_size_override("font_size", font_size)
	apply_font(button, true)
	button.custom_minimum_size.y = TOUCH_MIN
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_press_animation(button)
	add_hover_lift(button)
	return button

static func style_wooden_button(font_size: int = 30) -> StyleBoxFlat:
	return _button_style("blue")

static func make_wooden_button(text: String, font_size: int = 30) -> Button:
	return make_button(text, "blue", font_size)

## Circular level node on the mission path (premium glossy disc).
static func make_node_disc(label_text: String, state: String, accent: Color, size: float = 108.0) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(size, size)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := StyleBoxFlat.new()
	var lip := Color("#D8E2F0")
	match state:
		"cleared":
			normal.bg_color = JUNGLE
			lip = JUNGLE_DEEP
		"next":
			normal.bg_color = YELLOW if accent.a <= 0.0 else accent
			lip = (YELLOW if accent.a <= 0.0 else accent).darkened(0.22)
		"open":
			normal.bg_color = WHITE
			lip = Color("#C6D4E8")
		_:
			normal.bg_color = Color("#E3EAF4")
			lip = Color("#C3CFE2")
	# Premium: navy outer rim + white halo illusion via thick border.
	normal.border_color = NAVY if state != "locked" else Color("#9AA7BD")
	normal.set_border_width_all(6 if state == "next" else 5)
	normal.set_corner_radius_all(9999)
	normal.anti_aliasing = true
	normal.shadow_color = Color(0.08, 0.16, 0.28, 0.28)
	normal.shadow_size = 20 if state == "next" else 12
	normal.shadow_offset = Vector2(0, 9)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = normal.bg_color.lightened(0.06)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = normal.bg_color.darkened(0.08)
	pressed.shadow_size = 4
	pressed.shadow_offset = Vector2(0, 2)
	button.add_theme_stylebox_override("pressed", pressed)
	if state == "locked":
		var locked_box := normal.duplicate() as StyleBoxFlat
		locked_box.bg_color = Color("#E7EDF7")
		locked_box.border_color = Color("#9AA7BD")
		locked_box.shadow_size = 4
		locked_box.shadow_offset = Vector2(0, 2)
		button.add_theme_stylebox_override("disabled", locked_box)
	var use_dark_text := normal.bg_color.get_luminance() > 0.55
	var tcol := INK if use_dark_text else WHITE
	button.add_theme_color_override("font_color", tcol)
	button.add_theme_color_override("font_hover_color", tcol)
	button.add_theme_color_override("font_pressed_color", tcol)
	if use_dark_text:
		button.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.0))
		button.add_theme_constant_override("outline_size", 0)
	else:
		button.add_theme_color_override("font_outline_color", lip.darkened(0.30))
		button.add_theme_constant_override("outline_size", maxi(4, int(size / 22.0)))
	button.add_theme_font_size_override("font_size", int(size * 0.38))
	apply_font(button, true)
	button.disabled = state == "locked"
	if state == "locked":
		button.add_theme_color_override("font_disabled_color", Color("#93A2B8"))
	add_press_animation(button)
	add_hover_lift(button)
	return button

## ------------------------------------------------------------------ progress
static func make_progress_bar(value: int, max_value: int, fill: Color, height: float = 40.0) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = float(max_value)
	bar.value = float(clampi(value, 0, max_value))
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#E4ECF7")
	bg.border_color = NAVY
	bg.set_border_width_all(3)
	bg.set_corner_radius_all(999)
	bg.anti_aliasing = true
	bg.shadow_color = Color(0.12, 0.23, 0.37, 0.14)
	bg.shadow_size = 8
	bg.shadow_offset = Vector2(0, 3)
	bar.add_theme_stylebox_override("background", bg)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill.lightened(0.05)
	fg.border_color = fill.darkened(0.18)
	fg.set_border_width_all(2)
	fg.set_corner_radius_all(999)
	fg.anti_aliasing = true
	fg.shadow_color = Color(fill.r, fill.g, fill.b, 0.35)
	fg.shadow_size = 10
	fg.shadow_offset = Vector2(0, 3)
	bar.add_theme_stylebox_override("fill", fg)
	bar.custom_minimum_size = Vector2(0, height)
	return bar

## ------------------------------------------------------------------ headers
## Screen title plate used by mission/section screens.
static func make_wood_sign(title: String, subtitle: String = "", font_size: int = 46) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := style_card(RADIUS_MD)
	style.bg_color = WHITE
	style.border_color = Color(BLUE.r, BLUE.g, BLUE.b, 0.20)
	style.content_margin_left = 34
	style.content_margin_right = 34
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	panel.add_child(box)
	var title_label := make_display(title, font_size, NAVY)
	box.add_child(title_label)
	if subtitle != "":
		box.add_child(make_label(subtitle, maxi(16, int(font_size * 0.38)), MUTED))
	return panel

## Consistent top HUD row: back button, title, optional right-side controls.
static func make_hud(title: String, subtitle: String = "", title_size: int = 34) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var title_box := VBoxContainer.new()
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", -2)
	row.add_child(title_box)
	var t := make_display(title, title_size, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	t.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.14, 0.55))
	t.add_theme_constant_override("outline_size", 6)
	title_box.add_child(t)
	if subtitle != "":
		var s := make_label(subtitle, 20, Color(1, 1, 1, 0.82), HORIZONTAL_ALIGNMENT_LEFT)
		title_box.add_child(s)
	return row

## ------------------------------------------------------------------ misc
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

## Card with ribbon medallion + title + description + optional status pill (premium).
static func make_item_card(title: String, description: String, glyph: String, accent: Color, pill_text: String = "", pill_kind: String = "") -> PanelContainer:
	var card := make_parchment()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	card.add_child(row)
	var medal := PanelContainer.new()
	var mstyle := StyleBoxFlat.new()
	mstyle.bg_color = accent
	mstyle.border_color = NAVY
	mstyle.set_border_width_all(4)
	mstyle.set_corner_radius_all(RADIUS_MD)
	mstyle.anti_aliasing = true
	mstyle.content_margin_left = 16
	mstyle.content_margin_right = 16
	mstyle.content_margin_top = 16
	mstyle.content_margin_bottom = 16
	mstyle.shadow_color = Color(accent.r, accent.g, accent.b, 0.35)
	mstyle.shadow_size = 12
	mstyle.shadow_offset = Vector2(0, 5)
	medal.add_theme_stylebox_override("panel", mstyle)
	var glyph_label := make_display(glyph, 36, WHITE)
	glyph_label.add_theme_color_override("font_outline_color", accent.darkened(0.35))
	glyph_label.add_theme_constant_override("outline_size", 4)
	medal.add_child(glyph_label)
	row.add_child(medal)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override("separation", 2)
	row.add_child(text)
	text.add_child(make_display(title, 26, NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	text.add_child(wrap_label(description, 19, MUTED))
	if pill_text != "":
		row.add_child(make_pill(pill_text, pill_kind if pill_kind != "" else "collected"))
	return card

## Rounded input field with focus ring and error state styling.
static func make_input(placeholder: String = "", font_size: int = 30) -> LineEdit:
	var edit := LineEdit.new()
	edit.placeholder_text = placeholder
	edit.add_theme_font_size_override("font_size", font_size)
	edit.add_theme_color_override("font_color", INK)
	edit.add_theme_color_override("font_placeholder_color", Color("#9AA7BD"))
	edit.add_theme_color_override("caret_color", BLUE)
	edit.add_theme_constant_override("minimum_character_width", 4)
	apply_font(edit, false)
	var normal := StyleBoxFlat.new()
	normal.bg_color = WHITE
	normal.border_color = NAVY
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(RADIUS_MD)
	normal.content_margin_left = 26
	normal.content_margin_right = 26
	normal.content_margin_top = 16
	normal.content_margin_bottom = 16
	normal.shadow_color = Color(0.12, 0.23, 0.37, 0.14)
	normal.shadow_size = 10
	normal.shadow_offset = Vector2(0, 5)
	edit.add_theme_stylebox_override("normal", normal)
	var focus := normal.duplicate() as StyleBoxFlat
	focus.border_color = BLUE
	focus.set_border_width_all(4)
	focus.shadow_color = Color(BLUE.r, BLUE.g, BLUE.b, 0.20)
	focus.shadow_size = 10
	edit.add_theme_stylebox_override("focus", focus)
	edit.custom_minimum_size.y = TOUCH_COMFORT
	return edit

static func make_divider(color: Color = Color("#E6EEF9"), thickness: int = 3) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = color
	rect.custom_minimum_size = Vector2(0, thickness)
	return rect

## Rounded track + solid grabber so sliders match the component library (premium).
static func apply_slider_theme(s: HSlider, accent: Color = BLUE) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#E4EBF6")
	track.border_color = NAVY
	track.set_border_width_all(3)
	track.set_corner_radius_all(12)
	track.content_margin_top = 8
	track.content_margin_bottom = 8
	track.shadow_color = Color(0.12, 0.23, 0.37, 0.12)
	track.shadow_size = 6
	track.shadow_offset = Vector2(0, 2)
	s.add_theme_stylebox_override("slider", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = accent
	fill.set_corner_radius_all(12)
	fill.content_margin_top = 8
	fill.content_margin_bottom = 8
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	s.add_theme_icon_override("grabber", _knob_icon(accent, 38))
	s.add_theme_icon_override("grabber_highlight", _knob_icon(accent, 42))

static func _knob_icon(color: Color, size: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var r := float(size) * 0.5 - 3.0
	var c := Vector2(size * 0.5, size * 0.5)
	for y in range(size):
		for x in range(size):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			var a := clampf(r - d + 1.0, 0.0, 1.0)
			var col := Color(1, 1, 1, a) if d > r - 6.0 else Color(color.r, color.g, color.b, 1.0)
			if d <= r - 6.0:
				# navy rim on the knob for candy weight
				if d > r - 10.0:
					col = Color(0.12, 0.23, 0.37, 1.0)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

## Small floating label for hero/section copy on dark backgrounds.
static func make_hero_text(text: String, font_size: int, color: Color = WHITE, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := make_display(text, font_size, color, align)
	label.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.15, 0.45))
	label.add_theme_constant_override("outline_size", 8)
	return label

# =====================================================================
# PREMIUM GAME CONTROLS — new factories (preserve old names for compat)
# Reusable components centralizing dimensions, typography, states.
# =====================================================================

## Primary game button: YELLOW lip with deep shadow, tall, wide, bold.
static func make_game_primary(text: String, icon_text: String = "", font_size: int = 32) -> Button:
	var full := (icon_text + "  " + text) if icon_text != "" else text
	var b := make_button(full, "orange", font_size)
	b.custom_minimum_size = Vector2(maxf(BTN_W_PRIMARY_MIN, b.custom_minimum_size.x), BTN_H_PRIMARY)
	b.add_theme_constant_override("outline_size", 0)
	add_press_animation(b)
	return b

## Secondary game button: clean white, blue edge, quieter.
static func make_game_secondary(text: String, icon_text: String = "", font_size: int = 26) -> Button:
	var full := (icon_text + "  " + text) if icon_text != "" else text
	var b := make_button(full, "light", font_size)
	b.custom_minimum_size = Vector2(BTN_W_SECONDARY_MIN, BTN_H_SECONDARY)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_press_animation(b)
	return b

## Compact / utility button (hint, small actions).
static func make_game_compact(text: String, kind: String = "blue", font_size: int = 22) -> Button:
	var b := make_button(text, kind, font_size)
	b.custom_minimum_size = Vector2(220, BTN_H_COMPACT)
	add_press_animation(b)
	return b

## Icon button — balanced padding + guaranteed 88px hit target.
static func make_game_icon(glyph: String, accent: Color = BLUE, size: float = ICON_MD) -> Button:
	var b := make_medallion(glyph, accent, size)
	if b.custom_minimum_size.x < ICON_TOUCH:
		b.custom_minimum_size = Vector2(ICON_TOUCH, ICON_TOUCH)
	add_press_animation(b)
	return b

## Adds a quick 0.94 squash press bounce (does not alter logic/timing).
static func add_press_animation(btn: Button) -> void:
	if btn.has_meta("_press_anim"):
		return
	btn.set_meta("_press_anim", true)
	btn.pivot_offset = Vector2.ZERO
	var do_anim := func() -> void:
		if not is_instance_valid(btn):
			return
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(0.94, 0.94), 0.06)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	btn.button_down.connect(func(): do_anim.call())

## Premium modal entrance: fade + rise 26 px + scale 0.94→1.0 with back ease.
static func animate_modal_enter(panel: Control) -> void:
	# Position tween is safe only for manually-anchored panels (CenterContainer
	# child panels are layout-owned). Use modulate+scale for container children.
	panel.modulate.a = 0.0
	panel.scale = Vector2(0.94, 0.94)
	panel.pivot_offset = panel.size * 0.5 if panel.size != Vector2.ZERO else Vector2(450, 200)
	var tw := panel.create_tween()
	tw.set_parallel(true)
	tw.tween_property(panel, "modulate:a", 1.0, ANIM_NORMAL).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Modal exit: fade + scale down 0.18 s, then callback (e.g. queue_free + emit).
## Input stays blocked during exit (caller controls layer visibility).
static func animate_modal_exit(panel: Control, callback: Callable) -> void:
	if panel.has_meta("_exiting"):
		return
	panel.set_meta("_exiting", true)
	panel.pivot_offset = panel.size * 0.5 if panel.size != Vector2.ZERO else Vector2(450, 200)
	var tw := panel.create_tween()
	tw.set_parallel(true)
	tw.tween_property(panel, "modulate:a", 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(panel, "scale", Vector2(0.94, 0.94), 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(callback)

## Staggered entrance for a VBox row (hero buttons, cards). Delays each child.
static func animate_stagger(parent: Control, step: float = 0.07) -> void:
	var i := 0
	for child in parent.get_children():
		if child is Control:
			var c := child as Control
			c.modulate.a = 0.0
			var tw := c.create_tween()
			var d := float(i) * step
			tw.tween_interval(d)
			tw.tween_property(c, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			i += 1

## Toggle switch for settings (game-style, not website checkbox).
## Returns a Button with ON/OFF styling; caller sets `pressed` + text via `set_toggle_state`.
static func make_toggle(on: bool, accent: Color = BLUE) -> Button:
	var b := Button.new()
	b.text = "ON" if on else "OFF"
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(160, 72)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", 22)
	apply_font(b, true)
	set_toggle_visual(b, on, accent)
	b.set_meta("toggle_accent", accent)
	return b

static func set_toggle_visual(b: Button, on: bool, accent: Color = BLUE) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = accent if on else Color("#E7EDF7")
	track.border_color = NAVY if on else Color("#C6D2E4")
	track.set_border_width_all(3)
	track.set_corner_radius_all(999)
	track.anti_aliasing = true
	track.content_margin_left = 22
	track.content_margin_right = 22
	track.content_margin_top = 14
	track.content_margin_bottom = 14
	track.shadow_color = Color(0.12, 0.23, 0.37, 0.18 if on else 0.08)
	track.shadow_size = 10 if on else 4
	track.shadow_offset = Vector2(0, 4 if on else 2)
	b.add_theme_stylebox_override("normal", track)
	var hover := track.duplicate() as StyleBoxFlat
	hover.bg_color = track.bg_color.lightened(0.08)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("focus", hover)
	var pressed := track.duplicate() as StyleBoxFlat
	pressed.shadow_size = 3
	pressed.shadow_offset = Vector2(0, 1)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_color_override("font_color", WHITE if on else MUTED)
	b.add_theme_color_override("font_hover_color", WHITE if on else NAVY)
	b.text = "ON" if on else "OFF"

## Game card: white + accent top stripe + deep soft shadow (premium).
static func make_game_card(accent: Color = Color("transparent"), radius: int = RADIUS_LG) -> PanelContainer:
	var panel := PanelContainer.new()
	var st := style_card(radius, accent)
	st.content_margin_left = 30
	st.content_margin_right = 30
	st.content_margin_top = 22
	st.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", st)
	return panel

## Game card with a solid accent ribbon on its top edge (stage / briefing cards).
## The caller adds content to the returned inner VBox. Structure is stable:
## PanelContainer > MarginContainer+VBOX (stripe + content host named "CardBody").
static func make_ribbon_card(accent: Color, radius: int = RADIUS_LG) -> PanelContainer:
	var panel := make_game_card(Color("transparent"), radius)
	panel.set_meta("ribbon", true)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(root)
	var stripe := ColorRect.new()
	stripe.color = accent
	stripe.custom_minimum_size = Vector2(0, 12)
	stripe.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(stripe)
	var body := VBoxContainer.new()
	body.name = "CardBody"
	body.add_theme_constant_override("separation", 10)
	root.add_child(body)
	return panel

## Settings row: icon medallion + title/caption + control (toggle/slider/button).
## Control stays a direct child so callers can connect signals.
static func make_settings_row(icon_glyph: String, accent: Color, title: String, caption: String, control: Control) -> PanelContainer:
	var card := make_game_card(Color("transparent"), RADIUS_MD)
	var st := card.get_theme_stylebox("panel") as StyleBoxFlat
	st.content_margin_left = 22
	st.content_margin_right = 22
	st.content_margin_top = 16
	st.content_margin_bottom = 16
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var medal := make_medallion(icon_glyph, accent, 72.0)
	medal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(medal)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	row.add_child(box)
	box.add_child(make_display(title, 26, NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	box.add_child(wrap_label(caption, 18, MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(control)
	return card

## Slider: compact, thumb-friendly (min height 56), with accent fill.
static func make_game_slider(accent: Color = BLUE) -> HSlider:
	var s := HSlider.new()
	s.custom_minimum_size = Vector2(340, 56)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	apply_slider_theme(s, accent)
	return s

## Section header for settings / hubs: eyebrow + gold rule + title.
## Wrapped in a MarginContainer so the eyebrow never touches the card edge
## on narrow screens — header, icon and text share one left inset.
static func make_section_header(text: String, accent: Color = YELLOW) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 8)
	m.add_theme_constant_override("margin_right", 8)
	m.add_theme_constant_override("margin_top", 14)
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	var eyebrow := make_label(text.to_upper(), 22, Color(1, 1, 1, 0.95), HORIZONTAL_ALIGNMENT_LEFT)
	apply_font(eyebrow, true)
	eyebrow.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
	eyebrow.add_theme_constant_override("shadow_offset_x", 2)
	eyebrow.add_theme_constant_override("shadow_offset_y", 2)
	v.add_child(eyebrow)
	var rule := ColorRect.new()
	rule.color = accent
	rule.custom_minimum_size = Vector2(160, 6)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(rule)
	m.add_child(v)
	return m

## Modal panel: cream hero-styled card ready for dim overlay; animate on enter.
static func make_modal_panel(min_w: float = 900.0) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(min_w, 0)
	var st := style_cream(RADIUS_XL)
	st.shadow_color = OFFSET_SHADOW
	st.shadow_size = 0
	st.shadow_offset = Vector2(16, 16)
	st.content_margin_left = 40
	st.content_margin_right = 40
	st.content_margin_top = 32
	st.content_margin_bottom = 28
	p.add_theme_stylebox_override("panel", st)
	return p

## HUD progress chip row (compact, thumb-safe).
static func make_hud_chip(text: String, accent: Color, font_size: int = 20) -> PanelContainer:
	var c := make_stat_chip_dark(text, accent, font_size)
	c.add_theme_constant_override("separation", 0)
	return c

## Selection card (survivor / mode): white tile with accent ring when chosen.
static func make_selection_card(title: String, subtitle: String, glyph: String, accent: Color, chosen: bool = false) -> PanelContainer:
	var card := make_card(accent if chosen else Color("transparent"), RADIUS_LG)
	if chosen:
		var st := card.get_theme_stylebox("panel") as StyleBoxFlat
		st.bg_color = Color("#EAF2FF")
		st.set_border_width_all(4)
		st.border_color = accent
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var tile := PanelContainer.new()
	var ts := StyleBoxFlat.new()
	ts.bg_color = accent
	ts.set_corner_radius_all(RADIUS_MD)
	ts.content_margin_left = 14
	ts.content_margin_right = 14
	ts.content_margin_top = 14
	ts.content_margin_bottom = 14
	ts.shadow_color = Color(accent.r, accent.g, accent.b, 0.35)
	ts.shadow_size = 10
	ts.shadow_offset = Vector2(0, 4)
	tile.add_theme_stylebox_override("panel", ts)
	tile.add_child(make_display(glyph, 36, WHITE))
	row.add_child(tile)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(col)
	col.add_child(make_display(title, 26, NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	col.add_child(make_label(subtitle, 18, MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	return card
