class_name SurvivorScreen
extends FigulexoraScreen
## SURVIVOR SELECTION — the eight client survivors (PDF p2: Adrian, Ruby, Kai, Aivan,
## Dimple, Flor, Kate, Marie). SOLO: pick one. GROUP (D-19): pick 2–4, order defines roster.

var _selected: Array[String] = []
var _cards: Dictionary = {}
var _is_group := false
var _confirm: Button
var _spotlight_vp: SubViewport
var _spotlight_stage: Node3D

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	add_scrim(0.3)
	AudioManager.play_open()
	_is_group = SaveService.mode() == "group"
	var m := safe_margins()

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 28)
	margin.add_theme_constant_override("margin_right", m.right + 28)
	margin.add_theme_constant_override("margin_top", m.top + 12)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 12)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	margin.add_child(column)

	var top := HBoxContainer.new()
	column.add_child(top)
	var back := UIKit.make_medallion("←", UIKit.WOOD_LIGHT, 92.0)
	back.name = "BackButton"
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/home/home.tscn"))
	top.add_child(back)
	top.add_child(_hspacer())
	top.add_child(UIKit.make_label("CHOOSE YOUR SURVIVOR", 50, UIKit.GOLD))
	top.add_child(_hspacer())
	top.add_child(Control.new())  # balance the back button

	var subtitle := UIKit.make_label(
		"Meet the survivors who'll join you. Pick your survivor!" if not _is_group
		else "Pass-and-play: pick 2–4 survivors. Each player gets a name and their own score.",
		24, Color("#FFF3D6"))
	column.add_child(subtitle)

	_add_spotlight(column)

	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(grid)
	for entry in GameData.characters():
		grid.add_child(_make_card(entry))

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 20)
	column.add_child(footer)
	var hint := UIKit.make_label(_hint_text(), 22, Color("#DFF3FF", 0.85))
	hint.name = "SelectionHint"
	footer.add_child(hint)
	_confirm = UIKit.make_button("START", "orange", 38)
	_confirm.name = "StartButton"
	_confirm.custom_minimum_size = Vector2(340, 104)
	_confirm.disabled = true
	_confirm.pressed.connect(_on_confirm)
	footer.add_child(_confirm)

func _make_card(entry: Dictionary) -> Control:
	var id := String(entry.get("id", ""))
	var panel := PanelContainer.new()
	panel.name = "SurvivorCard_" + id
	var style := StyleBoxFlat.new()
	style.bg_color = UIKit.CREAM
	style.border_color = UIKit.PARCHMENT_EDGE
	style.set_border_width_all(5)
	style.set_corner_radius_all(22)
	style.shadow_color = Color(0.1, 0.06, 0.02, 0.32)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 7)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(198, 392)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_toggle_select(id)
		elif event is InputEventScreenTouch and event.pressed:
			_toggle_select(id))
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var frame := PanelContainer.new()
	var fs := StyleBoxFlat.new()
	fs.bg_color = Color("#E8F4FF")
	fs.border_color = UIKit.WOOD_LIGHT
	fs.set_border_width_all(4)
	fs.set_corner_radius_all(16)
	frame.add_theme_stylebox_override("panel", fs)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(frame)
	var portrait := TextureRect.new()
	portrait.texture = load(String(entry.get("portrait", "")))
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(160, 196)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(portrait)
	var name_label := UIKit.make_display(String(entry.get("name", id)), 30, UIKit.NAVY)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(name_label)
	var role := UIKit.make_label(String(entry.get("role", "")), 16, UIKit.WOOD_MID)
	role.mouse_filter = Control.MOUSE_FILTER_IGNORE
	role.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	role.custom_minimum_size = Vector2(170, 0)
	box.add_child(role)
	_cards[id] = panel
	return panel

func _toggle_select(id: String) -> void:
	AudioManager.play_click()
	if _is_group:
		if _selected.has(id):
			_selected.erase(id)
		else:
			if _selected.size() >= 4:
				AudioManager.play_wrong()
				return
			_selected.append(id)
	else:
		_selected = [id]
	_refresh()

