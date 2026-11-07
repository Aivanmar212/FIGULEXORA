extends Node3D
## Realistic-feeling 3D adventure world map for FIGULEXORA (procedural, original).
## Mobile-conscious: shared materials, moderate geometry, no external assets.
## Shows the full journey: Crash Site -> Jungle (Simile) -> River (Metaphor)
## -> Repair Road (Personification) -> Mastery Summit -> Home.
## Used as a SubViewport backdrop behind the interactive 2D world-map markers.

var _time := 0.0
var _cam_pivot: Node3D
var _camera: Camera3D
var _rotor: Node3D
var _water: MeshInstance3D

# Materials cache (created once)
var _mat: Dictionary = {}

func _ready() -> void:
	_build_materials()
	_build_environment()
	_build_lighting()
	_build_terrain()
	_build_water()
	_build_path()
	_build_crash_site(Vector3(-7.5, 0.35, -3.8))
	_build_jungle(Vector3(-3.8, 0.1, 1.2))
	_build_river_area(Vector3(2.2, 0.05, 2.8))
	_build_repair_area(Vector3(5.2, 0.08, 6.2))
	_build_mastery_summit(Vector3(6.8, 0.0, -4.2))
	_build_home_area(Vector3(10.2, 0.12, 6.0))
	_build_skyline_props()
	_build_camera()
	set_process(true)

func _process(delta: float) -> void:
	_time += delta
	if _cam_pivot:
		_cam_pivot.rotation.y = sin(_time * 0.055) * 0.11
	if _camera:
		_camera.position.y = 13.8 + sin(_time * 0.18) * 0.25
	if _rotor:
		_rotor.rotation.y += delta * 6.0
	if _water:
		var m := _water.material_override as StandardMaterial3D
		if m:
			m.uv1_offset.y = fmod(_time * 0.018, 1.0)
			m.uv1_offset.x = fmod(_time * 0.008, 1.0)

func _mat_solid(key: String, color: Color, rough: float = 0.85, metallic: float = 0.0) -> StandardMaterial3D:
	if _mat.has(key):
		return _mat[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metallic
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	_mat[key] = m
	return m

func _build_materials() -> void:
	_mat_solid("grass", Color("#2F8A45"), 0.96)
	_mat_solid("grass2", Color("#3FA34D"), 0.95)
	_mat_solid("grass_dark", Color("#1F6B34"), 0.97)
	_mat_solid("dirt", Color("#8A5A2B"), 1.0)
	_mat_solid("dirt_light", Color("#B07B3F"), 0.98)
	_mat_solid("rock", Color("#7A7F86"), 0.92)
	_mat_solid("rock_dark", Color("#5E646B"), 0.94)
	_mat_solid("trunk", Color("#6B4220"), 0.95)
	_mat_solid("leaf", Color("#1E7A3A"), 0.88)
	_mat_solid("leaf2", Color("#2FA84D"), 0.86)
	_mat_solid("leaf3", Color("#165C2D"), 0.9)
	_mat_solid("sand", Color("#D8C27A"), 0.98)
	_mat_solid("road", Color("#6E6258"), 0.96)
	_mat_solid("metal", Color("#A8ADB3"), 0.35, 0.75)
	_mat_solid("wood", Color("#8A5A2B"), 0.82)
	_mat_solid("wood_dark", Color("#4A2C14"), 0.86)
	_mat_solid("gold", Color("#FFC93C"), 0.22, 0.85)
	_mat_solid("white", Color("#F4F1E8"), 0.8)
	_mat_solid("red", Color("#D93B32"), 0.55)
	_mat_solid("blue", Color("#2E8BD0"), 0.5)
	_mat_solid("orange", Color("#F28C28"), 0.55)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.16, 0.52, 0.78, 0.88)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.roughness = 0.08
	water.metallic = 0.15
	water.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	water.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat["water"] = water

func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#79C8F0")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#CFEAFA")
	env.ambient_light_energy = 0.95
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.fog_enabled = true
	env.fog_light_color = Color("#A8D5F0")
	env.fog_light_energy = 0.9
	env.fog_density = 0.0045
	env.fog_sky_affect = 0.35
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_strength = 0.75
	env.glow_bloom = 0.04
	we.environment = env
	add_child(we)

