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
	"crash": Vector2(0.282, 0.372),
	"simile": Vector2(0.435, 0.340),
	"metaphor": Vector2(0.618, 0.318),
	"personification": Vector2(0.785, 0.495),
	"mastery": Vector2(0.800, 0.338),
	"home": Vector2(0.900, 0.660),
}
const MARKER_LABELS := {
	"crash": ["Crash Site", ""],
	"simile": ["Jungle Mission", "SIMILE"],
	"metaphor": ["River Home", "METAPHOR"],
	"personification": ["Repair Mission", "PERSONIFICATION & MASTERY"],
	"mastery": ["MASTERY", ""],
	"home": ["HOME", ""],
}
const MARKER_ORDER := ["crash", "simile", "metaphor", "personification", "mastery", "home"]

var _ui: CanvasLayer
var _markers: Dictionary = {}
var _holders: Dictionary = {}


func _ready() -> void:
	super()
	Flow.clear_crash_intro()
	if not SaveService.intro_seen():
		change_scene.call_deferred("res://scenes/lessons/lessons.tscn")
		return
	add_backdrop(BG)
	# Stretch the painted map to the full rect (instead of aspect-cover crop)
	# so fractional marker anchors stay aligned with the painted landmarks at
	# every landscape aspect (16:9, 18:9, 19.5:9 phones).
	var bg_rect := get_child(0) as TextureRect
	if bg_rect != null:
		bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_build_frame()
	_ui = CanvasLayer.new()
	_ui.name = "MapUILayer"
	_ui.layer = 10
	add_child(_ui)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_build_logo()
	_build_profile_panel()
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
	st.border_color = Color(0.89, 0.73, 0.42, 0.55)
	st.set_border_width_all(3)
	st.set_corner_radius_all(30)
	st.anti_aliasing = true
	st.shadow_color = Color(0.01, 0.04, 0.07, 0.35)
	st.shadow_size = 14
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
	st2.border_color = Color(0.89, 0.73, 0.42, 0.20)
	st2.set_border_width_all(1)
	st2.set_corner_radius_all(19)
	st2.anti_aliasing = true
	inner.add_theme_stylebox_override("panel", st2)
	add_child(inner)


# ------------------------------------------------------------------ top HUD
func _build_logo() -> void:
	# Wooden FIGULEXORA plaque (reference top-left sign, leaves + compass O).
	var logo := TextureRect.new()
	logo.name = "LogoSign"
	logo.texture = load(UI + "logo_plaque.png") as Texture2D
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.anchor_left = 0.214
	logo.anchor_right = 0.447
	logo.anchor_top = 0.008
	logo.anchor_bottom = 0.140
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(logo)


## Explorer profile panel (top-left): selected survivor portrait + player
## name/title on a wooden sign. Display only; no save writes.
func _build_profile_panel() -> void:
	var panel := PanelContainer.new()
	panel.name = "ProfilePanel"
	panel.anchor_left = 0.012
	panel.anchor_right = 0.208
	panel.anchor_top = 0.012
	panel.anchor_bottom = 0.155
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _tex_style(UI + "wood_sign.png", 22, 18, 22, 18, 16, 12, 16, 12))
	_ui.add_child(panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)

	var avatar := TextureRect.new()
	avatar.name = "ProfileAvatar"
	var art := PlayerCharacter.portrait()
	if ResourceLoader.exists(art):
		avatar.texture = load(art) as Texture2D
	avatar.custom_minimum_size = Vector2(72, 72)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(avatar)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	var pname := SaveService.active_player_name()
	if pname.strip_edges() == "":
		pname = "Explorer"
	col.add_child(_plain(pname.substr(0, 16), 21, Color("#FFF6E0"), HORIZONTAL_ALIGNMENT_LEFT))
	col.add_child(_plain(PlayerCharacter.title(), 14, Color("#F3E2B8"), HORIZONTAL_ALIGNMENT_LEFT))
	if SaveService.is_testing_unlock_active():
		var chip_text := "PRESENTATION MODE — ALL UNLOCKED" if OS.has_feature("presentation_build") else "TEST MODE — ALL UNLOCKED"
		col.add_child(_plain(chip_text, 14, Color("#FFD34D"), HORIZONTAL_ALIGNMENT_LEFT))
		# Testing-only inspection shortcuts (unlocked state skips these flows):
		# revisit the Mini Lesson intro and the Crash Site story on demand.
		var qa_row := HBoxContainer.new()
		qa_row.add_theme_constant_override("separation", 8)
		col.add_child(qa_row)
		var lesson_btn := UIKit.make_button("LESSONS", "orange", 15)
		lesson_btn.name = "QaMiniLessonButton"
		lesson_btn.custom_minimum_size = Vector2(0, 44)
		lesson_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lesson_btn.pressed.connect(func(): change_scene("res://scenes/lessons/lessons.tscn"))
		qa_row.add_child(lesson_btn)
		var crash_btn := UIKit.make_button("CRASH STORY", "light", 15)
		crash_btn.name = "QaCrashStoryButton"
		crash_btn.custom_minimum_size = Vector2(0, 44)
		crash_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		crash_btn.pressed.connect(func():
			Flow.story_intro_id = "plane_crash"
			Flow.story_next_scene = "res://scenes/mission_map/mission_map.tscn"
			Flow.from_crash_site = true
			change_scene("res://scenes/story/story_intro.tscn"))
		qa_row.add_child(crash_btn)


