class_name MissionMapScreen
extends FigulexoraScreen
## S18/S20/S22 MISSION MAP — 10 numbered nodes per session band.
## The client shows three 10-level bands per figure; tabs switch bands and
## unlock in order. Node tap opens that band's Session Hub.
##
## JUNGLE MISSION is presented as an illustrated parchment adventure map:
## a painted winding trail, ten level clearings, a river/waterfall, huts,
## ruins and a compass. The existing level logic, node names and routing are
## preserved exactly; only the presentation layer changes.

# Jungle trail follows the reference spiral: START bottom-left, levels climb
# the west side, cross the top, descend the east side, and finish lower-middle
# before the PROCEED TO OCEAN PART sign (bottom-right). Fractions of 1920x1080.
const NODE_LAYOUT := {
	"jungle": [
		Vector2(0.160, 0.790), Vector2(0.240, 0.700), Vector2(0.305, 0.580),
		Vector2(0.400, 0.485), Vector2(0.530, 0.420), Vector2(0.630, 0.500),
		Vector2(0.665, 0.630), Vector2(0.585, 0.760), Vector2(0.685, 0.815),
		Vector2(0.775, 0.765),
	],
	# Metaphor river islands (target layout): serpentine rows across the lake,
	# 1-2-3 top row, 4-5-6 middle, 7-8-9-10 bottom. Fractions of 1920x1080.
	"river": [
		Vector2(0.437, 0.405), Vector2(0.605, 0.400), Vector2(0.790, 0.400),
		Vector2(0.498, 0.532), Vector2(0.682, 0.532), Vector2(0.888, 0.532),
		Vector2(0.413, 0.675), Vector2(0.587, 0.675), Vector2(0.755, 0.675),
		Vector2(0.895, 0.675),
	],
	# Personification adventure trail: serpentine path across the illustrated
	# kingdom, below the castle and between the five destination landmarks.
	# Fractions of 1920x1080. Keep in sync with
	# tools/personification_map_art_gen.py (NODE_POINTS + trail).
	"repair": [
		Vector2(0.295, 0.560), Vector2(0.375, 0.505), Vector2(0.460, 0.575),
		Vector2(0.545, 0.515), Vector2(0.630, 0.585), Vector2(0.715, 0.525),
		Vector2(0.795, 0.595), Vector2(0.865, 0.535), Vector2(0.885, 0.650),
		Vector2(0.825, 0.695),
	],
}

# River map tokens
const RIVER_BG := "res://assets/art/backgrounds/bg_map_metaphor_storybook.svg"
const METAPHOR_BG := "res://assets/art/backgrounds/bg_map_metaphor_river.png"
const BOAT_HULL := "res://assets/art/world_map/ui/boat_hull.png"
const EXPLORER_BOY := "res://assets/art/world_map/ui/explorer_host.png"
const BOOK_DISC := "res://assets/art/ui2d/disc_book.png"
const HOME_ICON := "res://assets/art/world_map/ui/icon_home.png"
const STAR_ICON := "res://assets/art/world_map/ui/icon_star.png"
const WORKSHOP_PATH := "res://scenes/mission_map/mission_map.tscn"
const RIVER_ACCENT := Color("#2E8BD0")
const RIVER_MARKER_RIM := Color("#1A4F5A")
const RIVER_MARKER_FACE := Color("#F3F2EB")
const RIVER_MARKER_GLOW := "res://assets/art/world_map/ui/river_marker_glow.png"
const MARKER_DIR := "res://assets/art/world_map/ui"
# Tropical island backdrop + wooden-coin markers for the Simile jungle map.
const TROPICAL_BG := "res://assets/art/backgrounds/bg_map_simile_tropical.svg"
const JUNGLE_MARKER_GLOW := "res://assets/art/world_map/ui/jungle_marker_glow.png"
const JUNGLE_COMPASS := "res://assets/art/world_map/ui/icon_compass.png"
const JUNGLE_ARROW := "res://assets/art/world_map/ui/arrow_next.png"
const JUNGLE_START_PT := Vector2(0.070, 0.820)
const JUNGLE_END_PT := Vector2(0.905, 0.828)
const PARCH := Color("#F6E7C6")
const PARCH_LIGHT := Color("#FFF3D4")
const PARCH_DEEP := Color("#DFC18B")
const INK_BROWN := Color("#3B2412")
const WOOD := Color("#6B4423")
const WOOD_DARK := Color("#422812")
const MAP_GOLD := Color("#C89A45")
const MAP_GOLD_LIGHT := Color("#E7C87C")
const MAP_JUNGLE := Color("#2F6B3C")
# Personification storybook map (exclusive redesign): illustrated adventure
# kingdom + five destination landmarks. Each destination covers six of the
# existing 30 personification levels (in order); tapping a destination opens
# the Session Hub at its first uncleared level via the existing _on_node flow.
const PERSON_BG := "res://assets/art/backgrounds/bg_map_personification_adventure.svg"
const PERSON_DESTINATIONS := [
	{"name": "WHISPERING FOREST", "pos": Vector2(0.375, 0.700), "first": 1, "accent": Color("#2F7D32")},
	{"name": "SINGING RIVER", "pos": Vector2(0.175, 0.640), "first": 7, "accent": Color("#1F7FB8")},
	{"name": "DANCING MEADOW", "pos": Vector2(0.720, 0.700), "first": 13, "accent": Color("#C94F7C")},
	{"name": "CRYING MOUNTAIN", "pos": Vector2(0.175, 0.310), "first": 19, "accent": Color("#7456A3")},
	{"name": "TALKING CASTLE", "pos": Vector2(0.660, 0.335), "first": 25, "accent": Color("#F28C28")},
]

var _figure := "simile"
var _sessions: Array = []
var _band := 0
var _stage: Control
var _nodes_layer: Control
var _tabs: HBoxContainer
var _info: Control
var _band_chip: PanelContainer
var _river_storybook := false
var _jungle_storybook := false
var _person_storybook := false
var _river_progress_bar: ProgressBar = null
var _river_progress_count: Label = null

func _ready() -> void:
	super()
	_figure = Flow.figure
	if _figure == "mastery":
		_figure = "personification"
	var env := Content.figure_environment(_figure)
	_river_storybook = env == "river"
	_jungle_storybook = env == "jungle"
	_person_storybook = _figure == "personification"
	if _person_storybook:
		var person_bg := add_backdrop(PERSON_BG)
		person_bg.stretch_mode = TextureRect.STRETCH_SCALE
	elif _river_storybook:
		if ResourceLoader.exists(METAPHOR_BG):
			add_backdrop(METAPHOR_BG)
			# Full-rect stretch keeps painted ripple rings under the island
			# nodes at every landscape aspect (same approach as World Map).
			var bg_rect := get_child(0) as TextureRect
			if bg_rect != null:
				bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
		else:
			add_backdrop(RIVER_BG)
	elif _jungle_storybook:
		add_backdrop(TROPICAL_BG)
	else:
		var bg_v2 := "res://assets/art/backgrounds/bg_map_%s_v2.svg" % env
		if ResourceLoader.exists(bg_v2):
			add_backdrop(bg_v2)
		else:
			add_backdrop("res://assets/art/backgrounds/bg_map_%s.svg" % env)
		var grade := UIKit.make_sky_gradient(Color(0.02, 0.10, 0.16, 0.55), Color(0.02, 0.10, 0.16, 0.10))
		add_child(grade)
		move_child(grade, 1)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_sessions = Content.sessions_for_figure(_figure)
	# open on the first unfinished session
	_band = 0
	for i in range(_sessions.size()):
		if not SaveService.session_complete(_sessions[i]):
			_band = i
			break
	_build_stage()
	_build_top()
	_build_tabs()
	_build_footer()
	_refresh()

## True for the illustrated storybook maps (river + tropical jungle).
func _is_storybook() -> bool:
	return _river_storybook or _jungle_storybook

