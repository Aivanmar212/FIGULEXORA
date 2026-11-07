class_name FinaleScreen
extends FigulexoraScreen
## S25/S26 FINALE — two-stage ending (PDF p6 panels 4 & 5):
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
	add_backdrop("res://assets/art/backgrounds/bg_ending.svg")
	add_scrim(0.12)
	AudioManager.play_complete()
	AudioManager.play_context("finale")
	_build()
	_show_stage(0)

func _build() -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 90)
	margin.add_theme_constant_override("margin_right", m.right + 90)
	margin.add_theme_constant_override("margin_top", m.top + 18)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 18)
	add_child(margin)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	column.add_child(UIKit.make_spacer_v(0.3))

	var chip_row := HBoxContainer.new()
	chip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_kicker = UIKit.make_chip("THE JOURNEY HOME", UIKit.GOLD, 22)
	chip_row.add_child(_kicker)
	column.add_child(chip_row)
	_title = UIKit.make_outlined("Congratulations, Explorer! You did it!", 52, Color("#FFF3D6"), Color("#2A2418"))
	column.add_child(_title)

	var panel := UIKit.make_parchment()
	panel.custom_minimum_size = Vector2(1320, 0)
	column.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 10)
	scroll.add_child(_body)

	# survivor celebration row
	var survivors := HBoxContainer.new()
	survivors.alignment = BoxContainer.ALIGNMENT_CENTER
	survivors.add_theme_constant_override("separation", 6)
	column.add_child(survivors)
	for entry in GameData.characters():
		var card := VBoxContainer.new()
		card.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_theme_constant_override("separation", 0)
		var portrait := TextureRect.new()
		portrait.texture = load(String(entry.get("portrait", "")))
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size = Vector2(108, 108)
		card.add_child(portrait)
		card.add_child(UIKit.make_label(String(entry.get("name", "")), 15, Color("#FFF3D6")))
		survivors.add_child(card)

	column.add_child(UIKit.make_spacer_v(0.4))
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 18)
	column.add_child(actions)
	var home := UIKit.make_button("HOME", "blue", 28)
	home.name = "HomeButton"
	home.custom_minimum_size = Vector2(260, 90)
	home.pressed.connect(func():
		AudioManager.play_close()
		change_scene("res://scenes/home/home.tscn"))
	actions.add_child(home)
	_button = UIKit.make_button("NEXT", "orange", 36)
	_button.name = "FinaleButton"
	_button.custom_minimum_size = Vector2(520, 104)
	_button.pressed.connect(_on_next)
	actions.add_child(_button)

func _show_stage(stage: int) -> void:
	_stage = stage
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	if stage == 0:
		for line in STAGE_ONE:
			_body.add_child(UIKit.wrap_label(String(line), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
		_button.text = "NEXT"
		_kicker.get_child(0).text = "MISSION COMPLETE"
		SaveService.set_story_complete(true)
	else:
		for line in STAGE_TWO:
			_body.add_child(UIKit.wrap_label(String(line), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
		var banner := UIKit.make_label("THE JOURNEY HOME IS COMPLETE!", 40, UIKit.JUNGLE)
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
