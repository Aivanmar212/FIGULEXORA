class_name SplashScreen
extends FigulexoraScreen
## Splash — premium portrait mobile title screen.
##
## Composition: full-bleed original jungle-sunrise art, integrated compass
## wordmark, a large live 3D explorer on a lit stage, three topic pills, and a
## thumb-reach CONTINUE action with an auto-advance loading line.
##
## Preserved contracts: tap / OK / Enter advances immediately; auto-advance
## after 2.6 s; _go_next is idempotent; destination is Welcome.

func _init() -> void:
	portrait_layout = true

var _advanced := false
var _load_bar: ProgressBar
var _load_tween: Tween

func _ready() -> void:
	super()
	UIKit.make_intro_background(self, "res://assets/art/backgrounds/bg_intro_splash.svg")
	AudioManager.play_open()
	_build_ui()
	_play_intro()
	var timer := get_tree().create_timer(3.0)
	timer.timeout.connect(_go_next)

func _build_ui() -> void:
	var safe := safe_margins()
	var margin := ResponsiveMargin.new()
	margin.name = "SplashRoot"
	margin.configure(980.0, 40.0, 150.0, 26.0, 26.0, safe)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	margin.add_child(col)

	# ---------------------------------------------------------------- brand
	var brand := UIKit.make_brand_lockup(false, 112.0, 20)
	brand.name = "SplashBrand"
	col.add_child(brand)

	col.add_child(_spacer(0.55))

	# ---------------------------------------------------------------- hero
	var hero_center := CenterContainer.new()
	hero_center.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	col.add_child(hero_center)
	var hero := UIKit.make_intro_hero(SaveService.survivor(), Vector2(660, 820))
	hero.name = "SplashHero"
	hero_center.add_child(hero)
	var stage: Node = hero.get_meta("stage", null)
	if stage != null and stage.has_method("play_state"):
		stage.call("play_state", "greeting")

	var tagline := UIKit.make_stat_chip_dark("★  THE GREAT LANGUAGE ADVENTURE", UIKit.YELLOW, 22)
	tagline.name = "TaglineLabel"
	tagline.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_center(tagline))

	col.add_child(_spacer(0.30))

	# ---------------------------------------------------------- topic pills
	var chips := HBoxContainer.new()
	chips.name = "TopicChips"
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 12)
	col.add_child(chips)
	chips.add_child(UIKit.make_stat_chip_dark("★  SIMILE", Color("#8FE3A6"), 20))
	chips.add_child(UIKit.make_stat_chip_dark("✦  METAPHOR", Color("#A9D9FF"), 20))
	chips.add_child(UIKit.make_stat_chip_dark("❀  PERSONIFICATION", Color("#FFC9A3"), 20))

	col.add_child(_spacer(0.22))

	# ------------------------------------------------------------ continue
	var cta := VBoxContainer.new()
	cta.name = "CtaBox"
	cta.add_theme_constant_override("separation", 12)
	col.add_child(cta)
	var ok := UIKit.make_button("CONTINUE  →", "orange", 34)
	ok.name = "OkButton"
	ok.custom_minimum_size = Vector2(0, 112)
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok.pressed.connect(_go_next)
	cta.add_child(ok)
	UIKit.add_pulse(ok)
	_load_bar = UIKit.make_load_bar(8)
	_load_bar.custom_minimum_size = Vector2(420, 8)
	_load_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cta.add_child(_load_bar)
	var hint := UIKit.make_outlined("TAP ANYWHERE TO CONTINUE", 18, Color("#EAF9FF"), Color("#0B2B4A"), HORIZONTAL_ALIGNMENT_CENTER, false)
	hint.name = "TapHint"
	hint.add_theme_constant_override("outline_size", 4)
	cta.add_child(hint)

func _play_intro() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var brand := find_child("SplashBrand", true, false) as Control
	var hero := find_child("SplashHero", true, false) as Control
	var chips := find_child("TopicChips", true, false) as Control
	var cta := find_child("CtaBox", true, false) as Control
	var tag := find_child("TaglineLabel", true, false) as Control
	for n in [brand, hero, chips, cta, tag]:
		if n:
			n.modulate.a = 0.0
	if brand:
		_pivot(brand)
		brand.scale = Vector2(0.94, 0.94)
	if hero:
		_pivot(hero)
		hero.scale = Vector2(0.92, 0.92)
	if cta:
		_pivot(cta)
		cta.scale = Vector2(0.97, 0.97)

	var tw := create_tween().set_parallel(true)
	if brand:
		tw.tween_property(brand, "modulate:a", 1.0, 0.34).set_delay(0.00).set_trans(Tween.TRANS_SINE)
		tw.tween_property(brand, "scale", Vector2.ONE, 0.44).set_delay(0.00).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if hero:
		tw.tween_property(hero, "modulate:a", 1.0, 0.42).set_delay(0.06).set_trans(Tween.TRANS_SINE)
		tw.tween_property(hero, "scale", Vector2.ONE, 0.52).set_delay(0.06).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if tag:
		tw.tween_property(tag, "modulate:a", 1.0, 0.26).set_delay(0.24)
	if chips:
		tw.tween_property(chips, "modulate:a", 1.0, 0.28).set_delay(0.32)
	if cta:
		tw.tween_property(cta, "modulate:a", 1.0, 0.28).set_delay(0.40)
		tw.tween_property(cta, "scale", Vector2.ONE, 0.36).set_delay(0.40).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Auto-advance cue. The screen still advances on tap/Enter immediately.
	if _load_bar:
		_load_tween = create_tween()
		_load_tween.tween_property(_load_bar, "value", 1.0, 2.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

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
