class_name HowToScreen
extends FigulexoraScreen
## How To Play (2D, client flow): 7 steps from Content (PDF p3) + tagline.

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	add_scrim(0.42)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var content := build_page("HOW TO PLAY", "Seven steps from take-off to home", _on_back)

	# Centered premium shell instead of a full-bleed cream panel.
	var tagline_wrap := UIKit.make_game_card(UIKit.GOLD, UIKit.RADIUS_LG)
	content.add_child(tagline_wrap)
	var tagline := VBoxContainer.new()
	tagline.add_theme_constant_override("separation", 12)
	tagline_wrap.add_child(tagline)
	tagline.add_child(UIKit.wrap_label(Content.how_to_tagline(), 22, Color("#F4FAFF"), HORIZONTAL_ALIGNMENT_CENTER))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 12)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)

	for step in Content.how_to_steps():
		list.add_child(_step_card(step))

func _step_card(step: Dictionary) -> PanelContainer:
	var card := UIKit.make_game_card(Color("transparent"), UIKit.RADIUS_MD)
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	card.add_child(box)
	var bubble := PanelContainer.new()
	bubble.custom_minimum_size = Vector2(84, 84)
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
