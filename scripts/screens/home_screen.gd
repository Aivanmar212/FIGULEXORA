class_name HomeScreen
extends FigulexoraScreen
## Main menu — "Gateway" composition.
##
## A single illustrated fantasy jungle carries the whole screen. The brand sits
## top-left, the player profile and settings top-right, the selected explorer
## stands on the left with the editorial welcome block beside them, and a
## floating parchment menu panel holds the primary actions on the right. A
## glass dock across the bottom keeps the secondary destinations one tap away.
##
## Contracts preserved: HomeRoot, ModePanelWrap, BottomBarWrap, SoloButton,
## GroupButton, ContinueButton, SettingsButton, HowToButton, BadgesButton,
## ProgressButton, BagButton. Routes and save writes are unchanged.

const HERO_W := 448.0
const INTRO_W := 620.0
const PANEL_W := 596.0

const GOLD_SOFT := Color("#D9BE86")
const CREAM_TEXT := Color("#FBF4E4")
const MUTED_LIGHT := Color(0.86, 0.89, 0.86, 0.74)

# Decorative fireflies: [anchor_x, anchor_y, size, colour]
const FIREFLIES := [
	[0.075, 0.40, 18, "#FFE9A8"],
	[0.145, 0.62, 12, "#FFF3C8"],
	[0.205, 0.31, 15, "#BFE9FF"],
	[0.105, 0.78, 11, "#FFD98A"],
	[0.255, 0.72, 20, "#FFE9A8"],
	[0.315, 0.48, 13, "#CFF6FF"],
	[0.585, 0.35, 15, "#FFF3C8"],
	[0.625, 0.66, 11, "#FFE9A8"],
	[0.545, 0.80, 16, "#BFE9FF"],
	[0.365, 0.86, 13, "#FFD98A"],
	[0.455, 0.24, 12, "#FFF3C8"],
	[0.525, 0.55, 19, "#FFE9A8"],
]

func _ready() -> void:
	super()
	UIKit.make_fantasy_background(false, 0.12, self)
	_add_vignette()
	_add_portal_glow()
	_add_intro_scrim()
	_add_bottom_scrim()
	_add_water_shimmer()
	_add_fireflies()
	AudioManager.play_open()
	AudioManager.play_context("menu")

	var m := safe_margins()
	var root := VBoxContainer.new()
	root.name = "HomeRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = m.left + 44
	root.offset_right = -m.right - 44
	root.offset_top = m.top + 22
	root.offset_bottom = -m.bottom - 20
	root.add_theme_constant_override("separation", 16)
	add_child(root)

	root.add_child(_build_top_bar())

	# Large font setting can raise the welcome column above the viewport. In that
	# case the centre row scrolls (the top bar and dock stay pinned); at the
	# default scale the original non-scrolling composition is untouched.
	var center_parent: Container = root
	if UIKit.font_scale > 1.1:
		var center_scroll := ScrollContainer.new()
		center_scroll.name = "CenterScroll"
		center_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		center_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		root.add_child(center_scroll)
		center_parent = center_scroll
	var center := HBoxContainer.new()
	center.name = "CenterRow"
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("separation", 28)
	center_parent.add_child(center)

	if UIKit.is_portrait_mode():
		center.add_child(_build_mode_panel())
	else:
		center.add_child(_build_hero_column())
		center.add_child(_build_intro_column())
		center.add_child(UIKit.make_spacer_h())
		center.add_child(_build_mode_panel())

	root.add_child(_build_dock())
	UIKit.animate_stagger(root, 0.08)

# =====================================================================
# Animated backdrop layers
# =====================================================================
func _radial_texture(center: Color, edge: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, center)
	g.set_color(1, edge)
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 1.0)
	return tex

func _additive(rect: TextureRect) -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	rect.material = mat

## Cinematic edge falloff. Pulls the eye to the explorer and the portal while
## giving the bright illustration a richer, more finished value range.
func _add_vignette() -> void:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.52, 1.0])
	g.colors = PackedColorArray([
		Color(0.01, 0.03, 0.05, 0.0),
		Color(0.01, 0.03, 0.05, 0.0),
		Color(0.01, 0.03, 0.05, 0.52),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 1.0)
	var rect := TextureRect.new()
	rect.name = "Vignette"
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)

