extends FigulexoraScreen
## World Map — premium 3D diorama background + 2D UI overlays (PDF-aligned narrative).
## Contracts preserved: Marker_simile/metaphor/personification/mastery (TextureButton),
## Marker_home (TextureButton, visible Home landmark), BagButton. 6 narrative landmarks shown.

const FIGURES := ["simile", "metaphor", "personification", "mastery"]
# UI positions (normalized) aligned to 3D landmark layout in isometric view.
const UI_POS := {
	"crash": Vector2(0.15, 0.29),
	"simile": Vector2(0.29, 0.50),
	"metaphor": Vector2(0.45, 0.63),
	"personification": Vector2(0.62, 0.45),
	"mastery": Vector2(0.76, 0.24),
	"home": Vector2(0.92, 0.62),
}
const UI_LABELS := {
	"crash": "CRASH SITE",
	"simile": "SIMILE",
	"metaphor": "METAPHOR",
	"personification": "PERSONIFICATION",
	"mastery": "MASTERY",
	"home": "HOME",
}

var _markers: Dictionary = {}
var _map3d: Node = null
var _ui: CanvasLayer
var _modal_layer: CanvasLayer
var _crash_modal: Control = null
var _guide_stage: Node = null
var _guide_bubble: Control = null

func _ready() -> void:
	super()
	Flow.clear_crash_intro()
	if not SaveService.intro_seen():
		change_scene.call_deferred("res://scenes/lessons/lessons.tscn")
		return
	_build_3d_background()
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
	_build_top_bar()
	_build_guide_character()
	_build_markers()
	_build_journey_tracker()
	_build_bottom_bar()
	_sync_3d_lock_states()

func _build_3d_background() -> void:
	# Dev debug flag: --no-island renders the 2D fallback backdrop instead of the
	# 3D diorama (engine-isolation diagnostics only; never set in production).
	if OS.get_cmdline_user_args().find("--no-island") != -1:
		add_backdrop("res://assets/art/backgrounds/bg_world_map.svg")
		return
	# Premium 3D diorama (imported Quaternius nature via AdventureMap3D) behind UI.
	var vp_wrap := SubViewportContainer.new()
	vp_wrap.name = "World3DViewport"
	vp_wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	vp_wrap.stretch = true
	vp_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vp_wrap)
	var vp := SubViewport.new()
	vp.name = "SubViewport"
	# Entry-level Android: the diorama is a background layer, so 960x540 cuts
	# fill-rate to one quarter of 1920x1080 while the 2D markers and HUD stay at
	# native resolution. The viewport is stretched by its container.
	vp.size = Vector2i(960, 540) if OS.has_feature("mobile") else Vector2i(1920, 1080)
	vp.transparent_bg = false
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	vp.use_taa = false
	# Keep the diorama in its own World3D: without this the stage/character
	# SubViewport and this one share the root world, the character camera
	# renders the island from inside it, and the character turns into a
	# dark, occluded silhouette in a foggy environment (this was the root
	# cause of the dark box with the ruined head on the World Map).
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp_wrap.add_child(vp)
	var map_script := load("res://scripts/world/adventure_map_3d.gd")
	if map_script:
		_map3d = Node3D.new()
		_map3d.name = "AdventureMap3D"
		_map3d.set_script(map_script)
		vp.add_child(_map3d)
	else:
		add_backdrop("res://assets/art/backgrounds/bg_world_map.svg")

func _sync_3d_lock_states() -> void:
	if _map3d == null or not _map3d.has_method("set_landmark_unlocked"):
		return
	_map3d.set_landmark_unlocked("crash", true)
	_map3d.set_landmark_unlocked("simile", Progress.region_unlocked("simile"))
	_map3d.set_landmark_unlocked("metaphor", Progress.region_unlocked("metaphor"))
	_map3d.set_landmark_unlocked("personification", Progress.region_unlocked("personification"))
	_map3d.set_landmark_unlocked("mastery", Progress.region_unlocked("mastery"))
	_map3d.set_landmark_unlocked("home", Progress.region_unlocked("home"))

