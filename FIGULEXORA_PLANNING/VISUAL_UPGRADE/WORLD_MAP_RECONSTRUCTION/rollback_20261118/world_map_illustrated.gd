extends FigulexoraScreen
## World Map — illustrated storybook reconstruction.
##
## Rebuilds the client reference composition with a generated tropical map,
## wooden/parchment HUD, illustrated mission markers, an explorer host, and a
## four-part bottom navigation (Bag, Badges, How to Play, Journey Progress).
##
## Contracts preserved: Marker_simile / Marker_metaphor /
## Marker_personification / Marker_mastery / Marker_home (TextureButton),
## LandmarkCrash, BagButton, mission IDs, lock chain, save data and routing.
## The old 3D screen remains in world_map_screen.gd for rollback.

const MAP_SCENE := "res://scenes/world_map/world_map.tscn"
const BG := "res://assets/art/world_map/world_map_illustrated.png"
const UI := "res://assets/art/world_map/ui/"
const FIGURES := ["simile", "metaphor", "personification", "mastery"]

const MARKER_POS := {
	"crash": Vector2(0.218, 0.468),
	"simile": Vector2(0.359, 0.610),
	"metaphor": Vector2(0.520, 0.640),
	"personification": Vector2(0.700, 0.495),
	"mastery": Vector2(0.838, 0.305),
	"home": Vector2(0.860, 0.720),
}
const MARKER_LABELS := {
	"crash": ["CRASH SITE", "BEGIN HERE"],
	"simile": ["JUNGLE MISSION", "SIMILE"],
	"metaphor": ["RIVER HOME", "METAPHOR"],
	"personification": ["REPAIR MISSION", "PERSONIFICATION"],
	"mastery": ["MASTERY", "CHALLENGE"],
	"home": ["HOME", "FINISH"],
}
const MARKER_ORDER := ["crash", "simile", "metaphor", "personification", "mastery", "home"]

var _ui: CanvasLayer
var _modal_layer: CanvasLayer
var _markers: Dictionary = {}
var _holders: Dictionary = {}
var _crash_modal: Control = null


func _ready() -> void:
	super()
	Flow.clear_crash_intro()
	if not SaveService.intro_seen():
		change_scene.call_deferred("res://scenes/lessons/lessons.tscn")
		return
	add_backdrop(BG)
	_build_frame()
	_ui = CanvasLayer.new()
	_ui.name = "MapUILayer"
	_ui.layer = 10
	add_child(_ui)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_modal_layer = CanvasLayer.new()
	_modal_layer.name = "ModalLayer"
	_modal_layer.layer = 20
	add_child(_modal_layer)
	_build_logo()
	_build_welcome()
	_build_top_actions()
	_build_explorer()
	_build_markers()
	_build_bottom_bar()


# ------------------------------------------------------------------ helpers
func _flat(bg: Color, border: Color, width: int, radius: int, shadow: int = 0) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(width)
	st.set_corner_radius_all(radius)
	st.anti_aliasing = true
	if shadow > 0:
		st.shadow_color = Color(0.08, 0.05, 0.02, 0.28)
		st.shadow_size = shadow
		st.shadow_offset = Vector2(0, maxf(2.0, shadow * 0.35))
	return st


func _tex_style(path: String, ml: int, mt: int, mr: int, mb: int,
		cl: int = 0, ct: int = 0, cr: int = 0, cb: int = 0) -> StyleBoxTexture:
	var st := StyleBoxTexture.new()
	var tex := load(path) as Texture2D
	st.texture = tex
	st.texture_margin_left = ml
	st.texture_margin_top = mt
	st.texture_margin_right = mr
	st.texture_margin_bottom = mb
	st.content_margin_left = cl
	st.content_margin_top = ct
	st.content_margin_right = cr
	st.content_margin_bottom = cb
	return st


func _tex_panel(path: String, ml: int, mt: int, mr: int, mb: int,
		cl: int = 0, ct: int = 0, cr: int = 0, cb: int = 0) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _tex_style(path, ml, mt, mr, mb, cl, ct, cr, cb))
	return p