func _build_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, 38.0, 0.0)
	sun.light_color = Color("#FFF4D6")
	sun.light_energy = 1.45
	sun.shadow_enabled = true
	sun.shadow_bias = 0.04
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20.0, -120.0, 0.0)
	fill.light_color = Color("#9CC4E4")
	fill.light_energy = 0.35
	fill.shadow_enabled = false
	add_child(fill)

func _mi(mesh: Mesh, mat: StandardMaterial3D, pos := Vector3.ZERO, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	n.rotation_degrees = rot
	n.scale = scl
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return n

func _box(size: Vector3, mat: String, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return _mi(m, _mat[mat], pos, rot, scl)

func _cyl(top_r: float, bot_r: float, h: float, mat: String, pos: Vector3, rot := Vector3.ZERO, seg := 10) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bot_r
	m.height = h
	m.radial_segments = seg
	m.rings = 1
	return _mi(m, _mat[mat], pos, rot)

func _sphere(r: float, mat: String, pos: Vector3, scl := Vector3.ONE, seg := 10, rings := 6) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = seg
	m.rings = rings
	return _mi(m, _mat[mat], pos, Vector3.ZERO, scl)

func _build_terrain() -> void:
	# ocean bed/base
	add_child(_box(Vector3(80, 1.2, 70), "grass_dark", Vector3(2, -0.7, 2)))
	# main island landmass (layered for relief)
	add_child(_box(Vector3(30, 1.4, 24), "grass", Vector3(2.0, -0.05, 1.5)))
	add_child(_box(Vector3(24, 1.5, 18), "grass2", Vector3(1.5, 0.02, 1.0)))
	add_child(_box(Vector3(16, 1.1, 12), "grass", Vector3(-2.5, 0.12, -0.5), Vector3(0, 8, 0)))
	add_child(_box(Vector3(12, 1.0, 10), "grass2", Vector3(7.5, 0.16, 3.5), Vector3(0, -12, 0)))
	# hills
	add_child(_sphere(3.8, "grass_dark", Vector3(-6.5, 0.2, -3.0), Vector3(1.2, 0.45, 1.0), 12, 8))
	add_child(_sphere(4.2, "grass", Vector3(7.2, 0.1, -3.8), Vector3(1.15, 0.55, 1.05), 12, 8))
	add_child(_sphere(2.8, "grass2", Vector3(-1.0, 0.1, 5.8), Vector3(1.2, 0.4, 1.1), 10, 7))
	add_child(_sphere(2.2, "rock", Vector3(6.8, 0.9, -4.2), Vector3(1.1, 0.9, 1.0), 10, 7))
	add_child(_sphere(1.6, "rock_dark", Vector3(7.8, 1.55, -4.6), Vector3(1.0, 0.75, 0.9), 9, 6))
	# sandy shores
	add_child(_sphere(5.2, "sand", Vector3(-9.0, -0.05, 2.0), Vector3(1.3, 0.22, 0.9), 12, 6))
	add_child(_sphere(4.0, "sand", Vector3(11.5, -0.02, 0.5), Vector3(1.1, 0.2, 1.2), 11, 6))
	add_child(_sphere(3.5, "sand", Vector3(4.5, -0.02, 8.5), Vector3(1.4, 0.18, 0.8), 10, 6))

func _build_water() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(80, 70)
	plane.subdivide_width = 2
	plane.subdivide_depth = 2
	_water = MeshInstance3D.new()
	_water.mesh = plane
	_water.material_override = _mat["water"]
	_water.position = Vector3(2, -0.18, 2)
	_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_water)

func _build_path() -> void:
	# winding dirt/stone path connecting landmarks
	var pts := [
		Vector3(-7.0, 0.68, -3.2), Vector3(-5.2, 0.72, -1.2), Vector3(-3.8, 0.74, 1.2),
		Vector3(-1.2, 0.75, 2.0), Vector3(1.5, 0.74, 2.8), Vector3(3.5, 0.74, 4.2),
		Vector3(5.0, 0.73, 5.8), Vector3(7.2, 0.72, 5.6), Vector3(9.2, 0.73, 5.8)
	]
	for i in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var mid := (a + b) * 0.5
		var len_v := a.distance_to(b)
		var seg := _box(Vector3(0.95, 0.08, len_v + 0.2), "dirt_light", mid)
		seg.look_at(Vector3(b.x, mid.y, b.z), Vector3.UP)
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(seg)
		# edge stones
		for t in [0.2, 0.5, 0.8]:
			var p := a.lerp(b, t)
			var side := (b - a).cross(Vector3.UP).normalized() * 0.55
			var stone := _sphere(0.12, "rock", Vector3(p.x, 0.76, p.z) + side, Vector3(1.2, 0.6, 1.0), 6, 4)
			stone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(stone)
	# branch up to mastery summit
	var b1 := Vector3(3.5, 0.74, 4.2)
	var b2 := Vector3(5.2, 1.0, 1.2)
	var b3 := Vector3(6.6, 1.6, -2.2)
	for pair in [[b1, b2], [b2, b3]]:
		var pa: Vector3 = pair[0]; var pb: Vector3 = pair[1]
		var mid := (pa + pb) * 0.5
		var seg := _box(Vector3(0.7, 0.08, pa.distance_to(pb) + 0.2), "dirt", mid)
		seg.look_at(Vector3(pb.x, mid.y, pb.z), Vector3.UP)
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(seg)

func _tree(pos: Vector3, h: float = 2.6, lean := Vector3.ZERO, leaf_mat := "leaf") -> void:
	var trunk_h := h * 0.45
	add_child(_cyl(0.12, 0.18, trunk_h, "trunk", pos + Vector3(0, trunk_h * 0.5, 0), lean, 8))
	var top := pos + Vector3(0, trunk_h + h * 0.22, 0)
	add_child(_sphere(h * 0.32, leaf_mat, top, Vector3(1.05, 0.95, 1.05), 9, 6))
	add_child(_sphere(h * 0.24, "leaf2" if leaf_mat == "leaf" else "leaf", top + Vector3(0.25, 0.2, 0.1), Vector3(1.0, 0.9, 1.0), 8, 5))

func _palm(pos: Vector3, h: float = 3.4) -> void:
	var trunk_h := h * 0.72
	add_child(_cyl(0.09, 0.14, trunk_h, "trunk", pos + Vector3(0, trunk_h * 0.5, 0), Vector3(0, 0, 4), 8))
	var top := pos + Vector3(0.12, trunk_h, 0)
	add_child(_sphere(0.22, "leaf3", top, Vector3.ONE, 7, 5))
	for i in range(6):
		var a := float(i) * TAU / 6.0
		var fr := _box(Vector3(0.08, 0.04, h * 0.36), "leaf2", top + Vector3(cos(a) * 0.45, 0.05, sin(a) * 0.45))
		fr.rotation_degrees = Vector3(18, rad_to_deg(-a), 0)
		fr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fr)

