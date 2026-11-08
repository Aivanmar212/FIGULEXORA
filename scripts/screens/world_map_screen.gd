class_name WorldMapScreen
extends FigulexoraScreen
## S16 WORLD MAP ΓÇö the parchment island hub (PDF p5 panel 1).
## Interactive mission markers with the client lock chain:
## Jungle Trail -> Tagbina River -> Repair Site -> Mastery cockpit -> Home.
## Bottom wooden bar: Explorer Bag / My Badges / How to Play.

const ACCENT := {
	"simile": Color("#3FA34D"),
	"metaphor": Color("#2E8BD0"),
	"personification": Color("#F28C28"),
	"mastery": Color("#FFC93C"),
	"home": Color("#E2488C"),
}

var _markers: Dictionary = {}
var _toast: PanelContainer

func _ready() -> void:
	super()
	Flow.clear_crash_intro()
	# Centralized guard: Main Adventure Map inaccessible until intro completed/skipped.
	if not SaveService.intro_seen():
		change_scene.call_deferred("res://scenes/lessons/lessons.tscn")
		return
	_add_3d_map()
	add_scrim(0.06)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	BuildWorldUI()
	_build_markers()
	_build_journey()
	_build_nav()
	_animate_next()

func _add_3d_map() -> void:
	# In capture/headless screenshot mode, prefer a static backdrop for reliability/speed.
	var args := OS.get_cmdline_user_args()
	var capture_mode := args.find("--capture-refinement2") != -1 or args.find("--capture-pass2") != -1 or args.find("--capture-m5") != -1 or args.find("--capture-m3") != -1 or args.find("--capture-initial-flow") != -1 or args.find("--capture-nav-stabilization") != -1 or args.find("--capture-navflow") != -1 or args.find("--capture") != -1
	if capture_mode and DisplayServer.get_name() == "headless":
		add_backdrop("res://assets/art/backgrounds/bg_world_map.svg")
		return
	# Realistic 3D adventure world backdrop (procedural, mobile-conscious).
	var holder := SubViewportContainer.new()
	holder.name = "AdventureMap3D"
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.stretch = true
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	move_child(holder, 0)
	var vp := SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.own_world_3d = true
	vp.transparent_bg = false
	holder.add_child(vp)
	var world_script := load("res://scripts/world/adventure_map_3d.gd")
	if world_script:
		var world := Node3D.new()
		world.set_script(world_script)
		vp.add_child(world)

