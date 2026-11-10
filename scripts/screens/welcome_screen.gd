extends FigulexoraScreen
## Welcome — Phase 7.1+ cinematic game intro (redesigned).
##
## Landscape: LEFT = dominant close 3D explorer (knees-up cinematic framing),
##            RIGHT = brand + layered welcome copy + adventure selections + CTAs.
## Portrait:  separately composed mobile layout (character prominent top,
##            copy/actions balanced below). No website-style stacked card.
##
## Contracts preserved: WelcomeBrand/WelcomeHeroWrap/WelcomeHero/WelcomeSpeech/
## WelcomeCard/TopicTiles/WelcomeActions, StartButton/ContinueButton + routing.

func _ready() -> void:
	super()
	UIKit.make_intro_background(self, "res://assets/art/backgrounds/bg_intro_welcome.svg")
	# Subtle atmospheric grade to focus the character and reduce sky waste.
	var grade := ColorRect.new()
	grade.name = "AtmosGrade"
	grade.set_anchors_preset(Control.PRESET_FULL_RECT)
	grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grade.color = Color(0.02, 0.06, 0.16, 0.10)
	add_child(grade)
	AudioManager.play_open()
	AudioManager.play_context("menu")

	var safe := safe_margins()
	var margin := ResponsiveMargin.new()
	margin.name = "WelcomeRoot"

	# Detect actual orientation from the live window instead of forcing portrait.
	var win_size := DisplayServer.window_get_size()
	var is_landscape := win_size.x > win_size.y
	if is_landscape:
		if UIKit.is_portrait_mode():
			UIKit.set_presentation(false)
		_build_landscape(margin, safe)
	else:
		if not UIKit.is_portrait_mode():
			UIKit.set_presentation(true)
		_build_portrait(margin, safe)

	add_child(margin)

func _build_portrait(margin: ResponsiveMargin, safe: Dictionary) -> void:
	margin.configure(980.0, 28.0, 48.0, 12.0, 12.0, safe)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	margin.add_child(col)

	# Compact brand (top, not oversized).
	var brand := UIKit.make_brand_lockup(true, 48.0, 10)
	brand.name = "WelcomeBrand"
	brand.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(brand)

	col.add_child(_spacer(0.02))

	# Large cinematic hero — dominant focal point, closer framing, reduced sky.
	var hero_wrap := Control.new()
	hero_wrap.name = "WelcomeHeroWrap"
	hero_wrap.custom_minimum_size = Vector2(840, 820)
	hero_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hero_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(hero_wrap)

	var hero := UIKit.make_intro_hero(SaveService.survivor(), Vector2(840, 820))
	hero.name = "WelcomeHero"
	hero.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero_wrap.add_child(hero)
	var stage: Node = hero.get_meta("stage", null)
	if stage != null and stage.has_method("set_spin"):
		stage.call("set_spin", false)
	if stage != null and stage.has_method("play_state"):
		stage.call("play_state", "waving")

	var pill := UIKit.make_speech_pill("HI, EXPLORER!", UIKit.ORANGE)
	pill.name = "WelcomeSpeech"
	pill.position = Vector2(450, 680)
	hero_wrap.add_child(pill)
	UIKit.add_float(pill, 0.02, 1.8)

	col.add_child(_spacer(0.01))

	# Layered action area (contract name preserved) — glassy, compact.
	var card := PanelContainer.new()
	card.name = "WelcomeCard"
	card.add_theme_stylebox_override("panel", _glass_panel_style())
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	_fill_welcome_copy(box)

	_play_intro(brand, hero, pill, card, box)