func _build_welcome() -> void:
	# Parchment welcome sign (reference top-centre), player name preserved.
	var welcome := PanelContainer.new()
	welcome.name = "WelcomeParchment"
	welcome.anchor_left = 0.475
	welcome.anchor_right = 0.798
	welcome.anchor_top = 0.015
	welcome.anchor_bottom = 0.205
	welcome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	welcome.add_theme_stylebox_override("panel", _tex_style(UI + "parchment.png", 26, 22, 26, 22, 44, 30, 44, 30))
	_ui.add_child(welcome)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	welcome.add_child(box)
	var name := SaveService.active_player_name()
	if name.strip_edges() == "":
		name = "Explorer"
	box.add_child(UIKit.make_display("Welcome, %s!" % name.substr(0, 14), 28, Color("#274B73"), HORIZONTAL_ALIGNMENT_CENTER))
	var body := UIKit.wrap_label("Are you ready to start your Language Adventure and find your way home?",
		18, Color("#33506E"), HORIZONTAL_ALIGNMENT_CENTER)
	body.custom_minimum_size = Vector2(420, 0)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(body)

	var compass := TextureRect.new()
	compass.name = "WelcomeCompass"
	compass.texture = load(UI + "icon_compass.png") as Texture2D
	compass.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	compass.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	compass.anchor_left = 0.750
	compass.anchor_right = 0.784
	compass.anchor_top = 0.148
	compass.anchor_bottom = 0.190
	compass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(compass)


func _build_top_actions() -> void:
	var m := safe_margins()

	var gear := Button.new()
	gear.name = "SettingsButton"
	gear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gear.offset_right = -m["right"] - 22
	gear.offset_left = gear.offset_right - 112
	gear.offset_top = m["top"] + 16
	gear.offset_bottom = gear.offset_top + 112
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
	# Blue compass/leaf medallion (reference top-right gear) + gear glyph.
	var gi := TextureRect.new()
	gi.texture = load(UI + "gear_blue.png") as Texture2D
	gi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear.add_child(gi)
	var gg := _icon(UI + "icon_gear.png", 52)
	gg.set_anchors_preset(Control.PRESET_CENTER)
	gg.offset_left = -26
	gg.offset_top = -26
	gg.offset_right = 26
	gg.offset_bottom = 26
	gg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear.add_child(gg)

	var home := Button.new()
	home.name = "HomeButton"
	home.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	home.offset_right = gear.offset_left - 14
	home.offset_left = home.offset_right - 84
	home.offset_top = gear.offset_top + 14
	home.offset_bottom = home.offset_top + 84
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

	var points := PanelContainer.new()
	var pst := _flat(Color("#FDF1D4"), Color("#7A4A20"), 2, 16, 3)
	pst.content_margin_left = 14
	pst.content_margin_right = 16
	pst.content_margin_top = 3
	pst.content_margin_bottom = 3
	points.add_theme_stylebox_override("panel", pst)
	points.name = "PointsChip"
	points.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	points.offset_right = gear.offset_right - 8
	points.offset_left = points.offset_right - 128
	points.offset_top = gear.offset_bottom + 6
	points.offset_bottom = points.offset_top + 48
	points.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(points)
	var prow := HBoxContainer.new()
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	prow.add_theme_constant_override("separation", 5)
	prow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	points.add_child(prow)
	prow.add_child(_icon(UI + "icon_star.png", 20))
	prow.add_child(_plain(str(SaveService.active_points()), 19, Color("#5A3A14")))


