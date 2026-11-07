class_name FigulexoraScreen
extends Control
## Base for FIGULEXORA screens: full-rect anchoring + backdrop helpers +
## safe-area margins + fade transitions between scenes.

const SAFE_MIN := 16

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func add_backdrop(path: String) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = load(path)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	move_child(rect, 0)
	return rect

func add_scrim(alpha: float = 0.35) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = Color(0.04, 0.1, 0.08, alpha)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	move_child(rect, 1)
	return rect

## Device safe-area inset (notch / bars) worth of pixels, clamped to a sane band.
func safe_margins() -> Dictionary:
	var top := SAFE_MIN
	var bottom := SAFE_MIN
	var left := SAFE_MIN
	var right := SAFE_MIN
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if safe.size.x > 0 and safe.size.y > 0:
		# safe area is in physical pixels of the current window size; convert coarsely
		left = maxi(SAFE_MIN, safe.position.x)
		top = maxi(SAFE_MIN, safe.position.y)
		right = SAFE_MIN
		bottom = SAFE_MIN
	return {"left": left, "top": top, "right": right, "bottom": bottom}

## Fade out, swap scene, fade back in. Call on UI buttons.
func change_scene(path: String) -> void:
	AudioManager.play_transition()
	var overlay := ColorRect.new()
	overlay.color = Color(0.02, 0.05, 0.04, 0.0)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layer := CanvasLayer.new()
	layer.layer = 40
	layer.add_child(overlay)
	add_child(layer)
	var tween := create_tween()
	tween.tween_property(overlay, "color:a", 1.0, 0.14).set_trans(Tween.TRANS_SINE)
	await tween.finished
	get_tree().change_scene_to_file(path)

## Place a control at a fractional anchor point of its (full-rect) parent.
func place_at(child: Control, fx: float, fy: float, w: float, h: float) -> void:
	child.anchor_left = fx
	child.anchor_right = fx
	child.anchor_top = fy
	child.anchor_bottom = fy
	child.offset_left = -w * 0.5
	child.offset_right = w * 0.5
	child.offset_top = -h * 0.5
	child.offset_bottom = h * 0.5

## Transient parchment toast anchored to the bottom centre.
func show_toast(text: String, accent: Color = UIKit.GOLD, seconds: float = 2.4) -> void:
	var existing := get_node_or_null("Toast")
	if existing:
		existing.queue_free()
	var panel := PanelContainer.new()
	panel.name = "Toast"
	var style := UIKit.style_parchment(18, 4)
	style.bg_color = Color("#FFF6DC")
	style.border_color = accent
	panel.add_theme_stylebox_override("panel", style)
	var label := UIKit.wrap_label(text, 24, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	label.custom_minimum_size = Vector2(760, 0)
	panel.add_child(label)
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -400
	panel.offset_right = 400
	panel.offset_top = -190
	panel.offset_bottom = -70
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var tween := create_tween()
	tween.tween_interval(seconds)
	tween.tween_property(panel, "modulate:a", 0.0, 0.3)
	tween.tween_callback(panel.queue_free)