func _build_top_bar() -> void:
	var m := safe_margins()
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = m.left + 18; bar.offset_right = -m.right - 18
	bar.offset_top = m.top + 12; bar.offset_bottom = m.top + 94
	var st := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.88)
	st.content_margin_left = 12
	st.content_margin_right = 12
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	bar.add_theme_stylebox_override("panel", st)
	_ui.add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_child(row)
	var home_btn := UIKit.make_medallion("⌂", UIKit.NAVY_DEEP, 84.0)
	home_btn.name = "HomeButton"
	home_btn.pressed.connect(func(): AudioManager.play_close(); Flow.clear_crash_intro(); change_scene("res://scenes/home/home.tscn"))
	row.add_child(home_btn)
	row.add_child(UIKit.make_spacer_h())
	var title_box := VBoxContainer.new()
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	title_box.add_theme_constant_override("separation", -2)
	row.add_child(title_box)
	var t := UIKit.make_display("THE GREAT LANGUAGE ADVENTURE", 26, UIKit.WHITE)
	t.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.14, 0.55))
	t.add_theme_constant_override("outline_size", 6)
	title_box.add_child(t)
	title_box.add_child(UIKit.make_label("WORLD MAP", 17, UIKit.YELLOW))
	row.add_child(UIKit.make_spacer_h())
	row.add_child(UIKit.make_stat_chip_dark("%s  ★ %d" % [SaveService.active_player_name().to_upper(), SaveService.active_points()], UIKit.YELLOW, 19))
	var gear := UIKit.make_medallion("⚙", UIKit.NAVY_DEEP, 84.0)
	gear.name = "SettingsButton"
	gear.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = "res://scenes/world_map/world_map.tscn"
		change_scene("res://scenes/settings/settings.tscn"))
	row.add_child(gear)

func _build_guide_character() -> void:
	# Phase 6.2 "hero host": the approved explorer rig presented as an expressive
	# game guide — closer camera framing, welcoming gesture sequence, and a short
	# greeting. Same identity/materials/rig as the intro; isolated World3D stage;
	# never overlaps the dock, journey tracker, or level markers. All IGNORE so
	# map drag/pan passes through.
	var m := safe_margins()
	var hero := UIKit.make_intro_hero(SaveService.survivor(), Vector2(340, 450))
	hero.name = "GuideCharacter"
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero.anchor_left = 0.0; hero.anchor_top = 1.0; hero.anchor_right = 0.0; hero.anchor_bottom = 1.0
	hero.offset_left = m.left + 2
	hero.offset_top = -(m.bottom + 600)
	hero.offset_right = m.left + 342
	hero.offset_bottom = -(m.bottom + 138)   # podium clear of the dock
	_ui.add_child(hero)

	var stage: Node = hero.get_meta("stage", null)
	_guide_stage = stage
	if stage != null and stage.has_method("set_spin"):
		stage.call("set_spin", false)
	if stage != null and stage.has_method("set_guide_framing"):
		stage.call("set_guide_framing")

	# Friendly speech bubble (guide host greeting). Positioned above the
	# character's head, to the right; fades with the intro sequence.
	var bubble := PanelContainer.new()
	bubble.name = "GuideSpeechBubble"
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.anchor_left = 0.0; bubble.anchor_top = 1.0; bubble.anchor_right = 0.0; bubble.anchor_bottom = 1.0
	bubble.offset_left = m.left + 185
	bubble.offset_top = -(m.bottom + 590)
	bubble.offset_right = m.left + 495
	bubble.offset_bottom = -(m.bottom + 510)
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color(1.0, 0.99, 0.96, 0.98)
	bst.border_color = UIKit.NAVY
	bst.set_border_width_all(3)
	bst.set_corner_radius_all(22)
	bst.anti_aliasing = true
	bst.content_margin_left = 14
	bst.content_margin_right = 14
	bst.content_margin_top = 8
	bst.content_margin_bottom = 10
	bst.shadow_color = Color(0.05, 0.12, 0.22, 0.22)
	bst.shadow_size = 10
	bst.shadow_offset = Vector2(0, 4)
	bubble.add_theme_stylebox_override("panel", bst)
	bubble.modulate.a = 0.0
	var bl := Label.new()
	bl.text = "Ready for an adventure,\nExplorer?"
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.autowrap_mode = TextServer.AUTOWRAP_OFF
	bl.add_theme_font_size_override("font_size", 19)
	bl.add_theme_color_override("font_color", UIKit.NAVY)
	UIKit.apply_font(bl, true)
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_child(bl)
	_ui.add_child(bubble)
	_guide_bubble = bubble

	_run_guide_intro.call_deferred()

