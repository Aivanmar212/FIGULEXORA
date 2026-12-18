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
	"crash": Vector2(0.297, 0.398),
	"simile": Vector2(0.452, 0.372),
	"metaphor": Vector2(0.632, 0.352),
	"personification": Vector2(0.762, 0.552),
	"mastery": Vector2(0.788, 0.362),
	"home": Vector2(0.895, 0.690),
}
const MARKER_LABELS := {
	"crash": ["CRASH SITE", "BEGIN HERE"],
	"simile": ["JUNGLE MISSION", "SIMILE"],
	"metaphor": ["RIVER HOME", "METAPHOR"],
	"personification": ["REPAIR MISSION", "PERSONIFICATION & MASTERY"],
	"mastery": ["MASTERY", "CHALLENGE"],
	"home": ["HOME", "(SUBSCRIBE)"],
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


func _plain(text: String, size: int, fill: Color,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := UIKit.make_display(text, size, fill, align)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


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
	st.set_border_width_all(20)
	st.set_corner_radius_all(30)
	st.anti_aliasing = true
	st.shadow_color = Color(0.15, 0.08, 0.02, 0.18)
	st.shadow_size = 12
	frame.add_theme_stylebox_override("panel", st)
	add_child(frame)

	var inner := Panel.new()
	inner.name = "FrameInnerLine"
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 29
	inner.offset_top = 29
	inner.offset_right = -29
	inner.offset_bottom = -29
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
	var logo := TextureRect.new()
	logo.name = "LogoSign"
	logo.texture = load(UI + "logo_plaque.png") as Texture2D
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.anchor_left = 0.028
	logo.anchor_right = 0.345
	logo.anchor_top = 0.035
	logo.anchor_bottom = 0.225
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(logo)


func _build_welcome() -> void:
	var welcome := _tex_panel(UI + "parchment.png", 44, 36, 44, 36, 24, 10, 24, 10)
	welcome.name = "WelcomeParchment"
	welcome.anchor_left = 0.478
	welcome.anchor_right = 0.790
	welcome.anchor_top = 0.058
	welcome.anchor_bottom = 0.242
	welcome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(welcome)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	welcome.add_child(box)
	box.add_child(_outlined("Welcome,", 34, Color("#5A3A1A"), Color("#FFF9E8"), true))
	box.add_child(_outlined("Explorer!", 34, Color("#5A3A1A"), Color("#FFF9E8"), true))
	var body := UIKit.wrap_label("Are you ready to start your Language Adventure and find your way home?",
		16, Color("#6B4522"), HORIZONTAL_ALIGNMENT_CENTER)
	body.custom_minimum_size = Vector2(340, 56)
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(body)


func _build_top_actions() -> void:
	var m := safe_margins()

	var gear := Button.new()
	gear.name = "SettingsButton"
	gear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gear.offset_right = -m["right"] - 22
	gear.offset_left = gear.offset_right - 104
	gear.offset_top = m["top"] + 16
	gear.offset_bottom = gear.offset_top + 104
	gear.text = ""
	gear.focus_mode = Control.FOCUS_NONE
	gear.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st in ["normal", "hover", "pressed", "focus"]:
		gear.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	gear.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = MAP_SCENE
		change_scene("res://scenes/settings/settings.tscn")
	)
	UIKit.add_press_animation(gear)
	_ui.add_child(gear)
	var gi := _icon(UI + "gear_blue.png", 104)
	gi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gear.add_child(gi)

	var home := Button.new()
	home.name = "HomeButton"
	home.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	home.offset_right = gear.offset_left - 14
	home.offset_left = home.offset_right - 62
	home.offset_top = gear.offset_top + 22
	home.offset_bottom = home.offset_top + 62
	home.text = ""
	home.focus_mode = Control.FOCUS_NONE
	home.tooltip_text = "Home"
	home.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var hn := _flat(Color("#FDF1D4"), Color("#7A4A20"), 4, 31, 6)
	home.add_theme_stylebox_override("normal", hn)
	home.add_theme_stylebox_override("hover", _flat(Color("#FFF9E6"), Color("#7A4A20"), 4, 31, 8))
	home.add_theme_stylebox_override("pressed", _flat(Color("#E8D5AE"), Color("#7A4A20"), 4, 31, 2))
	home.add_theme_stylebox_override("focus", hn)
	home.pressed.connect(func():
		AudioManager.play_close()
		Flow.clear_crash_intro()
		change_scene("res://scenes/home/home.tscn")
	)
	_ui.add_child(home)
	var hi := _icon(UI + "pin_home.png", 46)
	hi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hi.offset_left = 8
	hi.offset_top = 8
	hi.offset_right = -8
	hi.offset_bottom = -8
	home.add_child(hi)

	var points := _tex_panel(UI + "parchment.png", 40, 28, 40, 28, 12, 2, 12, 2)
	points.name = "PointsChip"
	points.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	points.offset_right = gear.offset_right - 8
	points.offset_left = points.offset_right - 128
	points.offset_top = gear.offset_bottom + 4
	points.offset_bottom = points.offset_top + 40
	points.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(points)
	var prow := HBoxContainer.new()
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	prow.add_theme_constant_override("separation", 5)
	prow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	points.add_child(prow)
	prow.add_child(_icon(UI + "icon_star.png", 20))
	prow.add_child(_outlined(str(SaveService.active_points()), 16, Color("#5A3A1A"), Color("#FFF7DE"), true))


# ------------------------------------------------------------------ explorer host
func _build_explorer() -> void:
	var hero := TextureRect.new()
	hero.name = "GuideCharacter"
	hero.texture = load(UI + "explorer_host.png") as Texture2D
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero.anchor_left = 0.006
	hero.anchor_right = 0.205
	hero.anchor_top = 0.235
	hero.anchor_bottom = 0.885
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(hero)
	UIKit.add_float(hero, 0.006, 3.4)

	var sign := TextureRect.new()
	sign.name = "GuideSign"
	sign.texture = load(UI + "sign_small_steps.png") as Texture2D
	sign.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sign.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sign.anchor_left = 0.012
	sign.anchor_right = 0.178
	sign.anchor_top = 0.648
	sign.anchor_bottom = 0.845
	sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(sign)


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

	# painted label plate, hung under the badge like the reference
	var wide := id == "personification"
	var plate := _tex_panel(UI + "label_plate_wood.png", 34, 26, 34, 26, 14, 4, 14, 4)
	plate.name = "Label_" + id
	plate.offset_left = -122 if wide else -102
	plate.offset_top = 52
	plate.offset_right = 122 if wide else 102
	plate.offset_bottom = 112
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(plate)
	var text_box := VBoxContainer.new()
	text_box.alignment = BoxContainer.ALIGNMENT_CENTER
	text_box.add_theme_constant_override("separation", -4)
	text_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(text_box)
	var labels: Array = MARKER_LABELS.get(id, [id.to_upper(), ""])
	var main_size := 15 if String(labels[0]).length() <= 13 else 13
	text_box.add_child(_outlined(String(labels[0]), main_size, Color("#FFF4D6"), Color("#35200E"), true))
	if String(labels[1]) != "":
		var sub_size := 11 if String(labels[1]).length() <= 22 else 9
		text_box.add_child(_outlined(String(labels[1]), sub_size, Color("#FFD79A"), Color("#35200E"), true))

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

	# progress / lock status, tucked under the plate
	var status := _outlined(_landmark_status(id), 12,
		Color("#FFF6D8") if unlocked else Color("#F1E5CA"), Color("#3E2712"), true)
	status.name = "Status_" + id
	status.offset_left = -110
	status.offset_top = 112
	status.offset_right = 110
	status.offset_bottom = 134
	# Progress is conveyed by the lock / check badge and the journey bar, as in
	# the reference, so the status text stays in the tree but out of the art.
	status.visible = false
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
	var bar := _tex_panel(UI + "wood_bar.png", 60, 28, 60, 28, 18, 6, 18, 6)
	bar.name = "BottomBar"
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = m["left"] + 16
	bar.offset_right = -m["right"] - 16
	# Height tracks the screen so the plank keeps the same visual weight on tall
	# phones and on 16:9 desktop windows, and never rides up over the Home pin.
	bar.anchor_top = 0.795
	bar.offset_top = 0
	bar.offset_bottom = -m["bottom"] - 18
	_ui.add_child(bar)

	var row := HBoxContainer.new()
	row.name = "BottomRow"
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.add_theme_constant_override("separation", 16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(row)

	var bag := _make_nav_button("BagButton", "icon_bag.svg", "EXPLORER BAG", "Collect your items!")
	bag.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = MAP_SCENE
		change_scene("res://scenes/bag/bag.tscn")
	)
	row.add_child(bag)

	var badges := _make_nav_button("BadgesButton", "icon_badge.svg", "MY BADGES", "Show your achievements!")
	badges.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = MAP_SCENE
		change_scene("res://scenes/badges/badges.tscn")
	)
	row.add_child(badges)

	var how := _make_nav_button("HowToPlayButton", "icon_howto.svg", "HOW TO PLAY", "Learn the basics!")
	how.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = MAP_SCENE
		change_scene("res://scenes/how_to/how_to.tscn")
	)
	row.add_child(how)

	row.add_child(_make_journey_panel())