func _icon(path: String, size: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path) as Texture2D
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size, size)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _outlined(text: String, size: int, fill: Color, outline: Color,
		display: bool = true, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := UIKit.make_display(text, size, fill, align) if display else UIKit.make_label(text, size, fill, align)
	l.add_theme_color_override("font_outline_color", outline)
	l.add_theme_constant_override("outline_size", maxi(2, int(size * 0.16)))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _set_full_rect(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


# ------------------------------------------------------------------ frame
func _build_frame() -> void:
	var frame := Panel.new()
	frame.name = "CreamFrame"
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 8
	frame.offset_top = 8
	frame.offset_right = -8
	frame.offset_bottom = -8
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0, 0, 0, 0)
	st.border_color = Color("#FFF3CE")
	st.set_border_width_all(14)
	st.set_corner_radius_all(26)
	st.anti_aliasing = true
	st.shadow_color = Color(0.15, 0.08, 0.02, 0.18)
	st.shadow_size = 12
	frame.add_theme_stylebox_override("panel", st)
	add_child(frame)

	var inner := Panel.new()
	inner.name = "FrameInnerLine"
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 23
	inner.offset_top = 23
	inner.offset_right = -23
	inner.offset_bottom = -23
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st2 := StyleBoxFlat.new()
	st2.bg_color = Color(0, 0, 0, 0)
	st2.border_color = Color("#D9A64A")
	st2.set_border_width_all(3)
	st2.set_corner_radius_all(19)
	st2.anti_aliasing = true
	inner.add_theme_stylebox_override("panel", st2)
	add_child(inner)


# ------------------------------------------------------------------ top HUD
func _build_logo() -> void:
	var m := safe_margins()
	var sign := _tex_panel(UI + "wood_sign.png", 44, 36, 44, 36, 22, 12, 22, 12)
	sign.name = "LogoSign"
	sign.set_anchors_preset(Control.PRESET_TOP_LEFT)
	sign.offset_left = m["left"] + 18
	sign.offset_top = m["top"] + 12
	sign.offset_right = sign.offset_left + 520
	sign.offset_bottom = sign.offset_top + 140
	sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(sign)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sign.add_child(row)

	var compass := _icon(UI + "icon_compass.png", 76)
	compass.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(compass)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", -4)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(box)

	var logo := _outlined("FIGULEXORA", 46, Color("#FFF7DE"), Color("#4A2A10"), true, HORIZONTAL_ALIGNMENT_LEFT)
	box.add_child(logo)
	var sub := _outlined("THE GREAT LANGUAGE ADVENTURE", 12, Color("#FFD98A"), Color("#4A2A10"), true, HORIZONTAL_ALIGNMENT_LEFT)
	box.add_child(sub)
	var world := _outlined("WORLD MAP", 10, Color("#FFF3CE"), Color("#6B3F1E"), true, HORIZONTAL_ALIGNMENT_LEFT)
	box.add_child(world)


func _build_welcome() -> void:
	var m := safe_margins()
	var welcome := _tex_panel(UI + "parchment.png", 44, 36, 44, 36, 22, 12, 22, 12)
	welcome.name = "WelcomeParchment"
	welcome.anchor_left = 0.5
	welcome.anchor_right = 0.5
	welcome.anchor_top = 0.0
	welcome.anchor_bottom = 0.0
	welcome.offset_left = -210
	welcome.offset_right = 210
	welcome.offset_top = m["top"] + 14
	welcome.offset_bottom = welcome.offset_top + 138
	welcome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(welcome)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	welcome.add_child(box)
	box.add_child(_outlined("Welcome, Explorer!", 24, Color("#5A3A1A"), Color("#FFF7DE"), true))
	box.add_child(_outlined("Ready for an adventure?", 16, Color("#7A5430"), Color("#FFF7DE"), false))
	var hint := _outlined("Tap a landmark to begin", 12, Color("#A56E2E"), Color("#FFF7DE"), false)
	box.add_child(hint)


func _build_top_actions() -> void:
	var m := safe_margins()

	var gear := Button.new()
	gear.name = "SettingsButton"
	gear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gear.offset_right = -m["right"] - 18
	gear.offset_left = gear.offset_right - 94
	gear.offset_top = m["top"] + 16
	gear.offset_bottom = gear.offset_top + 94
	gear.text = ""
	gear.focus_mode = Control.FOCUS_NONE
	gear.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var n := _flat(Color("#6B3B1B"), Color("#3E2110"), 4, 47, 14)
	var h := _flat(Color("#855027"), Color("#3E2110"), 4, 47, 14)
	var p := _flat(Color("#533015"), Color("#3E2110"), 4, 47, 4)
	gear.add_theme_stylebox_override("normal", n)
	gear.add_theme_stylebox_override("hover", h)
	gear.add_theme_stylebox_override("pressed", p)
	gear.add_theme_stylebox_override("focus", h)
	gear.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = MAP_SCENE
		change_scene("res://scenes/settings/settings.tscn")
	)
	_ui.add_child(gear)
	var gi := _icon(UI + "icon_gear.png", 56)
	gi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gi.offset_left = 19
	gi.offset_top = 19
	gi.offset_right = -19
	gi.offset_bottom = -19
	gear.add_child(gi)

	var home := Button.new()
	home.name = "HomeButton"
	home.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	home.offset_right = gear.offset_left - 12
	home.offset_left = home.offset_right - 78
	home.offset_top = gear.offset_top + 8
	home.offset_bottom = home.offset_top + 78
	home.text = ""
	home.focus_mode = Control.FOCUS_NONE
	home.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var hn := _flat(Color("#8A5127"), Color("#3E2110"), 3, 39, 10)
	home.add_theme_stylebox_override("normal", hn)
	home.add_theme_stylebox_override("hover", _flat(Color("#A36534"), Color("#3E2110"), 3, 39, 10))
	home.add_theme_stylebox_override("pressed", _flat(Color("#63391B"), Color("#3E2110"), 3, 39, 3))
	home.add_theme_stylebox_override("focus", hn)
	home.pressed.connect(func():
		AudioManager.play_close()
		Flow.clear_crash_intro()
		change_scene("res://scenes/home/home.tscn")
	)
	_ui.add_child(home)
	var hi := _icon(UI + "icon_home.png", 48)
	hi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hi.offset_left = 15
	hi.offset_top = 15
	hi.offset_right = -15
	hi.offset_bottom = -15
	home.add_child(hi)

	var points := _tex_panel(UI + "parchment.png", 40, 28, 40, 28, 12, 4, 12, 4)
	points.name = "PointsChip"
	points.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	points.offset_right = gear.offset_right
	points.offset_left = points.offset_right - 154
	points.offset_top = gear.offset_bottom + 10
	points.offset_bottom = points.offset_top + 46
	points.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(points)
	var prow := HBoxContainer.new()
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	prow.add_theme_constant_override("separation", 6)
	prow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	points.add_child(prow)
	prow.add_child(_icon(UI + "icon_star.png", 24))
	prow.add_child(_outlined(str(SaveService.active_points()), 18, Color("#5A3A1A"), Color("#FFF7DE"), true))


