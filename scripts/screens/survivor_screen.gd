class_name SurvivorScreen
extends FigulexoraScreen
## Survivor Selection — clean roster picker.
##
## Header + large preview card + a grid of survivor cards on one parchment
## surface language. Character art is the game's roster, framed consistently.
##
## Keeps contracts: SurvivorGrid, SurvivorCard_<id>, StartButton,
## PreviewPortrait, SelectedCount. Routes and save writes are unchanged.

var _selected: Array[String] = []
var _cards: Dictionary = {}
var _is_group := false
var _confirm: Button
var _preview_image: TextureRect
var _preview_name: Label
var _preview_role: Label
var _count_label: Label

func _ready() -> void:
	super()
	UIKit.make_fantasy_background(true, 0.30, self)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	_is_group = SaveService.mode() == "group" or Flow.play_mode == "group"

	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.name = "SurvivorRoot"
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 40)
	margin.add_theme_constant_override("margin_right", m.right + 40)
	margin.add_theme_constant_override("margin_top", m.top + 22)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 22)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)

	column.add_child(_build_header())

	var main := HBoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 24)
	column.add_child(main)
	main.add_child(_build_preview())
	main.add_child(_build_rack())

func _build_header() -> Control:
	var header := HBoxContainer.new()
	header.custom_minimum_size = Vector2(0, 104)
	header.add_theme_constant_override("separation", 16)

	var back := UIKit.make_game_icon(UIKit.ICON_BACK, UIKit.GOLD, 76.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 46)
	back.pressed.connect(func():
		AudioManager.play_close()
		change_scene("res://scenes/home/home.tscn"))
	header.add_child(back)

	var titles := VBoxContainer.new()
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	titles.add_theme_constant_override("separation", -2)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(titles)
	titles.add_child(UIKit.make_label("ADVENTURE PARTY", 17, Color("#E2B96B"), HORIZONTAL_ALIGNMENT_LEFT))
	var title := UIKit.make_display("CHOOSE YOUR SURVIVOR", 40, Color("#FBF4E4"), HORIZONTAL_ALIGNMENT_LEFT)
	title.add_theme_color_override("font_shadow_color", Color(0, 0.02, 0.05, 0.55))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	titles.add_child(title)

	var rule := UIKit.make_stat_chip("2–4 FOR GROUP · 1 FOR SOLO" if _is_group else "PICK ONE SURVIVOR", UIKit.GOLD, 18)
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(rule)
	header.add_child(UIKit.make_stat_chip_dark("★ %d" % SaveService.active_points(), UIKit.GOLD, 18))
	return header

func _build_preview() -> Control:
	var card := PanelContainer.new()
	card.name = "SurvivorPreviewPanel"
	card.custom_minimum_size = Vector2(380, 0)
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UIKit.style_cream())
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(col)

	col.add_child(UIKit.make_label("SURVIVOR PREVIEW", 17, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))

	var frame := PanelContainer.new()
	var fs := StyleBoxFlat.new()
	fs.bg_color = Color(0.92, 0.88, 0.79)
	fs.border_color = Color(0.79, 0.70, 0.53, 0.9)
	fs.set_border_width_all(2)
	fs.set_corner_radius_all(UIKit.RADIUS_LG)
	fs.anti_aliasing = true
	fs.content_margin_left = 14
	fs.content_margin_right = 14
	fs.content_margin_top = 14
	fs.content_margin_bottom = 14
	frame.add_theme_stylebox_override("panel", fs)
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(frame)

	_preview_image = TextureRect.new()
	_preview_image.name = "PreviewPortrait"
	_preview_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview_image.custom_minimum_size = Vector2(300, 380)
	_preview_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(_preview_image)

	_preview_name = UIKit.make_display("PICK A SURVIVOR", 28, UIKit.NAVY)
	col.add_child(_preview_name)
	_preview_role = UIKit.make_label("YOUR ADVENTURE COMPANION", 16, UIKit.MUTED)
	col.add_child(_preview_role)

	var divider := UIKit.make_divider(Color(0.79, 0.70, 0.53, 0.5), 2)
	col.add_child(divider)
	var tip := UIKit.wrap_label("Tap a portrait to add that survivor to your party.", 18, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	col.add_child(tip)
	return card

func _build_rack() -> Control:
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 12)
	right.add_child(_build_rack_header())

	var rack := ScrollContainer.new()
	rack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rack.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(rack)
	var grid := GridContainer.new()
	grid.name = "SurvivorGrid"
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	rack.add_child(grid)
	for entry in GameData.characters():
		grid.add_child(_make_card(entry))

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_child(footer)
	_confirm = UIKit.make_button("START THE ADVENTURE", "orange", 30)
	_confirm.name = "StartButton"
	_confirm.custom_minimum_size = Vector2(440, 112)
	_confirm.disabled = true
	_confirm.pressed.connect(_on_start)
	footer.add_child(_confirm)

	if not GameData.characters().is_empty():
		_update_preview(String(GameData.characters()[0].get("id", "aivan")))
	_preview_image.modulate = Color(1, 1, 1, 0.45)
	return right

func _build_rack_header() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var label := UIKit.make_display("THE ADVENTURE PARTY", 24, Color("#FBF4E4"), HORIZONTAL_ALIGNMENT_LEFT)
	row.add_child(label)
	row.add_child(UIKit.make_spacer_h())
	_count_label = UIKit.make_label(_count_text(), 18, Color("#D9BE86"), HORIZONTAL_ALIGNMENT_RIGHT)
	row.add_child(_count_label)
	return row