func _run_guide_intro() -> void:
	# Short, non-disruptive host sequence: settle -> wave greeting -> present
	# the adventure map -> subtle idle. Lightweight (timers only), guarded so
	# navigation/freed nodes never error. Does not alter gameplay or content.
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree() or _guide_stage == null or not is_instance_valid(_guide_stage):
		return
	# 1) Greeting wave
	if _guide_bubble and is_instance_valid(_guide_bubble):
		var tw := create_tween()
		tw.tween_property(_guide_bubble, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE)
	if _guide_stage.has_method("play_state"):
		_guide_stage.call("play_state", "greeting")
	await get_tree().create_timer(2.5).timeout
	if not is_inside_tree() or _guide_stage == null or not is_instance_valid(_guide_stage):
		return
	# 2) Present the adventure map (open-arm gesture + body turn toward map)
	if _guide_stage.has_method("play_state"):
		_guide_stage.call("play_state", "presenting")
	await get_tree().create_timer(3.0).timeout
	if not is_inside_tree():
		return
	# 3) Return to confident subtle idle; fade the bubble
	if _guide_stage and is_instance_valid(_guide_stage) and _guide_stage.has_method("play_state"):
		_guide_stage.call("play_state", "idle")
	if _guide_bubble and is_instance_valid(_guide_bubble):
		var tw2 := create_tween()
		tw2.tween_property(_guide_bubble, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
		tw2.tween_callback(func(): if _guide_bubble and is_instance_valid(_guide_bubble): _guide_bubble.visible = false)

func _build_markers() -> void:
	var stage := Control.new()
	stage.name = "MarkerStage"
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(stage)
	# Narrative 6 landmarks (contracts preserved via Marker_* names)
	_add_landmark(stage, "crash", false, false, true)
	_add_landmark(stage, "simile", Progress.region_unlocked("simile"), Progress.mission_complete("simile"), false)
	_add_landmark(stage, "metaphor", Progress.region_unlocked("metaphor"), Progress.mission_complete("metaphor"), false)
	_add_landmark(stage, "personification", Progress.region_unlocked("personification"), Progress.mission_complete("personification"), false)
	_add_landmark(stage, "mastery", Progress.region_unlocked("mastery"), Progress.mission_complete("mastery"), false)
	_add_landmark(stage, "home", Progress.region_unlocked("home"), Progress.mission_complete("mastery"), false)

func _marker_node_name(id: String) -> String:
	# CONTRACT: tests/flow expect Marker_simile/metaphor/personification/mastery/home
	if id == "crash":
		return "LandmarkCrash"
	return "Marker_" + id

func _add_landmark(stage: Control, id: String, unlocked: bool, complete: bool, always_open: bool) -> void:
	var is_open := unlocked or always_open
	var accent := Content.figure_color(id) if FIGURES.has(id) else (UIKit.GOLD if id == "home" else UIColor("crash"))
	var pos: Vector2 = UI_POS.get(id, Vector2(0.5, 0.5))
	var holder := Control.new()
	holder.name = "Holder_" + id
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place_at(holder, pos.x, pos.y, 300, 300)
	stage.add_child(holder)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(vb)

	# Destination label plate (premium: white + navy rim + deep shadow)
	var tag := PanelContainer.new()
	var tagst := StyleBoxFlat.new()
	tagst.bg_color = Color(1, 1, 1, 0.97) if is_open else Color(0.90, 0.93, 0.98, 0.94)
	tagst.border_color = UIKit.NAVY if is_open else Color("#9AA7BD")
	tagst.set_border_width_all(3); tagst.set_corner_radius_all(999)
	tagst.anti_aliasing = true
	tagst.content_margin_left = 20; tagst.content_margin_right = 20; tagst.content_margin_top = 7; tagst.content_margin_bottom = 7
	tagst.shadow_color = Color(0.03, 0.08, 0.18, 0.28)
	tagst.shadow_size = 14
	tagst.shadow_offset = Vector2(0, 6)
	tag.add_theme_stylebox_override("panel", tagst)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tl := Label.new()
	tl.text = String(UI_LABELS.get(id, id.to_upper())).replace("\n", " · ")
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 17)
	tl.add_theme_color_override("font_color", UIKit.NAVY if is_open else UIKit.MUTED)
	UIKit.apply_font(tl, true)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(tl)
	vb.add_child(tag)

	var btn_wrap := Control.new()
	# Premium touch target: 176px visual inside a 96px+ hit area via TextureButton
	btn_wrap.custom_minimum_size = Vector2(176, 176)
	btn_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(btn_wrap)
	var btn := TextureButton.new()
	btn.name = _marker_node_name(id) # CONTRACT names preserved
	btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.disabled = false
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	var tex := _make_sign_texture(accent, is_open, complete)
	btn.texture_normal = tex; btn.texture_hover = tex; btn.texture_pressed = tex; btn.texture_disabled = tex
	btn.modulate = Color(1,1,1,1) if is_open else Color(0.72, 0.76, 0.84, 1.0)
	btn.pivot_offset = Vector2(82, 82)
	btn.pressed.connect(_on_landmark.bind(id))
	btn.mouse_entered.connect(func():
		if _is_landmark_open(id): var t := create_tween(); t.tween_property(btn, "scale", Vector2(1.1,1.1), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	btn.mouse_exited.connect(func(): var t := create_tween(); t.tween_property(btn, "scale", Vector2.ONE, 0.1))
	btn_wrap.add_child(btn)
	_markers[id] = btn

	if not is_open and not always_open:
		_add_overlay_icon(btn_wrap, "🔒", 34, 0.5, 0.5)
	elif complete and id != "crash":
		_add_overlay_icon(btn_wrap, "✓", 30, 1.0, 0.0, Vector2(-34, 4))

	# Status
	var status := _landmark_status(id)
	if status != "":
		var sl := UIKit.make_label(status.to_upper(), 16, UIKit.NAVY_DEEP if is_open else Color("#3B4A63"), HORIZONTAL_ALIGNMENT_CENTER)
		sl.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.92))
		sl.add_theme_constant_override("outline_size", 5)
		UIKit.apply_font(sl, true)
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(sl)

	# Pulse next unlocked mission
	if FIGURES.has(id) and is_open and not complete and id == Progress.next_region():
		var tw := create_tween().set_loops()
		tw.tween_property(btn, "scale", Vector2(1.06,1.06), 0.55).set_trans(Tween.TRANS_SINE)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_SINE)
	elif id == "home" and is_open and not Progress.mission_complete("mastery"):
		pass

