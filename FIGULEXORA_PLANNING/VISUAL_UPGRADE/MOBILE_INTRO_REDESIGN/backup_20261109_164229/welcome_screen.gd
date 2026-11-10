class_name WelcomeScreen
extends FigulexoraScreen
## Welcome — reference-driven. Checkerboard backdrop, centered cream hero panel
## with offset shadow, gold-framed explorer, navy welcome copy, and candy
## START / CONTINUE actions. Routing and save semantics are unchanged.

var _ready_to_continue := false

func _ready() -> void:
	super()
	UIKit.make_hero_backdrop(self)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var m := safe_margins()

	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", m.left + 40)
	root.add_theme_constant_override("margin_right", m.right + 40)
	root.add_theme_constant_override("margin_top", m.top + 20)
	root.add_theme_constant_override("margin_bottom", m.bottom + 20)
	add_child(root)
	var center := CenterContainer.new()
	root.add_child(center)

	var wrap := UIKit.make_cream_panel(Vector2(1450, 0), 18.0)
	center.add_child(wrap)
	var panel := UIKit.cream_inner(wrap)
	var pstyle := panel.get_theme_stylebox("panel") as StyleBoxFlat
	pstyle.content_margin_left = 48
	pstyle.content_margin_right = 48
	pstyle.content_margin_top = 20
	pstyle.content_margin_bottom = 20

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	panel.add_child(row)

	# Stickers overlapping the panel edge.
	var s1 := UIKit.make_sticker("✦", UIKit.PINK, 110, -0.3)
	s1.set_anchors_preset(Control.PRESET_TOP_LEFT)
	s1.position = Vector2(-64, -24)
	panel.add_child(s1)
	var s2 := UIKit.make_sticker("★", UIKit.PINK, 72, 0.25)
	s2.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	s2.position = Vector2(-76, 24)
	panel.add_child(s2)

	# ---------------------------------------------------------------- hero
	var hero_col := VBoxContainer.new()
	hero_col.custom_minimum_size = Vector2(340, 0)
	hero_col.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_col.add_theme_constant_override("separation", 12)
	row.add_child(hero_col)
	var frame := UIKit.make_icon_frame("res://assets/art/characters/explorer_hero.svg", 188.0)
	frame.name = "WelcomeHero"
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hero_col.add_child(frame)
	var wstage := UIKit.install_stage_in_frame(frame, SaveService.survivor(), 188.0)
	if wstage != null:
		wstage.set_spin(false)
		wstage.play_state("waving")
	frame.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(frame, "modulate:a", 1.0, 0.5)
	tw.parallel().tween_property(frame, "position:y", frame.position.y - 12, 0.6).from(frame.position.y + 12)

	# ---------------------------------------------------------------- card
	var div := ColorRect.new()
	div.color = UIKit.GOLD
	div.custom_minimum_size = Vector2(5, 0)
	row.add_child(div)

	var pv := VBoxContainer.new()
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pv.add_theme_constant_override("separation", 10)
	row.add_child(pv)

	pv.add_child(UIKit.make_arch_title("FIGULEXORA", 42, UIKit.NAVY))
	pv.add_child(UIKit.make_display("Welcome, Explorer!", 42, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	pv.add_child(UIKit.make_label("THE GREAT LANGUAGE ADVENTURE", 20, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	var body := UIKit.wrap_label(
		"Learn similes, metaphors, and personification on a journey through Tagongon — and help rebuild the island's language along the way.",
		20, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
	body.custom_minimum_size = Vector2(680, 0)
	pv.add_child(body)

	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_BEGIN
	chips.add_theme_constant_override("separation", 8)
	pv.add_child(chips)
	chips.add_child(UIKit.make_stat_chip("★ SIMILE", UIKit.JUNGLE, 16))
	chips.add_child(UIKit.make_stat_chip("✦ METAPHOR", UIKit.SKY, 16))
	chips.add_child(UIKit.make_stat_chip("❀ PERSONIFICATION", UIKit.ORANGE, 16))

	var btns := VBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 8)
	pv.add_child(btns)

	var has_save := SaveService.has_profile() or SaveService.intro_seen() or SaveService.points() > 0 or Progress.total_cleared() > 0
	if has_save:
		var cont := UIKit.make_button("CONTINUE ADVENTURE", "blue", 26)
		cont.name = "ContinueButton"
		cont.custom_minimum_size = Vector2(0, 68)
		cont.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cont.pressed.connect(_on_continue)
		btns.add_child(cont)
	var start := UIKit.make_button("START ADVENTURE", "orange", 28)
	start.name = "StartButton"
	start.custom_minimum_size = Vector2(0, 68)
	start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start.pressed.connect(_on_start)
	UIKit.add_pulse(start)
	btns.add_child(start)

	modulate.a = 0.0
	var tw2 := create_tween()
	tw2.tween_property(self, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_continue() -> void:
	AudioManager.play_select()
	if SaveService.intro_seen():
		change_scene("res://scenes/world_map/world_map.tscn")
	elif SaveService.intro_lesson_page() > 0 or SaveService.has_profile():
		change_scene("res://scenes/lessons/lessons.tscn")
	else:
		change_scene("res://scenes/home/home.tscn")

func _on_start() -> void:
	AudioManager.play_select()
	change_scene("res://scenes/home/home.tscn")