func _build_top() -> void:
	if _river_storybook:
		_build_metaphor_top()
		return
	if _person_storybook:
		_build_person_top()
		return
	var m := safe_margins()
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = m.left + 18
	bar.offset_right = -m.right - 18
	bar.offset_top = m.top + 12
	bar.offset_bottom = m.top + 118
	var style: StyleBoxFlat
	if _is_storybook():
		# Carved wooden title board for the storybook river map.
		style = StyleBoxFlat.new()
		style.bg_color = Color("#4D3118")
		style.border_color = MAP_GOLD
		style.set_border_width_all(4)
		style.set_corner_radius_all(18)
		style.anti_aliasing = true
		style.shadow_color = Color(0.18, 0.10, 0.04, 0.34)
		style.shadow_size = 16
		style.shadow_offset = Vector2(0, 6)
	else:
		style = UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.80)
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	style.content_margin_left = 18
	style.content_margin_right = 18
	if not _is_storybook():
		style.border_color = Color(1, 1, 1, 0.16)
	bar.add_theme_stylebox_override("panel", style)
	add_child(bar)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 16)
	bar.add_child(top_row)

	var back := UIKit.make_medallion("‹", UIKit.NAVY_DEEP, 78.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 50)
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	top_row.add_child(back)

	var title := ""
	match _figure:
		"simile": title = "JUNGLE MISSION"
		"metaphor": title = "METAPHOR MISSION"
		"personification": title = "REPAIR MISSION"
	title = title if title != "" else Content.figure_title(_figure).to_upper() + " MISSION"
	var title_col := VBoxContainer.new()
	title_col.alignment = BoxContainer.ALIGNMENT_CENTER
	title_col.add_theme_constant_override("separation", -2)
	top_row.add_child(title_col)
	var title_color := PARCH_LIGHT if _is_storybook() else UIKit.WHITE
	var sub_color := MAP_GOLD_LIGHT if _is_storybook() else UIKit.YELLOW
	if _jungle_storybook:
		# Reference title sign: small JUNGLE MISSION over a big green SIMILE.
		title_col.add_child(UIKit.make_label("JUNGLE MISSION", 20, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT))
		var simile_title := UIKit.make_display("SIMILE", 40, Color("#3FA34D"), HORIZONTAL_ALIGNMENT_LEFT)
		simile_title.add_theme_color_override("font_outline_color", Color.WHITE)
		simile_title.add_theme_constant_override("outline_size", 9)
		title_col.add_child(simile_title)
	else:
		title_col.add_child(UIKit.make_display(title, 32, title_color, HORIZONTAL_ALIGNMENT_LEFT))
		title_col.add_child(UIKit.make_label("%s · %s" % [Content.figure_title(_figure).to_upper(), Content.figure_area(_figure)], 20, sub_color, HORIZONTAL_ALIGNMENT_LEFT))
	top_row.add_child(UIKit.make_spacer_h())

	var done := Progress.mission_complete(_figure)
	var chip_text := "MISSION COMPLETE" if done else "%d / %d CLEARED" % [Progress.cleared(_figure), Progress.total(_figure)]
	# Mission status lives in the tabs/info strip; keeping the header to title +
	# a single points chip guarantees it never collides at narrow widths.
	var progress_chip: Control
	var points_chip: Control
	if _is_storybook():
		progress_chip = UIKit.make_stat_chip(chip_text, MAP_GOLD, 18)
		points_chip = UIKit.make_stat_chip("★ %d" % SaveService.active_points(), MAP_GOLD, 18)
	else:
		progress_chip = UIKit.make_stat_chip_dark(chip_text, UIKit.GOLD, 18)
		points_chip = UIKit.make_stat_chip_dark("★ %d" % SaveService.active_points(), UIKit.YELLOW, 18)
	progress_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	points_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_row.add_child(progress_chip)
	top_row.add_child(points_chip)

## Metaphor target top row: round home button (top-left), wooden METAPHOR
## banner with open-book emblem, and the star goal sign (top-right).
func _build_metaphor_top() -> void:
	var m := safe_margins()

	var home_btn := Button.new()
	home_btn.name = "BackButton"
	home_btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
	home_btn.offset_left = m.left + 16
	home_btn.offset_top = m.top + 14
	home_btn.offset_right = m.left + 16 + 96
	home_btn.offset_bottom = m.top + 14 + 96
	home_btn.focus_mode = Control.FOCUS_NONE
	home_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var hstyle := StyleBoxFlat.new()
	hstyle.bg_color = Color("#F6E7C6")
	hstyle.border_color = WOOD_DARK
	hstyle.set_border_width_all(4)
	hstyle.set_corner_radius_all(999)
	hstyle.shadow_color = Color(0.10, 0.06, 0.02, 0.35)
	hstyle.shadow_size = 10
	hstyle.shadow_offset = Vector2(0, 4)
	for stname in ["normal", "hover", "focus", "pressed"]:
		home_btn.add_theme_stylebox_override(stname, StyleBoxEmpty.new())
	home_btn.add_theme_stylebox_override("normal", hstyle)
	home_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	add_child(home_btn)
	var hicon := TextureRect.new()
	hicon.texture = load(HOME_ICON) as Texture2D
	hicon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hicon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hicon.set_anchors_preset(Control.PRESET_CENTER)
	hicon.offset_left = -27
	hicon.offset_top = -27
	hicon.offset_right = 27
	hicon.offset_bottom = 27
	hicon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home_btn.add_child(hicon)

	var banner := PanelContainer.new()
	banner.name = "MetaphorBanner"
	banner.anchor_left = 0.098
	banner.anchor_right = 0.478
	banner.anchor_top = 0.018
	banner.anchor_bottom = 0.168
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = Color("#A8743A")
	bstyle.border_color = WOOD_DARK
	bstyle.set_border_width_all(4)
	bstyle.set_corner_radius_all(18)
	bstyle.anti_aliasing = true
	bstyle.shadow_color = Color(0.10, 0.06, 0.02, 0.35)
	bstyle.shadow_size = 14
	bstyle.shadow_offset = Vector2(0, 5)
	bstyle.content_margin_left = 22
	bstyle.content_margin_right = 22
	bstyle.content_margin_top = 12
	bstyle.content_margin_bottom = 12
	banner.add_theme_stylebox_override("panel", bstyle)
	add_child(banner)
	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 16)
	brow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(brow)
	var book := TextureRect.new()
	book.name = "BannerBook"
	var atlas := AtlasTexture.new()
	atlas.atlas = load(BOOK_DISC) as Texture2D
	atlas.region = Rect2(84, 88, 88, 88)
	book.texture = atlas
	book.custom_minimum_size = Vector2(104, 104)
	book.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	book.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	book.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brow.add_child(book)
	var bcol := VBoxContainer.new()
	bcol.alignment = BoxContainer.ALIGNMENT_CENTER
	bcol.add_theme_constant_override("separation", 0)
	bcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brow.add_child(bcol)
	var mtitle := UIKit.make_display("METAPHOR", 44, Color("#1D6FCE"), HORIZONTAL_ALIGNMENT_LEFT)
	mtitle.add_theme_color_override("font_outline_color", Color.WHITE)
	mtitle.add_theme_constant_override("outline_size", 8)
	mtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bcol.add_child(mtitle)
	var msub := UIKit.make_label("Discover deeper meanings!", 21, Color("#FFF3D4"), HORIZONTAL_ALIGNMENT_LEFT)
	msub.add_theme_color_override("font_outline_color", WOOD_DARK)
	msub.add_theme_constant_override("outline_size", 4)
	msub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bcol.add_child(msub)

	var sign := PanelContainer.new()
	sign.name = "MetaphorGoalSign"
	sign.anchor_left = 0.812
	sign.anchor_right = 0.985
	sign.anchor_top = 0.022
	sign.anchor_bottom = 0.152
	sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sstyle := StyleBoxFlat.new()
	sstyle.bg_color = Color("#8A5A2B")
	sstyle.border_color = WOOD_DARK
	sstyle.set_border_width_all(4)
	sstyle.set_corner_radius_all(14)
	sstyle.anti_aliasing = true
	sstyle.shadow_color = Color(0.10, 0.06, 0.02, 0.35)
	sstyle.shadow_size = 12
	sstyle.shadow_offset = Vector2(0, 5)
	sstyle.content_margin_left = 18
	sstyle.content_margin_right = 18
	sstyle.content_margin_top = 12
	sstyle.content_margin_bottom = 12
	sign.add_theme_stylebox_override("panel", sstyle)
	add_child(sign)
	var srow := HBoxContainer.new()
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 12)
	srow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sign.add_child(srow)
	var star := TextureRect.new()
	star.texture = load(STAR_ICON) as Texture2D
	star.custom_minimum_size = Vector2(56, 56)
	star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	srow.add_child(star)
	var stext := UIKit.wrap_label("Complete all levels to unlock the next adventure!", 20, Color("#FFF6E0"), HORIZONTAL_ALIGNMENT_LEFT)
	stext.custom_minimum_size = Vector2(210, 0)
	stext.mouse_filter = Control.MOUSE_FILTER_IGNORE
	srow.add_child(stext)