func UIColor(id: String) -> Color:
	if id == "crash": return Color("#E07A3A")
	return UIKit.GOLD

func _add_overlay_icon(parent: Control, text: String, size: int, ax: float, ay: float, off := Vector2.ZERO) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color(0,0,0,0.55))
	l.add_theme_constant_override("outline_size", 4)
	l.anchor_left = ax; l.anchor_top = ay; l.anchor_right = ax; l.anchor_bottom = ay
	l.offset_left = off.x - 16; l.offset_top = off.y - 16; l.offset_right = off.x + 16; l.offset_bottom = off.y + 16
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)

func _is_landmark_open(id: String) -> bool:
	# Strict lock chain (client flow / Progress API)
	if id == "crash":
		return true
	if id == "simile":
		# Unlocked by default after entry flow; keep compatible with Progress/tests.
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
		if not Progress.region_unlocked(id): return "LOCKED"
		if Progress.mission_complete(id): return "DONE ✓"
		return "%d / %d" % [Progress.cleared(id), Progress.total(id)]
	if id == "home":
		if Progress.region_unlocked("home"): return "FINISH"
		return "LOCKED"
	return ""

## Clean circular destination pin with a white halo and soft drop shadow.
func _make_sign_texture(accent: Color, unlocked: bool, complete: bool) -> Texture2D:
	var size := 176
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var center := Vector2(size * 0.5, size * 0.48)
	var base := accent if unlocked else Color("#9AA7BD")
	if complete:
		base = UIKit.JUNGLE
	# Clean circular destination pin with a navy outer rim + gloss (premium).
	# Draw order: soft shadow -> navy rim -> white halo -> glossy face -> top shine.
	var shadow_center := center + Vector2(0, 8)
	for y in range(size):
		for x in range(size):
			var ds := Vector2(x, y).distance_to(shadow_center)
			if ds <= 88.0:
				var a := clampf((88.0 - ds) / 18.0, 0.0, 1.0) * 0.34
				img.set_pixel(x, y, Color(0.03, 0.07, 0.16, a))
	for y in range(size):
		for x in range(size):
			var p := Vector2(x, y)
			var d := p.distance_to(center)
			if d > 80.0:
				continue
			var edge := clampf(80.0 - d, 0.0, 1.0)
			if d >= 72.0:
				# navy outer rim
				var rim := Color(0.10, 0.18, 0.32, edge)
				img.set_pixel(x, y, img.get_pixel(x, y).blend(rim))
			elif d >= 64.0:
				# white halo ring
				var ring := Color(1, 1, 1, edge)
				img.set_pixel(x, y, img.get_pixel(x, y).blend(ring))
			else:
				var t := clampf((float(y) - 20.0) / 130.0, 0.0, 1.0)
				var c := base.lightened(0.16 * (1.0 - t)).darkened(0.10 * t)
				# inner rim + top highlight give the pin depth
				if d >= 56.0:
					c = c.darkened(0.10)
				elif d >= 22.0 and y < center.y - 6.0:
					c = c.lightened(0.12 * (1.0 - (d - 22.0) / 40.0))
				c.a = clampf((64.0 - d) / 3.0, 0.0, 1.0)
				img.set_pixel(x, y, img.get_pixel(x, y).blend(c))
	return ImageTexture.create_from_image(img)