func _build_crash_site(pos: Vector3) -> void:
	# crashed plane suggestion + marker post
	add_child(_box(Vector3(1.8, 0.5, 0.55), "metal", pos + Vector3(0.2, 0.55, 0.0), Vector3(8, -25, 12)))
	add_child(_box(Vector3(0.55, 0.08, 1.9), "metal", pos + Vector3(-0.3, 0.72, 0.2), Vector3(0, -25, 8)))
	add_child(_box(Vector3(0.55, 0.08, 1.5), "metal", pos + Vector3(0.8, 0.42, -0.3), Vector3(0, -25, -18)))
	add_child(_cyl(0.06, 0.07, 1.4, "wood_dark", pos + Vector3(-1.2, 0.9, 0.8), Vector3(0, 0, 0), 6))
	var sign := _box(Vector3(0.8, 0.36, 0.06), "wood", pos + Vector3(-1.2, 1.55, 0.8))
	add_child(sign)
	for off in [Vector3(-0.8, 0, -0.6), Vector3(1.0, 0, 0.9), Vector3(-0.2, 0, 1.2)]:
		_palm(pos + off, 2.6)

func _build_jungle(pos: Vector3) -> void:
	# dense jungle landmark (Simile)
	var offsets := [
		Vector3(-1.2, 0, -0.8), Vector3(0.0, 0, 0.0), Vector3(1.1, 0, -0.4),
		Vector3(-0.6, 0, 1.0), Vector3(1.3, 0, 0.9), Vector3(-1.5, 0, 0.5),
		Vector3(0.5, 0, -1.2), Vector3(0.8, 0, 1.4)
	]
	var i := 0
	for o in offsets:
		var lm := "leaf3" if i % 3 == 0 else ("leaf2" if i % 3 == 1 else "leaf")
		_tree(pos + o, 2.2 + float(i % 3) * 0.45, Vector3(0, float(i) * 17.0, 0), lm)
		i += 1
	_palm(pos + Vector3(-1.8, 0, 1.1), 3.2)
	_palm(pos + Vector3(1.9, 0, -1.0), 3.0)
	# jungle arch/marker accent
	add_child(_cyl(0.07, 0.08, 1.5, "wood_dark", pos + Vector3(0, 1.15, 0), Vector3(0, 0, 0), 6))
	add_child(_sphere(0.22, "grass", pos + Vector3(0, 2.0, 0), Vector3(1.0, 0.7, 1.0), 8, 5))

