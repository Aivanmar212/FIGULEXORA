class_name NameScreen
extends FigulexoraScreen
## NAME ENTRY — solo: one name. Group: one name per picked player (pass-and-play),
## shown with their survivor portrait. Individual scores start at 0.

const MIN_LEN := 2
const MAX_LEN := 24

var _content: Control
var _field: LineEdit
var _warning: Label
var _step := 0
var _roster: Array = []
var _is_group := false

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	add_scrim(0.35)
	AudioManager.play_open()
	var m := safe_margins()

	_roster = SaveService.group_players()
	_is_group = SaveService.mode() == "group" and not _roster.is_empty()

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
	_build_step()

func _build_step() -> void:
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	if _is_group:
		_build_group()
	else:
		_build_solo()

func _build_solo() -> void:
	_content.add_child(_vspacer())
	_content.add_child(_character_card(SaveService.survivor()))
	var heading := UIKit.make_label("WHAT IS YOUR NAME?", 46, UIKit.GOLD)
	_content.add_child(heading)
	_field = _make_field("Explorer")
	_content.add_child(_field)
	_warning = _make_warning()
	_content.add_child(_warning)
	var start := UIKit.make_button("START THE ADVENTURE", "orange", 36)
	start.custom_minimum_size = Vector2(520, 110)
	start.pressed.connect(_on_solo_start)
	_content.add_child(start)
	_content.add_child(_vspacer(2.0))

func _build_group() -> void:
	var player: Dictionary = _roster[_step]
	var survivor_id := String(player.get("survivor", "aivan"))
	var entry := GameData.character(survivor_id)
	_content.add_child(_vspacer())
	_content.add_child(UIKit.make_label("PLAYER %d OF %d" % [_step + 1, _roster.size()], 34, UIKit.GOLD))
	_content.add_child(_character_card(survivor_id))
	var ask := UIKit.make_label("Name for %s?" % String(entry.get("name", survivor_id)), 44, UIKit.GOLD)
	_content.add_child(ask)
	_field = _make_field("")
	_content.add_child(_field)
	_warning = _make_warning()
	_content.add_child(_warning)
	var start := UIKit.make_button("NEXT" if _step < _roster.size() - 1 else "START THE ADVENTURE", "orange", 34)
	start.custom_minimum_size = Vector2(460, 104)
	start.pressed.connect(_on_group_next)
	_content.add_child(start)
	_content.add_child(_vspacer(2.0))

func _character_card(survivor_id: String) -> PanelContainer:
	var entry := GameData.character(survivor_id)
	var card := UIKit.make_parchment()
	card.custom_minimum_size = Vector2(300, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	var portrait := TextureRect.new()
	portrait.texture = load(String(entry.get("portrait", "")))
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(140, 140)
	box.add_child(portrait)
	box.add_child(UIKit.make_label(String(entry.get("name", survivor_id)).to_upper(), 32, UIKit.NAVY))
	return card

func _make_field(placeholder: String) -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = placeholder
	field.max_length = MAX_LEN
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.add_theme_font_size_override("font_size", 44)
	field.add_theme_color_override("font_color", UIKit.INK)
	field.add_theme_color_override("font_placeholder_color", UIKit.PARCHMENT_EDGE)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FFFDF2")
	style.border_color = UIKit.WOOD_DARK
	style.set_border_width_all(5)
	style.set_corner_radius_all(14)
	field.add_theme_stylebox_override("normal", style)
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color("#FFFDF2")
	focus.border_color = UIKit.GOLD
	focus.set_border_width_all(5)
	focus.set_corner_radius_all(14)
	field.add_theme_stylebox_override("focus", focus)
	field.custom_minimum_size = Vector2(560, 96)
	field.text_changed.connect(func(_t): if _warning: _warning.visible = false)
	return field

func _make_warning() -> Label:
	var warning := UIKit.make_label("", 24, UIKit.RED)
	warning.visible = false
	return warning

func _validate(text: String) -> String:
	if text.strip_edges().length() < MIN_LEN:
		return "Please type at least 2 characters."
	return ""

func _on_solo_start() -> void:
	var err := _validate(_field.text)
	if err != "":
		_warning.text = err
		_warning.visible = true
		return
	AudioManager.play_select()
	var clean := _field.text.strip_edges().substr(0, MAX_LEN)
	SaveService.set_identity(clean, SaveService.survivor(), "solo")
	# New player: Start Adventure -> Introductory Mini Lessons. Returning: world map.
	if SaveService.intro_seen():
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
	# New player: Start Adventure -> Introductory Mini Lessons. Returning: world map.
	if SaveService.intro_seen():
		change_scene("res://scenes/world_map/world_map.tscn")
	else:
		change_scene("res://scenes/lessons/lessons.tscn")

func _vspacer(ratio: float = 1.0) -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
