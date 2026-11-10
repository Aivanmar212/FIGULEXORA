class_name SplashScreen
extends FigulexoraScreen
## Splash — reference-driven intro. Blue-white checkerboard, centered warm-cream
## panel with hard offset shadow, arched FIGULEXORA branding, gold-framed
## explorer icon, corner stickers, and a chunky candy OK button.
## Preserved: tap / OK / Enter advances immediately, and _go_next is idempotent.

var _advanced := false

func _ready() -> void:
	super()
	UIKit.make_hero_backdrop(self)
	AudioManager.play_open()
	_build_ui()
	_play_intro()
	var timer := get_tree().create_timer(2.6)
	timer.timeout.connect(_go_next)

func _build_ui() -> void:
	var m := safe_margins()
	var root := MarginContainer.new()
	root.name = "SplashRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", m.left + 32)
	root.add_theme_constant_override("margin_right", m.right + 32)
	root.add_theme_constant_override("margin_top", m.top + 16)
	root.add_theme_constant_override("margin_bottom", m.bottom + 16)
	add_child(root)

	var center := CenterContainer.new()
	root.add_child(center)

	var panel_wrap := UIKit.make_cream_panel(Vector2(1320, 0), 18.0)
	panel_wrap.name = "CreamPanelWrap"
	center.add_child(panel_wrap)
	var panel := UIKit.cream_inner(panel_wrap)
	var pstyle := panel.get_theme_stylebox("panel") as StyleBoxFlat
	pstyle.content_margin_left = 56
	pstyle.content_margin_right = 56
	pstyle.content_margin_top = 12
	pstyle.content_margin_bottom = 14

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 4)
	panel.add_child(col)

	# --- decorative stickers (positioned over the panel edges) ---
	var s1 := UIKit.make_sticker("✦", UIKit.PINK, 110, -0.3)
	s1.name = "StickerStar1"
	s1.set_anchors_preset(Control.PRESET_TOP_LEFT)
	s1.position = Vector2(-64, -24)
	panel.add_child(s1)
	var s2 := UIKit.make_sticker("★", UIKit.PINK, 72, 0.25)
	s2.set_anchors_preset(Control.PRESET_TOP_LEFT)
	s2.position = Vector2(18, 44)
	panel.add_child(s2)
	var s3 := UIKit.make_sticker("✚", UIKit.SKY, 64, 0.0)
	s3.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	s3.position = Vector2(-56, 32)
	panel.add_child(s3)
	var s4 := UIKit.make_sticker("❤", UIKit.PINK, 76, -0.2)
	s4.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	s4.position = Vector2(-40, -96)
	s4.add_theme_color_override("font_color", Color("#F2C6D8"))
	s4.add_theme_color_override("font_outline_color", Color(0.12, 0.23, 0.37, 0.55))
	panel.add_child(s4)
	# Floating sparkle accent (fills the checkerboard corner).
	var bg_s1 := UIKit.make_sticker("✦", Color(1, 1, 1, 0.55), 84, 0.2)
	bg_s1.set_anchors_preset(Control.PRESET_TOP_LEFT)
	bg_s1.position = Vector2(140, 120)
	panel.add_child(bg_s1)

	# --- branding ---
	var arch := UIKit.make_arch_title("FIGULEXORA", 56, UIKit.NAVY)
	arch.name = "BrandLabel"
	col.add_child(arch)

	# --- centered icon in gold frame (live 3D explorer + SVG fallback) ---
	var icon_center := CenterContainer.new()
	col.add_child(icon_center)
	var frame := UIKit.make_icon_frame("res://assets/art/characters/explorer_hero.svg", 152.0)
	frame.name = "SplashHero"
	icon_center.add_child(frame)
	var stage := UIKit.install_stage_in_frame(frame, SaveService.survivor(), 152.0)
	if stage != null:
		stage.set_spin(false)
		stage.play_state("greeting")

	var tagline := UIKit.make_label("THE GREAT LANGUAGE ADVENTURE", 26, UIKit.NAVY)
	tagline.name = "TaglineLabel"
	col.add_child(tagline)

	# --- feature chips: the three figures (fills the panel, teaches the game) ---
	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 10)
	col.add_child(chips)
	chips.add_child(UIKit.make_stat_chip("★  SIMILE", UIKit.JUNGLE, 16))
	chips.add_child(UIKit.make_stat_chip("✦  METAPHOR", UIKit.SKY, 16))
	chips.add_child(UIKit.make_stat_chip("❀  PERSONIFICATION", UIKit.ORANGE, 16))

	# --- candy confirmation button ---
	var ok := UIKit.make_button("OK!  →", "orange", 28)
	ok.name = "OkButton"
	ok.custom_minimum_size = Vector2(280, 72)
	ok.pressed.connect(_go_next)
	UIKit.add_pulse(ok)
	var ok_center := CenterContainer.new()
	ok_center.add_child(ok)
	col.add_child(ok_center)

	var hint := UIKit.make_label("TAP TO CONTINUE", 16, UIKit.MUTED)
	hint.name = "TapHint"
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.visible = false
	var hint_wrap := CenterContainer.new()
	hint_wrap.visible = false
	hint_wrap.add_child(hint)
	col.add_child(hint_wrap)

func _play_intro() -> void:
	var brand := find_child("BrandLabel", true, false) as Control
	var tag := find_child("TaglineLabel", true, false) as Control
	var hero := find_child("SplashHero", true, false) as Control
	var hint := find_child("TapHint", true, false) as Control
	for n in [brand, tag, hero, hint]:
		if n: n.modulate.a = 0.0
	# Panel pop-in (scale from 0.95 with back ease) for a game-card entrance.
	var wrap := find_child("CreamPanelWrap", true, false) as Control
	var tw := create_tween()
	if wrap:
		wrap.pivot_offset = wrap.size * 0.5 if wrap.size != Vector2.ZERO else Vector2(660, 340)
		wrap.scale = Vector2(0.95, 0.95)
		wrap.modulate.a = 0.0
		tw.tween_property(wrap, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(wrap, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if brand:
		brand.modulate.a = 0.0
		brand.scale = Vector2(0.9, 0.9)
		brand.pivot_offset = brand.size * 0.5 if brand.size != Vector2.ZERO else Vector2(300, 60)
		tw.tween_interval(0.08)
		tw.tween_property(brand, "modulate:a", 1.0, 0.4).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(brand, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if tag:
		tw.tween_property(tag, "modulate:a", 1.0, 0.3)
	if hero:
		hero.scale = Vector2(0.92, 0.92)
		hero.pivot_offset = hero.size * 0.5 if hero.size != Vector2.ZERO else Vector2(134, 134)
		tw.parallel().tween_property(hero, "modulate:a", 1.0, 0.45)
		tw.parallel().tween_property(hero, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if hint:
		tw.tween_interval(0.25)
		tw.tween_property(hint, "modulate:a", 1.0, 0.3)

func _gui_input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventMouseButton:
		pressed = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		pressed = event.pressed
	elif event is InputEventKey:
		pressed = event.pressed and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE)
	if pressed:
		_go_next()

func _go_identity() -> void:
	_go_next()

func _go_next() -> void:
	if _advanced:
		return
	_advanced = true
	AudioManager.play_select()
	# Subtle reaction before leaving (does not gate navigation).
	var hero := find_child("SplashHero", true, false) as Control
	if hero:
		UIKit.svg_celebrate(hero)
	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree():
		return
	# splash -> welcome. Welcome handles continue/start routing.
	change_scene("res://scenes/welcome/welcome.tscn")
