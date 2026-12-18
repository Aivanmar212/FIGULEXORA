class_name HowToScreen
extends FigulexoraScreen
## How To Play (2D, client flow): 7 steps from Content (PDF p3) + tagline.

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_fantasy_page.svg")
	add_scrim(0.42)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var content := build_page("HOW TO PLAY", "Seven steps from take-off to home", _on_back)

	# Centered premium shell instead of a full-bleed cream panel.
	var tagline_wrap := UIKit.make_game_card(UIKit.GOLD, UIKit.RADIUS_LG)
	content.add_child(tagline_wrap)
	var tagline := VBoxContainer.new()
	tagline.add_theme_constant_override("separation", 8)
	tagline_wrap.add_child(tagline)
	tagline.add_child(UIKit.make_label("THE ADVENTURE IN ONE LINE", 16, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	tagline.add_child(UIKit.wrap_label(Content.how_to_tagline(), 22, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))

	var scroll := ScrollContainer.new()
	scroll.name = "HowToScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 12)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)

	var cards: Array[Control] = []
	for step in Content.how_to_steps():
		var card := _step_card(step)
		cards.append(card)
		list.add_child(card)

	# Step navigation: scrolls the tutorial like a guided walkthrough.
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 14)
	content.add_child(footer)
	var counter := UIKit.make_label("1 / %d" % cards.size(), 22, Color("#F6EEDC"))
	counter.custom_minimum_size = Vector2(90, 0)
	counter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer.add_child(counter)
	var prev := UIKit.make_game_secondary("‹  PREVIOUS", "", 22)
	prev.name = "HowToPreviousButton"
	prev.custom_minimum_size = Vector2(240, 104)
	footer.add_child(prev)
	var next := UIKit.make_game_secondary("NEXT  ›", "", 22)
	next.name = "HowToNextButton"
	next.custom_minimum_size = Vector2(240, 104)
	footer.add_child(next)
	var menu_btn := UIKit.make_game_secondary("MAIN MENU", "", 22)
	menu_btn.name = "HowToMenuButton"
	menu_btn.custom_minimum_size = Vector2(240, 104)
	menu_btn.pressed.connect(_on_back)
	footer.add_child(menu_btn)

	var index: Array[int] = [0]
	var goto := func(i: int) -> void:
		index[0] = clampi(i, 0, cards.size() - 1)
		scroll.scroll_vertical = int(cards[index[0]].position.y)
		counter.text = "%d / %d" % [index[0] + 1, cards.size()]
		prev.disabled = index[0] == 0
		next.disabled = index[0] == cards.size() - 1
	prev.pressed.connect(func(): AudioManager.play_click(); goto.call(index[0] - 1))
	next.pressed.connect(func(): AudioManager.play_click(); goto.call(index[0] + 1))
	goto.call(0)

func _step_card(step: Dictionary) -> PanelContainer:
	var card := UIKit.make_game_card(Color("transparent"), UIKit.RADIUS_MD)
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	card.add_child(box)
	var bubble := PanelContainer.new()
	bubble.custom_minimum_size = Vector2(96, 96)
	bubble.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = UIKit.BLUE
	bstyle.border_color = UIKit.NAVY
	bstyle.set_border_width_all(4)
	bstyle.set_corner_radius_all(999)
	bstyle.anti_aliasing = true
	bstyle.content_margin_left = 8
	bstyle.content_margin_right = 8
	bstyle.shadow_color = Color(0.12, 0.23, 0.37, 0.22)
	bstyle.shadow_size = 12
	bstyle.shadow_offset = Vector2(0, 5)
	bubble.add_theme_stylebox_override("panel", bstyle)
	var num := UIKit.make_display(String(step.get("n", "")), 36, UIKit.WHITE)
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bubble.add_child(num)
	box.add_child(bubble)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override("separation", 2)
	box.add_child(text)
	text.add_child(UIKit.make_display(String(step.get("title", "")), 28, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
	text.add_child(UIKit.wrap_label(String(step.get("body", "")), 20, UIKit.INK))
	return card

func _on_back() -> void:
	AudioManager.play_close()
	var target := Flow.return_scene if Flow.return_scene != "" else "res://scenes/home/home.tscn"
	Flow.return_scene = ""
	change_scene(target)