## Breathing cyan bloom over the ruin portal (drawn under the UI scrims).
func _add_portal_glow() -> void:
	var glow := TextureRect.new()
	glow.name = "PortalGlow"
	glow.texture = _radial_texture(Color(0.58, 0.97, 1.0, 0.80), Color(0.16, 0.72, 1.0, 0.0))
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.anchor_left = 0.475
	glow.anchor_right = 0.475
	glow.anchor_top = 0.585
	glow.anchor_bottom = 0.585
	glow.offset_left = -250
	glow.offset_right = 250
	glow.offset_top = -300
	glow.offset_bottom = 300
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.modulate.a = 0.55
	_additive(glow)
	add_child(glow)
	glow.resized.connect(func():
		if is_instance_valid(glow):
			glow.pivot_offset = glow.size * 0.5)
	var tw := glow.create_tween().set_loops()
	tw.tween_property(glow, "modulate:a", 0.95, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(glow, "scale", Vector2(1.04, 1.04), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(glow, "modulate:a", 0.50, 2.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(glow, "scale", Vector2(0.97, 0.97), 2.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

## Soft oval value lift behind the editorial column. A radial falloff on every
## side avoids the hard vertical band a linear scrim left across the portal.
func _add_intro_scrim() -> void:
	var rect := TextureRect.new()
	rect.name = "IntroScrim"
	rect.texture = _radial_texture(Color(0.015, 0.05, 0.08, 0.62), Color(0.015, 0.05, 0.08, 0.0))
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.anchor_left = 0.375
	rect.anchor_right = 0.375
	rect.anchor_top = 0.46
	rect.anchor_bottom = 0.46
	rect.offset_left = -620
	rect.offset_right = 620
	rect.offset_top = -380
	rect.offset_bottom = 380
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)

func _add_bottom_scrim() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(0.01, 0.03, 0.05, 0.0))
	g.set_color(1, Color(0.01, 0.03, 0.05, 0.55))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 8
	tex.height = 128
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	var rect := TextureRect.new()
	rect.name = "BottomScrim"
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.anchor_left = 0.0
	rect.anchor_right = 1.0
	rect.anchor_top = 1.0
	rect.anchor_bottom = 1.0
	rect.offset_top = -280
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)

## Slow cyan highlights drifting on the river below the ruin steps.
func _add_water_shimmer() -> void:
	var specs := [
		[0.470, 0.905, 340.0, 6.0, 3.1],
		[0.505, 0.940, 420.0, 5.0, 3.8],
		[0.455, 0.965, 280.0, 4.0, 2.7],
		[0.540, 0.885, 220.0, 4.0, 4.4],
	]
	for i in range(specs.size()):
		var s: Array = specs[i]
		var bar := TextureRect.new()
		bar.name = "WaterShimmer%d" % i
		var g := Gradient.new()
		g.set_color(0, Color(0.72, 0.96, 1.0, 0.0))
		g.set_color(1, Color(0.72, 0.96, 1.0, 0.0))
		g.add_point(0.5, Color(0.92, 1.0, 1.0, 0.9))
		var tex := GradientTexture2D.new()
		tex.gradient = g
		tex.width = 256
		tex.height = 8
		tex.fill_from = Vector2(0, 0)
		tex.fill_to = Vector2(1, 0)
		bar.texture = tex
		bar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bar.stretch_mode = TextureRect.STRETCH_SCALE
		bar.anchor_left = float(s[0])
		bar.anchor_right = float(s[0])
		bar.anchor_top = float(s[1])
		bar.anchor_bottom = float(s[1])
		bar.offset_left = -float(s[2]) * 0.5
		bar.offset_right = float(s[2]) * 0.5
		bar.offset_top = -float(s[3]) * 0.5
		bar.offset_bottom = float(s[3]) * 0.5
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.modulate.a = 0.20
		_additive(bar)
		add_child(bar)
		bar.resized.connect(func():
			if is_instance_valid(bar):
				bar.pivot_offset = bar.size * 0.5)
		var tw := bar.create_tween().set_loops()
		tw.tween_interval(0.35 * i)
		tw.tween_property(bar, "modulate:a", 0.62, 1.6).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(bar, "scale:x", 1.06, 1.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(bar, "modulate:a", 0.12, 1.9).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(bar, "scale:x", 0.96, 1.9).set_trans(Tween.TRANS_SINE)

## Warm motes drifting over the canopy and the ruin clearing.
func _add_fireflies() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 74
	for i in range(FIREFLIES.size()):
		var spec: Array = FIREFLIES[i]
		var size := float(spec[2])
		var dot := TextureRect.new()
		dot.name = "Firefly%d" % i
		dot.texture = _radial_texture(Color(1.0, 0.97, 0.78, 1.0), Color(1.0, 0.90, 0.52, 0.0))
		dot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		dot.stretch_mode = TextureRect.STRETCH_SCALE
		dot.anchor_left = float(spec[0])
		dot.anchor_right = float(spec[0])
		dot.anchor_top = float(spec[1])
		dot.anchor_bottom = float(spec[1])
		dot.offset_left = -size * 0.5
		dot.offset_right = size * 0.5
		dot.offset_top = -size * 0.5
		dot.offset_bottom = size * 0.5
		dot.modulate = Color.from_string(String(spec[3]), Color("#FFE9A8"))
		dot.modulate.a = 0.0
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_additive(dot)
		add_child(dot)
		var drift := Vector2(rng.randf_range(-26.0, 26.0), rng.randf_range(-34.0, -12.0))
		var dur := rng.randf_range(2.8, 4.6)
		var tw := dot.create_tween().set_loops()
		tw.tween_interval(rng.randf_range(0.0, 2.0))
		tw.tween_property(dot, "modulate:a", rng.randf_range(0.55, 0.95), 1.1).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(dot, "position", dot.position + drift, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(dot, "modulate:a", 0.08, 1.3).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(dot, "position", dot.position, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

# =====================================================================
# Top bar
# =====================================================================
func _build_top_bar() -> Control:
	var row := HBoxContainer.new()
	row.name = "TopBar"
	row.custom_minimum_size = Vector2(0, 96)
	row.add_theme_constant_override("separation", 16)

	var brand_wrap := PanelContainer.new()
	brand_wrap.name = "BrandWrap"
	brand_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brand_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(0.02, 0.06, 0.09, 0.58)
	bs.border_color = Color(0.89, 0.73, 0.42, 0.26)
	bs.set_border_width_all(1)
	bs.set_corner_radius_all(24)
	bs.anti_aliasing = true
	bs.content_margin_left = 18
	bs.content_margin_right = 24
	bs.content_margin_top = 8
	bs.content_margin_bottom = 10
	bs.shadow_color = Color(0.0, 0.02, 0.04, 0.35)
	bs.shadow_size = 16
	bs.shadow_offset = Vector2(0, 6)
	brand_wrap.add_theme_stylebox_override("panel", bs)
	brand_wrap.add_child(UIKit.make_brand_lockup(true, 72.0, 13))
	row.add_child(brand_wrap)

	row.add_child(UIKit.make_spacer_h())
	row.add_child(_build_profile_chip())

	var gear := UIKit.make_game_icon(UIKit.ICON_SETTINGS, UIKit.GOLD, 78.0)
	gear.name = "SettingsButton"
	gear.tooltip_text = "Settings"
	gear.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gear.pressed.connect(_open_settings)
	row.add_child(gear)
	return row

func _build_profile_chip() -> Control:
	var chip := PanelContainer.new()
	chip.name = "ProfileChip"
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.03, 0.08, 0.12, 0.84)
	st.border_color = Color(0.89, 0.73, 0.42, 0.42)
	st.set_border_width_all(2)
	st.set_corner_radius_all(999)
	st.anti_aliasing = true
	st.content_margin_left = 10
	st.content_margin_right = 26
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	st.shadow_color = Color(0.0, 0.02, 0.04, 0.42)
	st.shadow_size = 16
	st.shadow_offset = Vector2(0, 6)
	chip.add_theme_stylebox_override("panel", st)

	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	chip.add_child(line)
	var avatar := UIKit.make_avatar(PlayerCharacter.full_body(), 60.0)
	avatar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(avatar)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", -2)
	line.add_child(col)
	var pname := SaveService.active_player_name().strip_edges()
	if pname == "":
		pname = "Explorer"
	var name_label := UIKit.make_display(pname.substr(0, 14), 20, Color("#F6EEDC"), HORIZONTAL_ALIGNMENT_LEFT)
	col.add_child(name_label)
	var points := UIKit.make_label("★  %d POINTS" % SaveService.active_points(), 14, Color("#E9C46A"), HORIZONTAL_ALIGNMENT_LEFT)
	col.add_child(points)
	return chip

# =====================================================================
# Explorer hero
# =====================================================================
func _build_hero_column() -> Control:
	var col := VBoxContainer.new()
	col.name = "HeroColumn"
	col.custom_minimum_size = Vector2(HERO_W, 0)
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)

	var stage := Control.new()
	stage.name = "ExplorerHero"
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var halo := TextureRect.new()
	halo.name = "HeroHalo"
	halo.texture = _radial_texture(Color(1.0, 0.92, 0.62, 0.50), Color(1.0, 0.84, 0.38, 0.0))
	halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	halo.stretch_mode = TextureRect.STRETCH_SCALE
	halo.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	halo.offset_left = -270
	halo.offset_right = 270
	halo.offset_top = -470
	halo.offset_bottom = 50
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(halo)

	# Contact shadow so the explorer reads as standing on the jungle floor
	# instead of floating in front of the mountains.
	var shadow := TextureRect.new()
	shadow.name = "HeroContactShadow"
	shadow.texture = _radial_texture(Color(0.01, 0.04, 0.02, 0.52), Color(0.01, 0.04, 0.02, 0.0))
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_SCALE
	shadow.anchor_left = 0.5
	shadow.anchor_right = 0.5
	shadow.anchor_top = 1.0
	shadow.anchor_bottom = 1.0
	shadow.offset_left = -160
	shadow.offset_right = 160
	shadow.offset_top = -86
	shadow.offset_bottom = -26
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(shadow)

	var host := Control.new()
	host.name = "ExplorerHost"
	host.set_script(load("res://scripts/characters/illustrated_host.gd"))
	host.set_character(PlayerCharacter.id())
	host.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.offset_top = 4
	host.offset_bottom = -4
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.resized.connect(func():
		if is_instance_valid(host):
			host.pivot_offset = host.size * 0.5)
	stage.add_child(host)

	col.add_child(stage)
	col.add_child(_build_nameplate())
	return col

func _build_nameplate() -> Control:
	var center := CenterContainer.new()
	center.name = "HeroNameplate"
	var pill := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.03, 0.08, 0.12, 0.82)
	st.border_color = Color(0.89, 0.73, 0.42, 0.48)
	st.set_border_width_all(2)
	st.set_corner_radius_all(999)
	st.anti_aliasing = true
	st.content_margin_left = 20
	st.content_margin_right = 24
	st.content_margin_top = 8
	st.content_margin_bottom = 9
	st.shadow_color = Color(0.0, 0.02, 0.04, 0.40)
	st.shadow_size = 14
	st.shadow_offset = Vector2(0, 5)
	pill.add_theme_stylebox_override("panel", st)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	pill.add_child(row)
	var dot := PanelContainer.new()
	dot.custom_minimum_size = Vector2(10, 10)
	var ds := StyleBoxFlat.new()
	ds.bg_color = PlayerCharacter.accent()
	ds.set_corner_radius_all(999)
	ds.anti_aliasing = true
	dot.add_theme_stylebox_override("panel", ds)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(dot)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", -5)
	row.add_child(col)
	col.add_child(UIKit.make_display(PlayerCharacter.character_name().to_upper(), 20, CREAM_TEXT, HORIZONTAL_ALIGNMENT_LEFT))
	col.add_child(UIKit.make_label(PlayerCharacter.role().to_upper(), 13, GOLD_SOFT, HORIZONTAL_ALIGNMENT_LEFT))
	center.add_child(pill)
	return center

# =====================================================================
# Editorial intro
# =====================================================================
func _build_intro_column() -> Control:
	var col := VBoxContainer.new()
	col.name = "IntroColumn"
	col.custom_minimum_size = Vector2(INTRO_W, 0)
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 14)

	var eyebrow := UIKit.make_label("A  F A N T A S Y  L A N G U A G E  A D V E N T U R E", 16, Color("#F0D49A"), HORIZONTAL_ALIGNMENT_LEFT)
	eyebrow.add_theme_color_override("font_outline_color", Color(0.02, 0.07, 0.12, 0.85))
	eyebrow.add_theme_constant_override("outline_size", 3)
	eyebrow.add_theme_color_override("font_shadow_color", Color(0, 0.02, 0.05, 0.65))
	eyebrow.add_theme_constant_override("shadow_offset_x", 1)
	eyebrow.add_theme_constant_override("shadow_offset_y", 2)
	col.add_child(eyebrow)

	var headline := UIKit.make_outlined("THE WILD IS\nCALLING.", 68, CREAM_TEXT, Color(0.03, 0.10, 0.16, 0.92), HORIZONTAL_ALIGNMENT_LEFT)
	headline.add_theme_constant_override("outline_size", 5)
	headline.add_theme_color_override("font_shadow_color", Color(0, 0.02, 0.05, 0.70))
	headline.add_theme_constant_override("shadow_offset_x", 2)
	headline.add_theme_constant_override("shadow_offset_y", 5)
	headline.add_theme_constant_override("line_spacing", -6)
	headline.autowrap_mode = TextServer.AUTOWRAP_OFF
	col.add_child(headline)

	var sub := UIKit.make_outlined(
		"Guide the survivors home through the lost jungle of Tagongon. Learn figures of speech one expedition at a time.",
		22, Color(0.97, 0.99, 1.0, 0.99), Color(0.02, 0.07, 0.12, 0.92),
		HORIZONTAL_ALIGNMENT_LEFT, true)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.custom_minimum_size = Vector2(INTRO_W, 0)
	sub.add_theme_constant_override("outline_size", 3)
	sub.add_theme_color_override("font_shadow_color", Color(0, 0.02, 0.05, 0.70))
	sub.add_theme_constant_override("shadow_offset_x", 1)
	sub.add_theme_constant_override("shadow_offset_y", 2)
	col.add_child(sub)

	var rule := UIKit.make_divider(Color(0.89, 0.73, 0.42, 0.38), 2)
	rule.custom_minimum_size = Vector2(180, 2)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(rule)

	col.add_child(_build_topic_row())

	# Nudge the editorial block above the portal sightline.
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(0, 200)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(pad)
	return col

