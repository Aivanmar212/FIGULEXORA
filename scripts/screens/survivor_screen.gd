class_name SurvivorScreen
extends FigulexoraScreen
## Survivor Selection (2D UI + 3D preview podium). Keeps node-name contracts for tests/flow.
## 3D: SubViewport renders Survivor3D (rigged GLB from assets/characters/3d/<id>.glb when installed; honest proxy fallback).

var _selected: Array[String] = []
var _cards: Dictionary = {}
var _is_group := false
var _confirm: Button
var _preview_stage: Node = null
var _preview_portrait: TextureRect = null
var _preview_name: Label
var _preview_role: Label

func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_home.svg")
	add_scrim(0.40)
	AudioManager.play_open()
	AudioManager.play_context("menu")
	_is_group = SaveService.mode() == "group" or Flow.play_mode == "group"
	var subtitle := "Pick your survivor, then press START." if not _is_group else "Group mode: pick 2–4 survivors, then press START."
	var content := build_page("CHOOSE YOUR SURVIVOR", subtitle, _on_back)

	var main := HBoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 16)
	content.add_child(main)

	# 3D preview podium - premium presentation with fallback.
	var preview_panel := UIKit.make_ribbon_card(UIKit.BLUE, UIKit.RADIUS_LG)
	preview_panel.custom_minimum_size = Vector2(400, 0)
	preview_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(preview_panel)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 6)
	preview_panel.add_child(pv)
	pv.add_child(UIKit.make_eyebrow("SURVIVOR PREVIEW"))
	var vp_wrap := SubViewportContainer.new()
	vp_wrap.name = "SurvivorPreviewViewport"
	vp_wrap.custom_minimum_size = Vector2(360, 330)
	vp_wrap.stretch = true
	vp_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(vp_wrap)
	# Faint approved portrait behind the transparent 3D viewport, so the podium is
	# never an empty white box when no rigged GLB is installed.
	var ghost := TextureRect.new()
	ghost.name = "PreviewGhost"
	ghost.texture = load("res://assets/art/characters/explorer_hero.svg")
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ghost.modulate = Color(1, 1, 1, 0.28)
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vp_wrap.add_child(ghost)
	var vp := SubViewport.new()
	vp.name = "SubViewport"
	vp.size = Vector2i(512, 512)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp_wrap.add_child(vp)
	_preview_stage = _instantiate_preview_stage()
	if _preview_stage:
		vp.add_child(_preview_stage)
		var chars0: Array = GameData.characters()
		if not chars0.is_empty():
			_preview_stage.configure(String(chars0[0].get("id", "aivan")))
	# The project ships no rigged GLB podium model yet, so the transparent viewport
	# would read as an empty box. Show the approved portrait instead and keep the
	# viewport for when a rig is installed.
	var has_rig := false
	for entry in GameData.characters():
		var cid := String(entry.get("id", ""))
		if ResourceLoader.exists("res://assets/characters/3d/%s.fbx" % cid) or ResourceLoader.exists("res://assets/characters/3d/%s.glb" % cid):
			has_rig = true
			break
	if not has_rig:
		vp_wrap.visible = false
		_preview_portrait = TextureRect.new()
		_preview_portrait.name = "PreviewPortrait"
		_preview_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_preview_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_preview_portrait.custom_minimum_size = Vector2(0, 330)
		_preview_portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_preview_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var chars: Array = GameData.characters()
		if not chars.is_empty() and ResourceLoader.exists(String(chars[0].get("portrait", ""))):
			_preview_portrait.texture = load(String(chars[0].get("portrait", "")))
		pv.add_child(_preview_portrait)
	_preview_name = UIKit.make_display("YOUR EXPLORER", 26, UIKit.NAVY)
	pv.add_child(_preview_name)
	_preview_role = UIKit.wrap_label("Pick a survivor to join the mission. They appear live in the adventure!", 17, UIKit.MUTED)
	pv.add_child(_preview_role)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	main.add_child(right)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var grid := GridContainer.new()
	grid.name = "SurvivorGrid"
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	center.add_child(grid)
	for entry in GameData.characters():
		grid.add_child(_make_card(entry))

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 18)
	right.add_child(footer)
	_confirm = UIKit.make_button("START", "orange", 32)
	_confirm.name = "StartButton"
	_confirm.custom_minimum_size = Vector2(340, 100)
	_confirm.disabled = true
	_confirm.pressed.connect(_on_start)
	footer.add_child(_confirm)

