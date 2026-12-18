extends FigulexoraScreen
## Welcome — the adventure briefing.
##
## A composed, character-free introduction: brand lockup, a story panel on
## parchment, a "first steps" panel on dark glass, and two clear actions.
## Landscape uses two columns; portrait stacks them.
##
## Contracts preserved: WelcomeBrand, WelcomeCard, TopicTiles, WelcomeActions,
## StartButton / ContinueButton, and all routing.

func _ready() -> void:
	super()
	UIKit.make_fantasy_background(false, 0.12, self)
	AudioManager.play_open()
	AudioManager.play_context("menu")

	var safe := safe_margins()
	var root := MarginContainer.new()
	root.name = "WelcomeRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	var win_size := DisplayServer.window_get_size()
	var landscape := win_size.x > win_size.y
	if landscape and UIKit.is_portrait_mode():
		UIKit.set_presentation(false)
	elif not landscape and not UIKit.is_portrait_mode():
		UIKit.set_presentation(true)
	root.add_theme_constant_override("margin_left", safe.left + 40)
	root.add_theme_constant_override("margin_right", safe.right + 40)
	root.add_theme_constant_override("margin_top", safe.top + 20)
	root.add_theme_constant_override("margin_bottom", safe.bottom + 20)
	add_child(root)
	_build(root, landscape)

func _build(root: MarginContainer, landscape: bool) -> void:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 18)
	root.add_child(page)

	# ---- Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	page.add_child(header)
	var brand := UIKit.make_brand_lockup(true, 76.0, 16)
	brand.name = "WelcomeBrand"
	header.add_child(brand)
	header.add_child(UIKit.make_spacer_h())
	var tag := PanelContainer.new()
	var ts := StyleBoxFlat.new()
	ts.bg_color = Color(0.035, 0.085, 0.125, 0.78)
	ts.border_color = Color(0.89, 0.73, 0.42, 0.34)
	ts.set_border_width_all(2)
	ts.set_corner_radius_all(999)
	ts.content_margin_left = 22
	ts.content_margin_right = 22
	ts.content_margin_top = 8
	ts.content_margin_bottom = 8
	tag.add_theme_stylebox_override("panel", ts)
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tag.add_child(UIKit.make_label("CHAPTER ONE · TAGONGON", 16, Color("#D9BE86")))
	header.add_child(tag)

	# ---- Title
	var title_block := VBoxContainer.new()
	title_block.add_theme_constant_override("separation", 2)
	page.add_child(title_block)
	var eyebrow := UIKit.make_label("YOUR JOURNEY BEGINS", 17, Color("#E2B96B"), HORIZONTAL_ALIGNMENT_LEFT)
	title_block.add_child(eyebrow)
	var headline := UIKit.make_display("Welcome, Explorer.", 56 if landscape else 44, Color("#FBF4E4"), HORIZONTAL_ALIGNMENT_LEFT)
	headline.add_theme_color_override("font_shadow_color", Color(0, 0.02, 0.05, 0.55))
	headline.add_theme_constant_override("shadow_offset_x", 2)
	headline.add_theme_constant_override("shadow_offset_y", 3)
	title_block.add_child(headline)

	# ---- Cards
	var content := ScrollContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(content)
	var holder: BoxContainer = HBoxContainer.new() if landscape else VBoxContainer.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	(holder as BoxContainer).add_theme_constant_override("separation", 22)
	content.add_child(holder)

	if landscape:
		holder.add_child(_hero_art())
	holder.add_child(_story_card(landscape))
	holder.add_child(_steps_card())

	# ---- Actions
	var actions := HBoxContainer.new()
	actions.name = "WelcomeActions"
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 16)
	page.add_child(actions)

	var has_save := SaveService.has_profile() or SaveService.intro_seen() or SaveService.points() > 0 or Progress.total_cleared() > 0
	if has_save:
		var cont := UIKit.make_button("CONTINUE ADVENTURE", "blue", 26)
		cont.name = "ContinueButton"
		cont.custom_minimum_size = Vector2(340, 104)
		cont.pressed.connect(_on_continue)
		actions.add_child(cont)
	var start := UIKit.make_button("START ADVENTURE", "orange", 28)
	start.name = "StartButton"
	start.custom_minimum_size = Vector2(380, 112)
	start.pressed.connect(_on_start)
	UIKit.add_pulse(start)
	actions.add_child(start)

