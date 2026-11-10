class_name ResponsiveMargin
extends MarginContainer
## Responsive content gutter for the portrait intro screens.
## Keeps a readable maximum content width on tablets while guaranteeing a
## thumb-safe side margin on phones. Recomputes on resize (rotation / multi-
## window), so the composition never clips or stretches.

var max_content_width := 980.0
var side_min := 40.0
var side_max := 150.0
var top_min := 24.0
var bottom_min := 24.0
var extra_left := 0.0
var extra_right := 0.0
var extra_top := 0.0
var extra_bottom := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_apply_margins)
	_apply_margins()

func configure(max_w: float, side_lo: float, side_hi: float, top: float, bottom: float, safe: Dictionary = {}) -> void:
	max_content_width = max_w
	side_min = side_lo
	side_max = side_hi
	top_min = top
	bottom_min = bottom
	extra_left = float(safe.get("left", 0.0))
	extra_right = float(safe.get("right", 0.0))
	extra_top = float(safe.get("top", 0.0))
	extra_bottom = float(safe.get("bottom", 0.0))
	_apply_margins()

func _apply_margins() -> void:
	var w := size.x
	var side := clampf((w - max_content_width) * 0.5, side_min, side_max)
	add_theme_constant_override("margin_left", int(round(side + extra_left)))
	add_theme_constant_override("margin_right", int(round(side + extra_right)))
	add_theme_constant_override("margin_top", int(round(top_min + extra_top)))
	add_theme_constant_override("margin_bottom", int(round(bottom_min + extra_bottom)))