func BuildWorldUI() -> void:
	var m := safe_margins()
	# Root margin keeps all UI inside safe areas.
	var root := MarginContainer.new()
	root.name = "WorldUI"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", m.left + 14)
	root.add_theme_constant_override("margin_right", m.right + 14)
	root.add_theme_constant_override("margin_top", m.top + 8)
	root.add_theme_constant_override("margin_bottom", m.bottom + 8)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 6)
	root.add_child(v)

	# ---- top: compact row (welcome | title | player/home) ----
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 10)
	v.add_child(top)

	var welcome := PanelContainer.new()
	var wst := StyleBoxFlat.new()
	wst.bg_color = Color(1.0, 0.97, 0.88, 0.90)
	wst.border_color = UIKit.WOOD_DARK
	wst.set_border_width_all(3)
	wst.set_corner_radius_all(14)
	wst.content_margin_left = 12; wst.content_margin_right = 12
	wst.content_margin_top = 6; wst.content_margin_bottom = 6
	welcome.add_theme_stylebox_override("panel", wst)
	welcome.custom_minimum_size = Vector2(280, 0)
	welcome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	welcome.size_flags_stretch_ratio = 0.9
	var wv := VBoxContainer.new(); wv.add_theme_constant_override("separation", 0)
	welcome.add_child(wv)
	wv.add_child(UIKit.make_label("WELCOME, EXPLORER!", 18, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
	wv.add_child(UIKit.wrap_label("Choose a destination and help the survivors find the way home.", 15, UIKit.INK))
	top.add_child(welcome)

	var title_panel := UIKit.make_wood_sign("THE GREAT TAGONGON\nLANGUAGE ADVENTURE", "MAIN ADVENTURE MAP", 30)
	title_panel.custom_minimum_size = Vector2(420, 0)
	title_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_panel.size_flags_stretch_ratio = 1.4
	top.add_child(title_panel)

	var right := PanelContainer.new()
	var rst := StyleBoxFlat.new()
	rst.bg_color = Color(0.10, 0.14, 0.18, 0.72)
	rst.border_color = UIKit.GOLD
	rst.set_border_width_all(3)
	rst.set_corner_radius_all(14)
	rst.content_margin_left = 10; rst.content_margin_right = 10
	rst.content_margin_top = 6; rst.content_margin_bottom = 6
	right.add_theme_stylebox_override("panel", rst)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 0.8
	var rv := VBoxContainer.new(); rv.alignment = BoxContainer.ALIGNMENT_CENTER; rv.add_theme_constant_override("separation", 4)
	right.add_child(rv)
	var who := SaveService.active_player_name()
	var mode := "GROUP" if SaveService.mode() == "group" else "SOLO"
	rv.add_child(UIKit.make_chip("%s / %s" % [who.to_upper(), mode], UIKit.SKY, 16))
	rv.add_child(UIKit.make_chip("* %d" % SaveService.active_points(), UIKit.GOLD, 16))
	var close_btn := UIKit.make_medallion("X", UIKit.RED, 64.0)
	close_btn.name = "HomeButton"
	close_btn.tooltip_text = "Home"
	close_btn.pressed.connect(func(): AudioManager.play_close(); Flow.clear_crash_intro(); change_scene("res://scenes/home/home.tscn"))
	var crow := HBoxContainer.new(); crow.alignment = BoxContainer.ALIGNMENT_CENTER; crow.add_child(close_btn)
	rv.add_child(crow)
	top.add_child(right)

	# spacer pushes bottom UI down so map center stays readable
	var map_space := Control.new()
	map_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(map_space)

	_build_bottom_ui(v)

func _build_markers() -> void:
	var stage := Control.new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	move_child(stage, get_child_count() - 2)

	# Crash Site ΓÇö interactive starting location (client p5): opens opening story
	# on first visit, then routes to SIMILE mission map.
	_add_crash_site_marker(stage)

	_add_marker(stage, "simile", "JUNGLE TRAIL", 0.385, 0.495)
	_add_marker(stage, "metaphor", "TAGBINA RIVER", 0.575, 0.555)
	_add_marker(stage, "personification", "REPAIR SITE", 0.655, 0.705)
	_add_marker(stage, "mastery", "MASTERY", 0.705, 0.285)
	_add_marker(stage, "home", "HOME", 0.820, 0.705)

func _add_marker(stage: Control, figure: String, title: String, fx: float, fy: float) -> void:
	var state := Progress.region_state(figure)
	var glyph := "-"
	match figure:
		"simile": glyph = "S"
		"metaphor": glyph = "M"
		"personification": glyph = "P"
		"mastery": glyph = "Γÿà"
		"home": glyph = "H"
	var accent: Color = ACCENT[figure]

	var holder := VBoxContainer.new()
	holder.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_theme_constant_override("separation", 2)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place_at(holder, fx, fy, 260, 250)
	stage.add_child(holder)

	var disc_state := "open"
	if state == "complete":
		disc_state = "cleared"
	elif state == "locked":
		disc_state = "locked"
	else:
		disc_state = "next" if figure == Progress.next_region() else "open"
	var disc := UIKit.make_node_disc(glyph, disc_state, accent, 128.0)
	disc.name = "Marker_" + figure
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(disc)
	holder.add_child(row)
	disc.pressed.connect(_on_marker.bind(figure))

	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", _plaque_style(accent if state != "locked" else Color("#6E6A5C")))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	plate.add_child(box)
	box.add_child(UIKit.make_label(title, 19, Color("#FFF7E6")))
	var count_text := "%d / %d" % [Progress.cleared(figure), Progress.total(figure)]
	if figure == "home":
		count_text = "WAY HOME" if state != "locked" else "LOCKED"
	elif state == "complete":
		count_text = "COMPLETE"
	elif state == "locked":
		count_text = "LOCKED"
	box.add_child(UIKit.make_label(count_text, 15, Color("#FFEBC2")))
	holder.add_child(plate)
	_markers[figure] = disc
	if state == "locked":
		disc.modulate = Color(0.88, 0.88, 0.88, 0.95)

func _plaque_style(accent: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.16, 0.22, 0.18, 0.88)
	s.border_color = accent.lightened(0.1)
	s.set_border_width_all(3)
	s.set_corner_radius_all(14)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	s.shadow_color = Color(0, 0, 0, 0.28)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 4)
	return s

func _on_marker(figure: String) -> void:
	if not Progress.region_unlocked(figure):
		AudioManager.play_wrong()
		show_toast(Progress.prereq_text(figure), UIKit.ORANGE)
		_pulse(_markers[figure])
		return
	AudioManager.play_select()
	# Navigating to another mission must not inherit stale Crash Site intro state.
	Flow.clear_crash_intro()
	Flow.figure = figure
	if figure == "home":
		if Progress.mission_complete("mastery"):
			change_scene("res://scenes/finale/finale.tscn")
		else:
			show_toast(Progress.prereq_text("home"), UIKit.ORANGE)
		return
	if figure == "mastery":
		change_scene("res://scenes/mastery/mastery.tscn")
		return
	change_scene("res://scenes/mission_map/mission_map.tscn")

func _build_journey() -> void:
	pass # integrated into _build_bottom_ui for cleaner layout

func _build_nav() -> void:
	pass # integrated into _build_bottom_ui for cleaner layout

func _build_bottom_ui(parent: VBoxContainer) -> void:
	var bottom := PanelContainer.new()
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color(0.10, 0.08, 0.05, 0.88)
	bst.border_color = UIKit.GOLD
	bst.set_border_width_all(3)
	bst.set_corner_radius_all(16)
	bst.content_margin_left = 12; bst.content_margin_right = 12
	bst.content_margin_top = 6; bst.content_margin_bottom = 6
	bottom.add_theme_stylebox_override("panel", bst)
	parent.add_child(bottom)
	var bv := VBoxContainer.new(); bv.add_theme_constant_override("separation", 4)
	bottom.add_child(bv)

	# journey row
	var jrow := HBoxContainer.new(); jrow.alignment = BoxContainer.ALIGNMENT_CENTER; jrow.add_theme_constant_override("separation", 6)
	bv.add_child(jrow)
	jrow.add_child(UIKit.make_label("YOUR JOURNEY", 17, UIKit.GOLD))
	var entries := [["simile","SIMILE"],["metaphor","METAPHOR"],["personification","PERSONIFICATION"],["mastery","MASTERY"],["home","HOME"]]
	for i in range(entries.size()):
		if i > 0:
			jrow.add_child(UIKit.make_label(">", 18, Color("#C9A85C")))
		var figure: String = entries[i][0]
		var state := Progress.region_state(figure)
		var dot := "*" if state == "complete" else ("o" if state == "locked" else "*")
		var color: Color = ACCENT[figure] if state != "locked" else Color("#8D8D86")
		jrow.add_child(UIKit.make_chip("%s %s" % [dot, entries[i][1]], color, 14))
	jrow.add_child(UIKit.make_chip("%d / 5 CHAPTERS" % Progress.chapter_stars(), UIKit.GOLD, 14))

	# nav row
	var bar := PanelContainer.new()
	var nst := StyleBoxFlat.new()
	nst.bg_color = Color("#5C3A1E"); nst.border_color = Color("#2F1D0D")
	nst.set_border_width_all(4); nst.set_corner_radius_all(14)
	nst.content_margin_left = 10; nst.content_margin_right = 10
	nst.content_margin_top = 4; nst.content_margin_bottom = 4
	bar.add_theme_stylebox_override("panel", nst)
	bv.add_child(bar)
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation", 10)
	bar.add_child(row)
	var bag := UIKit.make_plank_button("EXPLORER BAG", "+", 19)
	bag.name = "BagButton"
	bag.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/bag/bag.tscn"))
	row.add_child(bag)
	var badges := UIKit.make_plank_button("MY BADGES", "*", 19)
	badges.name = "BadgesButton"
	badges.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/badges/badges.tscn"))
	row.add_child(badges)
	var how := UIKit.make_plank_button("HOW TO PLAY", "?", 19)
	how.name = "HowToButton"
	how.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/how_to/how_to.tscn"))
	row.add_child(how)
	row.add_child(_hspacer())
	row.add_child(UIKit.make_chip("%d / %d CHALLENGES" % [Progress.total_cleared(), Progress.total_questions()], UIKit.GOLD, 16))


func _animate_next() -> void:
	var figure := "crash" if not (SaveService.crash_story_seen() and SaveService.intro_seen()) else Progress.next_region()
	if figure == "" or not _markers.has(figure):
		return
	var disc: Button = _markers[figure]
	var tween := create_tween().set_loops()
	tween.tween_property(disc, "scale", Vector2(1.08, 1.08), 0.75).set_trans(Tween.TRANS_SINE)
	tween.tween_property(disc, "scale", Vector2.ONE, 0.75).set_trans(Tween.TRANS_SINE)

func _pulse(disc: Button) -> void:
	var tween := create_tween()
	tween.tween_property(disc, "scale", Vector2(1.14, 1.14), 0.08)
	tween.tween_property(disc, "scale", Vector2.ONE, 0.16)

func _hspacer() -> Control:
	return UIKit.make_spacer_h()
func _add_crash_site_marker(stage: Control) -> void:
	var holder := VBoxContainer.new()
	holder.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_theme_constant_override("separation", 2)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place_at(holder, 0.245, 0.335, 230, 150)
	stage.add_child(holder)
	var disc := Button.new()
	disc.name = "Marker_crash"
	disc.text = "!"
	disc.custom_minimum_size = Vector2(84, 84)
	disc.add_theme_font_size_override("font_size", 42)
	disc.add_theme_color_override("font_color", Color("#FFFDF2"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#C75B39")
	normal.border_color = Color("#FFF3D6")
	normal.set_border_width_all(5)
	normal.set_corner_radius_all(42)
	normal.shadow_color = Color(0, 0, 0, 0.28)
	normal.shadow_size = 10
	normal.shadow_offset = Vector2(0, 5)
	disc.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#D96A46")
	disc.add_theme_stylebox_override("hover", hover)
	disc.add_theme_stylebox_override("pressed", normal)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(disc)
	holder.add_child(row)
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", _plaque_style(Color("#C75B39")))
	plate.add_child(UIKit.make_label("CRASH SITE", 19, Color("#FFF7E6")))
	holder.add_child(plate)
	disc.pressed.connect(_on_crash_site)
	_markers["crash"] = disc

func _on_crash_site() -> void:
	AudioManager.play_select()
	Flow.figure = "simile"
	Flow.set_session(1)
	Flow.entry_level = 0
	var story_done := SaveService.crash_story_seen()
	var lessons_done := SaveService.intro_seen()
	if story_done and lessons_done:
		# Intro experience complete: resume at SIMILE mission map.
		Flow.from_crash_site = false
		Flow.crash_intro_pending = false
		change_scene("res://scenes/mission_map/mission_map.tscn")
		return
	# First-time/incomplete: Crash Site -> Opening Story/Intro Experience -> SIMILE map.
	Flow.crash_intro_pending = true
	if not story_done:
		Flow.from_crash_site = true
		change_scene("res://scenes/story/story.tscn")
		return
	# Story seen but figure mini-lessons not completed (edge/back-compat path).
	Flow.from_crash_site = false
	change_scene("res://scenes/lessons/lessons.tscn")