func _build_river_area(pos: Vector3) -> void:
	# river channel + boat (Metaphor)
	var river := _box(Vector3(2.8, 0.12, 8.5), "water", pos + Vector3(0.8, 0.62, 0.5), Vector3(0, -18, 0))
	river.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	river.material_override = _mat["water"]
	add_child(river)
	add_child(_box(Vector3(3.2, 0.1, 8.9), "sand", pos + Vector3(0.8, 0.58, 0.5), Vector3(0, -18, 0)))
	# boat
	var boat := Node3D.new()
	boat.position = pos + Vector3(0.8, 0.76, 1.0)
	boat.rotation_degrees = Vector3(0, -18, 0)
	add_child(boat)
	boat.add_child(_box(Vector3(0.9, 0.18, 0.42), "wood", Vector3.ZERO))
	boat.add_child(_box(Vector3(0.04, 0.55, 0.04), "wood_dark", Vector3(0, 0.32, 0)))
	var sail := _box(Vector3(0.02, 0.42, 0.28), "white", Vector3(0.12, 0.42, 0))
	boat.add_child(sail)
	# reeds/rocks
	for o in [Vector3(-0.8, 0, -1.2), Vector3(2.0, 0, 0.2), Vector3(-0.2, 0, 2.2)]:
		add_child(_sphere(0.18, "rock", pos + o + Vector3(0, 0.72, 0), Vector3(1.1, 0.65, 1.0), 7, 5))
	for o in [Vector3(-0.4, 0, -2.0), Vector3(1.8, 0, 1.8), Vector3(2.2, 0, -0.8)]:
		add_child(_cyl(0.03, 0.03, 0.55, "leaf3", pos + o + Vector3(0, 0.95, 0), Vector3(0, 0, 0), 5))

func _build_repair_area(pos: Vector3) -> void:
	# repair road + vehicle hint (Personification)
	var road := _box(Vector3(2.8, 0.07, 1.2), "road", pos + Vector3(0, 0.68, 0), Vector3(0, 12, 0))
	road.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(road)
	# simple SUV shape
	var car := Node3D.new()
	car.position = pos + Vector3(0.1, 0.88, 0.0)
	car.rotation_degrees = Vector3(0, 12, 0)
	add_child(car)
	car.add_child(_box(Vector3(1.15, 0.34, 0.56), "blue", Vector3.ZERO))
	car.add_child(_box(Vector3(0.62, 0.28, 0.52), "blue", Vector3(-0.05, 0.28, 0)))
	for wp in [Vector3(-0.38, -0.16, 0.28), Vector3(0.38, -0.16, 0.28), Vector3(-0.38, -0.16, -0.28), Vector3(0.38, -0.16, -0.28)]:
		car.add_child(_cyl(0.11, 0.11, 0.08, "rock_dark", wp, Vector3(90, 0, 0), 10))
	# cones/tools
	add_child(_cyl(0.0, 0.12, 0.3, "orange", pos + Vector3(0.95, 0.84, 0.45), Vector3(0, 0, 0), 8))
	add_child(_box(Vector3(0.35, 0.12, 0.22), "wood_dark", pos + Vector3(-0.85, 0.77, -0.35), Vector3(0, 20, 0)))
	_tree(pos + Vector3(-1.5, 0, 0.8), 2.3, Vector3.ZERO, "leaf")
	_tree(pos + Vector3(1.7, 0, -0.7), 2.5, Vector3.ZERO, "leaf2")