# ------------------------------------------------------------------ explorer host
func _build_explorer() -> void:
	var m := safe_margins()
	var shadow := Panel.new()
	shadow.name = "GuideShadow"
	shadow.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	shadow.offset_left = m["left"] + 44
	shadow.offset_right = m["left"] + 240
	shadow.offset_top = -m["bottom"] - 176
	shadow.offset_bottom = -m["bottom"] - 156
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.05, 0.02, 0.20)
	st.set_corner_radius_all(999)
	st.anti_aliasing = true
	shadow.add_theme_stylebox_override("panel", st)
	_ui.add_child(shadow)

	var hero := TextureRect.new()
	hero.name = "GuideCharacter"
	hero.texture = load("res://assets/art/characters/explorer_hero.svg") as Texture2D
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hero.offset_left = m["left"] + 16
	hero.offset_right = m["left"] + 258
	hero.offset_top = -m["bottom"] - 462
	hero.offset_bottom = -m["bottom"] - 160
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(hero)
	UIKit.add_float(hero, 0.008, 3.2)


# ------------------------------------------------------------------ markers
func _build_markers() -> void:
	var stage := Control.new()
	stage.name = "MarkerStage"
	_set_full_rect(stage)
	_ui.add_child(stage)
	for id in MARKER_ORDER:
		_add_landmark(stage, id)


func _marker_node_name(id: String) -> String:
	if id == "crash":
		return "LandmarkCrash"
	return "Marker_" + id