## Selected survivor standing beside the story briefing (landscape only) —
## the player meets their adventurer here first. Resolved through the Player
## Character Manager, so a returning player sees the hero they chose.
func _hero_art() -> Control:
	var holder := Control.new()
	holder.name = "WelcomeHero"
	holder.custom_minimum_size = Vector2(310, 0)
	holder.size_flags_vertical = Control.SIZE_FILL
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art := TextureRect.new()
	art.name = "HeroArt"
	art.texture = load(PlayerCharacter.full_body()) as Texture2D
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(art)
	var caption := UIKit.make_label(PlayerCharacter.title().to_upper(), 15, Color("#E2B96B"), HORIZONTAL_ALIGNMENT_CENTER)
	caption.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	caption.offset_top = -32
	caption.offset_bottom = -4
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(caption)
	return holder

func _story_card(landscape: bool) -> Control:
	var card := PanelContainer.new()
	card.name = "WelcomeCard"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 0 if landscape else 360)
	card.add_theme_stylebox_override("panel", UIKit.style_cream())
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	card.add_child(col)

	col.add_child(UIKit.make_display("THE STORY SO FAR", 28, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	var body := UIKit.wrap_label(
		"You and your friends were flying over Tagongon when the storm struck. Stranded in an unfamiliar valley, the survivors can only find their way home by mastering the language of the wild.",
		22, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
	body.custom_minimum_size = Vector2(380, 0)
	col.add_child(body)
	col.add_child(UIKit.make_divider(Color(0.79, 0.70, 0.53, 0.55), 2))
	col.add_child(UIKit.make_label("WHAT YOU WILL LEARN", 17, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))

	var topics := VBoxContainer.new()
	topics.name = "TopicTiles"
	topics.add_theme_constant_override("separation", 8)
	col.add_child(topics)
	for spec in [
		["SIMILE", "Comparing with like or as.", "◇", UIKit.JUNGLE],
		["METAPHOR", "Saying one thing is another.", "◆", UIKit.BLUE],
		["PERSONIFICATION", "Giving human qualities to things.", "✦", UIKit.ORANGE],
	]:
		topics.add_child(_topic_row(String(spec[0]), String(spec[1]), String(spec[2]), spec[3] as Color))
	return card

func _topic_row(title: String, detail: String, glyph: String, accent: Color) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(44, 44)
	var bs := StyleBoxFlat.new()
	bs.bg_color = accent
	bs.set_corner_radius_all(UIKit.RADIUS_SM)
	bs.anti_aliasing = true
	badge.add_theme_stylebox_override("panel", bs)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var gl := UIKit.make_display(glyph, 22, Color("#FFFFFF"))
	gl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(gl)
	row.add_child(badge)
	var text := VBoxContainer.new()
	text.add_theme_constant_override("separation", -2)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(text)
	text.add_child(UIKit.make_display(title, 22, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	text.add_child(UIKit.wrap_label(detail, 18, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	return row

func _steps_card() -> Control:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 0)
	card.add_theme_stylebox_override("panel", UIKit.style_menu_panel())
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	card.add_child(col)

	col.add_child(UIKit.make_display("YOUR FIRST STEPS", 28, Color("#FBF4E4"), HORIZONTAL_ALIGNMENT_LEFT))
	col.add_child(UIKit.make_divider(Color(0.89, 0.73, 0.42, 0.34), 2))
	col.add_child(_step(1, "CHOOSE A SURVIVOR", "Pick the explorer who will lead this expedition."))
	col.add_child(_step(2, "TRAVEL THE WORLD MAP", "Follow the trail through each language region."))
	col.add_child(_step(3, "MASTER THE WILD WORDS", "Answer challenges to unlock the road home."))
	col.add_child(UIKit.make_spacer_v())
	var note := UIKit.wrap_label("Progress saves automatically. No account or internet connection required.",
		18, Color(0.84, 0.88, 0.82, 0.72), HORIZONTAL_ALIGNMENT_LEFT)
	col.add_child(note)
	return card

func _step(number: int, title: String, detail: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var num := PanelContainer.new()
	num.custom_minimum_size = Vector2(46, 46)
	var ns := StyleBoxFlat.new()
	ns.bg_color = Color(0.89, 0.73, 0.42, 0.16)
	ns.border_color = Color(0.89, 0.73, 0.42, 0.70)
	ns.set_border_width_all(2)
	ns.set_corner_radius_all(999)
	ns.anti_aliasing = true
	num.add_theme_stylebox_override("panel", ns)
	num.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var nl := UIKit.make_display(str(number), 22, Color("#E2B96B"))
	nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.add_child(nl)
	row.add_child(num)
	var text := VBoxContainer.new()
	text.add_theme_constant_override("separation", 0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	text.add_child(UIKit.make_display(title, 22, Color("#F6EEDC"), HORIZONTAL_ALIGNMENT_LEFT))
	text.add_child(UIKit.wrap_label(detail, 18, Color(0.84, 0.88, 0.82, 0.78), HORIZONTAL_ALIGNMENT_LEFT))
	return row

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