func _refresh() -> void:
	for id in _cards:
		var panel: PanelContainer = _cards[id]
		var chosen := _selected.has(id)
		var style := StyleBoxFlat.new()
		style.bg_color = UIKit.CREAM if chosen else Color("#D6C8A6")
		style.border_color = UIKit.GOLD if chosen else UIKit.PARCHMENT_EDGE
		style.set_border_width_all(8 if chosen else 5)
		style.set_corner_radius_all(22)
		style.shadow_color = Color(0.15, 0.35, 0.12, 0.28) if chosen else Color(0.1, 0.06, 0.02, 0.22)
		style.shadow_size = 16 if chosen else 10
		style.shadow_offset = Vector2(0, 7)
		style.content_margin_left = 10
		style.content_margin_right = 10
		style.content_margin_top = 10
		style.content_margin_bottom = 10
		panel.add_theme_stylebox_override("panel", style)
	var hint := get_node_or_null("SelectionHint") as Label
	if hint:
		hint.text = _hint_text()
	if _is_group:
		_confirm.disabled = _selected.size() < 2
	else:
		_confirm.disabled = _selected.size() != 1
	_update_spotlight()

func _hint_text() -> String:
	if _is_group:
		return "Picked: %d / 4  (need at least 2)" % _selected.size()
	return "Tap a survivor" if _selected.is_empty() else "Selected: " + String(_entry(_selected[0]).get("name", _selected[0]))

func _entry(id: String) -> Dictionary:
	for entry in GameData.characters():
		if String(entry.get("id", "")) == id:
			return entry
	return {}

func _on_confirm() -> void:
	AudioManager.play_select()
	if _is_group:
		var roster: Array = []
		for id in _selected:
			var entry := _entry(id)
			roster.append({"name": "", "survivor": id})
		SaveService.set_group_players(roster)
		SaveService.set_identity("Player 1", _selected[0], "group")
		change_scene("res://scenes/name/name.tscn")
	else:
		SaveService.set_identity(SaveService.player_name(), _selected[0], "solo")
		change_scene("res://scenes/name/name.tscn")

func _hspacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
func _add_spotlight(column: VBoxContainer) -> void:
	var wrap := PanelContainer.new()
	wrap.name = "CharacterSpotlight"
	var ws := StyleBoxFlat.new()
	ws.bg_color = Color(0.06, 0.10, 0.16, 0.50)
	ws.border_color = UIKit.WOOD_DARK
	ws.set_border_width_all(3)
	ws.set_corner_radius_all(16)
	ws.content_margin_left = 10
	ws.content_margin_right = 10
	ws.content_margin_top = 6
	ws.content_margin_bottom = 6
	wrap.add_theme_stylebox_override("panel", ws)
	column.add_child(wrap)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	wrap.add_child(row)
	var lbl := UIKit.make_label("3D CHARACTER SPOTLIGHT ? GLB: assets/characters/3d/<id>.glb when available (fallback = 3D proxy).", 15, Color("#D8EEFF"))
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(lbl)
	var args := OS.get_cmdline_user_args()
	var capture_mode := args.find("--capture") != -1 or args.find("--capture-test") != -1 or args.find("--m3-test") != -1 or args.find("--m4-test") != -1 or args.find("--flow-test") != -1
	if capture_mode and DisplayServer.get_name() == "headless":
		return
	var vc := SubViewportContainer.new()
	vc.custom_minimum_size = Vector2(210, 165)
	vc.stretch = true
	vc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(vc)
	_spotlight_vp = SubViewport.new()
	_spotlight_vp.size = Vector2i(420, 330)
	_spotlight_vp.own_world_3d = true
	_spotlight_vp.transparent_bg = true
	_spotlight_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vc.add_child(_spotlight_vp)
	var script_res := load("res://scripts/ui/character_stage_3d.gd")
	if script_res:
		_spotlight_stage = Node3D.new()
		_spotlight_stage.set_script(script_res)
		_spotlight_vp.add_child(_spotlight_stage)
	_update_spotlight()

func _update_spotlight() -> void:
	if _spotlight_stage == null or not is_instance_valid(_spotlight_stage):
		return
	var id := ""
	if not _selected.is_empty():
		id = String(_selected[_selected.size() - 1])
	elif GameData.characters().size() > 0:
		id = String(GameData.characters()[0].get("id", ""))
	if id == "":
		return
	if _spotlight_stage.has_method("configure"):
		var cur := ""
		if _spotlight_stage.get("survivor_id") != null:
			cur = String(_spotlight_stage.get("survivor_id"))
		if cur != id:
			_spotlight_stage.call("configure", id)