func _on_back() -> void:
	AudioManager.play_close()
	change_scene("res://scenes/home/home.tscn")

func _instantiate_preview_stage() -> Node:
	# The shared stage handles the shipped FBX rig (Z-up, tiny units, no clips):
	# it orients, fits, lights and animates the model. The legacy Survivor3D scene
	# assumed a Y-up GLB and rendered these assets out of frame.
	var n := Node3D.new()
	n.name = "CharacterStage"
	n.set_script(load("res://scripts/ui/character_stage_3d.gd"))
	return n

func _make_card(entry: Dictionary) -> Control:
	var id := String(entry.get("id", ""))
	var panel := UIKit.make_game_card(Color("transparent"), UIKit.RADIUS_LG)
	panel.name = "SurvivorCard_" + id
	panel.custom_minimum_size = Vector2(250, 196)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var portrait := TextureRect.new()
	portrait.texture = load(String(entry.get("portrait", ""))) if ResourceLoader.exists(String(entry.get("portrait", ""))) else null
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(116, 116)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(portrait)
	var name_l := UIKit.make_display(String(entry.get("name", id)), 24, UIKit.NAVY)
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(name_l)
	var role := UIKit.make_label(String(entry.get("role", "Explorer")).to_upper(), 15, UIKit.MUTED)
	role.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(role)
	panel.gui_input.connect(func(event: InputEvent):
		var pressed := false
		if event is InputEventMouseButton:
			pressed = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		elif event is InputEventScreenTouch:
			pressed = event.pressed
		if pressed:
			_toggle_select(id))
	_cards[id] = panel
	return panel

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
	_update_preview(id)
	_refresh()

func _update_preview(id: String) -> void:
	var entry := _entry(id)
	if _preview_name:
		_preview_name.text = String(entry.get("name", id)).to_upper()
	if _preview_role:
		_preview_role.text = String(entry.get("role", "Explorer"))
	if _preview_portrait and ResourceLoader.exists(String(entry.get("portrait", ""))):
		_preview_portrait.texture = load(String(entry.get("portrait", "")))
	if _preview_stage and _preview_stage.has_method("configure"):
		_preview_stage.configure(id)
		if _preview_stage.has_method("play_state"):
			_preview_stage.call("play_state", "greeting")
		if _preview_stage.has_method("set_spin"):
			_preview_stage.call("set_spin", false)
	var chosen_card := _cards.get(id) as Control
	if chosen_card:
		UIKit.svg_celebrate(chosen_card)

func _refresh() -> void:
	for id in _cards:
		var panel: PanelContainer = _cards[id]
		var chosen := _selected.has(id)
		var st := UIKit.style_card(UIKit.RADIUS_LG, UIKit.BLUE if chosen else Color("transparent"))
		if chosen:
			st.bg_color = Color("#EAF2FF")
			st.set_border_width_all(4)
			st.border_color = UIKit.BLUE
		panel.add_theme_stylebox_override("panel", st)
	_confirm.disabled = (_selected.size() < 2 if _is_group else _selected.size() != 1)

func _on_start() -> void:
	AudioManager.play_select()
	if _is_group:
		var roster: Array = []
		for i in range(_selected.size()):
			var sid := _selected[i]
			roster.append({"name": "", "survivor": sid, "points": 0, "correct": 0, "wrong": 0, "answered": 0, "earned": []})
		SaveService.set_group_players(roster)
		SaveService.set_identity("", _selected[0], "group")
		Flow.play_mode = "group"
	else:
		SaveService.set_identity(SaveService.player_name(), _selected[0], "solo")
		SaveService.clear_group()
		Flow.play_mode = "solo"
	# Route through Name entry (solo/group) before the crash story, so real names are collected.
	Flow.story_intro_id = "plane_crash"
	Flow.story_next_scene = "res://scenes/world_map/world_map.tscn"
	change_scene("res://scenes/name/name.tscn")

func _entry(id: String) -> Dictionary:
	for entry in GameData.characters():
		if String(entry.get("id", "")) == id:
			return entry
	return {}