func _build_journey_tracker() -> void:
	var m := safe_margins()
	var wrap := PanelContainer.new()
	wrap.name = "JourneyTracker"
	wrap.anchor_left = 0.5; wrap.anchor_top = 1.0; wrap.anchor_right = 0.5; wrap.anchor_bottom = 1.0
	wrap.offset_left = -470; wrap.offset_right = 470
	wrap.offset_top = -(m.bottom + 226); wrap.offset_bottom = -(m.bottom + 138)
	var st := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.80)
	st.content_margin_left = 18; st.content_margin_right = 18; st.content_margin_top = 8; st.content_margin_bottom = 8
	st.border_color = UIKit.GOLD
	st.border_width_bottom = 6
	wrap.add_theme_stylebox_override("panel", st)
	_ui.add_child(wrap)
	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 4)
	wrap.add_child(vb)
	var head := HBoxContainer.new(); head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 8)
	vb.add_child(head)
	head.add_child(UIKit.make_label("YOUR JOURNEY", 14, Color(1, 1, 1, 0.66)))
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 6)
	vb.add_child(row)
	var steps := [
		{"label":"Simile","icon":"🌿","done": Progress.mission_complete("simile"), "reached": Progress.region_unlocked("simile")},
		{"label":"Metaphor","icon":"🌊","done": Progress.mission_complete("metaphor"), "reached": Progress.region_unlocked("metaphor")},
		{"label":"Personify","icon":"🔧","done": Progress.mission_complete("personification"), "reached": Progress.region_unlocked("personification")},
		{"label":"Mastery","icon":"🏛","done": Progress.mission_complete("mastery"), "reached": Progress.region_unlocked("mastery")},
		{"label":"Home","icon":"🏠","done": Progress.mission_complete("mastery"), "reached": Progress.region_unlocked("home") or Progress.mission_complete("mastery")},
	]
	for i in range(steps.size()):
		var s: Dictionary = steps[i]
		var reached := bool(s.get("reached", false))
		var done := bool(s.get("done", false))
		var chip := PanelContainer.new()
		var cst := StyleBoxFlat.new()
		cst.bg_color = Color(1, 1, 1, 0.18) if reached else Color(1, 1, 1, 0.06)
		cst.border_color = UIKit.JUNGLE if done else (UIKit.YELLOW if reached else Color(1, 1, 1, 0.16))
		cst.set_border_width_all(2 if reached else 1)
		cst.set_corner_radius_all(999)
		cst.content_margin_left = 9; cst.content_margin_right = 9; cst.content_margin_top = 3; cst.content_margin_bottom = 3
		chip.add_theme_stylebox_override("panel", cst)
		chip.modulate = Color(1, 1, 1, 1) if reached else Color(0.7, 0.7, 0.7, 1)
		var hl := HBoxContainer.new(); hl.add_theme_constant_override("separation", 4); chip.add_child(hl)
		hl.add_child(UIKit.make_label(String(s.get("label","")).to_upper(), 13, Color.WHITE if reached else Color(0.8, 0.85, 0.92, 1)))
		row.add_child(chip)
		if i < steps.size()-1:
			var arr := Label.new(); arr.text = "›"; arr.add_theme_font_size_override("font_size", 16); arr.add_theme_color_override("font_color", Color(1, 1, 1, 0.45)); arr.mouse_filter = Control.MOUSE_FILTER_IGNORE; row.add_child(arr)

