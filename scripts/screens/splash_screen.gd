class_name SplashScreen
extends FigulexoraScreen
## FIGULEXORA splash (PoC 0.1.0).
## Original artadwork: assets/art/backgrounds/bg_splash.svg (made for this app).
## Tap anywhere or wait — auto-advances to Home.

const AUTO_ADVANCE_SECONDS := 3.5

var _elapsed := 0.0
var _advanced := false

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_splash.svg")

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_bottom", 96)
	margin.add_theme_constant_override("margin_left", 60)
	margin.add_theme_constant_override("margin_right", 60)
	add_child(margin)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_END
	margin.add_child(column)

	# Brand wordmark (Godot-drawn: SVG importer drops <text>)
	var brand_anchor := Control.new()
	brand_anchor.set_anchors_preset(Control.PRESET_CENTER_TOP)
	brand_anchor.offset_top = 55
	brand_anchor.offset_bottom = 175
	brand_anchor.offset_left = -640
	brand_anchor.offset_right = 640
	add_child(brand_anchor)
	var brand := UIKit.make_label("FIGULEXORA", 118, Color("#FFD54A"))
	brand.add_theme_constant_override("outline_size", 14)
	brand.add_theme_color_override("font_outline_color", Color("#3B2410"))
	brand.set_anchors_preset(Control.PRESET_FULL_RECT)
	brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	brand_anchor.add_child(brand)

	var tagline := UIKit.make_label("THE GREAT LANGUAGE ADVENTURE", 30, Color("#FFF3D6"))
	tagline.add_theme_constant_override("outline_size", 6)
	tagline.add_theme_color_override("font_outline_color", Color("#3B2410"))
	tagline.set_anchors_preset(Control.PRESET_CENTER_TOP)
	tagline.offset_left = -640
	tagline.offset_right = 640
	tagline.offset_top = 320
	tagline.offset_bottom = 360
	add_child(tagline)

	var tap := UIKit.make_label("TAP TO BEGIN", 44, Color("#FFE98A"))
	tap.name = "TapToBegin"
	column.add_child(tap)
	var note := UIKit.make_label("Proof-of-concept build 0.1.0 · Android PoC", 20, Color("#DFF3FF"))
	column.add_child(note)

	var tween := create_tween().set_loops()
	tween.tween_property(tap, "modulate:a", 0.35, 0.8).set_trans(Tween.TRANS_SINE)
	tween.tween_property(tap, "modulate:a", 1.0, 0.8).set_trans(Tween.TRANS_SINE)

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
	get_tree().change_scene_to_file("res://scenes/home/home.tscn")
