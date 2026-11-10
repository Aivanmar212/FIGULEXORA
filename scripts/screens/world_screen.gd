class_name WorldScreen
extends Node3D
## FIGULEXORA PoC — 3D world scene with 2D cockpit-style HUD.
## Diorama: crash site on a jungle hill path, crashed plane, palms, goal gate.
## Camera: touch/mouse drag orbits the pivot; wheel/pinch zooms (clamped).

const PIVOT := Vector3(0.0, 0.0, 4.0)

var _yaw := 0.35
var _pitch := 0.42
var _radius := 26.0
var _target_radius := 26.0
var _camera: Camera3D
var _goal_coin: MeshInstance3D
var _coin_spin := 0.0
var _drag_last := Vector2.ZERO
var _dragging := false

func _ready() -> void:
	AudioManager.play_context("adventure")
	_build_environment()
	_build_terrain()
	_build_crashed_plane()
	_build_crash_site_details()
	_build_palms()
	_build_rocks()
	_build_player()
	_build_goal_gate()
	_build_sun()
	_build_camera()
	_build_hud()

func _process(delta: float) -> void:
	_radius = lerpf(_radius, _target_radius, 1.0 - exp(-8.0 * delta))
	var offset := Vector3(
		sin(_yaw) * cos(_pitch),
		sin(_pitch),
		cos(_yaw) * cos(_pitch)) * _radius
	_camera.global_position = PIVOT + offset
	_camera.look_at(PIVOT + Vector3(0, 1.2, 0), Vector3.UP)

	_coin_spin += delta * 1.6
	if _goal_coin:
		_goal_coin.rotation.y = _coin_spin
		_goal_coin.position.y = 3.6 + sin(_coin_spin * 1.7) * 0.35

func _build_environment() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#79C8F0")
	e.ambient_light_color = Color("#BFE6FA")
	e.ambient_light_energy = 0.9
	e.fog_enabled = true
	e.fog_light_color = Color("#9CC4E4")
	e.fog_density = 0.008
	env.environment = e
	add_child(env)

func _build_sun() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-52.0, 35.0, 0.0)
	light.light_energy = 1.35
	light.light_color = Color("#FFF3D0")
	light.shadow_enabled = true
	add_child(light)

func _build_camera() -> void:
	_camera = Camera3D.new()
	_camera.fov = 55.0
	_camera.current = true
	add_child(_camera)