func _build_topic_row() -> Control:
	var row := HBoxContainer.new()
	row.name = "TopicRow"
	row.add_theme_constant_override("separation", 10)
	var specs := [
		["SIMILE", UIKit.JUNGLE],
		["METAPHOR", UIKit.BLUE],
		["PERSONIFY", UIKit.ORANGE],
	]
	for spec in specs:
		var tile := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.03, 0.08, 0.12, 0.62)
		st.border_color = Color(0.89, 0.73, 0.42, 0.26)
		st.set_border_width_all(1)
		st.set_corner_radius_all(999)
		st.anti_aliasing = true
		st.content_margin_left = 16
		st.content_margin_right = 18
		st.content_margin_top = 8
		st.content_margin_bottom = 9
		tile.add_theme_stylebox_override("panel", st)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 9)
		tile.add_child(line)
		var dot := PanelContainer.new()
		dot.custom_minimum_size = Vector2(9, 9)
		var ds := StyleBoxFlat.new()
		ds.bg_color = spec[1] as Color
		ds.set_corner_radius_all(999)
		ds.anti_aliasing = true
		dot.add_theme_stylebox_override("panel", ds)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(dot)
		var label := UIKit.make_label(String(spec[0]), 14, Color("#EDE3CE"), HORIZONTAL_ALIGNMENT_LEFT)
		label.add_theme_color_override("font_shadow_color", Color(0, 0.02, 0.05, 0.5))
		line.add_child(label)
		row.add_child(tile)
	return row

