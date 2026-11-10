class_name FigulexoraScreen
extends Control
## Base for FIGULEXORA screens: full-rect anchoring + backdrop helpers +
## safe-area margins + fade transitions between scenes.

const SAFE_MIN := 16

## Intro/onboarding screens set this before _ready (via _init) to opt into
## the premium 1080x1920 portrait design space. Every other screen keeps the
## approved 1920x1080 landscape layout.
var portrait_layout := false

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UIKit.set_presentation(portrait_layout)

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

## Standard secondary-screen scaffold: safe margins, cream hero header with a
## gold accent bar, candy back button, and an expanding content column.
## Mobile-first: compact header (104px), thumb-reach footer, no clipped text.
func build_page(title: String, subtitle: String, on_back: Callable, on_close: Callable = Callable()) -> VBoxContainer:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 20)
	margin.add_theme_constant_override("margin_right", m.right + 20)
	margin.add_theme_constant_override("margin_top", m.top + 12)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 12)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)

	var header_wrap := UIKit.make_cream_panel(Vector2(0, 108), 8.0)
	header_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	column.add_child(header_wrap)
	var header := UIKit.cream_inner(header_wrap)
	var hstyle := header.get_theme_stylebox("panel") as StyleBoxFlat
	hstyle.content_margin_left = 14
	hstyle.content_margin_right = 14
	hstyle.content_margin_top = 6
	hstyle.content_margin_bottom = 6
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	header.add_child(row)
	# Gold accent bar (left edge) — unifies all 11 secondary headers.
	var bar := ColorRect.new()
	bar.color = UIKit.GOLD
	bar.custom_minimum_size = Vector2(10, 0)
	bar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bar)

	# Candy icon button (88px hit area, visible 68px face)
	var back := UIKit.make_game_icon(UIKit.ICON_BACK, UIKit.NAVY, 70.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 44)
	back.pressed.connect(on_back)
	row.add_child(back)

	var titles := VBoxContainer.new()
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	titles.add_theme_constant_override("separation", -2)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(titles)
	titles.add_child(UIKit.make_display(title, 34, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	if subtitle != "":
		titles.add_child(UIKit.make_label(subtitle, 18, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	row.add_child(UIKit.make_stat_chip("★ %d" % SaveService.active_points(), UIKit.GOLD, 18))
	if on_close.is_valid():
		var close_btn := UIKit.make_game_icon(UIKit.ICON_CLOSE, UIKit.RED, 70.0)
		close_btn.name = "CloseButton"
		close_btn.pressed.connect(on_close)
		row.add_child(close_btn)

	var content := VBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	column.add_child(content)
	# Gentle fade entrance (no layout shift): position tweening on a VBox-managed
	# child displaces the scroll over the header and clips the first item.
	content.modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(content, "modulate:a", 1.0, UIKit.ANIM_FAST)
	return content

## Device safe-area insets (notch/cutout/system bars), clamped to sane minimums.
## Uses display safe area relative to screen/window size where available. On desktop
## this typically resolves to SAFE_MIN margins. Android device validation remains
## required to confirm physical notch/rounded-corner behavior.
func safe_margins() -> Dictionary:
	var left := SAFE_MIN
	var top := SAFE_MIN
	var right := SAFE_MIN
	var bottom := SAFE_MIN
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var screen: Rect2i = DisplayServer.screen_get_usable_rect()
	if safe.size.x > 0 and safe.size.y > 0 and screen.size.x > 0 and screen.size.y > 0:
		left = maxi(SAFE_MIN, safe.position.x - screen.position.x)
		top = maxi(SAFE_MIN, safe.position.y - screen.position.y)
		right = maxi(SAFE_MIN, (screen.position.x + screen.size.x) - (safe.position.x + safe.size.x))
		bottom = maxi(SAFE_MIN, (screen.position.y + screen.size.y) - (safe.position.y + safe.size.y))
	# Cap extreme values so UI remains usable if a platform reports odd metrics.
	left = mini(left, 180)
	top = mini(top, 180)
	right = mini(right, 180)
	bottom = mini(bottom, 180)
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
	tween.tween_property(overlay, "color:a", 1.0, UIKit.ANIM_FAST).set_trans(Tween.TRANS_SINE)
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