func _ground(size: float, color: Color, y: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(size, size)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.95
	mat.metallic = 0.0
	mi.mesh = mesh
	mi.material_override = mat
	mi.position.y = y
	return mi

func _box(size: Vector3, color: Color, pos: Vector3, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.72
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	return mi

func _cyl(top_r: float, bot_r: float, height: float, color: Color, pos: Vector3, segments: int = 10) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bot_r
	mesh.height = height
	mesh.radial_segments = segments
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	return mi

func _sphere(radius: float, color: Color, pos: Vector3, scale_v := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.scale = scale_v
	return mi

func _build_terrain() -> void:
	add_child(_ground(90.0, Color("#2E7D4F"), -0.02))            # main grass
	add_child(_ground(16.0, Color("#3FA34D"), 0.0))             # lighter meadow disc
	# dirt path (long plane along z)
	var path := MeshInstance3D.new()
	var pmesh := PlaneMesh.new()
	pmesh.size = Vector2(3.4, 44.0)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color("#8A5A2B")
	pmat.roughness = 1.0
	path.mesh = pmesh
	path.material_override = pmat
	path.position = Vector3(0.0, 0.02, 2.0)
	add_child(path)
	# river to the east
	var river := MeshInstance3D.new()
	var rmesh := PlaneMesh.new()
	rmesh.size = Vector2(26.0, 90.0)
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color("#2B7CAE")
	rmat.roughness = 0.12
	rmat.metallic = 0.55
	rmat.metallic_specular = 0.9
	river.mesh = rmesh
	river.material_override = rmat
	river.position = Vector3(22.0, 0.01, 0.0)
	add_child(river)

func _build_crashed_plane() -> void:
	# fuselage, tilted nose-down into the hillside
	var fuselage := _box(Vector3(2.6, 2.6, 9.5), Color("#E8E4D6"), Vector3(-9.5, 1.15, 7.5), Vector3(14.0, 28.0, 6.0))
	add_child(fuselage)
	var tail := _box(Vector3(1.1, 2.4, 2.6), Color("#D6D2C2"), Vector3(-11.7, 2.15, 11.4), Vector3(14.0, 28.0, 6.0))
	add_child(tail)
	var wing_l := _box(Vector3(6.4, 0.28, 2.1), Color("#C9C5B5"), Vector3(-13.4, 1.7, 6.2), Vector3(0.0, 28.0, 18.0))
	add_child(wing_l)
	var wing_r := _box(Vector3(6.4, 0.28, 2.1), Color("#C9C5B5"), Vector3(-6.0, 0.75, 8.7), Vector3(0.0, 28.0, -12.0))
	add_child(wing_r)
	add_child(_box(Vector3(1.4, 1.0, 3.2), Color("#6E6A5C"), Vector3(-9.0, 0.42, 3.4), Vector3(14.0, 28.0, 6.0)))  # nose gear

## Phase 4 — crash-site environment upgrade: scorch crater, broken airframe
## fragments, debris field, survivor camp, smoke plume, shoreline, and extra
## vegetation. All geometry is original low-poly procedural art (no external
## assets); the camera/input/HUD contracts are unchanged.
func _build_crash_site_details() -> void:
	# Burned impact trench / scorch crater around the nose.
	var crater := MeshInstance3D.new()
	var cmesh := PlaneMesh.new()
	cmesh.size = Vector2(18.0, 14.0)
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color("#1B1A15")
	cmat.roughness = 1.0
	crater.mesh = cmesh
	crater.material_override = cmat
	crater.position = Vector3(-8.5, 0.06, 7.2)
	crater.rotation_degrees = Vector3(-90.0, 18.0, 0.0)
	add_child(crater)

	# Scattered fuselage panels and torn wing fragments.
	for i in range(14):
		var rng := RandomNumberGenerator.new()
		rng.seed = 9000 + i
		var x := -8.0 + rng.randf_range(-6.0, 6.0)
		var z := 7.0 + rng.randf_range(-5.0, 6.0)
		var panel := _box(Vector3(rng.randf_range(1.2, 2.8), 0.12, rng.randf_range(1.0, 2.2)),
			Color("#B9B5A6") if i % 3 == 0 else Color("#8F8B7D"),
			Vector3(x, 0.12 + rng.randf_range(0.0, 0.25), z),
			Vector3(rng.randf_range(-8.0, 8.0), rng.randf_range(0.0, 360.0), rng.randf_range(-10.0, 10.0)))
		panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Bent tail section half-buried in the ridge.
	add_child(_box(Vector3(1.0, 2.1, 3.4), Color("#C8C4B4"), Vector3(-12.6, 1.2, 12.6), Vector3(24.0, 32.0, 18.0)))
	add_child(_box(Vector3(0.9, 1.4, 0.8), Color("#8F8B7D"), Vector3(-13.8, 2.0, 14.1), Vector3(18.0, 32.0, 22.0)))

	# Survivor camp: tent, supply crates, and a small campfire (age-appropriate).
	add_child(_box(Vector3(3.2, 1.4, 2.2), Color("#D8B46A"), Vector3(-2.8, 0.7, 12.0), Vector3(0.0, 28.0, 0.0)))
	add_child(_box(Vector3(1.4, 1.0, 1.0), Color("#8A5A2B"), Vector3(-4.6, 0.5, 13.0), Vector3(0.0, 12.0, 0.0)))
	add_child(_box(Vector3(1.1, 0.8, 0.9), Color("#A97C50"), Vector3(-4.2, 0.4, 11.8), Vector3(0.0, -8.0, 0.0)))
	add_child(_cyl(0.45, 0.55, 0.25, Color("#3A2A1A"), Vector3(-1.6, 0.12, 11.4), 10))
	add_child(_box(Vector3(0.5, 0.12, 0.12), Color("#6B4220"), Vector3(-1.6, 0.3, 11.4), Vector3(0.0, 18.0, 0.0)))
	add_child(_box(Vector3(0.12, 0.12, 0.5), Color("#6B4220"), Vector3(-1.6, 0.3, 11.4), Vector3(22.0, 0.0, 0.0)))
	# Warm campfire glow (cheap, no external light dependency).
	var fire := _sphere(0.34, Color("#FFB84D"), Vector3(-1.6, 0.42, 11.4), Vector3(1.0, 1.25, 1.0))
	var fire_mat := StandardMaterial3D.new()
	fire_mat.albedo_color = Color("#FFB84D")
	fire_mat.emission_enabled = true
	fire_mat.emission = Color("#FF8A3D")
	fire_mat.emission_energy_multiplier = 1.6
	fire.material_override = fire_mat

	# Slow-rising smoke plume above the wreckage (billboarded soft spheres).
	for i in range(10):
		var t := float(i) / 10.0
		var puff := _sphere(0.9 + t * 1.1, Color("#6B6B6B"), Vector3(-9.8 + t * 0.6, 2.6 + t * 7.5, 7.2 - t * 0.4), Vector3(1.0, 1.2, 1.0))
		var pm := StandardMaterial3D.new()
		pm.albedo_color = Color("#7A7A7A")
		pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pm.albedo_color.a = 0.34 * (1.0 - t * 0.7)
		pm.roughness = 1.0
		puff.material_override = pm
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Shoreline + shallow water plane west/south of the crash ridge.
	var shore := _ground(48.0, Color("#C9B078"), 0.02)
	shore.position = Vector3(-24.0, 0.02, 18.0)
	var water := _ground(60.0, Color("#2B7CAE"), 0.06)
	water.position = Vector3(-34.0, 0.06, 18.0)
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color("#2B7CAE")
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wmat.albedo_color.a = 0.82
	wmat.roughness = 0.12
	wmat.metallic = 0.45
	wmat.metallic_specular = 0.8
	water.material_override = wmat

	# Extra tropical vegetation / ferns around the impact zone.
	for i in range(18):
		var rng := RandomNumberGenerator.new()
		rng.seed = 4242 + i
		var x := -8.0 + rng.randf_range(-10.0, 10.0)
		var z := 8.0 + rng.randf_range(-8.0, 8.0)
		if Vector2(x + 8.5, z - 7.2).length() < 5.0:
			continue
		_bush(x, z, rng.randf_range(0.8, 1.6), Color("#1E5C34") if i % 2 == 0 else Color("#2D9B4D"))

func _bush(x: float, z: float, r: float, color: Color) -> void:
	add_child(_sphere(r, color, Vector3(x, r * 0.62, z), Vector3(1.2, 0.72, 1.2)))
	add_child(_sphere(r * 0.65, color.lightened(0.12), Vector3(x + r * 0.7, r * 0.5, z - r * 0.35), Vector3(1.05, 0.68, 1.05)))

func _palm(x: float, z: float, lean: float, scale_v: float) -> void:
	var base := Vector3(x, 0.0, z)
	var trunk := _cyl(0.34 * scale_v, 0.5 * scale_v, 7.6 * scale_v, Color("#6B4220"), base + Vector3(0.0, 3.8 * scale_v, 0.0), 9)
	trunk.rotation_degrees = Vector3(0.0, 0.0, lean)
	trunk.position += Vector3(sin(deg_to_rad(lean)) * 3.8 * scale_v, 0.0, 0.0)
	add_child(trunk)
	var top := trunk.position + Vector3(sin(deg_to_rad(lean)) * 3.8 * scale_v, 3.8 * scale_v * cos(deg_to_rad(lean)), 0.0)
	for i in range(7):
		var angle := TAU * float(i) / 7.0
		var frond := _box(Vector3(0.32, 0.12, 4.4 * scale_v), Color("#1B5E3A" if i % 2 == 0 else "#237347"), top + Vector3(cos(angle) * 1.7, 0.35, sin(angle) * 1.7))
		frond.rotation_degrees = Vector3(0.0, -rad_to_deg(angle), 24.0)
		add_child(frond)

func _build_palms() -> void:
	_palm(-13.5, -3.0, 6.0, 1.15)
	_palm(12.5, -6.5, -8.0, 1.0)
	_palm(-15.0, 10.5, 10.0, 1.3)
	_palm(14.5, 9.0, -5.0, 1.2)
	_palm(-6.5, -10.5, 3.0, 0.9)
	_palm(8.0, -13.0, -4.0, 1.05)
	_palm(-17.5, 4.0, 12.0, 0.95)

func _build_rocks() -> void:
	add_child(_sphere(1.6, Color("#8E8E8E"), Vector3(-5.5, 0.75, 12.5), Vector3(1.0, 0.65, 0.9)))
	add_child(_sphere(1.1, Color("#A8A8A8"), Vector3(6.8, 0.5, 15.0), Vector3(1.0, 0.7, 1.0)))
	add_child(_sphere(2.1, Color("#7A7A7A"), Vector3(15.5, 0.95, 3.0), Vector3(1.1, 0.7, 0.9)))

func _build_player() -> void:
	# stylized explorer: capsule body + head + hat (original, temporary-quality PoC art)
	var body := _cyl(0.52, 0.62, 1.7, Color("#B7A369"), Vector3(0.0, 1.15, 11.0), 12)
	add_child(body)
	add_child(_sphere(0.5, Color("#E8B98A"), Vector3(0.0, 2.35, 11.0)))
	var brim := _cyl(0.82, 0.82, 0.16, Color("#8A5A2B"), Vector3(0.0, 2.62, 11.0), 16)
	add_child(brim)
	var crown := _cyl(0.42, 0.5, 0.42, Color("#8A5A2B"), Vector3(0.0, 2.82, 11.0), 12)
	add_child(crown)

func _build_goal_gate() -> void:
	# trail gate: two posts + floating reward coin + world-space label
	add_child(_cyl(0.22, 0.26, 3.4, Color("#5C3A1E"), Vector3(-2.4, 1.7, -15.5), 8))
	add_child(_cyl(0.22, 0.26, 3.4, Color("#5C3A1E"), Vector3(2.4, 1.7, -15.5), 8))
	add_child(_box(Vector3(5.6, 0.4, 0.35), Color("#8A5A2B"), Vector3(0.0, 3.45, -15.5)))
	var coin := MeshInstance3D.new()
	var cmesh := CylinderMesh.new()
	cmesh.top_radius = 0.85
	cmesh.bottom_radius = 0.85
	cmesh.height = 0.18
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color("#FFC93C")
	cmat.metallic = 0.95
	cmat.metallic_specular = 1.0
	cmat.roughness = 0.18
	cmat.emission_enabled = true
	cmat.emission = Color("#B8860B")
	cmat.emission_energy_multiplier = 0.7
	coin.mesh = cmesh
	coin.material_override = cmat
	coin.position = Vector3(0.0, 3.6, -15.5)
	coin.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	add_child(coin)
	_goal_coin = coin

	var label := Label3D.new()
	label.text = "JUNGLE MISSION 1-10"
	label.font_size = 96
	label.modulate = Color("#FFF3D6")
	label.outline_size = 14
	label.outline_modulate = Color("#3B2410")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0.0, 4.6, -15.5)
	label.no_depth_test = false
	add_child(label)

func _build_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.add_child(root)

	# top banner
	var banner := PanelContainer.new()
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = Color(0.09, 0.1, 0.08, 0.86)
	bstyle.border_color = UIKit.GOLD
	bstyle.set_border_width_all(3)
	bstyle.set_corner_radius_all(14)
	bstyle.content_margin_left = 22
	bstyle.content_margin_right = 22
	bstyle.content_margin_top = 10
	bstyle.content_margin_bottom = 10
	banner.add_theme_stylebox_override("panel", bstyle)
	banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	banner.offset_left = -330
	banner.offset_right = 330
	banner.offset_top = 26
	banner.offset_bottom = 96
	var banner_label := Label.new()
	banner_label.text = "CRASH SITE — TAGONGON, SURIGAO DEL SUR"
	banner_label.add_theme_font_size_override("font_size", 34)
	banner_label.add_theme_color_override("font_color", UIKit.GOLD)
	banner.add_child(banner_label)
	root.add_child(banner)

	# points chip, top-left
	var points_chip := UIKit.make_chip("POINTS  ☆  %d" % SaveService.active_points(), UIKit.GOLD)
	points_chip.name = "PointsChip"
	points_chip.set_anchors_preset(Control.PRESET_TOP_LEFT)
	points_chip.offset_left = 40
	points_chip.offset_top = 30
	root.add_child(points_chip)

	# group pass-and-play indicator
	var players := SaveService.group_players()
	if SaveService.mode() == "group" and players.size() > 0:
		var idx := SaveService.active_player_index()
		var turn_name := String(players[idx].get("name", "Player %d" % (idx + 1))) if idx < players.size() else "Player"
		var turn_chip := UIKit.make_chip("%s's turn (%d/%d)" % [turn_name, idx + 1, players.size()], UIKit.SKY)
		turn_chip.name = "TurnChip"
		turn_chip.set_anchors_preset(Control.PRESET_TOP_LEFT)
		turn_chip.offset_left = 40
		turn_chip.offset_top = 104
		root.add_child(turn_chip)

	# controls hint, top-right
	var hint := UIKit.make_label("Drag to look · Scroll to zoom", 22, Color("#DFF3FF", 0.85), HORIZONTAL_ALIGNMENT_RIGHT)
	hint.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	hint.offset_left = -460
	hint.offset_right = -40
	hint.offset_top = 42
	root.add_child(hint)

	# MISSION BRIEFING, top-centre under the banner (verbatim session-1 intro)
	var intro_lines: Array = Content.session(1).get("learn", {}).get("intro", [])
	var brief := UIKit.make_parchment()
	brief.set_anchors_preset(Control.PRESET_CENTER_TOP)
	brief.offset_left = -520
	brief.offset_right = 520
	brief.offset_top = 108
	brief.offset_bottom = 290
	var bbox := VBoxContainer.new()
	bbox.add_theme_constant_override("separation", 4)
	brief.add_child(bbox)
	bbox.add_child(UIKit.make_label("MISSION BRIEFING", 22, UIKit.WOOD_MID))
	bbox.add_child(UIKit.wrap_label(String(intro_lines[1]) if intro_lines.size() > 1 else "Help the survivors find their way home.", 20, UIKit.INK))
	root.add_child(brief)

	# YOUR JOURNEY panel, bottom-left (live lock chain)
	var journey := UIKit.make_parchment()
	var jbox := VBoxContainer.new()
	jbox.add_theme_constant_override("separation", 6)
	jbox.add_child(UIKit.make_label("YOUR JOURNEY", 28, UIKit.NAVY))
	var journey_row := HBoxContainer.new()
	journey_row.add_theme_constant_override("separation", 8)
	for pair in [["simile", "SIMILE", UIKit.JUNGLE], ["metaphor", "METAPHOR", UIKit.SKY], ["personification", "PERSONIFICATION", UIKit.ORANGE], ["mastery", "MASTERY", UIKit.GOLD]]:
		var figure := String(pair[0])
		var state := Progress.region_state(figure)
		var glyph := "★" if state == "complete" else ("●" if state == "open" else "○")
		journey_row.add_child(UIKit.make_chip("%s %s" % [glyph, pair[1]], pair[2] as Color, 16))
	jbox.add_child(journey_row)
	jbox.add_child(UIKit.make_label("%d / %d CHALLENGES CLEARED" % [Progress.total_cleared(), Progress.total_questions()], 22, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
	journey.add_child(jbox)
	journey.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	journey.offset_left = 40
	journey.offset_bottom = -34
	journey.offset_top = -216
	journey.offset_right = 900
	root.add_child(journey)

	# Start mission + home, bottom-right / bottom-center
	var cta_bar := HBoxContainer.new()
	cta_bar.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	cta_bar.offset_left = -1060
	cta_bar.offset_right = -40
	cta_bar.offset_top = -156
	cta_bar.offset_bottom = -34
	cta_bar.alignment = BoxContainer.ALIGNMENT_END
	cta_bar.add_theme_constant_override("separation", 18)
	var home_btn := UIKit.make_button("HOME", "blue", 30)
	home_btn.name = "HomeButton"
	home_btn.custom_minimum_size = Vector2(200, 96)
	home_btn.pressed.connect(func(): AudioManager.play_close(); get_tree().change_scene_to_file("res://scenes/home/home.tscn"))
	cta_bar.add_child(home_btn)
	var mission_btn := UIKit.make_button("CONTINUE TO THE MAP", "orange", 32)
	mission_btn.name = "StartMissionButton"
	mission_btn.custom_minimum_size = Vector2(520, 116)
	mission_btn.pressed.connect(func(): AudioManager.play_select(); get_tree().change_scene_to_file("res://scenes/world_map/world_map.tscn"))
	cta_bar.add_child(mission_btn)
	root.add_child(cta_bar)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		_yaw -= event.relative.x * 0.008
		_pitch = clampf(_pitch + event.relative.y * 0.006, 0.18, 1.05)
	elif event is InputEventScreenTouch:
		_dragging = event.pressed
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_yaw -= event.relative.x * 0.008
		_pitch = clampf(_pitch + event.relative.y * 0.006, 0.18, 1.05)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_target_radius = clampf(_target_radius - 2.0, 14.0, 40.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_target_radius = clampf(_target_radius + 2.0, 14.0, 40.0)