func _build_landscape(margin: ResponsiveMargin, safe: Dictionary) -> void:
	# Use ResponsiveMargin with reasonable side margins for a split layout.
	margin.configure(1800.0, 24.0, 48.0, 16.0, 16.0, safe)
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 0)
	split.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(split)

	# LEFT: 3D character, close and dominant (knees/waist-up cinematic).
	# ~42% of viewport width for the hero.
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.42
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	split.add_child(left)

	var hero_wrap := Control.new()
	hero_wrap.name = "WelcomeHeroWrap"
	hero_wrap.custom_minimum_size = Vector2(700, 800)
	hero_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hero_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hero_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(hero_wrap)

	var hero := UIKit.make_intro_hero(SaveService.survivor(), Vector2(700, 800))
	hero.name = "WelcomeHero"
	hero.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero_wrap.add_child(hero)
	var stage: Node = hero.get_meta("stage", null)
	if stage != null and stage.has_method("set_spin"):
		stage.call("set_spin", false)
	if stage != null and stage.has_method("play_state"):
		stage.call("play_state", "waving")
	if stage != null and stage.has_method("set_landscape_framing"):
		stage.call("set_landscape_framing")

	var pill := UIKit.make_speech_pill("HI, EXPLORER!", UIKit.ORANGE)
	pill.name = "WelcomeSpeech"
	pill.position = Vector2(380, 620)
	hero_wrap.add_child(pill)
	UIKit.add_float(pill, 0.02, 1.8)

	# RIGHT: intro copy + actions (layered, controlled transparency).
	# ~58% of viewport width for content.
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 0.58
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 12)
	split.add_child(right)

	# Bounded content container (max 560px wide).
	var content_wrap := CenterContainer.new()
	content_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	right.add_child(content_wrap)

	var content_col := VBoxContainer.new()
	content_col.custom_minimum_size = Vector2(520, 0)
	content_col.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content_col.add_theme_constant_override("separation", 12)
	content_wrap.add_child(content_col)

	var brand := UIKit.make_brand_lockup(true, 56.0, 12)
	brand.name = "WelcomeBrand"
	brand.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content_col.add_child(brand)

	# Layered glass panel for copy/actions (not a website card).
	var card := PanelContainer.new()
	card.name = "WelcomeCard"
	card.add_theme_stylebox_override("panel", _glass_panel_style())
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content_col.add_child(card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	card.add_child(box)
	_fill_welcome_copy(box)

	_play_intro(brand, hero, pill, card, box)

## Shared premium glass panel treatment.
func _glass_panel_style() -> StyleBoxFlat:
	var cs := StyleBoxFlat.new()
	cs.bg_color = Color(0.04, 0.10, 0.18, 0.40)
	cs.border_color = Color(1.0, 1.0, 1.0, 0.20)
	cs.set_border_width_all(2)
	cs.set_corner_radius_all(28)
	cs.anti_aliasing = true
	cs.content_margin_left = 28
	cs.content_margin_right = 28
	cs.content_margin_top = 16
	cs.content_margin_bottom = 18
	cs.shadow_color = Color(0.0, 0.0, 0.0, 0.18)
	cs.shadow_size = 16
	cs.shadow_offset = Vector2(0, 8)
	return cs

## Copy/topic/CTA content shared by portrait and landscape compositions.
func _fill_welcome_copy(box: VBoxContainer) -> void:
	var eyebrow := UIKit.make_outlined("YOUR JOURNEY BEGINS", 18, Color("#FFE08A"), Color("#08243F"), HORIZONTAL_ALIGNMENT_CENTER, false)
	eyebrow.add_theme_constant_override("outline_size", 5)
	box.add_child(eyebrow)
	box.add_child(UIKit.make_outlined("Welcome, Explorer!", 44, Color("#FFFFFF"), Color("#08243F"), HORIZONTAL_ALIGNMENT_CENTER, false))
	var body := UIKit.wrap_label(
		"Learn similes, metaphors, and personification in Tagongon — and guide the survivors home.",
		20, Color("#EAF4FF"), HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(body)

	var topics := HBoxContainer.new()
	topics.name = "TopicTiles"
	topics.alignment = BoxContainer.ALIGNMENT_CENTER
	topics.add_theme_constant_override("separation", 8)
	box.add_child(topics)
	topics.add_child(UIKit.make_topic_tile("★", "SIMILE", Color("#3D9B58")))
	topics.add_child(UIKit.make_topic_tile("✦", "METAPHOR", UIKit.BLUE))
	topics.add_child(UIKit.make_topic_tile("❀", "PERSONIFICATION", UIKit.ORANGE))

	var btns := VBoxContainer.new()
	btns.name = "WelcomeActions"
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 10)
	box.add_child(btns)

	var has_save := SaveService.has_profile() or SaveService.intro_seen() or SaveService.points() > 0 or Progress.total_cleared() > 0
	if has_save:
		var cont := UIKit.make_game_secondary("CONTINUE ADVENTURE", "", 26)
		cont.name = "ContinueButton"
		cont.custom_minimum_size = Vector2(520, 80)
		cont.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cont.pressed.connect(_on_continue)
		btns.add_child(cont)
	var start := UIKit.make_game_primary("START ADVENTURE", "", 30)
	start.name = "StartButton"
	start.custom_minimum_size = Vector2(520, 92)
	start.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start.pressed.connect(_on_start)
	UIKit.add_pulse(start)
	btns.add_child(start)

func _play_intro(brand: Control, hero: Control, pill: Control, card: Control, box: Control) -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	for n in [brand, hero, pill, card]:
		if n:
			n.modulate.a = 0.0
	if brand:
		_pivot(brand); brand.scale = Vector2(0.96, 0.96)
	if hero:
		_pivot(hero); hero.scale = Vector2(0.94, 0.94)
	if pill:
		_pivot(pill); pill.scale = Vector2(0.86, 0.86)
	if card:
		_pivot(card); card.scale = Vector2(0.98, 0.98)
	if box:
		for child in box.get_children():
			var ctrl := child as Control
			if ctrl:
				ctrl.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	if brand:
		tw.tween_property(brand, "modulate:a", 1.0, 0.28).set_delay(0.00)
		tw.tween_property(brand, "scale", Vector2.ONE, 0.34).set_delay(0.00).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if hero:
		tw.tween_property(hero, "modulate:a", 1.0, 0.40).set_delay(0.04).set_trans(Tween.TRANS_SINE)
		tw.tween_property(hero, "scale", Vector2.ONE, 0.48).set_delay(0.04).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if pill:
		tw.tween_property(pill, "modulate:a", 1.0, 0.24).set_delay(0.16)
		tw.tween_property(pill, "scale", Vector2.ONE, 0.34).set_delay(0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if card:
		tw.tween_property(card, "modulate:a", 1.0, 0.32).set_delay(0.12).set_trans(Tween.TRANS_SINE)
		tw.tween_property(card, "scale", Vector2.ONE, 0.38).set_delay(0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if box:
		var delay := 0.20
		for child in box.get_children():
			var ctrl := child as Control
			if ctrl:
				tw.tween_property(ctrl, "modulate:a", 1.0, 0.24).set_delay(delay).set_trans(Tween.TRANS_SINE)
				delay += 0.06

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

func _pivot(ctrl: Control) -> void:
	ctrl.pivot_offset = ctrl.size * 0.5 if ctrl.size != Vector2.ZERO else ctrl.custom_minimum_size * 0.5

func _spacer(ratio: float) -> Control:
	var s := Control.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_stretch_ratio = ratio
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s