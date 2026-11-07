class_name HomeScreen
extends FigulexoraScreen
## FIGULEXORA home (PoC). Landscape composition:
##   backdrop art · top-left points chip · top-right gear · center welcome panel ·
##   bottom plank CTAs [START THE ADVENTURE] [HOW TO PLAY] · footer prototype tag.

var _reset_armed := false

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	add_scrim(0.18)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 34)
	margin.add_theme_constant_override("margin_bottom", 30)
	add_child(margin)

	var column := VBoxContainer.new()
	margin.add_child(column)

	# --- top row: points chip (left), gear (right) ---
	var top := HBoxContainer.new()
	column.add_child(top)
	var points_chip := UIKit.make_chip("POINTS  ☆  %d" % SaveService.points(), UIKit.GOLD)
	points_chip.name = "PointsChip"
	top.add_child(points_chip)
	top.add_child(_make_spacer())
	var gear := UIKit.make_button("⚙", "blue", 40)
	gear.name = "SettingsButton"
	gear.custom_minimum_size = Vector2(96, 96)
	gear.pressed.connect(_open_how_to)
	top.add_child(gear)

	# --- center: welcome panel (brand wordmark above it) ---
	column.add_child(_make_spacer(0.4))
	var brand := UIKit.make_label("FIGULEXORA", 92, Color("#FFD54A"))
	brand.name = "BrandWordmark"
	brand.add_theme_constant_override("outline_size", 12)
	brand.add_theme_color_override("font_outline_color", Color("#3B2410"))
	column.add_child(brand)
	var brand_sub := UIKit.make_label("T H E   G R E A T   L A N G U A G E   A D V E N T U R E", 20, Color("#FFF3D6"))
	brand_sub.add_theme_constant_override("outline_size", 5)
	brand_sub.add_theme_color_override("font_outline_color", Color("#3B2410"))
	column.add_child(brand_sub)
	column.add_child(_make_spacer(0.8))
	var center := HBoxContainer.new()
	var pane_spacer := _make_spacer(1.0)
	center.add_child(pane_spacer)
	var panel := UIKit.make_parchment()
	panel.name = "WelcomePanel"
	panel.custom_minimum_size = Vector2(760, 0)
	var panel_box := VBoxContainer.new()
	panel_box.add_theme_constant_override("separation", 14)
	panel.add_child(panel_box)
	panel_box.add_child(UIKit.make_label("WELCOME, EXPLORER!", 58, UIKit.NAVY))
	var sub := UIKit.make_label("Simile · Metaphor · Personification — the figures of speech\nwill take you home.", 28, UIKit.INK)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_box.add_child(sub)
	var stats := UIKit.make_label("Best streak: %d   ·   Correct: %d   ·   Wrong: %d" % [
		int(SaveService.get_value("best_streak")), SaveService.correct(), SaveService.wrong()],
		26, UIKit.INK)
	panel_box.add_child(stats)
	center.add_child(panel)
	center.add_child(_make_spacer(1.0))
	column.add_child(center)

	# --- CTAs ---
	column.add_child(_make_spacer(1.2))
	var ctas := VBoxContainer.new()
	ctas.alignment = BoxContainer.ALIGNMENT_CENTER
	ctas.add_theme_constant_override("separation", 12)
	column.add_child(ctas)
	var start := UIKit.make_button("START THE ADVENTURE", "orange", 40)
	start.name = "StartAdventureButton"
	start.custom_minimum_size = Vector2(560, 110)
	start.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/world/world.tscn"))
	ctas.add_child(start)
	var how := UIKit.make_button("HOW TO PLAY", "blue", 30)
	ctas.add_child(how)
	how.pressed.connect(_open_how_to)

	# --- footer ---
	column.add_child(_make_spacer(0.4))
	var footer := HBoxContainer.new()
	var reset := Button.new()
	reset.name = "ResetProgressButton"
	reset.text = "Reset prototype progress"
	reset.flat = true
	reset.add_theme_font_size_override("font_size", 20)
	reset.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9, 0.75))
	reset.pressed.connect(_on_reset_pressed)
	footer.add_child(reset)
	footer.add_child(_make_spacer())
	var quit_btn := Button.new()
	quit_btn.name = "QuitButton"
	quit_btn.text = "QUIT"
	quit_btn.flat = true
	quit_btn.add_theme_font_size_override("font_size", 20)
	quit_btn.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9, 0.75))
	quit_btn.pressed.connect(get_tree().quit)
	footer.add_child(quit_btn)
	var tag := UIKit.make_label("PoC v0.1.0 · offline prototype", 18, Color("#DFF3FF", 0.75))
	footer.add_child(tag)
	footer.add_child(_make_spacer())
	column.add_child(footer)

func _make_spacer(ratio: float = 1.0) -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _open_how_to() -> void:
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.name = "HowToOverlay"
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.66)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := UIKit.make_parchment()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -430
	panel.offset_top = -230
	panel.offset_right = 430
	panel.offset_bottom = 230
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(UIKit.make_label("HOW TO PLAY", 40, UIKit.NAVY))
	for line in [
		"1 · Help the survivors reach home after the Tagongon plane crash.",
		"2 · Each mission teaches a figure of speech: simile, metaphor, or personification.",
		"3 · Answer questions. Correct answers move you forward. No hearts — try again as many times as you like.",
		"4 · Untimed practice, then a 10/30-second timed challenge. See your progress any time.",
	]:
		var l := UIKit.make_label(line, 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(l)
	var close := UIKit.make_button("GOT IT!", "green", 30)
	close.pressed.connect(overlay.queue_free)
	box.add_child(close)
	add_child(overlay)

func _on_reset_pressed() -> void:
	if not _reset_armed:
		_reset_armed = true
		var warn := UIKit.make_chip("Tap again to erase local progress", UIKit.RED)
		warn.name = "ResetWarning"
		warn.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		warn.offset_left = -220
		warn.offset_right = 220
		warn.offset_top = -140
		warn.offset_bottom = -96
		add_child(warn)
		var timer := get_tree().create_timer(3.0)
		timer.timeout.connect(func():
			_reset_armed = false
			if is_instance_valid(warn):
				warn.queue_free())
		return
	SaveService.reset_for_testing()
	get_tree().reload_current_scene()