func _add_landmark(stage: Control, id: String) -> void:
	var unlocked := _is_landmark_open(id)
	var complete := Progress.mission_complete(id) if FIGURES.has(id) else (id == "home" and Progress.mission_complete("mastery"))
	var pos: Vector2 = MARKER_POS.get(id, Vector2(0.5, 0.5))

	var holder := Control.new()
	holder.name = "Holder_" + id
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place_at(holder, pos.x, pos.y, 1, 1)
	stage.add_child(holder)
	_holders[id] = holder

	# current-mission halo (behind the pin)
	if FIGURES.has(id) and unlocked and not complete and id == Progress.next_region():
		var halo := Panel.new()
		halo.name = "ActiveHalo"
		halo.offset_left = -80
		halo.offset_top = -80
		halo.offset_right = 80
		halo.offset_bottom = 80
		halo.pivot_offset = Vector2(80, 80)
		halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var hs := StyleBoxFlat.new()
		hs.bg_color = Color(1, 0.82, 0.32, 0.10)
		hs.border_color = Color(1, 0.84, 0.36, 0.72)
		hs.set_border_width_all(3)
		hs.set_corner_radius_all(999)
		hs.anti_aliasing = true
		halo.add_theme_stylebox_override("panel", hs)
		holder.add_child(halo)
		var tw := halo.create_tween().set_loops()
		tw.tween_property(halo, "scale", Vector2(1.10, 1.10), 0.9).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(halo, "modulate:a", 0.45, 0.9)
		tw.tween_property(halo, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(halo, "modulate:a", 0.95, 0.9)

	# painted label plate
	var plate := _tex_panel(UI + "label_plate.png", 34, 26, 34, 26, 14, 5, 14, 5)
	plate.name = "Label_" + id
	plate.offset_left = -108
	plate.offset_top = -154
	plate.offset_right = 108
	plate.offset_bottom = -96
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(plate)
	var text_box := VBoxContainer.new()
	text_box.alignment = BoxContainer.ALIGNMENT_CENTER
	text_box.add_theme_constant_override("separation", -3)
	text_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(text_box)
	var labels: Array = MARKER_LABELS.get(id, [id.to_upper(), ""])
	var main_size := 15 if String(labels[0]).length() <= 13 else 13
	text_box.add_child(_outlined(String(labels[0]), main_size, Color("#4A2A10"), Color("#FFF7DE"), true))
	if String(labels[1]) != "":
		text_box.add_child(_outlined(String(labels[1]), 9, Color("#8A5A2E"), Color("#FFF7DE"), true))

	# pin
	var pin := TextureButton.new()
	pin.name = _marker_node_name(id)
	pin.texture_normal = load(UI + "pin_" + id + ".png") as Texture2D
	pin.texture_hover = pin.texture_normal
	pin.texture_pressed = pin.texture_normal
	pin.texture_disabled = pin.texture_normal
	pin.ignore_texture_size = true
	pin.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pin.offset_left = -56
	pin.offset_top = -56
	pin.offset_right = 56
	pin.offset_bottom = 56
	pin.pivot_offset = Vector2(56, 56)
	pin.focus_mode = Control.FOCUS_NONE
	pin.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pin.mouse_filter = Control.MOUSE_FILTER_STOP
	pin.modulate = Color(1, 1, 1, 1) if unlocked else Color(0.70, 0.73, 0.80, 0.95)
	pin.pressed.connect(_on_marker_pressed.bind(id))
	pin.mouse_entered.connect(func():
		if _is_landmark_open(id) and is_instance_valid(pin):
			var t := create_tween()
			t.tween_property(pin, "scale", Vector2(1.08, 1.08), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)
	pin.mouse_exited.connect(func():
		if is_instance_valid(pin):
			var t := create_tween()
			t.tween_property(pin, "scale", Vector2.ONE, 0.10)
	)
	holder.add_child(pin)
	_markers[id] = pin

	if not unlocked:
		var lock := _icon(UI + "icon_lock.png", 34)
		lock.offset_left = 32
		lock.offset_top = -52
		lock.offset_right = 66
		lock.offset_bottom = -18
		holder.add_child(lock)
	elif complete and id != "crash":
		var check := _icon(UI + "icon_check.png", 34)
		check.offset_left = 32
		check.offset_top = -52
		check.offset_right = 66
		check.offset_bottom = -18
		holder.add_child(check)

	# progress / lock status
	var status := _outlined(_landmark_status(id), 13,
		Color("#FFF6D8") if unlocked else Color("#F1E5CA"), Color("#4A2A10"), true)
	status.name = "Status_" + id
	status.offset_left = -105
	status.offset_top = 64
	status.offset_right = 105
	status.offset_bottom = 92
	holder.add_child(status)


func _is_landmark_open(id: String) -> bool:
	if id == "crash":
		return true
	if id == "simile":
		return Progress.region_unlocked("simile") or SaveService.intro_seen()
	if id == "metaphor":
		return Progress.mission_complete("simile")
	if id == "personification":
		return Progress.mission_complete("metaphor")
	if id == "mastery":
		return Progress.mission_complete("personification")
	if id == "home":
		return Progress.mission_complete("mastery")
	return false


func _landmark_status(id: String) -> String:
	if id == "crash":
		return "START"
	if FIGURES.has(id):
		if not _is_landmark_open(id):
			return "LOCKED"
		if Progress.mission_complete(id):
			return "DONE"
		return "%d / %d" % [Progress.cleared(id), Progress.total(id)]
	if id == "home":
		if not _is_landmark_open("home"):
			return "LOCKED"
		return "FINISH"
	return ""


func _lock_message(id: String) -> String:
	if FIGURES.has(id):
		return Progress.prereq_text(id)
	if id == "home":
		return "Complete Mastery first!"
	return "Locked."


# ------------------------------------------------------------------ bottom navigation
func _build_bottom_bar() -> void:
	var m := safe_margins()
	var bar := _tex_panel(UI + "wood_dark.png", 48, 38, 48, 38, 16, 10, 16, 10)
	bar.name = "BottomBar"
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = m["left"] + 30
	bar.offset_right = -m["right"] - 30
	bar.offset_top = -m["bottom"] - 172
	bar.offset_bottom = -m["bottom"] - 30
	_ui.add_child(bar)

	var row := HBoxContainer.new()
	row.name = "BottomRow"
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(row)

	var bag := _make_nav_button("BagButton", "icon_bag.svg", "EXPLORER BAG", 1.0)
	bag.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = MAP_SCENE
		change_scene("res://scenes/bag/bag.tscn")
	)
	row.add_child(bag)

	var badges := _make_nav_button("BadgesButton", "icon_badge.svg", "MY BADGES", 1.0)
	badges.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = MAP_SCENE
		change_scene("res://scenes/badges/badges.tscn")
	)
	row.add_child(badges)

	var how := _make_nav_button("HowToPlayButton", "icon_howto.svg", "HOW TO PLAY", 1.0)
	how.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = MAP_SCENE
		change_scene("res://scenes/how_to/how_to.tscn")
	)
	row.add_child(how)

	row.add_child(_make_journey_panel())