## Personification top row (storybook redesign): round home button (top-left),
## wooden PERSONIFICATION banner with open-book emblem, star goal sign
## (top-right). Mirrors the Metaphor header so the three storybook maps share
## one identity; Simile/Metaphor headers are untouched.
func _build_person_top() -> void:
	var m := safe_margins()

	var home_btn := Button.new()
	home_btn.name = "BackButton"
	home_btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
	home_btn.offset_left = m.left + 16
	home_btn.offset_top = m.top + 14
	home_btn.offset_right = m.left + 16 + 96
	home_btn.offset_bottom = m.top + 14 + 96
	home_btn.focus_mode = Control.FOCUS_NONE
	home_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var hstyle := StyleBoxFlat.new()
	hstyle.bg_color = Color("#F6E7C6")
	hstyle.border_color = WOOD_DARK
	hstyle.set_border_width_all(4)
	hstyle.set_corner_radius_all(999)
	hstyle.shadow_color = Color(0.10, 0.06, 0.02, 0.35)
	hstyle.shadow_size = 10
	hstyle.shadow_offset = Vector2(0, 4)
	for stname in ["normal", "hover", "focus", "pressed"]:
		home_btn.add_theme_stylebox_override(stname, StyleBoxEmpty.new())
	home_btn.add_theme_stylebox_override("normal", hstyle)
	home_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	add_child(home_btn)
	var hicon := TextureRect.new()
	hicon.texture = load(HOME_ICON) as Texture2D
	hicon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hicon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hicon.set_anchors_preset(Control.PRESET_CENTER)
	hicon.offset_left = -27
	hicon.offset_top = -27
	hicon.offset_right = 27
	hicon.offset_bottom = 27
	hicon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home_btn.add_child(hicon)

	var banner := PanelContainer.new()
	banner.name = "PersonificationBanner"
	banner.anchor_left = 0.098
	banner.anchor_right = 0.538
	banner.anchor_top = 0.018
	banner.anchor_bottom = 0.168
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = Color("#A8743A")
	bstyle.border_color = WOOD_DARK
	bstyle.set_border_width_all(4)
	bstyle.set_corner_radius_all(18)
	bstyle.anti_aliasing = true
	bstyle.shadow_color = Color(0.10, 0.06, 0.02, 0.35)
	bstyle.shadow_size = 14
	bstyle.shadow_offset = Vector2(0, 5)
	bstyle.content_margin_left = 22
	bstyle.content_margin_right = 22
	bstyle.content_margin_top = 12
	bstyle.content_margin_bottom = 12
	banner.add_theme_stylebox_override("panel", bstyle)
	add_child(banner)
	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 16)
	brow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(brow)
	var book := TextureRect.new()
	book.name = "BannerBook"
	var atlas := AtlasTexture.new()
	atlas.atlas = load(BOOK_DISC) as Texture2D
	atlas.region = Rect2(84, 88, 88, 88)
	book.texture = atlas
	book.custom_minimum_size = Vector2(104, 104)
	book.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	book.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	book.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brow.add_child(book)
	var bcol := VBoxContainer.new()
	bcol.alignment = BoxContainer.ALIGNMENT_CENTER
	bcol.add_theme_constant_override("separation", 0)
	bcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brow.add_child(bcol)
	var ptitle := UIKit.make_display("PERSONIFICATION", 36, Color("#F28C28"), HORIZONTAL_ALIGNMENT_LEFT)
	ptitle.add_theme_color_override("font_outline_color", Color.WHITE)
	ptitle.add_theme_constant_override("outline_size", 8)
	ptitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bcol.add_child(ptitle)
	var psub := UIKit.make_label("Give things human actions!", 21, Color("#FFF3D4"), HORIZONTAL_ALIGNMENT_LEFT)
	psub.add_theme_color_override("font_outline_color", WOOD_DARK)
	psub.add_theme_constant_override("outline_size", 4)
	psub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bcol.add_child(psub)

	var sign := PanelContainer.new()
	sign.name = "PersonGoalSign"
	sign.anchor_left = 0.775
	sign.anchor_right = 0.988
	sign.anchor_top = 0.022
	sign.anchor_bottom = 0.152
	sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sstyle := StyleBoxFlat.new()
	sstyle.bg_color = Color("#8A5A2B")
	sstyle.border_color = WOOD_DARK
	sstyle.set_border_width_all(4)
	sstyle.set_corner_radius_all(14)
	sstyle.anti_aliasing = true
	sstyle.shadow_color = Color(0.10, 0.06, 0.02, 0.35)
	sstyle.shadow_size = 12
	sstyle.shadow_offset = Vector2(0, 5)
	sstyle.content_margin_left = 18
	sstyle.content_margin_right = 18
	sstyle.content_margin_top = 12
	sstyle.content_margin_bottom = 12
	sign.add_theme_stylebox_override("panel", sstyle)
	add_child(sign)
	var srow := HBoxContainer.new()
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 12)
	srow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sign.add_child(srow)
	var star := TextureRect.new()
	star.texture = load(STAR_ICON) as Texture2D
	star.custom_minimum_size = Vector2(56, 56)
	star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	srow.add_child(star)
	var done := Progress.mission_complete(_figure)
	var goal_text := "Mission complete! ★ %d" % SaveService.active_points() if done else "Clear all 30 levels to unlock the Mastery!"
	var stext := UIKit.wrap_label(goal_text, 20, Color("#FFF6E0"), HORIZONTAL_ALIGNMENT_LEFT)
	stext.custom_minimum_size = Vector2(230, 0)
	stext.mouse_filter = Control.MOUSE_FILTER_IGNORE
	srow.add_child(stext)


func _build_stage() -> void:
	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_nodes_layer = Control.new()
	_nodes_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_nodes_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_nodes_layer)

func _build_tabs() -> void:
	var bar := PanelContainer.new()
	var style: StyleBoxFlat
	if _is_storybook() or _person_storybook:
		style = StyleBoxFlat.new()
		style.bg_color = Color(PARCH.r, PARCH.g, PARCH.b, 0.94)
		style.border_color = MAP_GOLD
		style.set_border_width_all(3)
		style.set_corner_radius_all(16)
		style.anti_aliasing = true
		style.shadow_color = Color(0.18, 0.10, 0.04, 0.26)
		style.shadow_size = 10
		style.shadow_offset = Vector2(0, 4)
	else:
		style = UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.80)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	if not (_is_storybook() or _person_storybook):
		style.border_color = Color(1, 1, 1, 0.16)
	bar.add_theme_stylebox_override("panel", style)
	bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	if _river_storybook or _person_storybook:
		bar.offset_left = -330
		bar.offset_right = 330
		bar.offset_top = 188
		bar.offset_bottom = 240
	else:
		bar.offset_left = -650
		bar.offset_right = 650
		bar.offset_top = 120
		bar.offset_bottom = 242
	add_child(bar)
	_tabs = HBoxContainer.new()
	_tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	_tabs.add_theme_constant_override("separation", 8)
	bar.add_child(_tabs)
	for i in range(_sessions.size()):
		var sess: Dictionary = _sessions[i]
		var label := "BAND %d · LEVELS %d–%d" % [i + 1, int(sess.get("level_start", 0)), int(sess.get("level_end", 0))]
		var button := Button.new()
		button.text = label
		button.name = "Band%d" % (i + 1)
		button.custom_minimum_size = Vector2(205, 54) if (_river_storybook or _person_storybook) else Vector2(390, 100)
		button.add_theme_font_size_override("font_size", UIKit.scaled_font_size(20))
		UIKit.apply_font(button, true)
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_on_band.bind(i))
		_tabs.add_child(button)
		_style_tab_button(button, i)

