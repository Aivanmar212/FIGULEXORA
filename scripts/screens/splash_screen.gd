class_name SplashScreen
extends FigulexoraScreen
## Splash — illustrated fantasy opening.
##
## Full-bleed twilight valley, the FIGULEXORA compass lockup, a short promise
## line, and one clear gold call to action. No character art.
##
## Preserved contracts: tap / OK / Enter advances immediately; auto-advance
## after the timer; _go_next is idempotent; destination is Welcome; TapToBegin.

func _init() -> void:
	portrait_layout = true

var _advanced := false

func _ready() -> void:
	super()
	UIKit.make_fantasy_background(false, 0.08, self)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	_build_ui()
	var timer := get_tree().create_timer(4.2)
	timer.timeout.connect(_go_next)

func _build_ui() -> void:
	var safe := safe_margins()
	var margin := MarginContainer.new()
	margin.name = "SplashRoot"
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", safe.left + 24)
	margin.add_theme_constant_override("margin_right", safe.right + 24)
	margin.add_theme_constant_override("margin_top", safe.top + 26)
	margin.add_theme_constant_override("margin_bottom", safe.bottom + 26)
	add_child(margin)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 20)
	margin.add_child(col)

	col.add_child(_spacer(0.30))

	# Brand lockup — compass + wordmark + tagline, shared with every screen.
	var brand := UIKit.make_brand_lockup(false, 168.0, 26)
	brand.name = "SplashLogo"
	brand.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(brand)

	var promise := UIKit.wrap_label("Guide the survivors home through a language adventure.",
		28, Color(0.92, 0.94, 0.93, 0.92), HORIZONTAL_ALIGNMENT_CENTER)
	promise.custom_minimum_size = Vector2(720, 0)
	promise.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	promise.add_theme_color_override("font_shadow_color", Color(0, 0.02, 0.05, 0.6))
	promise.add_theme_constant_override("shadow_offset_x", 1)
	promise.add_theme_constant_override("shadow_offset_y", 2)
	col.add_child(promise)

	col.add_child(_spacer(0.20))

	# Painted primary CTA (locked contract: TapToBegin).
	var tap := UIKit.make_button("TAP TO BEGIN", "orange", 32)
	tap.name = "TapToBegin"
	tap.custom_minimum_size = Vector2(440, 120)
	tap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tap.pressed.connect(_go_next)
	UIKit.add_pulse(tap)
	col.add_child(tap)

	var hint := UIKit.make_label("ARROW KEYS OR ENTER ALSO WORK", 18, Color(0.85, 0.87, 0.84, 0.62), HORIZONTAL_ALIGNMENT_CENTER)
	col.add_child(hint)

	var bar := UIKit.make_load_bar(5.0)
	bar.custom_minimum_size = Vector2(320, 5)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(bar)
	var tw := create_tween()
	tw.tween_property(bar, "value", 1.0, 4.2)

	col.add_child(_spacer(0.24))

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
	change_scene("res://scenes/welcome/welcome.tscn")

func _spacer(ratio: float) -> Control:
	var s := Control.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_stretch_ratio = ratio
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s