# =====================================================================
# Menu panel
# =====================================================================
func _panel_style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.035, 0.075, 0.105, 0.90)
	box.border_color = Color(0.89, 0.73, 0.42, 0.44)
	box.set_border_width_all(2)
	box.border_width_top = 3
	box.set_corner_radius_all(34)
	box.anti_aliasing = true
	box.content_margin_left = 34
	box.content_margin_right = 34
	box.content_margin_top = 30
	box.content_margin_bottom = 26
	box.shadow_color = Color(0.0, 0.02, 0.04, 0.58)
	box.shadow_size = 36
	box.shadow_offset = Vector2(0, 16)
	return box

func _build_mode_panel() -> Control:
	var wrap := PanelContainer.new()
	wrap.name = "ModePanelWrap"
	wrap.custom_minimum_size = Vector2(PANEL_W, 0)
	wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL if UIKit.is_portrait_mode() else Control.SIZE_SHRINK_END
	wrap.add_theme_stylebox_override("panel", _panel_style())

	var returning := SaveService.has_profile() or SaveService.intro_seen() or SaveService.intro_lesson_page() > 0

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	wrap.add_child(col)

	var tag := UIKit.make_label("WELCOME BACK, EXPLORER" if returning else "YOUR ADVENTURE AWAITS", 15, GOLD_SOFT, HORIZONTAL_ALIGNMENT_LEFT)
	col.add_child(tag)
	var title := UIKit.make_display("CHOOSE YOUR PATH", 32, CREAM_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	col.add_child(title)
	col.add_child(UIKit.make_divider(Color(0.89, 0.73, 0.42, 0.34), 2))

	if returning:
		var resume := _menu_action("CONTINUE ADVENTURE", "Pick up exactly where you left off", "▶", "gold")
		resume.name = "ContinueButton"
		resume.tooltip_text = "Return to your adventure where you left off"
		resume.pressed.connect(_on_continue)
		col.add_child(resume)

	var start := _menu_action("START ADVENTURE", "Begin a brand-new expedition", "✦", "blue" if returning else "gold")
	start.name = "SoloButton"
	start.tooltip_text = "Play on your own and learn at your own pace"
	start.pressed.connect(func(): _start_mode("solo"))
	col.add_child(start)

	var group := _menu_action("GROUP ADVENTURE", "Pass-and-play with 2–4 friends", "◈", "glass")
	group.name = "GroupButton"
	group.tooltip_text = "Pass-and-play with 2–4 friends"
	group.pressed.connect(func(): _start_mode("group"))
	col.add_child(group)

	var utility := HBoxContainer.new()
	utility.add_theme_constant_override("separation", 10)
	var settings := _compact_action("SETTINGS", "⚙", "glass")
	settings.name = "SettingsMenuButton"
	settings.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings.pressed.connect(_open_settings)
	utility.add_child(settings)
	var quit := _compact_action("EXIT GAME", "✕", "glass")
	quit.name = "ExitButton"
	quit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quit.pressed.connect(_confirm_exit)
	utility.add_child(quit)
	col.add_child(utility)

	col.add_child(_panel_footer())
	return wrap

func _text_color(kind: String) -> Color:
	match kind:
		"gold":
			return Color("#14202E")
		"blue":
			return Color("#FFFFFF")
		_:
			return CREAM_TEXT

func _sub_text_color(kind: String) -> Color:
	match kind:
		"gold":
			return Color(0.10, 0.14, 0.18, 0.72)
		"blue":
			return Color(1, 1, 1, 0.76)
		_:
			return Color(0.94, 0.90, 0.82, 0.62)

func _disc_bg(kind: String) -> Color:
	match kind:
		"gold":
			return Color(0.08, 0.13, 0.18, 0.14)
		"blue":
			return Color(1, 1, 1, 0.16)
		_:
			return Color(0.89, 0.73, 0.42, 0.16)

func _action_style(kind: String, state: String) -> StyleBoxFlat:
	var bg := Color("#E9C46A")
	var edge := Color("#8A6420")
	match kind:
		"gold":
			bg = Color("#E9C46A")
			edge = Color("#8A6420")
		"blue":
			bg = Color("#2E6E9E")
			edge = Color("#1D5278")
		_:
			bg = Color(0.06, 0.13, 0.19, 0.88)
			edge = Color(0.89, 0.73, 0.42, 0.42)
	if state == "hover":
		bg = bg.lightened(0.07)
		if kind == "glass":
			edge = Color(0.94, 0.81, 0.53, 0.86)
		else:
			edge = edge.lightened(0.10)
	elif state == "pressed":
		bg = bg.darkened(0.10)
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = edge
	box.set_border_width_all(2)
	box.border_width_bottom = 4 if state != "pressed" else 2
	box.set_corner_radius_all(20)
	box.anti_aliasing = true
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 8
	box.content_margin_bottom = 10 if state != "pressed" else 8
	box.shadow_color = Color(0.0, 0.02, 0.04, 0.44 if state != "pressed" else 0.18)
	box.shadow_size = 16 if state != "pressed" else 4
	box.shadow_offset = Vector2(0, 8 if state != "pressed" else 2)
	return box

func _apply_action_styles(b: Button, kind: String) -> void:
	var normal := _action_style(kind, "normal")
	var hover := _action_style(kind, "hover")
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("focus", hover)
	b.add_theme_stylebox_override("pressed", _action_style(kind, "pressed"))

func _menu_action(title: String, subtitle: String, glyph: String, kind: String) -> Button:
	var b := Button.new()
	b.text = ""
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 108)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_action_styles(b, kind)

	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12
	row.offset_right = -14
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)

	var disc := PanelContainer.new()
	disc.custom_minimum_size = Vector2(52, 52)
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ds := StyleBoxFlat.new()
	ds.bg_color = _disc_bg(kind)
	ds.set_corner_radius_all(999)
	ds.anti_aliasing = true
	disc.add_theme_stylebox_override("panel", ds)
	var gl := UIKit.make_display(glyph, 23, _text_color(kind))
	gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.add_child(gl)
	row.add_child(disc)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", -4)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	var t := UIKit.make_display(title, 21, _text_color(kind), HORIZONTAL_ALIGNMENT_LEFT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(t)
	var s := UIKit.make_label(subtitle, 14, _sub_text_color(kind), HORIZONTAL_ALIGNMENT_LEFT)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(s)

	var chev := UIKit.make_display("›", 30, _sub_text_color(kind))
	chev.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chev.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(chev)

	b.pressed.connect(func(): AudioManager.play_click())
	UIKit.add_press_animation(b)
	UIKit.add_hover_lift(b)
	return b

