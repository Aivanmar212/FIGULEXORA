class_name WelcomeScreen
extends FigulexoraScreen
## Welcome — premium portrait mobile onboarding.
##
## Composition: original daytime jungle art, compact brand lockup, a large live
## 3D explorer with a greeting pill, and a floating cream action sheet with the
## welcome copy, three topic tiles, and the approved START / CONTINUE actions.
##
## Routing and save semantics are unchanged. Node names StartButton /
## ContinueButton / WelcomeHero are preserved for QA contracts.

func _init() -> void:
	portrait_layout = true

func _ready() -> void:
	super()
	UIKit.make_intro_background(self, "res://assets/art/backgrounds/bg_intro_welcome.svg")
	AudioManager.play_open()
	AudioManager.play_context("menu")

	var safe := safe_margins()
	var margin := ResponsiveMargin.new()
	margin.name = "WelcomeRoot"
	margin.configure(1000.0, 36.0, 150.0, 20.0, 22.0, safe)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	margin.add_child(col)

	# ---------------------------------------------------------------- brand
	var brand := UIKit.make_brand_lockup(true, 68.0, 14)
	brand.name = "WelcomeBrand"
	brand.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(brand)

	col.add_child(_spacer(0.15))

	# ----------------------------------------------------------------- hero
	var hero_wrap := Control.new()
	hero_wrap.name = "WelcomeHeroWrap"
	hero_wrap.custom_minimum_size = Vector2(640, 620)
	hero_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hero_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(hero_wrap)

	var hero := UIKit.make_intro_hero(SaveService.survivor(), Vector2(640, 620))
	hero.name = "WelcomeHero"
	hero.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero_wrap.add_child(hero)
	var stage: Node = hero.get_meta("stage", null)
	if stage != null and stage.has_method("play_state"):
		stage.call("play_state", "waving")

	var pill := UIKit.make_speech_pill("HI, EXPLORER!", UIKit.ORANGE)
	pill.name = "WelcomeSpeech"
	pill.position = Vector2(336, 14)
	hero_wrap.add_child(pill)
	UIKit.add_float(pill, 0.02, 1.8)

	col.add_child(_spacer(0.10))

	# ----------------------------------------------------------- action card
	var card := PanelContainer.new()
	card.name = "WelcomeCard"
	var cs := StyleBoxFlat.new()
	cs.bg_color = Color("#FFFDF5")
	cs.border_color = Color("#EFE2BC")
	cs.set_border_width_all(3)
	cs.set_corner_radius_all(40)
	cs.anti_aliasing = true
	cs.content_margin_left = 34
	cs.content_margin_right = 34
	cs.content_margin_top = 18
	cs.content_margin_bottom = 20
	cs.shadow_color = Color(0.04, 0.14, 0.24, 0.30)
	cs.shadow_size = 24
	cs.shadow_offset = Vector2(0, 10)
	card.add_theme_stylebox_override("panel", cs)
	col.add_child(card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)

	var eyebrow := UIKit.make_label("YOUR JOURNEY BEGINS", 20, UIKit.BLUE_DEEP)
	eyebrow.add_theme_constant_override("outline_size", 0)
	box.add_child(eyebrow)
	box.add_child(UIKit.make_display("Welcome, Explorer!", 50, UIKit.NAVY))
	var body := UIKit.wrap_label(
		"Learn similes, metaphors, and personification on a journey through Tagongon — and help rebuild the island's language along the way.",
		23, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	body.custom_minimum_size = Vector2(0, 0)
	box.add_child(body)

	var topics := HBoxContainer.new()
	topics.name = "TopicTiles"
	topics.alignment = BoxContainer.ALIGNMENT_CENTER
	topics.add_theme_constant_override("separation", 12)
	box.add_child(topics)
	topics.add_child(UIKit.make_topic_tile("★", "SIMILE", Color("#3D9B58")))
	topics.add_child(UIKit.make_topic_tile("✦", "METAPHOR", UIKit.BLUE))
	topics.add_child(UIKit.make_topic_tile("❀", "PERSONIFICATION", UIKit.ORANGE))

	var btns := VBoxContainer.new()
	btns.name = "WelcomeActions"
	btns.add_theme_constant_override("separation", 10)
	box.add_child(btns)

	var has_save := SaveService.has_profile() or SaveService.intro_seen() or SaveService.points() > 0 or Progress.total_cleared() > 0
	if has_save:
		var cont := UIKit.make_button("CONTINUE ADVENTURE", "blue", 30)
		cont.name = "ContinueButton"
		cont.custom_minimum_size = Vector2(0, 98)
		cont.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cont.pressed.connect(_on_continue)
		btns.add_child(cont)
	var start := UIKit.make_button("START ADVENTURE", "orange", 34)
	start.name = "StartButton"
	start.custom_minimum_size = Vector2(0, 112)
	start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start.pressed.connect(_on_start)
	UIKit.add_pulse(start)
	btns.add_child(start)

	_play_intro(brand, hero, pill, card, box)

func _play_intro(brand: Control, hero: Control, pill: Control, card: Control, box: Control) -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	for n in [brand, hero, pill, card]:
		if n:
			n.modulate.a = 0.0
	if brand:
		_pivot(brand)
		brand.scale = Vector2(0.96, 0.96)
	if hero:
		_pivot(hero)
		hero.scale = Vector2(0.93, 0.93)
	if pill:
		_pivot(pill)
		pill.scale = Vector2(0.86, 0.86)
	if card:
		_pivot(card)
		card.scale = Vector2(0.97, 0.97)
	if box:
		for child in box.get_children():
			var ctrl := child as Control
			if ctrl:
				ctrl.modulate.a = 0.0

	# One parallel track with small delays: snappy but still staged.
	var tw := create_tween().set_parallel(true)
	if brand:
		tw.tween_property(brand, "modulate:a", 1.0, 0.30).set_delay(0.00)
		tw.tween_property(brand, "scale", Vector2.ONE, 0.38).set_delay(0.00).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if hero:
		tw.tween_property(hero, "modulate:a", 1.0, 0.44).set_delay(0.05).set_trans(Tween.TRANS_SINE)
		tw.tween_property(hero, "scale", Vector2.ONE, 0.52).set_delay(0.05).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if pill:
		tw.tween_property(pill, "modulate:a", 1.0, 0.28).set_delay(0.18)
		tw.tween_property(pill, "scale", Vector2.ONE, 0.38).set_delay(0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if card:
		tw.tween_property(card, "modulate:a", 1.0, 0.36).set_delay(0.14).set_trans(Tween.TRANS_SINE)
		tw.tween_property(card, "scale", Vector2.ONE, 0.44).set_delay(0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if box:
		var delay := 0.22
		for child in box.get_children():
			var ctrl := child as Control
			if ctrl:
				tw.tween_property(ctrl, "modulate:a", 1.0, 0.26).set_delay(delay).set_trans(Tween.TRANS_SINE)
				delay += 0.07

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