# Explorer + "Small Steps... Big Dreams!" sign at the left of the map
# (reference placement). The shared illustrated host shows the player's
# selected survivor, idling with a breath bob and a blink.
func _build_explorer() -> void:
	var sign := TextureRect.new()
	sign.name = "SmallStepsSign"
	sign.texture = load(UI + "sign_small_steps.png") as Texture2D
	sign.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sign.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sign.anchor_left = 0.018
	sign.anchor_right = 0.182
	sign.anchor_top = 0.585
	sign.anchor_bottom = 0.770
	sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(sign)

	var host := load("res://scripts/characters/illustrated_host.gd").new() as Control
	host.name = "GuideCharacter"
	host.visible = true
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.anchor_left = 0.018
	host.anchor_right = 0.208
	host.anchor_top = 0.258
	host.anchor_bottom = 0.628
	host.offset_left = 0
	host.offset_right = 0
	host.offset_top = 0
	host.offset_bottom = 0
	host.set_character(PlayerCharacter.id())
	_ui.add_child(host)

func _guide_intro() -> void:
	pass


# ------------------------------------------------------------------ markers
func _build_markers() -> void:
	var stage := Control.new()
	stage.name = "MarkerStage"
	_set_full_rect(stage)
	_ui.add_child(stage)
	_build_route_trail(stage)
	for id in MARKER_ORDER:
		_add_landmark(stage, id)


