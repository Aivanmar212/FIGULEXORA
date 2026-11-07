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
	add_scrim(0.08)
	AudioManager.play_open()

	# Subtle top glow panel for brand readability
	var brand_panel := PanelContainer.new()
	var bps := StyleBoxFlat.new()
	bps.bg_color = Color(0.08, 0.16, 0.30, 0.22)
	bps.set_corner_radius_all(28)
	bps.content_margin_left = 34
	bps.content_margin_right = 34
	bps.content_margin_top = 10
	bps.content_margin_bottom = 10
	brand_panel.add_theme_stylebox_override("panel", bps)
	brand_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	brand_panel.offset_left = -560
	brand_panel.offset_right = 560
	brand_panel.offset_top = 34
	brand_panel.offset_bottom = 196
	brand_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(brand_panel)
	var bv := VBoxContainer.new()
	bv.alignment = BoxContainer.ALIGNMENT_CENTER
	bv.add_theme_constant_override("separation", -2)
	brand_panel.add_child(bv)
	var brand := UIKit.make_outlined("FIGULEXORA", 112, Color("#FFD54A"), Color("#2A1808"))
	brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bv.add_child(brand)
	var tagline := UIKit.make_label("THE GREAT LANGUAGE ADVENTURE", 28, Color("#FFF6DC"))
	tagline.add_theme_color_override("font_outline_color", Color("#2A1808"))
	tagline.add_theme_constant_override("outline_size", 5)
	bv.add_child(tagline)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_bottom", 64)
	margin.add_theme_constant_override("margin_left", 60)
	margin.add_theme_constant_override("margin_right", 60)
	add_child(margin)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_END
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	var ok := UIKit.make_button("TAP TO BEGIN", "gold", 36)
	ok.name = "TapToBegin"
	ok.custom_minimum_size = Vector2(460, 96)
	ok.pressed.connect(_go_home)
	var ok_row := HBoxContainer.new()
	ok_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ok_row.add_child(ok)
	column.add_child(ok_row)
	var note_panel := PanelContainer.new()
	var nps := StyleBoxFlat.new()
	nps.bg_color = Color(0.05, 0.12, 0.18, 0.38)
	nps.set_corner_radius_all(14)
	nps.content_margin_left = 18
	nps.content_margin_right = 18
	nps.content_margin_top = 6
	nps.content_margin_bottom = 6
	note_panel.add_theme_stylebox_override("panel", nps)
	note_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var note := UIKit.make_label("A landscape English 5 adventure · Simile · Metaphor · Personification", 20, Color("#EAF6FF"))
	note_panel.add_child(note)
	var nr := HBoxContainer.new()
	nr.alignment = BoxContainer.ALIGNMENT_CENTER
	nr.add_child(note_panel)
	column.add_child(nr)
	var tween := create_tween().set_loops()
	tween.tween_property(ok, "scale", Vector2(1.03, 1.03), 0.9).set_trans(Tween.TRANS_SINE)
	tween.tween_property(ok, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE)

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
