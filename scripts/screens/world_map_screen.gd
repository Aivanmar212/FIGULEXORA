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
	# World map is never between story->lessons; clear stale abandoned-intro state.
	Flow.clear_crash_intro()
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
	var capture_mode := args.find("--capture-refinement2") != -1 or args.find("--capture-pass2") != -1 or args.find("--capture-m5") != -1 or args.find("--capture-m3") != -1 or args.find("--capture") != -1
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
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 20)
	margin.add_theme_constant_override("margin_right", m.right + 20)
	margin.add_theme_constant_override("margin_top", m.top + 8)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 8)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	margin.add_child(column)

	# ---- top row: welcome bubble | wooden sign | player + close ----
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	column.add_child(top)

	var welcome := UIKit.make_parchment()
	var wstyle := UIKit.style_parchment(20, 5)
	wstyle.bg_color = Color("#FFF6DC")
	welcome.add_theme_stylebox_override("panel", wstyle)
	welcome.custom_minimum_size = Vector2(470, 0)
	var wbox := VBoxContainer.new()
	wbox.add_theme_constant_override("separation", 2)
	welcome.add_child(wbox)
	wbox.add_child(UIKit.make_label("WELCOME, EXPLORER!", 24, UIKit.WOOD_MID, HORIZONTAL_ALIGNMENT_LEFT))
	var bubble := UIKit.wrap_label("Are you ready to start your Language Adventure and find your way home?", 21, UIKit.INK)
	wbox.add_child(bubble)
	top.add_child(welcome)
	top.add_child(_hspacer())

	var sign := UIKit.make_wood_sign("THE GREAT TAGONGON\nLANGUAGE ADVENTURE", "WORLD MAP", 44)
	sign.custom_minimum_size = Vector2(720, 0)
	top.add_child(sign)
	top.add_child(_hspacer())

	var right := VBoxContainer.new()
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 6)
	top.add_child(right)
	var player_row := HBoxContainer.new()
	player_row.alignment = BoxContainer.ALIGNMENT_END
	player_row.add_theme_constant_override("separation", 8)
	right.add_child(player_row)
	var who := SaveService.active_player_name()
	var mode := "GROUP" if SaveService.mode() == "group" else "SOLO"
	player_row.add_child(UIKit.make_chip("%s ┬╖ %s" % [who.to_upper(), mode], UIKit.SKY, 22))
	player_row.add_child(UIKit.make_chip("Γÿà %d" % SaveService.active_points(), UIKit.GOLD, 22))
	var close_btn := UIKit.make_medallion("Γ£ò", UIKit.RED, 84.0)
	close_btn.name = "HomeButton"
	close_btn.tooltip_text = "Home"
	close_btn.pressed.connect(func(): AudioManager.play_close(); Flow.clear_crash_intro(); change_scene("res://scenes/home/home.tscn"))
	right.add_child(close_btn)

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
	var glyph := "?"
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
	var ribbon := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.09, 0.04, 0.94)
	style.border_color = UIKit.GOLD
	style.set_border_width_all(4)
	style.set_corner_radius_all(18)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	ribbon.add_theme_stylebox_override("panel", style)
	ribbon.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	ribbon.offset_left = -600
	ribbon.offset_right = 600
	ribbon.offset_top = -218
	ribbon.offset_bottom = -118
	add_child(ribbon)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	ribbon.add_child(row)
	row.add_child(UIKit.make_label("YOUR JOURNEY", 22, UIKit.GOLD))
	var entries := [
		["simile", "SIMILE"], ["metaphor", "METAPHOR"],
		["personification", "PERSONIFICATION"], ["mastery", "MASTERY"], ["home", "HOME"],
	]
	for i in range(entries.size()):
		if i > 0:
			row.add_child(UIKit.make_label("ΓÇ║", 26, Color("#C9A85C")))
		var figure: String = entries[i][0]
		var state := Progress.region_state(figure)
		var dot := "ΓùÅ"
		var color: Color = ACCENT[figure]
		if state == "complete":
			dot = "Γÿà"
		elif state == "locked":
			dot = "Γùï"
			color = Color("#8D8D86")
		var chip := UIKit.make_chip("%s %s" % [dot, entries[i][1]], color, 18)
		row.add_child(chip)
	var stars := UIKit.make_chip("%d / 5 CHAPTERS" % Progress.chapter_stars(), UIKit.GOLD, 18)
	row.add_child(stars)

func _build_nav() -> void:
	var bar := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#5C3A1E")
	style.border_color = Color("#2F1D0D")
	style.set_border_width_all(6)
	style.set_corner_radius_all(20)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	bar.add_theme_stylebox_override("panel", style)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.offset_left = -760
	bar.offset_right = 760
	bar.offset_top = -106
	bar.offset_bottom = -14
	add_child(bar)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	bar.add_child(row)
	var bag := UIKit.make_plank_button("EXPLORER BAG", "+", 24)
	bag.name = "BagButton"
	bag.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/bag/bag.tscn"))
	row.add_child(bag)
	var badges := UIKit.make_plank_button("MY BADGES", "Γÿà", 24)
	badges.name = "BadgesButton"
	badges.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/badges/badges.tscn"))
	row.add_child(badges)
	var how := UIKit.make_plank_button("HOW TO PLAY", "?", 24)
	how.name = "HowToButton"
	how.pressed.connect(func(): AudioManager.play_click(); change_scene("res://scenes/how_to/how_to.tscn"))
	row.add_child(how)
	row.add_child(_hspacer())
	var medallion := UIKit.make_chip("%d / %d CHALLENGES" % [Progress.total_cleared(), Progress.total_questions()], UIKit.GOLD, 20)
	row.add_child(medallion)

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

