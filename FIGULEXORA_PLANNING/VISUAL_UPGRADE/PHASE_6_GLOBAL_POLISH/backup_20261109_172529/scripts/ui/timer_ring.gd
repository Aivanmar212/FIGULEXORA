class_name TimerRing
extends Control
## Circular countdown ring: orange arc depleting, red under 3 s.
## A number label sits in the center.

const TRACK := Color(1.0, 1.0, 1.0, 0.22)
const ARC_OK := Color("#FFC93C")
const ARC_LOW := Color("#E2483C")

var _fraction := 1.0
var _seconds := 10.0
var _label: Label

func _ready() -> void:
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 52)
	_label.add_theme_color_override("font_color", Color("#FFF3D6"))
	_label.add_theme_color_override("font_outline_color", Color("#3B2410"))
	_label.add_theme_constant_override("outline_size", 6)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_label)
	_sync_label()

func set_value(fraction: float, seconds_left: float) -> void:
	_fraction = clampf(fraction, 0.0, 1.0)
	_seconds = maxf(0.0, seconds_left)
	_sync_label()
	queue_redraw()

func _sync_label() -> void:
	if _label:
		_label.text = str(int(ceilf(_seconds)))

func _draw() -> void:
	var r: float = minf(size.x, size.y) * 0.42
	var c: Vector2 = size * 0.5
	draw_circle(c, r + 10.0, Color(0.06, 0.08, 0.07, 0.75))
	draw_arc(c, r, 0.0, TAU, 48, TRACK, 14.0, true)
	var arc_color := ARC_OK if _seconds > 3.0 else ARC_LOW
	var end_angle := -PI / 2.0 + TAU * _fraction
	draw_arc(c, r, -PI / 2.0, end_angle, 48, arc_color, 14.0, true)
	var ang_deg := rad_to_deg(end_angle)
	var tip := c + Vector2(cos(end_angle), sin(end_angle)) * r
	draw_circle(tip, 12.0, arc_color)