func _build_bottom_bar() -> void:
	var m := safe_margins()
	var bottom := PanelContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = m.left + 18; bottom.offset_right = -m.right - 18
	bottom.offset_top = -(m.bottom + 84); bottom.offset_bottom = -(m.bottom + 12)
	var bst := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.82)
	bst.content_margin_left = 12; bst.content_margin_right = 12
	bst.content_margin_top = 6; bst.content_margin_bottom = 6
	bottom.add_theme_stylebox_override("panel", bst)
	_ui.add_child(bottom)
	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 12)
	bottom.add_child(brow)
	# CONTRACT — compact thumb-safe dock (icon + label), not full-height planks.
	var bag := UIKit.make_nav_chip("res://assets/art/ui/icon_bag.svg", "BAG", 190)
	bag.name = "BagButton"
	bag.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = "res://scenes/world_map/world_map.tscn"
		change_scene("res://scenes/bag/bag.tscn"))
	brow.add_child(bag)
	var badges := UIKit.make_nav_chip("res://assets/art/ui/icon_badge.svg", "BADGES", 190)
	badges.name = "BadgesButton"
	badges.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = "res://scenes/world_map/world_map.tscn"
		change_scene("res://scenes/badges/badges.tscn"))
	brow.add_child(badges)
	var how := UIKit.make_nav_chip("res://assets/art/ui/icon_howto.svg", "HOW TO", 190)
	how.name = "HowToPlayButton"
	how.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = "res://scenes/world_map/world_map.tscn"
		change_scene("res://scenes/how_to/how_to.tscn"))
	brow.add_child(how)
	var progress := UIKit.make_nav_chip("res://assets/art/ui/icon_progress.svg", "PROGRESS", 190)
	progress.name = "ProgressButton"
	progress.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = "res://scenes/world_map/world_map.tscn"
		change_scene("res://scenes/progress/progress.tscn"))
	brow.add_child(progress)

func _on_landmark(id: String) -> void:
	_on_marker_pressed(id)