func _make_nav_button(node_name: String, icon_file: String, text: String, blurb: String) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = ""
	b.custom_minimum_size = Vector2(0, 118)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_stretch_ratio = 1.0
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var n := _flat(Color("#8F5327"), Color("#5A3115"), 3, 14, 6)
	var h := _flat(Color("#A96833"), Color("#5A3115"), 3, 14, 9)
	var p := _flat(Color("#71401C"), Color("#5A3115"), 3, 14, 2)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", h)
	UIKit.add_press_animation(b)

	var margin := MarginContainer.new()
	_set_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	b.add_child(margin)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)

	var disc := PanelContainer.new()
	disc.custom_minimum_size = Vector2(58, 58)
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ds := _flat(Color("#FDF1D4"), Color("#6B3E1C"), 3, 20, 3)
	ds.content_margin_left = 7
	ds.content_margin_right = 7
	ds.content_margin_top = 7
	ds.content_margin_bottom = 7
	disc.add_theme_stylebox_override("panel", ds)
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(disc)
	var ic := _icon("res://assets/art/ui/" + icon_file, 44)
	disc.add_child(ic)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", -1)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	col.add_child(_outlined(text, 16, Color("#FFF7DE"), Color("#4A2A10"), true, HORIZONTAL_ALIGNMENT_LEFT))
	col.add_child(_outlined(blurb, 13, Color("#FFF3D6"), Color("#4A2A10"), false, HORIZONTAL_ALIGNMENT_LEFT))
	return b


