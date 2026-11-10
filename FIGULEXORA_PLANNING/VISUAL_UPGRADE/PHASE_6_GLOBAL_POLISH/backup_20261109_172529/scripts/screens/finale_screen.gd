class_name FinaleScreen
extends FigulexoraScreen
## FINALE — two-stage ending (PDF p6 panels 4 & 5):
## NEXT -> final copy -> FINISH -> Home. Marks the story complete.

const STAGE_ONE := [
	"You completed the Great Tagongon Language Adventure and successfully helped the survivors find their way home. Throughout your journey, you showed what you have learned: Simile, Metaphor, and Personification.",
	"From helping them escape the Tagongon Jungle Trail, to helping them cross the river, repair the damaged car, and finally fix the map, you guided the survivors one step closer to home.",
	"Every correct answer helped them complete their missions and continue their journey. Because of your knowledge, effort, and determination, the survivors can finally return home safely!",
	"Mission Complete! You are now a Tagongon Language Explorer!",
]
const STAGE_TWO := [
	"You completed all the adventures and helped the survivors find their way home! You showed great improvement in Simile, Metaphor, Personification and successfully completed the final Mastery Challenge.",
	"The survivors are safe and ready to go home because of your help! You've been a great Explorer. Keep learning, keep improving, and keep doing great things!",
]

var _stage := 0
var _body: VBoxContainer
var _button: Button
var _kicker: PanelContainer
var _title: Label

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_ending_v2.svg" if ResourceLoader.exists("res://assets/art/backgrounds/bg_ending_v2.svg") else "res://assets/art/backgrounds/bg_ending.svg")
	add_scrim(0.30)
	var grade := UIKit.make_sky_gradient(Color(0.03, 0.12, 0.26, 0.55), Color(0.03, 0.12, 0.26, 0.25))
	add_child(grade)
	move_child(grade, 1)
	AudioManager.play_complete()
	AudioManager.play_context("finale")
	_build()
	_show_stage(0)

func _build() -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 70)
	margin.add_theme_constant_override("margin_right", m.right + 70)
	margin.add_theme_constant_override("margin_top", m.top + 18)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 18)
	add_child(margin)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)

	var chip_row := HBoxContainer.new()
	chip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_kicker = UIKit.make_chip("THE JOURNEY HOME", UIKit.YELLOW, 20)
	chip_row.add_child(_kicker)
	column.add_child(chip_row)

	_title = UIKit.make_display("Congratulations, Explorer! You did it!", 54, UIKit.WHITE)
	_title.add_theme_color_override("font_outline_color", Color(0.02, 0.08, 0.18, 0.55))
	_title.add_theme_constant_override("outline_size", 12)
	column.add_child(_title)

	var panel := UIKit.make_card(Color("transparent"), UIKit.RADIUS_LG)
	var pstyle := UIKit.style_card(UIKit.RADIUS_LG)
	pstyle.content_margin_left = 40
	pstyle.content_margin_right = 40
	pstyle.content_margin_top = 26
	pstyle.content_margin_bottom = 26
	panel.add_theme_stylebox_override("panel", pstyle)
	panel.custom_minimum_size = Vector2(1280, 0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 250)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 10)
	scroll.add_child(_body)

	# Survivor celebration row
	var survivors := HBoxContainer.new()
	survivors.alignment = BoxContainer.ALIGNMENT_CENTER
	survivors.add_theme_constant_override("separation", 10)
	column.add_child(survivors)
	for entry in GameData.characters():
		var frame := PanelContainer.new()
		var fstyle := StyleBoxFlat.new()
		fstyle.bg_color = Color(1, 1, 1, 0.92)
		fstyle.set_corner_radius_all(UIKit.RADIUS_MD)
		fstyle.set_border_width_all(2)
		fstyle.border_color = Color(1, 1, 1, 0.6)
		fstyle.content_margin_left = 6
		fstyle.content_margin_right = 6
		fstyle.content_margin_top = 6
		fstyle.content_margin_bottom = 4
		fstyle.shadow_color = Color(0.02, 0.08, 0.18, 0.20)
		fstyle.shadow_size = 8
		fstyle.shadow_offset = Vector2(0, 4)
		frame.add_theme_stylebox_override("panel", fstyle)
		survivors.add_child(frame)
		var card := VBoxContainer.new()
		card.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_theme_constant_override("separation", 0)
		frame.add_child(card)
		var portrait := TextureRect.new()
		portrait.texture = load(String(entry.get("portrait", "")))
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size = Vector2(104, 104)
		card.add_child(portrait)
		card.add_child(UIKit.make_label(String(entry.get("name", "")), 14, UIKit.NAVY))

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 18)
	column.add_child(actions)
	var home := UIKit.make_button("HOME", "light", 26)
	home.name = "HomeButton"
	home.custom_minimum_size = Vector2(260, 96)
	home.pressed.connect(func():
		AudioManager.play_close()
		change_scene("res://scenes/home/home.tscn"))
	actions.add_child(home)
	_button = UIKit.make_button("NEXT", "orange", 34)
	_button.name = "FinaleButton"
	_button.custom_minimum_size = Vector2(520, 100)
	_button.pressed.connect(_on_next)
	actions.add_child(_button)

func _show_stage(stage: int) -> void:
	_stage = stage
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	if stage == 0:
		for line in STAGE_ONE:
			_body.add_child(UIKit.wrap_label(String(line), 25, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
		_button.text = "NEXT"
		_kicker.get_child(0).text = "MISSION COMPLETE"
		SaveService.set_story_complete(true)
	else:
		for line in STAGE_TWO:
			_body.add_child(UIKit.wrap_label(String(line), 27, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
		var banner := PanelContainer.new()
		var bstyle := StyleBoxFlat.new()
		bstyle.bg_color = Color("#EAFBF2")
		bstyle.border_color = Color("#BFEBD5")
		bstyle.set_border_width_all(2)
		bstyle.set_corner_radius_all(UIKit.RADIUS_MD)
		bstyle.content_margin_left = 24
		bstyle.content_margin_right = 24
		bstyle.content_margin_top = 14
		bstyle.content_margin_bottom = 14
		banner.add_theme_stylebox_override("panel", bstyle)
		banner.add_child(UIKit.make_display("THE JOURNEY HOME IS COMPLETE!", 32, UIKit.JUNGLE_DEEP))
		_body.add_child(banner)
		_button.text = "FINISH"
		_kicker.get_child(0).text = "THE JOURNEY HOME IS COMPLETE"

func _on_next() -> void:
	AudioManager.play_click()
	if _stage == 0:
		AudioManager.play_complete()
		_show_stage(1)
		return
	AudioManager.play_complete()
	SaveService.set_story_complete(true)
	SaveService.award_badge("badge_homehero")
	change_scene("res://scenes/home/home.tscn")