func _compact_action(title: String, glyph: String, kind: String) -> Button:
	var b := Button.new()
	b.text = ""
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 104)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_action_styles(b, kind)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	var gl := UIKit.make_display(glyph, 18, _sub_text_color(kind))
	gl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(gl)
	var label := UIKit.make_display(title, 16, _text_color(kind), HORIZONTAL_ALIGNMENT_LEFT)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	b.pressed.connect(func(): AudioManager.play_click())
	UIKit.add_press_animation(b)
	UIKit.add_hover_lift(b)
	return b

func _panel_footer() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var dot := PanelContainer.new()
	dot.custom_minimum_size = Vector2(8, 8)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color("#6FD08C")
	ds.set_corner_radius_all(999)
	ds.anti_aliasing = true
	dot.add_theme_stylebox_override("panel", ds)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(dot)
	row.add_child(UIKit.make_label("PROGRESS SAVED AUTOMATICALLY", 12, Color(0.85, 0.87, 0.80, 0.55)))
	return row

# =====================================================================
# Bottom dock
# =====================================================================
func _dock_style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.03, 0.07, 0.10, 0.80)
	box.border_color = Color(0.89, 0.73, 0.42, 0.32)
	box.set_border_width_all(1)
	box.border_width_top = 2
	box.set_corner_radius_all(999)
	box.anti_aliasing = true
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	box.shadow_color = Color(0.0, 0.02, 0.04, 0.45)
	box.shadow_size = 22
	box.shadow_offset = Vector2(0, 9)
	return box