func _build_mastery_summit(pos: Vector3) -> void:
	# rocky summit + helicopter pad (Mastery)
	add_child(_cyl(1.35, 1.55, 0.16, "rock", pos + Vector3(0, 2.42, 0), Vector3(0, 0, 0), 16))
	add_child(_cyl(0.0, 0.12, 0.6, "orange", pos + Vector3(1.0, 2.78, 0.9), Vector3(0, 0, 0), 6))
	# helicopter
	var heli := Node3D.new()
	heli.position = pos + Vector3(0, 2.78, 0)
	heli.rotation_degrees = Vector3(0, -30, 0)
	add_child(heli)
	heli.add_child(_box(Vector3(1.0, 0.34, 0.42), "white", Vector3.ZERO))
	heli.add_child(_box(Vector3(0.95, 0.08, 0.08), "metal", Vector3(-0.85, 0.08, 0)))
	_rotor = Node3D.new()
	_rotor.position = Vector3(0, 0.24, 0)
	heli.add_child(_rotor)
	_rotor.add_child(_box(Vector3(1.7, 0.02, 0.08), "rock_dark", Vector3.ZERO))
	_rotor.add_child(_box(Vector3(0.08, 0.02, 1.7), "rock_dark", Vector3.ZERO))
	# mastery glow marker
	var glow := _sphere(0.28, "gold", pos + Vector3(0, 3.55, 0), Vector3.ONE, 10, 6)
	var gm := _mat["gold"].duplicate() as StandardMaterial3D
	gm.emission_enabled = true
	gm.emission = Color("#FFC93C")
	gm.emission_energy_multiplier = 1.2
	glow.material_override = gm
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glow)

func _build_home_area(pos: Vector3) -> void:
	# welcoming home/village marker
	add_child(_box(Vector3(1.0, 0.72, 0.85), "wood", pos + Vector3(0, 1.06, 0)))
	var roof := _box(Vector3(1.2, 0.18, 1.05), "red", pos + Vector3(0, 1.5, 0), Vector3(0, 0, 0))
	add_child(roof)
	add_child(_box(Vector3(0.26, 0.42, 0.06), "wood_dark", pos + Vector3(0, 0.9, 0.43)))
	add_child(_cyl(0.05, 0.06, 1.2, "wood_dark", pos + Vector3(0.85, 1.3, 0.0), Vector3(0, 0, 0), 6))
	var flag := _box(Vector3(0.02, 0.28, 0.32), "gold", pos + Vector3(1.0, 1.75, 0.0))
	var fm := _mat["gold"].duplicate() as StandardMaterial3D
	fm.emission_enabled = true
	fm.emission = Color("#FFC93C")
	fm.emission_energy_multiplier = 0.7
	flag.material_override = fm
	add_child(flag)
	_tree(pos + Vector3(-1.2, 0, -0.6), 2.4)
	_palm(pos + Vector3(1.4, 0, 0.9), 2.8)

func _build_skyline_props() -> void:
	# distant background trees/hills for depth (low detail)
	var far := [
		Vector3(-14, 0.2, -8), Vector3(-12, 0.2, 10), Vector3(16, 0.2, -10),
		Vector3(18, 0.2, 8), Vector3(-4, 0.2, -14), Vector3(8, 0.2, 14)
	]
	for p in far:
		add_child(_sphere(2.2, "grass_dark", p, Vector3(1.4, 0.5, 1.2), 8, 5))
		_tree(p + Vector3(0.3, 0.5, 0.2), 2.8, Vector3.ZERO, "leaf3")

func _build_camera() -> void:
	_cam_pivot = Node3D.new()
	_cam_pivot.position = Vector3(1.2, 0.0, 1.2)
	add_child(_cam_pivot)
	_camera = Camera3D.new()
	_camera.position = Vector3(0, 13.8, 16.5)
	_camera.rotation_degrees = Vector3(-38, 0, 0)
	_camera.fov = 42.0
	_camera.near = 0.2
	_camera.far = 140.0
	_camera.current = true
	_cam_pivot.add_child(_camera)