## Glowing golden dotted trail along the painted route, drawn under the
## pins/labels: Crash Site -> Jungle Mission -> River Home -> Mastery shrine
## -> Repair Mission truck -> Home house. One continuous path; the playable
## progression Repair Mission -> Mastery -> Home runs along its final leg.
func _build_route_trail(stage: Control) -> void:
	var trail := Control.new()
	trail.name = "RouteTrail"
	_set_full_rect(trail)
	stage.add_child(trail)
	var waypoints := [
		Vector2(0.258, 0.448), Vector2(0.325, 0.458), Vector2(0.398, 0.448),
		Vector2(0.460, 0.458), Vector2(0.525, 0.462), Vector2(0.605, 0.452),
		Vector2(0.663, 0.410), Vector2(0.725, 0.373), Vector2(0.782, 0.360),
		Vector2(0.811, 0.425), Vector2(0.807, 0.465), Vector2(0.804, 0.505),
		Vector2(0.808, 0.545), Vector2(0.828, 0.590), Vector2(0.858, 0.642),
		Vector2(0.888, 0.688), Vector2(0.910, 0.715),
	]
	var halo_style := _flat(Color(1.0, 0.83, 0.30, 0.28), Color(0, 0, 0, 0), 0, 999, 0)
	var dot_style := _flat(Color("#FFD34D"), Color("#B47A12"), 1, 999, 1)
	for i in range(waypoints.size() - 1):
		var a: Vector2 = waypoints[i]
		var b: Vector2 = waypoints[i + 1]
		var steps := maxi(1, int(a.distance_to(b) / 0.016))
		for s in range(steps + 1):
			if i > 0 and s == 0:
				continue
			var p := a.lerp(b, float(s) / float(steps))
			var halo := Panel.new()
			halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			halo.add_theme_stylebox_override("panel", halo_style)
			place_at(halo, p.x, p.y, 22, 22)
			trail.add_child(halo)
			var dot := Panel.new()
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.add_theme_stylebox_override("panel", dot_style)
			place_at(dot, p.x, p.y, 12, 12)
			trail.add_child(dot)
	# Gentle glow pulse so the route reads as alive, not painted on.
	var tw := trail.create_tween().set_loops()
	tw.tween_property(trail, "modulate:a", 0.82, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(trail, "modulate:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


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

	# Cream wooden place sign hung under the marker (reference sign plates).
	var wide := id == "personification"
	var plate := PanelContainer.new()
	plate.name = "Label_" + id
	# Mastery/Repair signs sit beside the painted trail (not on it) so the
	# Mastery -> Repair -> Home route stays visually continuous.
	var plate_dx := 0
	if id == "mastery":
		plate_dx = 150
	elif id == "personification":
		plate_dx = -140
	plate.offset_left = (-158 if wide else -126) + plate_dx
	plate.offset_top = 54
	plate.offset_right = (158 if wide else 126) + plate_dx
	plate.offset_bottom = 122
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_theme_stylebox_override("panel", _tex_style(UI + "label_plate.png", 20, 16, 20, 16, 30, 10, 30, 10))
	holder.add_child(plate)
	var text_box := VBoxContainer.new()
	text_box.alignment = BoxContainer.ALIGNMENT_CENTER
	text_box.add_theme_constant_override("separation", -3)
	text_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(text_box)
	var labels: Array = MARKER_LABELS.get(id, [id.to_upper(), ""])
	var main_size := 23 if String(labels[0]).length() <= 13 else 20
	text_box.add_child(_plain(String(labels[0]), main_size, Color("#4A2C0E"), HORIZONTAL_ALIGNMENT_CENTER))
	if String(labels[1]) != "":
		var sub_size := 15 if String(labels[1]).length() <= 22 else 13
		text_box.add_child(_plain(String(labels[1]), sub_size, Color("#7A4A20"), HORIZONTAL_ALIGNMENT_CENTER))

	# Raised stone platform under the pin (shadow + stone disc + highlight).
	var plat_shadow := Panel.new()
	plat_shadow.name = "PlatformShadow"
	plat_shadow.offset_left = -60
	plat_shadow.offset_top = 34
	plat_shadow.offset_right = 60
	plat_shadow.offset_bottom = 62
	plat_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plat_shadow.add_theme_stylebox_override("panel", _flat(Color(0, 0, 0, 0.28), Color(0, 0, 0, 0), 0, 999, 0))
	holder.add_child(plat_shadow)
	var plat := Panel.new()
	plat.name = "StonePlatform"
	plat.offset_left = -66
	plat.offset_top = -38
	plat.offset_right = 66
	plat.offset_bottom = 58
	plat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plat.add_theme_stylebox_override("panel", _flat(Color("#AEB9C0"), Color("#5D6B74"), 4, 999, 3))
	holder.add_child(plat)
	var plat_top := Panel.new()
	plat_top.offset_left = -52
	plat_top.offset_top = -48
	plat_top.offset_right = 52
	plat_top.offset_bottom = 30
	plat_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plat_top.add_theme_stylebox_override("panel", _flat(Color("#C7D1D7"), Color(0, 0, 0, 0), 0, 999, 0))
	holder.add_child(plat_top)

	# pin (Mastery uses the trophy disc; Repair keeps its tools/wrench pin)
	var pin := TextureButton.new()
	pin.name = _marker_node_name(id)
	var pin_path := "res://assets/art/ui2d/disc_trophy.png" if id == "mastery" else UI + "pin_" + id + ".png"
	pin.texture_normal = load(pin_path) as Texture2D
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

	# Red "!" alert badge on the Crash Site pin (reference marker).
	if id == "crash":
		var badge := Panel.new()
		badge.name = "CrashBadge"
		badge.offset_left = -74
		badge.offset_top = -62
		badge.offset_right = -38
		badge.offset_bottom = -26
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", _flat(Color("#E23B3B"), Color("#FFFFFF"), 3, 999, 2))
		holder.add_child(badge)
		var bl := _plain("!", 24, Color("#FFFFFF"), HORIZONTAL_ALIGNMENT_CENTER)
		bl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(bl)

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
	if SaveService.is_testing_unlock_active():
		return true
	if id == "crash":
		return true
	if id == "simile":
		# The Crash Site is the gate: Jungle Mission opens only after the
		# CHAPTER 1 story + SIMILE lesson are completed — OR the player has
		# already passed through real simile gameplay (legacy earned access,
		# kept so returning players lose nothing they already earned).
		return SaveService.intro_seen() and (SaveService.crash_site_seen() or Progress.cleared("simile") > 0)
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
	if id == "simile":
		return "Finish the story in Chapter 1 — the Crash Site — to unlock the Jungle Mission."
	if FIGURES.has(id):
		return Progress.prereq_text(id)
	if id == "home":
		return "Complete Mastery first!"
	return "Locked."


# ------------------------------------------------------------------ bottom navigation
func _build_bottom_bar() -> void:
	var m := safe_margins()
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", _tex_style(UI + "wood_plank.png", 30, 26, 30, 26, 30, 18, 30, 16))
	bar.name = "BottomBar"
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = m["left"] + 16
	bar.offset_right = -m["right"] - 16
	# Wooden plank navigation bar (reference bottom bar). Height tracks the
	# screen so it keeps the same visual weight on tall phones and on 16:9
	# desktop windows, and never rides up over the Home pin.
	bar.anchor_top = 0.762
	bar.offset_top = 0
	bar.offset_bottom = -m["bottom"] - 16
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
	b.custom_minimum_size = Vector2(0, 150)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_stretch_ratio = 1.0
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var n := StyleBoxEmpty.new()
	var h := _flat(Color(1, 1, 1, 0.10), Color(0, 0, 0, 0), 0, 16, 4)
	var p := _flat(Color(0, 0, 0, 0.14), Color(0, 0, 0, 0), 0, 16, 1)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", n)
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
	disc.custom_minimum_size = Vector2(68, 68)
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ds := _flat(Color("#F6EEDC"), Color(0.89, 0.73, 0.42, 0.9), 2, 20, 3)
	ds.content_margin_left = 7
	ds.content_margin_right = 7
	ds.content_margin_top = 7
	ds.content_margin_bottom = 7
	disc.add_theme_stylebox_override("panel", ds)
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(disc)
	var ic := _icon("res://assets/art/ui/" + icon_file, 54)
	disc.add_child(ic)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", -1)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	col.add_child(_plain(text, 21, Color("#FFF6E0"), HORIZONTAL_ALIGNMENT_LEFT))
	col.add_child(_plain(blurb, 16, Color("#F3E2B8"), HORIZONTAL_ALIGNMENT_LEFT))
	return b


func _make_journey_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _tex_style(UI + "journey_panel.png", 36, 26, 36, 26, 30, 10, 30, 8))
	panel.name = "JourneyTracker"
	panel.custom_minimum_size = Vector2(0, 192)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.size_flags_stretch_ratio = 2.25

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
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	btn.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vb)

	var done := _journey_done()
	vb.add_child(_plain("YOUR JOURNEY", 19, Color("#5A3A14"), HORIZONTAL_ALIGNMENT_CENTER))

	var steps := [
		{"id": "simile", "short": "Simile"},
		{"id": "metaphor", "short": "Metaphor"},
		{"id": "personification", "short": "Personification"},
		{"id": "mastery", "short": "Mastery"},
		{"id": "home", "short": "Home"},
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
		node.custom_minimum_size = Vector2(110, 0)
		node.add_theme_constant_override("separation", -2)
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nodes.add_child(node)

		# State circle (reference journey tracker): green check when complete,
		# gold star/check for the current step, tan "?" while locked.
		var circ_bg := Color("#D8C9A8")
		var circ_sym := "?"
		var circ_col := Color("#7A4A20")
		if finished:
			circ_bg = Color("#58B368")
			circ_sym = "✓"
			circ_col = Color("#FFFFFF")
		elif open and sid == next_id:
			circ_bg = Color("#F5B93F")
			circ_sym = "★" if sid in ["mastery", "home"] else "✓"
			circ_col = Color("#7A4A20") if circ_sym == "✓" else Color("#FFFFFF")
		elif open:
			circ_bg = Color("#F5B93F")
			circ_sym = "★" if sid in ["mastery", "home"] else "✓"
			circ_col = Color("#7A4A20") if circ_sym == "✓" else Color("#FFFFFF")
		var wrap := PanelContainer.new()
		wrap.custom_minimum_size = Vector2(42, 42)
		wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrap.add_theme_stylebox_override("panel", _flat(circ_bg, Color("#7A4A20"), 3, 999, 2))
		node.add_child(wrap)
		var sym := _plain(circ_sym, 19, circ_col, HORIZONTAL_ALIGNMENT_CENTER)
		sym.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sym.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrap.add_child(sym)

		var col := Color("#B47A12") if sid == next_id and open else Color("#5A3A14")
		node.add_child(_plain(String(s.get("short", "")), 12, col))
		if i < steps.size() - 1:
			var slot := Control.new()
			slot.custom_minimum_size = Vector2(12, 40)
			slot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			nodes.add_child(slot)
			var arrow := _icon(UI + "arrow_next.png", 17)
			arrow.offset_left = 0
			arrow.offset_top = 11
			arrow.offset_right = 17
			arrow.offset_bottom = 28
			slot.add_child(arrow)

	vb.add_child(_plain("%d / 5 Challenges completed" % done, 18,
		Color("#5A3A14"), HORIZONTAL_ALIGNMENT_CENTER))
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
		Flow.clear_crash_intro()
		Flow.figure = "simile"
		Flow.set_session(1)
		Flow.entry_level = 0
		Flow.return_scene = MAP_SCENE
		if SaveService.crash_site_seen():
			# Completed Crash Site: continue to the Jungle Mission (existing navigation).
			change_scene("res://scenes/mission_map/mission_map.tscn")
			return
		# First time (or legacy save that never finished the Crash Site):
		# the full cinematic story + SIMILE lesson runs first.
		Flow.story_intro_id = "plane_crash"
		Flow.story_next_scene = "res://scenes/mission_map/mission_map.tscn"
		Flow.from_crash_site = true
		change_scene("res://scenes/story/story_intro.tscn")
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
