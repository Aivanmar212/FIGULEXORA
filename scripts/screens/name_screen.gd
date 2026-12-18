class_name NameScreen
extends FigulexoraScreen
## Identity / Name Entry (2D).
## Flow: "Welcome, Explorer! What should we call you?" -> save name -> Mini
## Lesson (fresh) or World Map (returning). Home must NOT appear between name
## confirmation and the Mini Lesson.
## Preserves group roster naming when a group roster is in progress.

const MIN_LEN := 2
const MAX_LEN := 24

var _content: Control
var _field: LineEdit
var _warning: Label
var _step := 0
var _roster: Array = []
var _is_group := false
var _identity_only := false

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_fantasy_page.svg")
	add_scrim(0.40)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	var m := safe_margins()

	_roster = SaveService.group_players()
	_is_group = SaveService.mode() == "group" and not _roster.is_empty()
	_identity_only = not _is_group and (not SaveService.has_profile() or Flow.play_mode == "" or SaveService.player_name() == "Explorer")

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 36)
	margin.add_theme_constant_override("margin_right", m.right + 36)
	margin.add_theme_constant_override("margin_top", m.top + 20)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 20)
	add_child(margin)

	_content = VBoxContainer.new()
	_content.alignment = BoxContainer.ALIGNMENT_CENTER
	_content.add_theme_constant_override("separation", 12)
	margin.add_child(_content)
	# Back affordance — returns to survivor selection (solo) or the previous
	# roster step (group naming). Anchored on the screen root (NOT the
	# MarginContainer — MarginContainer would stretch a second child full-rect).
	var back := UIKit.make_game_secondary("BACK", "", 22)
	back.name = "BackButton"
	back.custom_minimum_size = Vector2(190, 104)
	back.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	back.offset_left = m.left + 18.0
	back.offset_top = -(m.bottom + 122.0)
	back.offset_right = m.left + 208.0
	back.offset_bottom = -(m.bottom + 18.0)
	back.pressed.connect(_on_back)
	add_child(back)
	_build_step()

func _build_step() -> void:
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	if _is_group:
		_build_group()
	else:
		_build_identity()