func _build_dock() -> Control:
	var center := CenterContainer.new()
	center.name = "BottomBarWrap"
	center.custom_minimum_size = Vector2(0, 124)
	var bar := PanelContainer.new()
	bar.name = "DockBar"
	bar.custom_minimum_size = Vector2(1180, 120)
	bar.add_theme_stylebox_override("panel", _dock_style())
	var row := HBoxContainer.new()
	row.name = "DockRow"
	row.add_theme_constant_override("separation", 2)
	bar.add_child(row)

	var specs := [
		["HowToButton", "HOW TO PLAY", "book", func():
			Flow.return_scene = "res://scenes/home/home.tscn"
			change_scene("res://scenes/how_to/how_to.tscn")],
		["BadgesButton", "MY BADGES", "badge", func():
			Flow.return_scene = "res://scenes/home/home.tscn"
			change_scene("res://scenes/badges/badges.tscn")],
		["ProgressButton", "MY PROGRESS", "trophy", func():
			Flow.return_scene = "res://scenes/home/home.tscn"
			change_scene("res://scenes/progress/progress.tscn")],
		["BagButton", "EXPLORER BAG", "bag", func():
			Flow.return_scene = "res://scenes/home/home.tscn"
			change_scene("res://scenes/bag/bag.tscn")],
	]
	for i in range(specs.size()):
		if i > 0:
			var sep := ColorRect.new()
			sep.color = Color(0.89, 0.73, 0.42, 0.16)
			sep.custom_minimum_size = Vector2(1, 36)
			sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(sep)
		var spec: Array = specs[i]
		_add_dock_button(row, String(spec[0]), String(spec[1]), String(spec[2]), spec[3])
	center.add_child(bar)
	return center