## Applies the active/cleared/locked look for one band tab. Called on build and
## again on every refresh so the highlight follows the band the player opened.
func _style_tab_button(button: Button, index: int) -> void:
	if button == null or index < 0 or index >= _sessions.size():
		return
	var sess: Dictionary = _sessions[index]
	var unlocked := Progress.session_unlocked(sess)
	var done := SaveService.session_complete(sess)
	var active := index == _band
	if _is_storybook() or _person_storybook:
		button.add_theme_stylebox_override("normal", _tab_style_river_storybook(active, done, unlocked))
		button.add_theme_stylebox_override("hover", _tab_style_river_storybook(true, done, unlocked))
		button.add_theme_stylebox_override("focus", _tab_style_river_storybook(active, done, unlocked))
		button.add_theme_stylebox_override("pressed", _tab_style_river_storybook(true, done, unlocked))
	else:
		button.add_theme_stylebox_override("normal", _tab_style(active, done, unlocked))
		button.add_theme_stylebox_override("hover", _tab_style(true, done, unlocked))
		button.add_theme_stylebox_override("focus", _tab_style(active, done, unlocked))
		button.add_theme_stylebox_override("pressed", _tab_style(true, done, unlocked))
	var text_color: Color
	if _is_storybook() or _person_storybook:
		if active:
			text_color = INK_BROWN
		elif done:
			text_color = UIKit.CREAM
		elif unlocked:
			text_color = INK_BROWN
		else:
			text_color = Color(0.33, 0.27, 0.20, 0.55)
	else:
		text_color = UIKit.NAVY if active else (UIKit.WHITE if unlocked else Color(1, 1, 1, 0.45))
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", INK_BROWN if (_is_storybook() or _person_storybook) else (UIKit.NAVY if unlocked else Color(1, 1, 1, 0.6)))
	button.add_theme_color_override("font_disabled_color", Color(0.33, 0.27, 0.20, 0.45) if (_is_storybook() or _person_storybook) else Color(1, 1, 1, 0.35))
	button.disabled = not unlocked

func _tab_style(active: bool, done: bool, unlocked: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	if active:
		box.bg_color = UIKit.WHITE
	elif unlocked:
		box.bg_color = Color(1, 1, 1, 0.14)
	else:
		box.bg_color = Color(1, 1, 1, 0.05)
	if done and not active:
		box.bg_color = Color(UIKit.JUNGLE, 0.55)
	box.border_color = Color(1, 1, 1, 0.22)
	box.set_border_width_all(2 if active else 0)
	box.set_corner_radius_all(999)
	box.anti_aliasing = true
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	if active:
		box.shadow_color = Color(0.02, 0.06, 0.16, 0.22)
		box.shadow_size = 10
		box.shadow_offset = Vector2(0, 4)
	return box

func _tab_style_river_storybook(active: bool, done: bool, unlocked: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	if active:
		box.bg_color = PARCH_LIGHT
	elif done:
		box.bg_color = MAP_JUNGLE
	elif unlocked:
		box.bg_color = Color("#DCC194")
	else:
		box.bg_color = Color("#C9B78F")
	box.border_color = MAP_GOLD if active else WOOD
	box.set_border_width_all(3 if active else 2)
	box.set_corner_radius_all(12)
	box.anti_aliasing = true
	box.content_margin_left = 22
	box.content_margin_right = 22
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	box.shadow_color = Color(0.18, 0.10, 0.04, 0.24)
	box.shadow_size = 8 if active else 4
	box.shadow_offset = Vector2(0, 4 if active else 2)
	return box

func _on_band(index: int) -> void:
	var sess: Dictionary = _sessions[index]
	if not Progress.session_unlocked(sess):
		AudioManager.play_wrong()
		show_toast("Finish the previous band to unlock these levels.", UIKit.ORANGE)
		return
	AudioManager.play_click()
	_band = index
	_refresh()

func _refresh() -> void:
	for child in _nodes_layer.get_children():
		_nodes_layer.remove_child(child)
		child.queue_free()
	if _info:
		_info.queue_free()
		_info = null
	if _band < 0 or _band >= _sessions.size():
		return
	if _tabs:
		for i in range(_tabs.get_child_count()):
			_style_tab_button(_tabs.get_child(i) as Button, i)
	var sess: Dictionary = _sessions[_band]
	var questions := Content.session_questions(sess)
	var env := Content.figure_environment(_figure)
	var points: Array = NODE_LAYOUT.get(env, NODE_LAYOUT["jungle"])
	if _river_storybook:
		_build_river_signs()
	elif _jungle_storybook:
		_build_trail_dots(points, true)
		_build_jungle_signs()
	elif _person_storybook:
		_build_trail_dots(points, false)
		_build_person_destinations()
	else:
		# dotted path between nodes
		for i in range(points.size() - 1):
			var a: Vector2 = points[i]
			var b: Vector2 = points[i + 1]
			for step in range(1, 7):
				var t := float(step) / 7.0
				var p := a.lerp(b, t)
				var dot := PanelContainer.new()
				var ds := StyleBoxFlat.new()
				ds.bg_color = Color(1, 1, 1, 0.85)
				ds.set_corner_radius_all(999)
				ds.set_border_width_all(0)
				ds.shadow_color = Color(0.02, 0.08, 0.16, 0.22)
				ds.shadow_size = 6
				ds.shadow_offset = Vector2(0, 2)
				dot.add_theme_stylebox_override("panel", ds)
				dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
				place_at(dot, p.x, p.y, 14, 14)
				_nodes_layer.add_child(dot)
	# nodes — larger hit area (108px) for thumb comfort; locked discs muted but tappable for feedback
	for i in range(questions.size()):
		var q: Dictionary = questions[i]
		var state := Progress.node_state(q)
		var accent := Content.figure_color(_figure)
		var p: Vector2 = points[i % points.size()]
		if _river_storybook or _jungle_storybook or _person_storybook:
			var marker := _make_marker(i + 1, state, "jungle" if (_jungle_storybook or _person_storybook) else "river")
			if _river_storybook:
				place_at(marker, p.x, p.y, 196, 176)
			else:
				place_at(marker, p.x, p.y, 108, 108)
			_nodes_layer.add_child(marker)
			marker.pressed.connect(_on_node.bind(q))
			if state == "next":
				var glow := marker.get_node_or_null("Glow") as TextureRect
				if glow:
					var tw := create_tween().set_loops()
					tw.tween_property(glow, "modulate:a", 1.0, 0.85).set_trans(Tween.TRANS_SINE)
					tw.tween_property(glow, "modulate:a", 0.45, 0.95).set_trans(Tween.TRANS_SINE)
		else:
			var disc_state := "locked"
			if state == "cleared":
				disc_state = "cleared"
			elif state == "next":
				disc_state = "next"
			var disc := UIKit.make_node_disc(str(i + 1), disc_state, accent, 108.0)
			disc.name = "Node%d" % (i + 1)
			place_at(disc, p.x, p.y, 108, 108)
			_nodes_layer.add_child(disc)
			disc.pressed.connect(_on_node.bind(q))
			# Locked nodes stay enabled for toast feedback (preserves _on_node lock handling)
			if disc.disabled and state == "locked":
				disc.disabled = false
			if state == "next":
				var tween := create_tween().set_loops()
				tween.tween_property(disc, "scale", Vector2(1.1, 1.1), 0.7).set_trans(Tween.TRANS_SINE)
				tween.tween_property(disc, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)
	# per-band info label
	var info_text := "%s · %d / %d cleared in this band" % [
		String(sess.get("title", "")),
		SaveService.session_cleared_count(sess),
		questions.size()]
	_info = _build_info_strip(info_text)

## Metaphor Progress panel (target bottom-right): wooden board with title,
## progress bar, star count, and the Proceed / World Map / Open Hub actions
## (names preserved from the classic footer/signs). Rebuilt every refresh via
## _build_info_strip, so counts always reflect saved progress.
func _build_metaphor_progress_panel(_text: String) -> Control:
	var sess: Dictionary = _sessions[_band] if _band >= 0 and _band < _sessions.size() else {}
	var total := 10
	var cleared := 0
	if not sess.is_empty():
		var qs := Content.session_questions(sess)
		total = maxi(1, qs.size())
		cleared = SaveService.session_cleared_count(sess)

	var panel := PanelContainer.new()
	panel.name = "BandInfo"
	panel.anchor_left = 0.728
	panel.anchor_right = 0.988
	panel.anchor_top = 0.780
	panel.anchor_bottom = 0.982
	var pstyle := _wood_sign_style(Color("#E3B96F"), false)
	pstyle.content_margin_left = 20
	pstyle.content_margin_right = 20
	pstyle.content_margin_top = 12
	pstyle.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", pstyle)
	add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(vb)

	var title := UIKit.make_display("Progress", 24, INK_BROWN, HORIZONTAL_ALIGNMENT_CENTER)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(title)

	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 10)
	brow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(brow)
	var bar := ProgressBar.new()
	bar.name = "MetaphorProgressBar"
	bar.min_value = 0
	bar.max_value = total
	bar.value = cleared
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(210, 26)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#6B4423")
	track.set_corner_radius_all(999)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#E7C93C")
	fill.set_corner_radius_all(999)
	bar.add_theme_stylebox_override("background", track)
	bar.add_theme_stylebox_override("fill", fill)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brow.add_child(bar)
	_river_progress_bar = bar
	var star := TextureRect.new()
	star.texture = load(STAR_ICON) as Texture2D
	star.custom_minimum_size = Vector2(34, 34)
	star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brow.add_child(star)
	_river_progress_count = UIKit.make_display("%d / %d" % [cleared, total], 26, INK_BROWN, HORIZONTAL_ALIGNMENT_LEFT)
	_river_progress_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brow.add_child(_river_progress_count)

	var proceed := Button.new()
	proceed.name = "ProceedSign"
	proceed.text = "PROCEED TO PERSONIFICATION"
	proceed.custom_minimum_size = Vector2(0, 44)
	proceed.add_theme_stylebox_override("normal", _wood_sign_style(WOOD, false))
	proceed.add_theme_stylebox_override("hover", _wood_sign_style(WOOD, true))
	proceed.add_theme_stylebox_override("focus", _wood_sign_style(WOOD, true))
	proceed.add_theme_stylebox_override("pressed", _wood_sign_style(WOOD.darkened(0.12), false))
	proceed.add_theme_font_override("font", UIKit.display_font())
	proceed.add_theme_font_size_override("font_size", UIKit.scaled_font_size(17))
	proceed.add_theme_color_override("font_color", Color("#FFF3D4"))
	proceed.add_theme_color_override("font_hover_color", Color.WHITE)
	proceed.add_theme_color_override("font_outline_color", WOOD_DARK)
	proceed.add_theme_constant_override("outline_size", 4)
	proceed.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	proceed.pressed.connect(_on_proceed)
	vb.add_child(proceed)

	var arow := HBoxContainer.new()
	arow.alignment = BoxContainer.ALIGNMENT_CENTER
	arow.add_theme_constant_override("separation", 10)
	vb.add_child(arow)
	var map_btn := UIKit.make_button("WORLD MAP", "light", 19)
	map_btn.name = "WorldMapButton"
	map_btn.custom_minimum_size = Vector2(205, 48)
	map_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	arow.add_child(map_btn)
	var open_btn := UIKit.make_button("OPEN HUB", "orange", 19)
	open_btn.name = "OpenHubButton"
	open_btn.custom_minimum_size = Vector2(205, 48)
	open_btn.pressed.connect(_open_current_hub)
	arow.add_child(open_btn)
	return panel


func _build_info_strip(text: String) -> Control:
	if _river_storybook:
		return _build_metaphor_progress_panel(text)
	if _person_storybook:
		# Parchment pill just above the footer: band progress without covering
		# the castle landmark at map center.
		var m := safe_margins()
		var panel := PanelContainer.new()
		panel.name = "BandInfo"
		panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		panel.offset_left = -390
		panel.offset_right = 390
		panel.offset_top = -(m.bottom + 176)
		panel.offset_bottom = -(m.bottom + 128)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var box := StyleBoxFlat.new()
		box.bg_color = Color(PARCH.r, PARCH.g, PARCH.b, 0.94)
		box.border_color = MAP_GOLD
		box.set_border_width_all(2)
		box.set_corner_radius_all(999)
		box.anti_aliasing = true
		box.content_margin_left = 18
		box.content_margin_right = 18
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		box.shadow_color = Color(0.18, 0.10, 0.04, 0.18)
		box.shadow_size = 6
		box.shadow_offset = Vector2(0, 3)
		panel.add_theme_stylebox_override("panel", box)
		var label := UIKit.make_label(text, 20, INK_BROWN, HORIZONTAL_ALIGNMENT_CENTER)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(label)
		add_child(panel)
		return panel
	if _is_storybook():
		var panel := PanelContainer.new()
		panel.name = "BandInfo"
		panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
		panel.offset_left = -300
		panel.offset_right = 300
		panel.offset_top = 252
		panel.offset_bottom = 296
		var box := StyleBoxFlat.new()
		box.bg_color = Color(PARCH.r, PARCH.g, PARCH.b, 0.94)
		box.border_color = MAP_GOLD
		box.set_border_width_all(2)
		box.set_corner_radius_all(999)
		box.anti_aliasing = true
		box.content_margin_left = 18
		box.content_margin_right = 18
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		box.shadow_color = Color(0.18, 0.10, 0.04, 0.18)
		box.shadow_size = 6
		box.shadow_offset = Vector2(0, 3)
		panel.add_theme_stylebox_override("panel", box)
		var label := UIKit.make_label(text, 20, INK_BROWN, HORIZONTAL_ALIGNMENT_CENTER)
		label.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.0))
		panel.add_child(label)
		add_child(panel)
		return panel
	var label2 := UIKit.make_label(text, 22, UIKit.WHITE)
	label2.add_theme_color_override("font_outline_color", Color(0.02, 0.09, 0.18, 0.75))
	label2.add_theme_constant_override("outline_size", 6)
	label2.set_anchors_preset(Control.PRESET_CENTER_TOP)
	label2.offset_left = -520
	label2.offset_right = 520
	label2.offset_top = 252
	label2.offset_bottom = 288
	add_child(label2)
	return label2