func _make_journey_panel() -> PanelContainer:
	var panel := _tex_panel(UI + "journey_panel.png", 44, 12, 44, 12, 16, 4, 16, 4)
	panel.name = "JourneyTracker"
	panel.custom_minimum_size = Vector2(0, 128)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.size_flags_stretch_ratio = 2.55

	var btn := Button.new()
	btn.name = "JourneyButton"
	btn.text = ""
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_stylebox_override("hover", _flat(Color(1, 1, 1, 0.05), Color(0, 0, 0, 0), 0, 16))
	btn.add_theme_stylebox_override("pressed", _flat(Color(0, 0, 0, 0.07), Color(0, 0, 0, 0), 0, 16))
	btn.pressed.connect(_open_progress)
	panel.add_child(btn)
	btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	_set_full_rect(margin)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 9)
	margin.add_theme_constant_override("margin_bottom", 7)
	btn.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vb)

	var done := _journey_done()
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 6)
	vb.add_child(head)
	head.add_child(_outlined("YOUR JOURNEY", 17, Color("#5A3A1A"), Color("#FFF7DE"), true, HORIZONTAL_ALIGNMENT_LEFT))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(spacer)


	var steps := [
		{"id": "simile", "short": "SIMILE"},
		{"id": "metaphor", "short": "METAPHOR"},
		{"id": "personification", "short": "PERSONIFICATION"},
		{"id": "mastery", "short": "MASTERY"},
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

		var wrap := Control.new()
		wrap.custom_minimum_size = Vector2(36, 36)
		wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.add_child(wrap)
		var ic := _icon(UI + "pin_" + sid + ".png", 36)
		ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if not open:
			ic.modulate = Color(0.58, 0.58, 0.62, 0.85)
		wrap.add_child(ic)
		if finished:
			var chk := _icon(UI + "icon_check.png", 17)
			chk.offset_left = 27
			chk.offset_top = -2
			chk.offset_right = 44
			chk.offset_bottom = 15
			wrap.add_child(chk)

		var col := Color("#8A4A18") if sid == next_id and open else Color("#4A3018")
		node.add_child(_plain(String(s.get("short", "")), 11, col))
		if i < steps.size() - 1:
			var slot := Control.new()
			slot.custom_minimum_size = Vector2(18, 40)
			slot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			nodes.add_child(slot)
			var arrow := _icon(UI + "arrow_next.png", 17)
			arrow.offset_left = 0
			arrow.offset_top = 11
			arrow.offset_right = 17
			arrow.offset_bottom = 28
			slot.add_child(arrow)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 3)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(gap)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(foot)

	var track := StyleBoxFlat.new()
	track.bg_color = Color("#EADCB8")
	track.border_color = Color("#A8814A")
	track.set_border_width_all(1)
	track.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#2F8ACB")
	fill.set_corner_radius_all(6)
	var bar := ProgressBar.new()
	bar.name = "JourneyBar"
	bar.max_value = 5
	bar.value = done
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 11)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background", track)
	bar.add_theme_stylebox_override("fill", fill)
	foot.add_child(bar)

	var count := _plain("%d / 5 Challenges Completed" % done, 11,
		Color("#6B4522"), HORIZONTAL_ALIGNMENT_RIGHT)
	count.custom_minimum_size = Vector2(180, 0)
	foot.add_child(count)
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