func _add_dock_button(bar: HBoxContainer, node_name: String, caption: String, disc_name: String, action: Callable) -> void:
	var b := Button.new()
	b.name = node_name
	b.text = ""
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 104)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0)
	normal.set_corner_radius_all(999)
	normal.anti_aliasing = true
	normal.content_margin_left = 8
	normal.content_margin_right = 8
	b.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(1, 1, 1, 0.08)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("focus", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0, 0, 0, 0.24)
	b.add_theme_stylebox_override("pressed", pressed)

	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	var disc := TextureRect.new()
	disc.texture = GameKit.disc_texture(disc_name)
	disc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	disc.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	disc.custom_minimum_size = Vector2(52, 52)
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(disc)
	var cap := UIKit.make_label(caption, 15, Color("#EDE3CE"), HORIZONTAL_ALIGNMENT_LEFT)
	cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(cap)

	b.pressed.connect(func(): AudioManager.play_click(); action.call())
	UIKit.add_press_animation(b)
	bar.add_child(b)

# =====================================================================
# Actions
# =====================================================================
func _start_mode(mode: String) -> void:
	AudioManager.play_select()
	Flow.play_mode = mode
	SaveService.set_identity(SaveService.player_name(), SaveService.survivor(), mode)
	if mode != "group":
		SaveService.clear_group()
	change_scene("res://scenes/survivor/survivor.tscn")