## Metaphor river decor (target design): dotted white route between the
## island levels, explorer boy standing in a wooden boat at left. The
## PROCEED TO PERSONIFICATION action lives in the Progress panel
## (_build_info_strip / _build_metaphor_progress_panel).
func _build_river_signs() -> void:
	_build_trail_dots(NODE_LAYOUT["river"], false)

	var boy := TextureRect.new()
	boy.name = "BoatExplorer"
	boy.texture = load(EXPLORER_BOY) as Texture2D
	boy.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	boy.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	boy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boy.anchor_left = 0.040
	boy.anchor_right = 0.205
	boy.anchor_top = 0.285
	boy.anchor_bottom = 0.650
	_nodes_layer.add_child(boy)

	var boat := TextureRect.new()
	boat.name = "WoodenBoat"
	boat.texture = load(BOAT_HULL) as Texture2D
	boat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	boat.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	boat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boat.anchor_left = 0.010
	boat.anchor_right = 0.250
	boat.anchor_top = 0.465
	boat.anchor_bottom = 0.695
	_nodes_layer.add_child(boat)

	# Boat tap target keeps the START sign contract (toast hint).
	var start := Button.new()
	start.name = "StartSign"
	start.text = ""
	start.flat = true
	for state in ["normal", "hover", "focus", "pressed"]:
		start.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	start.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	start.pressed.connect(func():
		AudioManager.play_click()
		show_toast("All aboard, Explorer! Tap Level 1 to start the river journey.", RIVER_ACCENT))
	place_at(start, 0.130, 0.560, 420, 280)
	_nodes_layer.add_child(start)

## Dotted trail dots along a polyline of fractional points (jungle map).
func _build_trail_dots(points: Array, include_ends: bool) -> void:
	var full: Array = []
	if include_ends:
		full.append(JUNGLE_START_PT)
	full.append_array(points)
	if include_ends:
		full.append(JUNGLE_END_PT)
	for i in range(full.size() - 1):
		var a: Vector2 = full[i]
		var b: Vector2 = full[i + 1]
		var dist := Vector2((b.x - a.x) * 1920.0, (b.y - a.y) * 1080.0).length()
		var steps := maxi(3, int(dist / 58.0))
		for step in range(1, steps):
			var t := float(step) / float(steps)
			var p := a.lerp(b, t)
			var dot := PanelContainer.new()
			var ds := StyleBoxFlat.new()
			ds.bg_color = Color(1, 0.98, 0.92, 0.95)
			ds.set_corner_radius_all(999)
			ds.border_color = Color("#8A6238")
			ds.set_border_width_all(3)
			ds.shadow_color = Color(0.10, 0.06, 0.02, 0.30)
			ds.shadow_size = 5
			ds.shadow_offset = Vector2(0, 2)
			dot.add_theme_stylebox_override("panel", ds)
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			place_at(dot, p.x, p.y, 17, 17)
			_nodes_layer.add_child(dot)

