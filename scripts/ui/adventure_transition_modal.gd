extends Control
## Reusable story/congratulations/next-adventure modal overlay (client flow).
## Dim overlay blocks background interaction; underlying screen remains visible.
## Does NOT change scenes by itself except via emitted signals/callback usage pattern;
## callers decide navigation and persistence on confirmation.

signal primary_pressed
signal secondary_pressed
signal closed

var _primary_text := "NEXT"
var _secondary_text := "BACK"
var _show_secondary := true

func configure(cfg: Dictionary) -> void:
	# cfg keys actually consumed:
	#   banner (stat chip), title, subtitle?, body?, next_info?, badge_text?,
	#   primary_text (default "NEXT"), secondary_text (default "BACK"),
	#   show_secondary (default true), art_path (auto-upgrade: fall back to the
	#   brand compass emblem when omitted and show_hero != "false")
	#   (The doc sheet earlier mentioned background_accent/icon_art/scroll_body;
	#    those keys are not implemented — configure with the keys above.)
	set_meta("atm_cfg", cfg)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	name = "AdventureTransitionModal"
	var cfg: Dictionary = get_meta("atm_cfg", {}) if has_meta("atm_cfg") else {}

	var dim := UIKit.make_dialog_dim()
	add_child(dim)

	var center := UIKit.make_dialog_center()
	add_child(center)

	# Responsive: cap to viewport minus gutters.
	var cap_w := minf(1240.0, get_viewport_rect().size.x - 120.0)
	var panel := UIKit.make_dialog_panel(cap_w, UIKit.RADIUS_XL)
	var st := panel.get_theme_stylebox("panel") as StyleBoxFlat
	# This layout pads its own columns (art flush to the edge, text inset) —
	# zero the panel's internal margins.
	st.content_margin_left = 0
	st.content_margin_right = 0
	st.content_margin_top = 0
	st.content_margin_bottom = 0
	panel.name = "TransitionPanel"
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(panel)

	var root := HBoxContainer.new()
	root.add_theme_constant_override("separation", 0)
	panel.add_child(root)

	# Approved artwork column with a soft brand panel
	var art_path := String(cfg.get("art_path", ""))
	if art_path == "" and String(cfg.get("show_hero", "true")) == "true":
		art_path = "res://assets/art/ui/logo_compass.svg"
	if art_path != "" and ResourceLoader.exists(art_path):
		var art_panel := PanelContainer.new()
		art_panel.custom_minimum_size = Vector2(340, 0)
		var ast := StyleBoxFlat.new()
		ast.bg_color = UIKit.CREAM_SOFT
		ast.border_color = Color(0.89, 0.73, 0.42, 0.55)
		ast.set_border_width_all(3)
		ast.set_corner_radius_all(0)
		ast.corner_radius_top_left = UIKit.RADIUS_XL
		ast.corner_radius_bottom_left = UIKit.RADIUS_XL
		ast.content_margin_left = 26
		ast.content_margin_right = 26
		ast.content_margin_top = 26
		ast.content_margin_bottom = 26
		art_panel.add_theme_stylebox_override("panel", ast)
		root.add_child(art_panel)
		var art_col := VBoxContainer.new()
		art_col.alignment = BoxContainer.ALIGNMENT_CENTER
		art_col.add_theme_constant_override("separation", 10)
		art_panel.add_child(art_col)
		var art := TextureRect.new()
		art.name = "ModalArt"
		art.texture = load(art_path)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(240, 260)
		art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_col.add_child(art)
		art_col.add_child(UIKit.make_display("FIGULEXORA", 24, UIKit.NAVY))
		art_col.add_child(UIKit.make_label("THE GREAT LANGUAGE ADVENTURE", 13, UIKit.MUTED))

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 12)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 40)
	pad.add_theme_constant_override("margin_right", 40)
	pad.add_theme_constant_override("margin_top", 34)
	pad.add_theme_constant_override("margin_bottom", 30)
	root.add_child(pad)
	pad.add_child(column)

	var banner_text := String(cfg.get("banner", ""))
	if banner_text != "":
		var banner_row := HBoxContainer.new()
		banner_row.alignment = BoxContainer.ALIGNMENT_BEGIN
		banner_row.add_child(UIKit.make_stat_chip(banner_text, UIKit.JUNGLE, 18))
		column.add_child(banner_row)

	var title := String(cfg.get("title", "ADVENTURE"))
	column.add_child(UIKit.make_display(title, 48, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	var subtitle := String(cfg.get("subtitle", ""))
	if subtitle != "":
		column.add_child(UIKit.make_label(subtitle, 24, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))

	column.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))

	var scroll := ScrollContainer.new()
	scroll.name = "TransitionScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, minf(300.0, get_viewport_rect().size.y - 260.0))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	var body := String(cfg.get("body", ""))
	if body != "":
		content.add_child(UIKit.wrap_label(body, 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))

	var next_info := String(cfg.get("next_info", ""))
	if next_info != "":
		content.add_child(UIKit.wrap_label(next_info, 24, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))

	var badge_text := String(cfg.get("badge_text", ""))
	if badge_text != "":
		content.add_child(UIKit.make_label(badge_text, 22, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_END
	bottom.add_theme_constant_override("separation", 14)
	column.add_child(bottom)

	_show_secondary = bool(cfg.get("show_secondary", true))
	_secondary_text = String(cfg.get("secondary_text", "BACK"))
	_primary_text = String(cfg.get("primary_text", "NEXT"))
	if _show_secondary:
		var back_btn := UIKit.make_button(_secondary_text, "light", 24)
		back_btn.name = "SecondaryButton"
		back_btn.custom_minimum_size = Vector2(220, 104)
		back_btn.pressed.connect(_on_secondary)
		bottom.add_child(back_btn)
	var primary_btn := UIKit.make_button(_primary_text, "orange", 30)
	primary_btn.name = "PrimaryButton"
	primary_btn.custom_minimum_size = Vector2(maxi(360, 15 * _primary_text.length() + 90), 112)
	primary_btn.pressed.connect(_on_primary)
	bottom.add_child(primary_btn)

	# Entrance animation (fade + pop; container-safe — no position tween)
	UIKit.animate_modal_enter(panel)

func _on_secondary() -> void:
	AudioManager.play_close()
	secondary_pressed.emit()
	closed.emit()

func _on_primary() -> void:
	AudioManager.play_select()
	primary_pressed.emit()