func _make_nav_button(node_name: String, icon_file: String, text: String, grow: float) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = ""
	b.custom_minimum_size = Vector2(0, 96)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.size_flags_stretch_ratio = grow
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var n := _flat(Color("#9A5B2D"), Color("#4A2A10"), 3, 16, 7)
	var h := _flat(Color("#B5733C"), Color("#4A2A10"), 3, 16, 9)
	var p := _flat(Color("#77431F"), Color("#4A2A10"), 3, 16, 3)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", h)
	UIKit.add_press_animation(b)

	var margin := MarginContainer.new()
	_set_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	b.add_child(margin)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)

	var disc := PanelContainer.new()
	disc.custom_minimum_size = Vector2(54, 54)
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ds := _flat(Color("#FFF7DE"), Color("#5A3418"), 2, 27, 2)
	ds.content_margin_left = 8
	ds.content_margin_right = 8
	ds.content_margin_top = 8
	ds.content_margin_bottom = 8
	disc.add_theme_stylebox_override("panel", ds)
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(disc)
	var ic := _icon("res://assets/art/ui/" + icon_file, 34)
	disc.add_child(ic)

	var label := _outlined(text, 18, Color("#FFF7DE"), Color("#4A2A10"), true, HORIZONTAL_ALIGNMENT_LEFT)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	return b