func _on_marker_pressed(id: String) -> void:
	if not _is_landmark_open(id):
		AudioManager.play_wrong()
		show_toast(_lock_message(id), UIKit.ORANGE)
		_shake_marker(id)
		return
	# Focus 3D camera before routing
	if _map3d and _map3d.has_method("focus_landmark"):
		_map3d.focus_landmark(id)
	AudioManager.play_select()
	await _pulse_success(id)

	if id == "crash":
		# Client flow (corrected UX): first-time Crash Site shows Plane Crash story as a
		# MODAL OVERLAY on top of the World Map (no immediate scene change to Jungle Mission).
		# If already seen, resume/open SIMILE mission map directly (no repeat).
		if SaveService.crash_story_seen():
			Flow.clear_crash_intro()
			Flow.figure = "simile"
			Flow.set_session(1)
			Flow.return_scene = "res://scenes/world_map/world_map.tscn"
			change_scene("res://scenes/mission_map/mission_map.tscn")
			return
		_show_crash_story_modal()
		return
	if id == "home":
		if _is_landmark_open("home"):
			change_scene("res://scenes/finale/finale.tscn")
		else:
			show_toast("Complete Mastery first!", UIKit.ORANGE)
		return
	# Mission figures: route through the gated Mission Map -> Session Hub path.
	# (Previously routed through StoryIntro (*_intro) + MiniLesson, which force-marked
	# LEARN/EXPLORE and bypassed the intended session requirements.)
	Flow.clear_crash_intro()
	Flow.figure = id
	Flow.entry_level = 0
	Flow.return_scene = "res://scenes/world_map/world_map.tscn"
	if id == "mastery":
		Flow.set_session(10)
		change_scene("res://scenes/mastery/mastery.tscn")
		return
	var _sess_list: Array = Content.sessions_for_figure(id)
	if not _sess_list.is_empty():
		Flow.set_session(int(_sess_list[0].get("number", 1)))
	change_scene("res://scenes/mission_map/mission_map.tscn")

func _show_crash_story_modal() -> void:
	if _crash_modal and is_instance_valid(_crash_modal):
		return
	Flow.begin_crash_intro()
	Flow.return_scene = "res://scenes/world_map/world_map.tscn"
	var modal_script := load("res://scripts/ui/crash_story_modal.gd")
	if modal_script == null:
		# Fallback to standalone scene if modal script unavailable (safety).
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
	# Do not mark crash_story_seen; remain on World Map.

func _on_crash_modal_confirmed() -> void:
	if _crash_modal and is_instance_valid(_crash_modal):
		_crash_modal.queue_free()
	_crash_modal = null
	# Story confirmation already persisted in modal; open Jungle Mission (Simile) map.
	Flow.figure = "simile"
	Flow.set_session(1)
	Flow.entry_level = 0
	Flow.return_scene = "res://scenes/world_map/world_map.tscn"
	change_scene("res://scenes/mission_map/mission_map.tscn")

func _lock_message(id: String) -> String:
	if FIGURES.has(id):
		return Progress.prereq_text(id)
	if id == "home":
		return "Complete Mastery first!"
	return "Locked."

func _shake_marker(id: String) -> void:
	if not _markers.has(id): return
	var btn: Control = _markers[id]
	var base_x := btn.position.x
	var tw := create_tween()
	tw.tween_property(btn, "position:x", base_x + 8, 0.045)
	tw.tween_property(btn, "position:x", base_x - 7, 0.045)
	tw.tween_property(btn, "position:x", base_x + 5, 0.04)
	tw.tween_property(btn, "position:x", base_x, 0.04)

func _pulse_success(id: String) -> void:
	if not _markers.has(id):
		await get_tree().create_timer(0.05).timeout
		return
	var btn: TextureButton = _markers[id]
	var tw := create_tween()
	tw.tween_property(btn, "scale", Vector2(1.18, 1.18), 0.11).set_trans(Tween.TRANS_BACK)
	tw.tween_property(btn, "scale", Vector2.ONE, 0.09)
	await tw.finished

## Background drags/pinches pan and zoom the diorama. Marker taps are consumed by
## their own buttons, so they never reach here.
func _unhandled_input(event: InputEvent) -> void:
	if _map3d == null:
		return
	if event is InputEventScreenDrag:
		_map3d.call("pan_by", event.relative)
	elif event is InputEventMagnifyGesture:
		_map3d.call("zoom_by", 1.0 / maxf(0.2, event.factor))
	elif event is InputEventPanGesture:
		_map3d.call("pan_by", event.delta * 18.0)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_map3d.call("zoom_by", 0.94)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_map3d.call("zoom_by", 1.06)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_map3d.call("reset_view")
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_MIDDLE):
		_map3d.call("pan_by", event.relative)