func _wood_sign_style(bg: Color, hovered: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg.lightened(0.08) if hovered else bg
	box.border_color = WOOD_DARK
	box.set_border_width_all(4)
	box.set_corner_radius_all(14)
	box.anti_aliasing = true
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 6
	box.content_margin_bottom = 6
	box.shadow_color = Color(0.10, 0.06, 0.02, 0.35)
	box.shadow_size = 10
	box.shadow_offset = Vector2(0, 4)
	return box

## Tropical jungle signs: compass rose (top-right), wooden START arrow sign
## (lower-left) and the PROCEED TO OCEAN PART destination sign (lower-right).
## PROCEED reuses _on_proceed, preserving the existing next-stage behaviour.
func _build_jungle_signs() -> void:
	var compass := TextureRect.new()
	compass.name = "CompassRose"
	if ResourceLoader.exists(JUNGLE_COMPASS):
		compass.texture = load(JUNGLE_COMPASS)
	compass.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	compass.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	compass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place_at(compass, 0.94, 0.205, 150, 150)
	_nodes_layer.add_child(compass)

	var start := Button.new()
	start.name = "StartSign"
	start.text = "START"
	start.add_theme_stylebox_override("normal", _wood_sign_style(WOOD, false))
	start.add_theme_stylebox_override("hover", _wood_sign_style(WOOD, true))
	start.add_theme_stylebox_override("focus", _wood_sign_style(WOOD, true))
	start.add_theme_stylebox_override("pressed", _wood_sign_style(WOOD.darkened(0.12), false))
	start.add_theme_font_override("font", UIKit.display_font())
	start.add_theme_font_size_override("font_size", UIKit.scaled_font_size(30))
	start.add_theme_color_override("font_color", Color.WHITE)
	start.add_theme_color_override("font_hover_color", Color.WHITE)
	start.add_theme_color_override("font_pressed_color", PARCH_LIGHT)
	start.add_theme_color_override("font_outline_color", WOOD_DARK)
	start.add_theme_constant_override("outline_size", 6)
	start.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	start.pressed.connect(func():
		AudioManager.play_click()
		show_toast("Here's the jungle trail, Explorer. Tap Level 1 to begin!", MAP_GOLD))
	place_at(start, JUNGLE_START_PT.x, JUNGLE_START_PT.y, 250, 104)
	_nodes_layer.add_child(start)

	var proceed := Button.new()
	proceed.name = "ProceedSign"
	proceed.text = "PROCEED TO\nOCEAN PART"
	proceed.add_theme_stylebox_override("normal", _wood_sign_style(WOOD, false))
	proceed.add_theme_stylebox_override("hover", _wood_sign_style(WOOD, true))
	proceed.add_theme_stylebox_override("focus", _wood_sign_style(WOOD, true))
	proceed.add_theme_stylebox_override("pressed", _wood_sign_style(WOOD.darkened(0.12), false))
	proceed.add_theme_font_override("font", UIKit.display_font())
	proceed.add_theme_font_size_override("font_size", UIKit.scaled_font_size(27))
	proceed.add_theme_color_override("font_color", Color("#FFF3D4"))
	proceed.add_theme_color_override("font_hover_color", Color.WHITE)
	proceed.add_theme_color_override("font_pressed_color", PARCH)
	proceed.add_theme_color_override("font_outline_color", WOOD_DARK)
	proceed.add_theme_constant_override("outline_size", 5)
	proceed.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	proceed.pressed.connect(_on_proceed)
	var arrow := TextureRect.new()
	arrow.name = "ProceedArrow"
	if ResourceLoader.exists(JUNGLE_ARROW):
		arrow.texture = load(JUNGLE_ARROW)
	arrow.modulate = Color(0.45, 0.80, 1.0)
	arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arrow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arrow.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	arrow.offset_left = -84
	arrow.offset_right = -14
	arrow.offset_top = -24
	arrow.offset_bottom = 24
	proceed.add_child(arrow)
	place_at(proceed, JUNGLE_END_PT.x, JUNGLE_END_PT.y, 360, 122)
	_nodes_layer.add_child(proceed)

func _make_river_marker(number: int, state: String) -> Button:
	return _make_marker(number, state, "river")

func _make_marker(number: int, state: String, kind: String) -> Button:
	if kind == "river":
		return _make_river_island(number, state)
	var button := Button.new()
	button.name = "Node%d" % number
	button.custom_minimum_size = Vector2(108, 108)
	button.flat = true
	for style_name in ["normal", "hover", "focus", "pressed", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	# Current level: soft glow behind the medallion.
	if state == "next":
		var glow := TextureRect.new()
		glow.name = "Glow"
		glow.texture = load(JUNGLE_MARKER_GLOW if kind == "jungle" else RIVER_MARKER_GLOW)
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		glow.set_anchors_preset(Control.PRESET_FULL_RECT)
		glow.offset_left = -26
		glow.offset_top = -26
		glow.offset_right = 26
		glow.offset_bottom = 26
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.modulate.a = 0.85
		button.add_child(glow)

	var face := TextureRect.new()
	face.name = "Face"
	face.texture = load("%s/%s_marker_%s.png" % [MARKER_DIR, kind, state])
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.set_anchors_preset(Control.PRESET_FULL_RECT)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(face)

	var num := Label.new()
	num.text = str(number)
	num.set_anchors_preset(Control.PRESET_FULL_RECT)
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	num.add_theme_font_override("font", UIKit.display_font())
	num.add_theme_font_size_override("font_size", 44)
	var num_color := INK_BROWN
	var outline_color := Color(1, 0.97, 0.86, 0.55)
	if state == "cleared":
		num_color = Color("#FFF3D0")
		outline_color = Color(0.10, 0.24, 0.13, 0.75)
	elif state == "locked":
		num_color = Color("#5A4830")
		outline_color = Color(1, 0.97, 0.88, 0.55)
	num.add_theme_color_override("font_color", num_color)
	num.add_theme_color_override("font_outline_color", outline_color)
	num.add_theme_constant_override("outline_size", 3)
	button.add_child(num)

	if state == "cleared":
		var star := TextureRect.new()
		star.name = "Star"
		star.texture = load("res://assets/art/world_map/ui/icon_star.png")
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		star.offset_left = -54
		star.offset_top = -16
		star.offset_right = -2
		star.offset_bottom = 36
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(star)
	elif state == "locked":
		var lock := TextureRect.new()
		lock.name = "Lock"
		lock.texture = load("res://assets/art/world_map/ui/icon_lock.png")
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		lock.offset_left = -54
		lock.offset_top = -54
		lock.offset_right = 2
		lock.offset_bottom = 2
		lock.modulate = Color(0.58, 0.45, 0.28)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(lock)

	UIKit.add_press_animation(button)
	UIKit.add_hover_lift(button)
	return button

## Metaphor island marker (target design): rocky floating island with a
## grassy top, open book emblem and big number. State children keep the
## storybook contracts (Glow for next, Star for cleared, Lock for locked).
func _make_river_island(number: int, state: String) -> Button:
	var button := Button.new()
	button.name = "Node%d" % number
	button.custom_minimum_size = Vector2(196, 176)
	button.flat = true
	for style_name in ["normal", "hover", "focus", "pressed", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	if state == "next":
		var glow := TextureRect.new()
		glow.name = "Glow"
		glow.texture = load(RIVER_MARKER_GLOW) as Texture2D
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		glow.set_anchors_preset(Control.PRESET_FULL_RECT)
		glow.offset_left = -34
		glow.offset_top = -34
		glow.offset_right = 34
		glow.offset_bottom = 34
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.modulate.a = 0.85
		button.add_child(glow)

	var dim := Color(0.72, 0.72, 0.72) if state == "locked" else Color.WHITE

	var rock := Panel.new()
	rock.name = "Rock"
	rock.offset_left = -90
	rock.offset_top = 8
	rock.offset_right = 90
	rock.offset_bottom = 88
	rock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rock_style := StyleBoxFlat.new()
	rock_style.bg_color = Color("#8A9BA3")
	rock_style.border_color = Color("#54656E")
	rock_style.set_border_width_all(4)
	rock_style.set_corner_radius_all(999)
	rock_style.shadow_color = Color(0.05, 0.10, 0.14, 0.35)
	rock_style.shadow_size = 10
	rock_style.shadow_offset = Vector2(0, 5)
	rock.add_theme_stylebox_override("panel", rock_style)
	rock.modulate = dim
	button.add_child(rock)

	var shade := Panel.new()
	shade.offset_left = -90
	shade.offset_top = 46
	shade.offset_right = 90
	shade.offset_bottom = 88
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shade_style := StyleBoxFlat.new()
	shade_style.bg_color = Color("#6E7F88")
	shade_style.set_corner_radius_all(999)
	shade.add_theme_stylebox_override("panel", shade_style)
	shade.modulate = dim
	button.add_child(shade)

	var grass := Panel.new()
	grass.name = "GrassTop"
	grass.offset_left = -78
	grass.offset_top = -12
	grass.offset_right = 78
	grass.offset_bottom = 36
	grass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grass_style := StyleBoxFlat.new()
	grass_style.bg_color = Color("#63B354") if state != "locked" else Color("#8FA38A")
	grass_style.border_color = Color("#2F6B2C") if state != "locked" else Color("#5D6B5D")
	grass_style.set_border_width_all(3)
	grass_style.set_corner_radius_all(999)
	grass.add_theme_stylebox_override("panel", grass_style)
	button.add_child(grass)

	var book := TextureRect.new()
	book.name = "Face"
	var atlas := AtlasTexture.new()
	atlas.atlas = load(BOOK_DISC) as Texture2D
	atlas.region = Rect2(84, 88, 88, 88)
	atlas.filter_clip = true
	book.texture = atlas
	book.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	book.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	book.offset_left = -47
	book.offset_top = -80
	book.offset_right = 47
	book.offset_bottom = 14
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if state == "locked":
		book.modulate = Color(0.62, 0.62, 0.62)
	button.add_child(book)

	var num := Label.new()
	num.text = str(number)
	num.set_anchors_preset(Control.PRESET_CENTER)
	num.offset_left = -50
	num.offset_top = -46
	num.offset_right = 50
	num.offset_bottom = 6
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	num.add_theme_font_override("font", UIKit.display_font())
	num.add_theme_font_size_override("font_size", 50)
	num.add_theme_color_override("font_color", Color.WHITE if state != "locked" else Color("#D8D2C2"))
	num.add_theme_color_override("font_outline_color", Color("#4A2C0E") if state != "locked" else Color("#5A4830"))
	num.add_theme_constant_override("outline_size", 9)
	button.add_child(num)

	if state == "cleared":
		var star := TextureRect.new()
		star.name = "Star"
		star.texture = load(STAR_ICON) as Texture2D
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
		star.offset_left = -64
		star.offset_top = -62
		star.offset_right = -12
		star.offset_bottom = -10
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(star)
	elif state == "locked":
		var lock := TextureRect.new()
		lock.name = "Lock"
		lock.texture = load("res://assets/art/world_map/ui/icon_lock.png") as Texture2D
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
		lock.offset_left = -62
		lock.offset_top = -34
		lock.offset_right = -10
		lock.offset_bottom = 18
		lock.modulate = Color(0.58, 0.45, 0.28)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(lock)

	UIKit.add_press_animation(button)
	UIKit.add_hover_lift(button)
	return button


## ---------------------------------------------------------------------------
## Personification destinations (storybook redesign). Each destination covers
## six consecutive existing personification levels over the full 30-level
## figure, in adventure order. Stars/lock/current state come straight from
## the existing Progress/SaveService question states — no new save data.
func _person_destination_questions(idx: int) -> Array:
	var dest: Dictionary = PERSON_DESTINATIONS[idx]
	var first := int(dest.get("first", 1))
	var out: Array = []
	for lvl in range(first, first + 6):
		var q := Content.question("personification", lvl)
		if not q.is_empty():
			out.append(q)
	return out


func _person_destination_state(idx: int) -> Dictionary:
	var qs := _person_destination_questions(idx)
	var cleared := 0
	var current := false
	for q in qs:
		var st := Progress.node_state(q)
		if st == "cleared":
			cleared += 1
		elif st == "next":
			current = true
	var locked := cleared == 0 and not current and not qs.is_empty()
	return {
		"cleared": cleared,
		"total": qs.size(),
		"locked": locked,
		"current": current,
		"complete": not qs.is_empty() and cleared >= qs.size(),
	}


func _build_person_destinations() -> void:
	for i in range(PERSON_DESTINATIONS.size()):
		var dest: Dictionary = PERSON_DESTINATIONS[i]
		var state := _person_destination_state(i)
		var btn := _make_person_destination(i, dest, state)
		var pos: Vector2 = dest.get("pos", Vector2(0.5, 0.5))
		place_at(btn, pos.x, pos.y, 330, 240)
		_nodes_layer.add_child(btn)
		btn.pressed.connect(_on_person_destination.bind(i))
		if bool(state.get("current", false)):
			var glow := btn.get_node_or_null("Glow") as TextureRect
			if glow:
				var tw := create_tween().set_loops()
				tw.tween_property(glow, "modulate:a", 1.0, 0.85).set_trans(Tween.TRANS_SINE)
				tw.tween_property(glow, "modulate:a", 0.45, 0.95).set_trans(Tween.TRANS_SINE)


func _make_person_destination(idx: int, dest: Dictionary, state: Dictionary) -> Button:
	var accent: Color = dest.get("accent", MAP_GOLD)
	var locked := bool(state.get("locked", false))
	var current := bool(state.get("current", false))
	var complete := bool(state.get("complete", false))
	var cleared := int(state.get("cleared", 0))
	var total := maxi(1, int(state.get("total", 6)))

	var button := Button.new()
	button.name = "Destination%d" % (idx + 1)
	button.custom_minimum_size = Vector2(330, 240)
	button.flat = true
	for style_name in ["normal", "hover", "focus", "pressed", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	if current:
		var glow := TextureRect.new()
		glow.name = "Glow"
		glow.texture = load(RIVER_MARKER_GLOW) as Texture2D
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		glow.set_anchors_preset(Control.PRESET_FULL_RECT)
		glow.offset_left = -30
		glow.offset_top = -46
		glow.offset_right = 30
		glow.offset_bottom = 30
		glow.modulate.a = 0.85
		button.add_child(glow)

	# Gold ring framing the painted landmark in the background artwork.
	var ring := Panel.new()
	ring.name = "Ring"
	ring.set_anchors_preset(Control.PRESET_CENTER)
	ring.offset_left = -84
	ring.offset_right = 84
	ring.offset_top = -118
	ring.offset_bottom = 50
	var ring_style := StyleBoxFlat.new()
	if locked:
		ring_style.bg_color = Color(0.45, 0.42, 0.36, 0.22)
		ring_style.border_color = Color("#8A7A63")
	elif current or complete:
		ring_style.bg_color = Color(1, 1, 1, 0.10)
		ring_style.border_color = MAP_GOLD_LIGHT
	else:
		ring_style.bg_color = Color(1, 1, 1, 0.08)
		ring_style.border_color = accent
	ring_style.set_border_width_all(6 if (current or complete) else 5)
	ring_style.set_corner_radius_all(999)
	ring_style.shadow_color = Color(0.08, 0.10, 0.04, 0.35)
	ring_style.shadow_size = 10
	ring_style.shadow_offset = Vector2(0, 4)
	ring.add_theme_stylebox_override("panel", ring_style)
	button.add_child(ring)

	# Wooden name plaque with star progress for this destination's levels.
	var plaque := PanelContainer.new()
	plaque.name = "Plaque"
	plaque.anchor_left = 0.0
	plaque.anchor_right = 1.0
	plaque.anchor_top = 1.0
	plaque.anchor_bottom = 1.0
	plaque.offset_left = 8
	plaque.offset_right = -8
	plaque.offset_top = -122
	plaque.offset_bottom = -6
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color("#6E5B43") if locked else Color("#7A4A21")
	pstyle.border_color = WOOD_DARK
	pstyle.set_border_width_all(3)
	pstyle.set_corner_radius_all(14)
	pstyle.anti_aliasing = true
	pstyle.shadow_color = Color(0.10, 0.06, 0.02, 0.35)
	pstyle.shadow_size = 10
	pstyle.shadow_offset = Vector2(0, 4)
	pstyle.content_margin_left = 12
	pstyle.content_margin_right = 12
	pstyle.content_margin_top = 8
	pstyle.content_margin_bottom = 8
	plaque.add_theme_stylebox_override("panel", pstyle)
	button.add_child(plaque)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	plaque.add_child(vb)
	var num := UIKit.make_label("DESTINATION %02d" % (idx + 1), 15, MAP_GOLD_LIGHT if not locked else Color("#C9BBA4"), HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(num)
	var dname := UIKit.make_display(String(dest.get("name", "")), 21, Color("#FFF3D4") if not locked else Color("#D8CBB2"), HORIZONTAL_ALIGNMENT_CENTER)
	dname.add_theme_color_override("font_outline_color", WOOD_DARK)
	dname.add_theme_constant_override("outline_size", 4)
	dname.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(dname)

	var srow := HBoxContainer.new()
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 3)
	vb.add_child(srow)
	for s in range(total):
		var star := TextureRect.new()
		star.texture = load(STAR_ICON) as Texture2D
		star.custom_minimum_size = Vector2(24, 24)
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.modulate = Color.WHITE if s < cleared else Color(0.42, 0.38, 0.30, 0.55)
		srow.add_child(star)
	var count := UIKit.make_label("%d/%d" % [cleared, total], 17, Color("#FFF3D4") if not locked else Color("#C9BBA4"), HORIZONTAL_ALIGNMENT_LEFT)
	srow.add_child(count)

	if locked:
		var lock := TextureRect.new()
		lock.name = "Lock"
		lock.texture = load("res://assets/art/world_map/ui/icon_lock.png") as Texture2D
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.set_anchors_preset(Control.PRESET_CENTER)
		lock.offset_left = 30
		lock.offset_right = 84
		lock.offset_top = -134
		lock.offset_bottom = -80
		button.add_child(lock)
	elif complete:
		var badge := TextureRect.new()
		badge.name = "StarBadge"
		badge.texture = load(STAR_ICON) as Texture2D
		badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge.set_anchors_preset(Control.PRESET_CENTER)
		badge.offset_left = 44
		badge.offset_right = 102
		badge.offset_top = -154
		badge.offset_bottom = -96
		button.add_child(badge)

	_set_mouse_ignore_recursive(button)
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	UIKit.add_press_animation(button)
	UIKit.add_hover_lift(button)
	return button


func _set_mouse_ignore_recursive(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_set_mouse_ignore_recursive(child)


## Destination tap: enter at the destination's first uncleared level through
## the existing node flow (Session Hub -> Mini Lesson -> Challenges). A fully
## cleared destination replays from its first level; a locked destination
## gives feedback and stays on the map.
func _on_person_destination(idx: int) -> void:
	var qs := _person_destination_questions(idx)
	if qs.is_empty():
		return
	var target: Dictionary = qs[0]
	for q in qs:
		if not SaveService.is_cleared(String(q.get("question_id", ""))):
			target = q
			break
	if Progress.node_state(target) == "locked":
		AudioManager.play_wrong()
		show_toast("Clear the earlier levels first, Explorer.", UIKit.ORANGE)
		return
	_on_node(target)


func _on_proceed() -> void:
	if _band < 0 or _band >= _sessions.size():
		return
	var sess: Dictionary = _sessions[_band]
	var next_label := "OCEAN PATH"
	var in_text := "Clear all ten levels in this band to chart the Ocean Path."
	if _figure == "metaphor":
		next_label = "PERSONIFICATION"
		in_text = "Clear all ten levels in this band to reach the Personification figure."
	if not SaveService.session_complete(sess):
		AudioManager.play_wrong()
		show_toast(in_text, UIKit.ORANGE)
		return
	AudioManager.play_select()
	if _band + 1 < _sessions.size():
		var next_sess: Dictionary = _sessions[_band + 1]
		if Progress.session_unlocked(next_sess):
			_band += 1
			_refresh()
			return
	show_toast("%s! Return to the Adventure Map to continue." % next_label, MAP_GOLD)
	change_scene("res://scenes/world_map/world_map.tscn")

func _on_node(q: Dictionary) -> void:
	var state := Progress.node_state(q)
	if state == "locked":
		AudioManager.play_wrong()
		show_toast("Clear the earlier levels first, Explorer.", UIKit.ORANGE)
		return
	AudioManager.play_select()
	Flow.set_session(int(q.get("session", 1)))
	Flow.entry_level = int(q.get("level", 1))
	change_scene("res://scenes/session_hub/session_hub.tscn")

## Metaphor bottom-left wooden nav buttons (target design): Explorer Bag /
## My Badges / How to Play, returning to this mission map afterwards.
func _build_metaphor_footer() -> void:
	var m := safe_margins()
	var row := HBoxContainer.new()
	row.name = "MetaphorNavRow"
	row.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	row.offset_left = m.left + 16
	row.offset_top = -(m.bottom + 152)
	row.offset_right = m.left + 680
	row.offset_bottom = -(m.bottom + 18)
	row.add_theme_constant_override("separation", 14)
	add_child(row)
	row.add_child(_metaphor_nav_button("BagButton", "res://assets/art/ui2d/disc_bag.png", "Explorer\nBag", "res://scenes/bag/bag.tscn"))
	row.add_child(_metaphor_nav_button("BadgesButton", "res://assets/art/ui2d/disc_badge.png", "My\nBadges", "res://scenes/badges/badges.tscn"))
	row.add_child(_metaphor_nav_button("HowToPlayButton", "res://assets/art/ui2d/disc_book.png", "How to\nPlay", "res://scenes/how_to/how_to.tscn"))


func _metaphor_nav_button(node_name: String, icon_path: String, label: String, target: String) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = ""
	b.custom_minimum_size = Vector2(208, 132)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("normal", _wood_sign_style(WOOD, false))
	b.add_theme_stylebox_override("hover", _wood_sign_style(WOOD.lightened(0.10), true))
	b.add_theme_stylebox_override("focus", _wood_sign_style(WOOD, true))
	b.add_theme_stylebox_override("pressed", _wood_sign_style(WOOD.darkened(0.12), false))
	b.pressed.connect(func():
		AudioManager.play_click()
		Flow.return_scene = WORKSHOP_PATH
		change_scene(target))
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 8
	vb.offset_right = -8
	vb.offset_top = 8
	vb.offset_bottom = -8
	b.add_child(vb)
	var icon := TextureRect.new()
	icon.texture = load(icon_path) as Texture2D
	icon.custom_minimum_size = Vector2(52, 52)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(icon)
	var lab := UIKit.make_label(label, 20, Color("#FFF3D4"), HORIZONTAL_ALIGNMENT_CENTER)
	lab.add_theme_color_override("font_outline_color", WOOD_DARK)
	lab.add_theme_constant_override("outline_size", 4)
	lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(lab)
	return b


func _build_footer() -> void:
	if _river_storybook:
		_build_metaphor_footer()
		return
	var m := safe_margins()
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = m.left + 18
	bar.offset_right = -m.right - 18
	bar.offset_top = -(m.bottom + 108)
	bar.offset_bottom = -(m.bottom + 16)
	var style: StyleBoxFlat
	if _is_storybook() or _person_storybook:
		style = StyleBoxFlat.new()
		style.bg_color = Color(0.29, 0.18, 0.09, 0.94)
		style.border_color = MAP_GOLD
		style.set_border_width_all(3)
		style.set_corner_radius_all(18)
		style.anti_aliasing = true
		style.shadow_color = Color(0.14, 0.08, 0.03, 0.36)
		style.shadow_size = 14
		style.shadow_offset = Vector2(0, 5)
	else:
		style = UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.84)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	if not (_is_storybook() or _person_storybook):
		style.border_color = Color(1, 1, 1, 0.18)
	bar.add_theme_stylebox_override("panel", style)
	add_child(bar)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	bar.add_child(row)
	var btn_h := 64.0 if _person_storybook else 104.0
	var map_btn := UIKit.make_button("WORLD MAP", "light", 24)
	map_btn.name = "WorldMapButton"
	map_btn.custom_minimum_size = Vector2(290, btn_h)
	map_btn.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	row.add_child(map_btn)
	var hint_text := "Tap a destination or a numbered level to enter its session hub." if _person_storybook else "Tap a numbered level to enter its session hub."
	var hint := UIKit.make_label(hint_text, 21, Color("#F8E8C4") if (_is_storybook() or _person_storybook) else Color(1, 1, 1, 0.85))
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _is_storybook() or _person_storybook:
		hint.add_theme_color_override("font_outline_color", Color(0.14, 0.08, 0.03, 0.55))
		hint.add_theme_constant_override("outline_size", 3)
	row.add_child(hint)
	var open := UIKit.make_button("OPEN SESSION HUB", "orange", 24)
	open.name = "OpenHubButton"
	open.custom_minimum_size = Vector2(350, btn_h)
	open.pressed.connect(_open_current_hub)
	row.add_child(open)

func _open_current_hub() -> void:
	if _band < 0 or _band >= _sessions.size():
		return
	var sess: Dictionary = _sessions[_band]
	AudioManager.play_select()
	Flow.set_session(int(sess.get("number", 1)))
	Flow.entry_level = 0
	change_scene("res://scenes/session_hub/session_hub.tscn")