func _make_journey_panel() -> PanelContainer:
	var panel := _tex_panel(UI + "wood_plank.png", 44, 34, 44, 34, 12, 6, 12, 6)
	panel.name = "JourneyTracker"
	panel.custom_minimum_size = Vector2(0, 100)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.size_flags_stretch_ratio = 1.45
	_ui_stats(panel)

	var btn := Button.new()
	btn.name = "JourneyButton"
	btn.text = ""
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_stylebox_override("hover", _flat(Color(1, 1, 1, 0.06), Color(0, 0, 0, 0), 0, 12))
	btn.add_theme_stylebox_override("pressed", _flat(Color(0, 0, 0, 0.08), Color(0, 0, 0, 0), 0, 12))
	btn.pressed.connect(_open_progress)
	panel.add_child(btn)
	btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	_set_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 3)
	margin.add_theme_constant_override("margin_bottom", 3)
	btn.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vb)

	var done := _journey_done()
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 6)
	vb.add_child(head)
	head.add_child(_outlined("YOUR JOURNEY", 15, Color("#FFF7DE"), Color("#4A2A10"), true, HORIZONTAL_ALIGNMENT_LEFT))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(spacer)
	head.add_child(_icon(UI + "icon_star.png", 17))
	head.add_child(_outlined("%d / 5" % done, 15, Color("#FFD76A"), Color("#4A2A10"), true, HORIZONTAL_ALIGNMENT_RIGHT))
	head.add_child(_outlined("OPEN PROGRESS ›", 11, Color("#FFE6AE"), Color("#4A2A10"), true, HORIZONTAL_ALIGNMENT_RIGHT))

	var steps := [
		{"id": "simile", "short": "SIM"},
		{"id": "metaphor", "short": "MET"},
		{"id": "personification", "short": "PER"},
		{"id": "mastery", "short": "MAS"},
		{"id": "home", "short": "HOME"},
	]
	var nodes := HBoxContainer.new()
	nodes.alignment = BoxContainer.ALIGNMENT_CENTER
	nodes.add_theme_constant_override("separation", 8)
	nodes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(nodes)
	var next_id := Progress.next_region()
	for i in range(steps.size()):
		var s: Dictionary = steps[i]
		var sid := String(s.get("id", ""))
		var open := _is_landmark_open(sid)
		var finished := Progress.mission_complete(sid) if FIGURES.has(sid) else _is_landmark_open("home")
		var node := VBoxContainer.new()
		node.alignment = BoxContainer.ALIGNMENT_CENTER
		node.add_theme_constant_override("separation", -2)
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nodes.add_child(node)
		var ic := _icon(UI + "pin_" + sid + ".png", 30)
		if not open:
			ic.modulate = Color(0.55, 0.56, 0.60, 0.90)
		elif not finished:
			ic.modulate = Color(1.0, 1.0, 1.0, 1.0)
		node.add_child(ic)
		var short := String(s.get("short", ""))
		var col := Color("#FFD76A") if sid == next_id and open else Color("#FFF7DE")
		node.add_child(_outlined(short, 10, col, Color("#4A2A10"), true))
		if i < steps.size() - 1:
			nodes.add_child(_outlined("›", 14, Color("#FFD76A"), Color("#4A2A10"), true))
	return panel


func _ui_stats(_panel: Control) -> void:
	pass


func _journey_done() -> int:
	var done := 0
	for f in FIGURES:
		if Progress.mission_complete(f):
			done += 1
	if Progress.mission_complete("mastery"):
		done += 1
	return done


func _open_progress() -> void:
	AudioManager.play_click()
	Flow.return_scene = MAP_SCENE
	change_scene("res://scenes/progress/progress.tscn")


# ------------------------------------------------------------------ routing
func _on_marker_pressed(id: String) -> void:
	if not _is_landmark_open(id):
		AudioManager.play_wrong()
		_map_toast(_lock_message(id), UIKit.ORANGE)
		_shake_marker(id)
		return
	AudioManager.play_select()
	await _pulse_success(id)

	if id == "crash":
		if SaveService.crash_story_seen():
			Flow.clear_crash_intro()
			Flow.figure = "simile"
			Flow.set_session(1)
			Flow.return_scene = MAP_SCENE
			change_scene("res://scenes/mission_map/mission_map.tscn")
			return
		_show_crash_story_modal()
		return

	if id == "home":
		Flow.clear_crash_intro()
		Flow.return_scene = MAP_SCENE
		change_scene("res://scenes/finale/finale.tscn")
		return

	Flow.clear_crash_intro()
	Flow.figure = id
	Flow.entry_level = 0
	Flow.return_scene = MAP_SCENE
	if id == "mastery":
		Flow.set_session(10)
		change_scene("res://scenes/mastery/mastery.tscn")
		return
	var sessions: Array = Content.sessions_for_figure(id)
	if not sessions.is_empty():
		Flow.set_session(int(sessions[0].get("number", 1)))
	change_scene("res://scenes/mission_map/mission_map.tscn")


