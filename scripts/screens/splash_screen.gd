class_name SplashScreen
extends FigulexoraScreen
## FIGULEXORA splash (M2).
## Original SVG artwork + engine-drawn wordmark; tap or auto-advance to Home.

const AUTO_ADVANCE_SECONDS := 3.5

var _elapsed := 0.0
var _advanced := false

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_splash.svg")
	AudioManager.play_open()

	# Brand wordmark painted over the wooden sign area
	var brand_anchor := Control.new()
	brand_anchor.set_anchors_preset(Control.PRESET_CENTER_TOP)
	brand_anchor.offset_left = -700
	brand_anchor.offset_right = 700
	brand_anchor.offset_top = 48
	brand_anchor.offset_bottom = 178
	add_child(brand_anchor)
	var brand := UIKit.make_label("FIGULEXORA", 110, Color("#FFD54A"))
	brand.add_theme_constant_override("outline_size", 14)
	brand.add_theme_color_override("font_outline_color", Color("#3B2410"))
	brand.set_anchors_preset(Control.PRESET_FULL_RECT)
	brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	brand_anchor.add_child(brand)
	var tagline := UIKit.make_label("THE GREAT LANGUAGE ADVENTURE", 26, Color("#FFF3D6"))
	tagline.add_theme_constant_override("outline_size", 5)
	tagline.add_theme_color_override("font_outline_color", Color("#3B2410"))
	tagline.set_anchors_preset(Control.PRESET_CENTER_TOP)
	tagline.offset_left = -640
	tagline.offset_right = 640
	tagline.offset_top = 178
	tagline.offset_bottom = 216
	add_child(tagline)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_bottom", 88)
	margin.add_theme_constant_override("margin_left", 60)
	margin.add_theme_constant_override("margin_right", 60)
	add_child(margin)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_END
	margin.add_child(column)
	var ok := UIKit.make_button("OK · TAP TO BEGIN", "gold", 34)
	ok.name = "TapToBegin"
	ok.custom_minimum_size = Vector2(420, 88)
	ok.pressed.connect(_go_home)
	var ok_row := HBoxContainer.new()
	ok_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ok_row.add_child(ok)
	column.add_child(ok_row)
	var note := UIKit.make_label("A landscape learning adventure in English 5 · simile, metaphor, personification", 19, Color("#DFF3FF"))
	column.add_child(note)
	var tween := create_tween().set_loops()
	tween.tween_property(ok, "modulate:a", 0.55, 0.85).set_trans(Tween.TRANS_SINE)
	tween.tween_property(ok, "modulate:a", 1.0, 0.85).set_trans(Tween.TRANS_SINE)

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= AUTO_ADVANCE_SECONDS:
		_go_home()

func _gui_input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventMouseButton:
		pressed = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		pressed = event.pressed
	elif event is InputEventKey:
		pressed = event.pressed
	if pressed:
		_go_home()

func _go_home() -> void:
	if _advanced:
		return
	_advanced = true
	change_scene("res://scenes/home/home.tscn")
