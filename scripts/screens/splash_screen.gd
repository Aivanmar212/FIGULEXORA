class_name SplashScreen
extends FigulexoraScreen
## Splash — premium mascot loading screen (Revision 2).
##
## Composition: clean deep-blue gradient background, very subtle compass ring
## behind the character, large centered 3D Explorer head portrait (face ~60-70%
## of screen height), minimal three-dot loading animation at the bottom.
##
## No titles, taglines, topic pills, buttons, rectangular glow, or sparkles.
##
## Preserved contracts: tap / OK / Enter advances immediately; auto-advance
## after 3.0 s; _go_next is idempotent; destination is Welcome.

func _init() -> void:
	portrait_layout = true

var _advanced := false
var _dot_tween: Tween

func _ready() -> void:
	super()
	# Paint the branded loading screen before touching anything 3D. On a cold
	# low-end launch the FBX import/scene instantiation used to execute inside
	# this first frame, leaving the OS to present a black window until it ended.
	_build_background()
	_build_ui()
	_load_audio_deferred()
	_load_hero_deferred()
	var timer := get_tree().create_timer(3.0)
	timer.timeout.connect(_go_next)

func _build_background() -> void:
	# Clean deep adventure-blue gradient (no rectangular panels).
	var grad := Gradient.new()
	grad.set_color(0, Color("#081E38"))
	grad.set_color(1, Color("#123A62"))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 8
	tex.height = 256
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	var bg := TextureRect.new()
	bg.texture = tex
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# Very subtle radial light behind the character (not a rectangular glow).
	var glow := TextureRect.new()
	var ggrad := Gradient.new()
	ggrad.set_color(0, Color(0.30, 0.55, 0.85, 0.18))
	ggrad.set_color(1, Color(0.10, 0.30, 0.60, 0.0))
	var gtex := GradientTexture2D.new()
	gtex.gradient = ggrad
	gtex.width = 256
	gtex.height = 256
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(1.0, 1.0)
	glow.texture = gtex
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.set_anchors_preset(Control.PRESET_CENTER)
	glow.offset_left = -420
	glow.offset_right = 420
	glow.offset_top = -420
	glow.offset_bottom = 420
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)

func _build_ui() -> void:
	var safe := safe_margins()
	var margin := ResponsiveMargin.new()
	margin.name = "SplashRoot"
	margin.configure(980.0, 40.0, 80.0, 20.0, 20.0, safe)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(col)

	# Reserved slot for the 3D Explorer head portrait. The hero content is
	# added after the first rendered frame (see _load_hero_deferred) so the
	# gradient/loading dots are already on screen while it initialises.
	var hero_center := CenterContainer.new()
	hero_center.name = "HeroHost"
	hero_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_center.custom_minimum_size = Vector2(820, 820) if UIKit.is_portrait_mode() else Vector2(720, 720)
	col.add_child(hero_center)

	# Minimal three-dot loading animation at the bottom.
	var dots := HBoxContainer.new()
	dots.name = "LoadingDots"
	dots.alignment = BoxContainer.ALIGNMENT_CENTER
	dots.add_theme_constant_override("separation", 16)
	dots.custom_minimum_size = Vector2(0, 40)
	col.add_child(dots)
	for i in range(3):
		var dot := PanelContainer.new()
		var ds := StyleBoxFlat.new()
		ds.bg_color = Color("#DCEAFF")
		ds.set_corner_radius_all(999)
		ds.anti_aliasing = true
		ds.content_margin_left = 8
		ds.content_margin_right = 8
		ds.content_margin_top = 8
		ds.content_margin_bottom = 8
		dot.add_theme_stylebox_override("panel", ds)
		dots.add_child(dot)

	# Animate dots.
	_dot_tween = create_tween().set_loops()
	for i in range(3):
		var d := dots.get_child(i) as Control
		_dot_tween.tween_interval(0.2 * i)
		_dot_tween.tween_property(d, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_SINE)
		_dot_tween.parallel().tween_property(d, "scale", Vector2(1.3, 1.3), 0.3).set_trans(Tween.TRANS_SINE)
		_dot_tween.tween_property(d, "modulate:a", 0.4, 0.3).set_trans(Tween.TRANS_SINE)
		_dot_tween.parallel().tween_property(d, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_SINE)

func _load_audio_deferred() -> void:
	# Audio must never gate the first frame: load and start the menu bed only
	# after the loading screen has been presented once.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	AudioManager.play_open()
	AudioManager.play_context("menu")

func _load_hero_deferred() -> void:
	# Give the loading screen two presented frames before the 3D scene is built.
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var host := find_child("HeroHost", true, false) as Control
	if host == null:
		return
	var hero_size := host.custom_minimum_size
	if hero_size == Vector2.ZERO:
		hero_size = Vector2(720, 720)
	var hero := UIKit.make_intro_hero(SaveService.survivor(), hero_size)
	hero.name = "SplashHero"
	# Remove halo, ground disc, and sparkles for clean loading screen.
	for child in hero.get_children():
		if child.name == "HeroHalo" or child.name == "IntroStageView":
			continue
		if child is TextureRect and child.name != "IntroStageView":
			child.queue_free()
		elif child is Label:
			child.queue_free()
	host.add_child(hero)
	var stage: Node = hero.get_meta("stage", null)
	if stage != null and stage.has_method("set_head_framing"):
		stage.call("set_head_framing")
	if stage != null and stage.has_method("set_spin"):
		stage.call("set_spin", false)
	if stage != null and stage.has_method("play_state"):
		stage.call("play_state", "greeting")
	_play_intro()

func _play_intro() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var hero := find_child("SplashHero", true, false) as Control
	if hero:
		hero.modulate.a = 0.0
		_pivot(hero)
		hero.scale = Vector2(0.92, 0.92)
		var tw := create_tween()
		tw.tween_property(hero, "modulate:a", 1.0, 0.50).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(hero, "scale", Vector2.ONE, 0.60).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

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

func _go_next() -> void:
	if _advanced:
		return
	_advanced = true
	AudioManager.play_select()
	var hero := find_child("SplashHero", true, false) as Control
	if hero:
		UIKit.svg_celebrate(hero)
	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree():
		return
	change_scene("res://scenes/welcome/welcome.tscn")

func _pivot(ctrl: Control) -> void:
	ctrl.pivot_offset = ctrl.size * 0.5 if ctrl.size != Vector2.ZERO else ctrl.custom_minimum_size * 0.5

func _center(ctrl: Control) -> Control:
	var c := CenterContainer.new()
	c.add_child(ctrl)
	return c

func _spacer(ratio: float) -> Control:
	var s := Control.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_stretch_ratio = ratio
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s