func _show_crash_story_modal() -> void:
	if _crash_modal and is_instance_valid(_crash_modal):
		return
	Flow.begin_crash_intro()
	Flow.return_scene = MAP_SCENE
	var modal_script := load("res://scripts/ui/crash_story_modal.gd")
	if modal_script == null:
		change_scene("res://scenes/story/story.tscn")
		return
	_crash_modal = Control.new()
	_crash_modal.set_script(modal_script)
	_crash_modal.configure(true, true)
	_modal_layer.add_child(_crash_modal)
	if _crash_modal.has_signal("confirmed"):
		_crash_modal.connect("confirmed", Callable(self, "_on_crash_modal_confirmed"))
	if _crash_modal.has_signal("closed"):
		_crash_modal.connect("closed", Callable(self, "_on_crash_modal_closed"))


func _on_crash_modal_closed() -> void:
	if _crash_modal and is_instance_valid(_crash_modal):
		_crash_modal.queue_free()
	_crash_modal = null


func _on_crash_modal_confirmed() -> void:
	if _crash_modal and is_instance_valid(_crash_modal):
		_crash_modal.queue_free()
	_crash_modal = null
	Flow.figure = "simile"
	Flow.set_session(1)
	Flow.entry_level = 0
	Flow.return_scene = MAP_SCENE
	change_scene("res://scenes/mission_map/mission_map.tscn")


func _shake_marker(id: String) -> void:
	if not _markers.has(id):
		return
	var pin: TextureButton = _markers[id]
	var base := pin.position
	var tw := create_tween()
	tw.tween_property(pin, "position:x", base.x + 8, 0.045)
	tw.tween_property(pin, "position:x", base.x - 7, 0.045)
	tw.tween_property(pin, "position:x", base.x + 5, 0.04)
	tw.tween_property(pin, "position:x", base.x, 0.04)


func _pulse_success(id: String) -> void:
	if not _markers.has(id):
		await get_tree().create_timer(0.05).timeout
		return
	var pin: TextureButton = _markers[id]
	var tw := create_tween()
	tw.tween_property(pin, "scale", Vector2(1.14, 1.14), 0.11).set_trans(Tween.TRANS_BACK)
	tw.tween_property(pin, "scale", Vector2.ONE, 0.09)
	await tw.finished


func _map_toast(text: String, accent: Color = UIKit.GOLD, seconds: float = 2.4) -> void:
	if _ui == null:
		return
	var old := _ui.get_node_or_null("Toast")
	if old:
		# Detach immediately so the replacement keeps the "Toast" name instead of
		# being auto-renamed to "@Toast@2" while the old node is pending deletion.
		_ui.remove_child(old)
		old.queue_free()
	var toast := PanelContainer.new()
	toast.name = "Toast"
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.14, 0.24, 0.96)
	st.border_color = accent
	st.set_border_width_all(3)
	st.set_corner_radius_all(999)
	st.content_margin_left = 22
	st.content_margin_right = 22
	st.content_margin_top = 9
	st.content_margin_bottom = 11
	st.anti_aliasing = true
	st.shadow_color = Color(0.02, 0.06, 0.12, 0.38)
	st.shadow_size = 14
	st.shadow_offset = Vector2(0, 5)
	toast.add_theme_stylebox_override("panel", st)
	toast.anchor_left = 0.5
	toast.anchor_right = 0.5
	toast.anchor_top = 0.0
	toast.anchor_bottom = 0.0
	toast.offset_left = -330
	toast.offset_right = 330
	toast.offset_top = 118
	toast.offset_bottom = 178
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := UIKit.wrap_label(text, 18, Color("#F2F7FF"), HORIZONTAL_ALIGNMENT_CENTER)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.add_child(label)
	_ui.add_child(toast)
	toast.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(toast, "modulate:a", 1.0, 0.18)
	tw.tween_interval(seconds)
	tw.tween_property(toast, "modulate:a", 0.0, 0.30)
	tw.tween_callback(toast.queue_free)