func _shell(width: float, pad := 44) -> VBoxContainer:
	var card := UIKit.make_game_card(UIKit.GOLD, UIKit.RADIUS_LG)
	card.custom_minimum_size = Vector2(width, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var st := card.get_theme_stylebox("panel") as StyleBoxFlat
	st.content_margin_left = 64
	st.content_margin_right = 64
	st.content_margin_top = 40
	st.content_margin_bottom = 40
	_content.add_child(card)
	var v := VBoxContainer.new(); card.add_child(v)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	return v

func _build_identity() -> void:
	_content.add_child(_vspacer())
	var v := _shell(900)
	var chip_row := CenterContainer.new()
	chip_row.add_child(UIKit.make_stat_chip("FIGULEXORA WORLD EXPLORERS", UIKit.YELLOW, 16))
	v.add_child(chip_row)
	v.add_child(_character_card(PlayerCharacter.id()))
	v.add_child(UIKit.make_display("Welcome, Explorer!", 46, UIKit.NAVY))
	v.add_child(UIKit.make_label("What should we call you?", 23, Color("#3E5265")))
	_field = _make_field("Explorer")
	v.add_child(_field)
	_warning = _make_warning()
	v.add_child(_warning)
	var ok_row := CenterContainer.new()
	var ok := UIKit.make_button("LET'S GO", "orange", 32)
	ok.name = "OkButton"
	ok.custom_minimum_size = Vector2(340, 104)
	ok.pressed.connect(_on_identity_ok)
	ok_row.add_child(ok)
	v.add_child(ok_row)
	_content.add_child(_vspacer(1.2))

func _build_group() -> void:
	var player: Dictionary = _roster[_step]
	var survivor_id := String(player.get("survivor", "aivan"))
	var entry := GameData.character(survivor_id)
	_content.add_child(_vspacer(0.6))
	var v := _shell(820)
	var chip_row := CenterContainer.new()
	chip_row.add_child(UIKit.make_stat_chip("PLAYER %d OF %d" % [_step + 1, _roster.size()], UIKit.BLUE, 18))
	v.add_child(chip_row)
	v.add_child(_character_card(survivor_id))
	v.add_child(UIKit.make_display("Name for %s?" % String(entry.get("name", survivor_id)), 38, UIKit.NAVY))
	_field = _make_field("")
	_field.text = String(player.get("name", ""))
	v.add_child(_field)
	_warning = _make_warning()
	v.add_child(_warning)
	var start := UIKit.make_button("NEXT" if _step < _roster.size() - 1 else "START THE ADVENTURE", "orange", 30)
	start.custom_minimum_size = Vector2(480, 104)
	start.pressed.connect(_on_group_next)
	var srow := CenterContainer.new()
	srow.add_child(start)
	v.add_child(srow)
	_content.add_child(_vspacer())

func _character_card(survivor_id: String) -> PanelContainer:
	var entry := GameData.character(survivor_id)
	var card := UIKit.make_card(UIKit.BLUE, UIKit.RADIUS_LG)
	card.custom_minimum_size = Vector2(300, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	var portrait := TextureRect.new()
	var painted := PlayerCharacter.art_for(survivor_id)
	var portrait_path := painted if ResourceLoader.exists(painted) else String(entry.get("portrait", ""))
	portrait.texture = load(portrait_path)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(150, 150)
	box.add_child(portrait)
	box.add_child(UIKit.make_display(String(entry.get("name", survivor_id)).to_upper(), 28, UIKit.NAVY))
	box.add_child(UIKit.make_label(String(entry.get("role", "")), 16, UIKit.MUTED))
	return card

func _make_field(placeholder: String) -> LineEdit:
	var field := UIKit.make_input(placeholder, 40)
	field.max_length = MAX_LEN
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.custom_minimum_size = Vector2(580, 116)
	field.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	field.text_changed.connect(func(_t): if _warning: _warning.visible = false)
	return field

func _make_warning() -> Label:
	var warning := UIKit.make_label("", 22, UIKit.RED)
	warning.visible = false
	return warning

func _validate(text: String) -> String:
	if text.strip_edges().length() < MIN_LEN:
		return "Please type at least 2 characters."
	return ""

func _on_back() -> void:
	AudioManager.play_close()
	if _is_group and _step > 0:
		# Preserve what the player already typed for this roster slot.
		_roster[_step]["name"] = _field.text.strip_edges().substr(0, MAX_LEN)
		SaveService.set_group_players(_roster)
		_step -= 1
		_build_step()
		return
	# Always reachable from Survivor selection in the current flow.
	change_scene("res://scenes/survivor/survivor.tscn")

func _on_identity_ok() -> void:
	var err := _validate(_field.text)
	if err != "":
		_warning.text = err
		_warning.visible = true
		return
	AudioManager.play_select()
	var clean := _field.text.strip_edges().substr(0, MAX_LEN)
	SaveService.set_identity(clean, SaveService.survivor(), SaveService.mode())
	# Route to the pending story bridge if one is explicitly set, otherwise
	# straight into the adventure (mirrors _on_group_next): fresh players who
	# have not seen the intro go directly to the Mini Lesson, returning
	# players go to the World Map. Home must not appear between name
	# confirmation and the Mini Lesson; the Crash Site stays on the map as the
	# first experience after the lesson.
	if Flow.story_intro_id != "":
		change_scene("res://scenes/story/story_intro.tscn")
	elif SaveService.intro_seen():
		change_scene("res://scenes/world_map/world_map.tscn")
	else:
		change_scene("res://scenes/lessons/lessons.tscn")

func _on_group_next() -> void:
	var err := _validate(_field.text)
	if err != "":
		_warning.text = err
		_warning.visible = true
		return
	AudioManager.play_select()
	var clean := _field.text.strip_edges().substr(0, MAX_LEN)
	_roster[_step]["name"] = clean
	SaveService.set_group_players(_roster)
	if _step < _roster.size() - 1:
		_step += 1
		_build_step()
		return
	SaveService.set_identity(String(_roster[0].get("name", "Player 1")), String(_roster[0].get("survivor", "aivan")), "group")
	if Flow.story_intro_id != "":
		change_scene("res://scenes/story/story_intro.tscn")
	elif SaveService.intro_seen():
		change_scene("res://scenes/world_map/world_map.tscn")
	else:
		change_scene("res://scenes/lessons/lessons.tscn")

func _vspacer(ratio: float = 1.0) -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