func _on_continue() -> void:
	AudioManager.play_select()
	if SaveService.intro_seen():
		change_scene("res://scenes/world_map/world_map.tscn")
	elif SaveService.intro_lesson_page() > 0 or (not SaveService.intro_seen() and SaveService.has_profile()):
		change_scene("res://scenes/lessons/lessons.tscn")
	else:
		change_scene("res://scenes/world_map/world_map.tscn")

func _open_settings() -> void:
	AudioManager.play_click()
	Flow.return_scene = "res://scenes/home/home.tscn"
	change_scene("res://scenes/settings/settings.tscn")

func _confirm_exit() -> void:
	AudioManager.play_click()
	var overlay := Control.new()
	overlay.name = "ExitConfirm"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(UIKit.make_dialog_dim(Color(0.01, 0.03, 0.06, 0.80)))
	var center := UIKit.make_dialog_center()
	overlay.add_child(center)
	var panel := UIKit.make_modal_panel(620.0)
	center.add_child(panel)
	UIKit.animate_modal_enter(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	box.add_child(UIKit.make_display("LEAVE THE ADVENTURE?", 32, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(UIKit.wrap_label("Your progress is saved automatically. You can return any time.", 20, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	var stay := UIKit.make_game_secondary("STAY", "", 24)
	stay.custom_minimum_size = Vector2(200, 84)
	stay.pressed.connect(func():
		AudioManager.play_close()
		UIKit.animate_modal_exit(panel, func(): overlay.queue_free()))
	row.add_child(stay)
	var leave := UIKit.make_game_primary("EXIT GAME", "", 24)
	leave.custom_minimum_size = Vector2(240, 84)
	leave.pressed.connect(func():
		AudioManager.play_close()
		get_tree().quit())
	row.add_child(leave)
	add_child(overlay)