func _count_text() -> String:
	return ("%d / 4 SELECTED" if _is_group else "%d / 1 SELECTED") % _selected.size()

func _make_card(entry: Dictionary) -> Control:
	var id := String(entry.get("id", ""))
	var button := Button.new()
	button.name = "SurvivorCard_" + id
	button.custom_minimum_size = Vector2(196, 252)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_stylebox_override("normal", _card_style(false))
	button.add_theme_stylebox_override("hover", _card_style(false, true))
	button.add_theme_stylebox_override("focus", _card_style(false, true))
	button.add_theme_stylebox_override("pressed", _card_style(true))
	button.add_theme_stylebox_override("disabled", _card_style(false))

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 12
	box.offset_right = -12
	box.offset_top = 12
	box.offset_bottom = -12
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(box)

	var portrait := TextureRect.new()
	var path := PlayerCharacter.art_for(id)
	if ResourceLoader.exists(path):
		portrait.texture = load(path)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(120, 150)
	portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(portrait)

	var name_l := UIKit.make_display(String(entry.get("name", id)).to_upper(), 21, UIKit.NAVY)
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(name_l)
	var role := UIKit.make_label(String(entry.get("role", "Explorer")).to_upper(), 15, UIKit.MUTED)
	role.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(role)

	var badge := PanelContainer.new()
	badge.name = "SelectedBadge"
	badge.custom_minimum_size = Vector2(34, 34)
	var bs := StyleBoxFlat.new()
	bs.bg_color = UIKit.JUNGLE
	bs.border_color = Color("#FFFFFF")
	bs.set_border_width_all(2)
	bs.set_corner_radius_all(999)
	bs.anti_aliasing = true
	badge.add_theme_stylebox_override("panel", bs)
	badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	badge.offset_left = -44
	badge.offset_top = 8
	badge.offset_right = -10
	badge.offset_bottom = 42
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.visible = false
	var check := UIKit.make_display("✓", 20, Color("#FFFFFF"))
	check.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(check)
	button.add_child(badge)

	button.pressed.connect(func(): _toggle_select(id))
	_cards[id] = button
	return button

func _card_style(chosen: bool, hover := false) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#FCF7EC") if not hover else Color("#FFFFFF")
	st.border_color = UIKit.GOLD if chosen else Color(0.79, 0.70, 0.53, 0.75)
	st.set_border_width_all(4 if chosen else 2)
	st.set_corner_radius_all(UIKit.RADIUS_LG)
	st.anti_aliasing = true
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 10
	st.content_margin_bottom = 10
	st.shadow_color = Color(0.02, 0.06, 0.10, 0.34)
	st.shadow_size = 18 if hover else 12
	st.shadow_offset = Vector2(0, 8 if hover else 5)
	return st

func _toggle_select(id: String) -> void:
	AudioManager.play_click()
	if _is_group:
		if _selected.has(id):
			_selected.erase(id)
		elif _selected.size() < 4:
			_selected.append(id)
		else:
			AudioManager.play_wrong()
	else:
		_selected = [id]
	# Persist the active pick immediately so every screen (home, map, HUD,
	# lessons, finale) shows the chosen adventurer the moment it is tapped.
	if not _selected.is_empty():
		PlayerCharacter.select(_selected[0])
	_update_preview(String(_selected.back() if not _selected.is_empty() else ""))
	_refresh()

func _update_preview(id: String) -> void:
	_preview_image.modulate = Color(1, 1, 1, 1.0) if not _selected.is_empty() else Color(1, 1, 1, 0.55)
	var entry := _entry(id)
	if entry.is_empty():
		_preview_name.text = "PICK A SURVIVOR"
		_preview_role.text = "YOUR ADVENTURE COMPANION"
		_preview_image.texture = null
		return
	_preview_name.text = String(entry.get("name", id)).to_upper()
	_preview_role.text = String(entry.get("role", "Explorer")).to_upper()
	var illustrated := PlayerCharacter.art_for(id)
	_preview_image.texture = load(illustrated)

func _refresh() -> void:
	for id in _cards:
		var card: Button = _cards[id]
		var chosen := _selected.has(id)
		card.add_theme_stylebox_override("normal", _card_style(chosen))
		card.add_theme_stylebox_override("hover", _card_style(chosen, true))
		card.add_theme_stylebox_override("pressed", _card_style(true))
		var badge := card.get_node_or_null("SelectedBadge") as PanelContainer
		if badge:
			badge.visible = chosen
	_confirm.disabled = (_selected.size() < 2 if _is_group else _selected.size() != 1)
	if _count_label:
		_count_label.text = _count_text()

func _on_start() -> void:
	AudioManager.play_select()
	if _is_group:
		var roster: Array = []
		for i in range(_selected.size()):
			var sid := _selected[i]
			roster.append({"name": "", "survivor": sid, "points": 0, "correct": 0,
				"wrong": 0, "answered": 0, "earned": []})
		SaveService.set_group_players(roster)
		SaveService.set_identity("", _selected[0], "group")
		Flow.play_mode = "group"
	else:
		SaveService.set_identity(SaveService.player_name(), _selected[0], "solo")
		SaveService.clear_group()
		Flow.play_mode = "solo"
	# Do NOT fire the Crash Site here — the Crash Site is the story experience
	# ON THE MAP; it opens when the player taps the CRASH SITE marker (fresh
	# profiles route name -> intro lessons -> map first).
	Flow.story_intro_id = ""
	Flow.story_next_scene = ""
	change_scene("res://scenes/name/name.tscn")

func _entry(id: String) -> Dictionary:
	for entry in GameData.characters():
		if String(entry.get("id", "")) == id:
			return entry
	return {}
