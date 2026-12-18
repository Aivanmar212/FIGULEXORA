class_name AdventureMap3D
extends Node3D
## FIGULEXORA adventure world map — 3D diorama (procedural, original) for premium presentation.
## Mobile-conscious: instanced nature (MultiMesh), simple materials, optional water shader fallback.
## Retained for reuse; WorldMapScreen can host it in a SubViewport (keeps UI/marker contracts).

var _time := 0.0
var _cam_pivot: Node3D
var _camera: Camera3D
## Single documented default field of view (M2 camera pass). Every write path
## (_build_camera, reset_view, _process breathing) derives from this constant so the
## declaration can never drift from the runtime value again.
const CAM_DEFAULT_FOV := 42.0
var _base_fov := CAM_DEFAULT_FOV
const CAM_MIN_FOV := 24.0
const CAM_MAX_FOV := 52.0
## M2 §12.7: the boom is 20% longer, so the legitimate pan before the island leaves the
## frame is smaller. 5.0 keeps the diorama on screen at the clamp extreme.
const PAN_LIMIT := 5.0
var _rotor: Node3D
var _water: MeshInstance3D
var _mat: Dictionary = {}
var _noise := FastNoiseLite.new()

func _ready() -> void:
	_noise.seed = 1337
	_noise.frequency = 0.16
	_noise.fractal_octaves = 3
	_build_materials()
	_build_environment()
	_build_lighting()
	_build_terrain_mesh()
	_build_water()
	_build_river_channel()
	_build_river_crossing()
	_build_extra_bridges()
	_build_paths()
	_build_mission_trail()
	_build_instanced_nature()
	_build_river_palms()
	_build_palm_clusters()
	_build_broadleaf_clusters()
	# M3.3: Enhanced tropical vegetation and natural details.
	_build_banana_plants()
	_build_coastal_vegetation()
	_build_elevated_vegetation()
	_build_tropical_details()
	_build_landmark_vegetation_zones()
	_build_landmarks()
	_build_landmark_dressing()
	_build_landmark_structures()
	# M3.4: Illustrated landmark destination signboards (one combined mesh per landmark = 6 draw calls).
	_build_landmark_signboards()
	_build_rocky_coast()
	_build_ground_cover()
	_build_distant_depth()
	_build_camera()
	set_process(true)

func _process(delta: float) -> void:
	_time += delta
	if _cam_pivot:
		# M2 §12.6: same period and phase (the idle "breathing" the client liked), but the
		# amplitude was a ±5.16° yaw drift that slid markers in and out of the HUD band.
		_cam_pivot.rotation.y = sin(_time * 0.04) * 0.03
		_cam_pivot.position.y = sin(_time * 0.12) * 0.03
	if _camera:
		_camera.fov = _base_fov + sin(_time * 0.07) * 0.1
	if _rotor:
		_rotor.rotation.y += delta * 7.5

func _mat_s(key: String, color: Color, rough := 0.86, metallic := 0.0, emit := Color.BLACK, emit_e := 0.0) -> StandardMaterial3D:
	if _mat.has(key):
		return _mat[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metallic
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	_mat[key] = m
	return m

func _build_materials() -> void:
	_mat_s("grass_a", Color("#3A9A4A"), 0.97)
	_mat_s("grass_b", Color("#2E7D3F"), 0.98)
	_mat_s("grass_c", Color("#4CAF56"), 0.95)
	_mat_s("dirt", Color("#8A6238"), 1.0)
	_mat_s("dirt2", Color("#A97C50"), 0.98)
	_mat_s("rock", Color("#7C8288"), 0.93)
	_mat_s("rock2", Color("#636A72"), 0.95)
	_mat_s("bark", Color("#5E3A1C"), 0.96)
	_mat_s("bark2", Color("#7A4E28"), 0.95)
	_mat_s("leaf", Color("#1FAF4A"), 0.84)
	_mat_s("leaf2", Color("#33C46A"), 0.82)
	_mat_s("leaf3", Color("#147A3A"), 0.88)
	_mat_s("palm", Color("#2DB85A"), 0.8)
	_mat_s("sand", Color("#D6C38A"), 0.99)
	_mat_s("seabed", Color("#0B2E47"), 1.0)
	_mat_s("road", Color("#5F5852"), 0.97)
	_mat_s("wood", Color("#8A5A2B"), 0.84)
	_mat_s("wood_d", Color("#4A2C14"), 0.88)
	_mat_s("metal", Color("#B3B8BE"), 0.28, 0.72)
	_mat_s("metal_d", Color("#7A8088"), 0.35, 0.55)
	_mat_s("white", Color("#F4F1E8"), 0.78)
	_mat_s("blue", Color("#2E8BD0"), 0.45)
	_mat_s("orange", Color("#F28C28"), 0.5)
	_mat_s("red", Color("#D93B32"), 0.5)
	_mat_s("gold", Color("#FFC93C"), 0.2, 0.8, Color("#FFC93C"), 0.9)
	_mat_s("glass", Color("#8FD0FF"), 0.05, 0.1, Color("#6BB8E8"), 0.15)

func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#6FB7E8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#CFE9FB")
	env.ambient_light_energy = 0.40 # richer, less washed-out island colour
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.92
	env.tonemap_white = 1.0
	env.fog_enabled = true
	env.fog_light_color = Color("#9FD0EE")
	env.fog_light_energy = 0.82
	env.fog_density = 0.0015
	env.fog_sky_affect = 0.35
	env.fog_aerial_perspective = 0.18
	# Glow is a full-screen post-process; skip it on Android where the diorama
	# already sits behind a bright 2D HUD and the fill-rate is precious.
	env.glow_enabled = not OS.has_feature("mobile")
	env.glow_intensity = 0.16
	env.glow_strength = 0.6
	env.glow_bloom = 0.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.06
	we.environment = env
	add_child(we)

func _build_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 40, 0)
	sun.light_color = Color("#FFF5D8")
	sun.light_energy = 1.05 # warm key light; keeps foliage saturated
	sun.shadow_enabled = true
	sun.shadow_bias = 0.035
	sun.shadow_normal_bias = 1.2
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 45.0
	sun.directional_shadow_blend_splits = true
	# Android performance: disable shadows on mobile if needed (keep for desktop).
	if OS.has_feature("mobile"):
		sun.shadow_enabled = false
	# Mobile note: keep project shadow atlas/mobile-friendly (e.g. directional shadow size ~2048 in Project Settings).
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, -135, 0)
	fill.light_color = Color("#A6D4F0")
	fill.light_energy = 0.45
	add_child(fill)
	var rim := OmniLight3D.new()
	rim.position = Vector3(12, 8, -8)
	rim.light_color = Color("#FFF0C8")
	rim.light_energy = 0.35
	rim.omni_range = 30.0
	rim.shadow_enabled = false
	add_child(rim)

func _mi(mesh: Mesh, mat: Material, pos := Vector3.ZERO, rot := Vector3.ZERO, scl := Vector3.ONE, shadow := true) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	n.rotation_degrees = rot
	n.scale = scl
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

func _box(size: Vector3, mat_key: String, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE, shadow := true) -> MeshInstance3D:
	var m := BoxMesh.new(); m.size = size
	return _mi(m, _mat[mat_key], pos, rot, scl, shadow)

func _cyl(tr: float, br: float, h: float, mat_key: String, pos: Vector3, rot := Vector3.ZERO, seg := 10, shadow := true) -> MeshInstance3D:
	var m := CylinderMesh.new(); m.top_radius = tr; m.bottom_radius = br; m.height = h; m.radial_segments = seg; m.rings = 1
	return _mi(m, _mat[mat_key], pos, rot, Vector3.ONE, shadow)

func _sph(r: float, mat_key: String, pos: Vector3, scl := Vector3.ONE, seg := 12, rings := 8, shadow := true) -> MeshInstance3D:
	var m := SphereMesh.new(); m.radius = r; m.height = r*2.0; m.radial_segments = seg; m.rings = rings
	return _mi(m, _mat[mat_key], pos, Vector3.ZERO, scl, shadow)

## River centreline in world XZ. Flows from the mastery ridge to the southern sea.
const RIVER_PATH := [
	Vector2(9.6, -7.4), Vector2(7.4, -5.2), Vector2(4.6, -5.6), Vector2(1.8, -6.0),
	Vector2(-1.4, -5.8), Vector2(-4.2, -6.4), Vector2(-7.0, -7.2), Vector2(-9.8, -8.6),
	Vector2(-12.2, -9.6),
]
const RIVER_HALF_WIDTH := 2.3
const RIVER_BANK := 5.2
const RIVER_DEPTH := 0.95

func _river_dist(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var best := 9999.0
	for i in range(RIVER_PATH.size() - 1):
		var a: Vector2 = RIVER_PATH[i]
		var b: Vector2 = RIVER_PATH[i + 1]
		var ab := b - a
		var t := clampf((p - a).dot(ab) / maxf(0.0001, ab.length_squared()), 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	var first: Vector2 = RIVER_PATH[0]
	var last: Vector2 = RIVER_PATH[RIVER_PATH.size() - 1]
	best = minf(best, minf(p.distance_to(first), p.distance_to(last)))
	return best

func _height_at(x: float, z: float) -> float:
	var n := _noise.get_noise_2d(x, z)
	var n2 := _noise.get_noise_2d(x * 2.3, z * 2.1)
	var h := n * 0.28
	# Distinct archipelago islands: anisotropic, rotated silhouettes with
	# varied elevation. Each entry: cx, cz, rx, rz, angle, height, ridge.
	var islands := [
		[-7.5, -3.0, 4.6, 3.9, 0.35, 1.25, 0.35],
		[-3.6, 1.2, 4.3, 3.7, -0.2, 1.05, 0.30],
		[1.0, 1.6, 5.6, 4.4, 0.15, 2.0, 0.75],
		[6.4, -4.0, 4.0, 3.4, 0.5, 1.95, 0.70],
		[5.0, 5.9, 4.2, 3.5, -0.35, 0.95, 0.25],
		[9.5, 5.6, 4.0, 3.7, 0.2, 1.05, 0.30],
		[12.0, -2.0, 3.2, 2.8, 0.0, 0.70, 0.20],
		[-10.5, 4.5, 3.3, 2.9, 0.4, 0.75, 0.20],
		[0.0, -9.0, 3.6, 3.0, -0.25, 0.65, 0.15],
		[-4.0, 8.5, 3.1, 2.7, 0.3, 0.60, 0.15],
		[2.5, -6.5, 2.6, 2.2, 0.1, 0.55, 0.12],
	]
	var influence := 0.0
	for isl in islands:
		var cx: float = isl[0]; var cz: float = isl[1]
		var rx: float = isl[2]; var rz: float = isl[3]
		var ang: float = isl[4]; var ih: float = isl[5]; var ridge: float = isl[6]
		var dx := x - cx
		var dz := z - cz
		var ca := cos(ang); var sa := sin(ang)
		var rxz := dx * ca + dz * sa
		var rzz := -dx * sa + dz * ca
		var nx := rxz / rx
		var nz := rzz / rz
		var d2 := nx*nx + nz*nz
		if d2 > 1.0:
			continue
		var wobble := 1.0 + _noise.get_noise_2d(x * 1.7, z * 1.7) * 0.22
		var dd := d2 / (wobble * wobble)
		if dd > 1.0:
			continue
		var falloff := 1.0 - dd
		falloff = falloff * falloff * (3.0 - 2.0 * falloff)
		h += falloff * ih + ridge * falloff * exp(-dd * 2.2)
		influence = maxf(influence, falloff)
	# Open water between islands (shallower to create more connected feel).
	if influence < 0.03:
		h = minf(h, -0.75)
	# Landmark hills keep destinations prominent.
	h += 0.95 * exp(-((x+7.5)*(x+7.5) + (z+3.0)*(z+3.0)) / 13.0)
	h += 1.10 * exp(-((x+3.6)*(x+3.6) + (z-1.2)*(z-1.2)) / 12.0)
	h += 1.55 * exp(-((x-1.0)*(x-1.0) + (z-1.6)*(z-1.6)) / 11.0)
	h += 1.85 * exp(-((x-6.4)*(x-6.4) + (z+4.0)*(z+4.0)) / 10.0)
	h += 0.95 * exp(-((x-5.0)*(x-5.0) + (z-5.9)*(z-5.9)) / 11.0)
	h += 1.05 * exp(-((x-9.5)*(x-9.5) + (z-5.6)*(z-5.6)) / 11.0)
	# Gentle rolling hills between main islands for natural elevation variation.
	h += 0.35 * exp(-((x+1.0)*(x+1.0) + (z-0.5)*(z-0.5)) / 18.0)
	h += 0.40 * exp(-((x+4.0)*(x+4.0) + (z+1.0)*(z+1.0)) / 16.0)
	h += 0.30 * exp(-((x-3.0)*(x-3.0) + (z+2.0)*(z+2.0)) / 20.0)
	h += 0.25 * exp(-((x+0.5)*(x+0.5) + (z+5.0)*(z+5.0)) / 14.0)
	# Cliff bands (smoother transitions).
	var cliff := smoothstep(1.3, 1.8, h)
	h += cliff * 0.45
	# Carve river channels (keep existing river identity).
	var rd := _river_dist(x, z)
	var carve := smoothstep(RIVER_BANK, RIVER_HALF_WIDTH + 0.6, rd)
	if carve > 0.001:
		h = lerp(h, -RIVER_DEPTH, carve)
	# Extra straits between islands (reduced to create more cohesive landmass).
	for strait in [Vector2(-1.0, -2.0), Vector2(4.0, 0.5), Vector2(8.0, 1.0), Vector2(1.0, 7.0)]:
		var sd := Vector2(x - strait.x, z - strait.y).length()
		if sd < 2.8:
			var sc := smoothstep(2.8, 0.8, sd)
			h = lerp(h, -0.5, sc * 0.45)
	# Shallow beach shelf around islands (wider, more gradual transition).
	if h < 0.55 and h > -0.55:
		h = lerp(h, 0.10, 0.50)
	h += n2 * 0.15
	return h

func _build_terrain_mesh() -> void:
	# Main terrain as height-varied mesh (more natural than stacked boxes)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var size_x := 34.0
	var size_z := 28.0
	var cx := 1.5
	var cz := 1.5
	var div := 72
	for iz in range(div + 1):
		for ix in range(div + 1):
			var fx := float(ix) / float(div)
			var fz := float(iz) / float(div)
			var x := cx - size_x * 0.5 + fx * size_x
			var z := cz - size_z * 0.5 + fz * size_z
			var y := _height_at(x, z)
			var uv := Vector2(fx, fz)
			var n2 := clampf(-_noise.get_noise_2d(x*1.7, z*1.7)*0.5+0.5, 0.0, 1.0)
			var n3 := clampf(-_noise.get_noise_2d(x*3.1, z*2.9)*0.5+0.5, 0.0, 1.0)
			var n4 := clampf(-_noise.get_noise_2d(x*0.9, z*0.8)*0.5+0.5, 0.0, 1.0)
			var c := Color("#4BBF5A").lerp(Color("#1F7A3A"), n2*0.7)
			c = c.lerp(Color("#2E8B45"), n3*0.22)
			c = c.lerp(Color("#56B86A"), n4*0.18)
			# M3.2: Enhanced sand color variations for tropical coastline.
			# Wet-sand shallows: stronger wet-sand identity at waterline.
			if y < 0.22:
				c = c.lerp(Color("#B8A878"), clampf((0.22 - y) / 0.38, 0.0, 1.0) * 0.65)
			# Sun-bleached beach shelf — wider band so sand reads at map scale.
			if y < 0.90:
				var beach := clampf((0.90 - y) / 0.75, 0.0, 1.0)
				c = c.lerp(Color("#F2E1B4"), beach * 0.92)
			# Dry sand further inland — subtle warm tone variation.
			if y >= 0.85 and y < 1.15:
				var dry := clampf((1.15 - y) / 0.30, 0.0, 1.0)
				c = c.lerp(Color("#E8D4A0"), dry * 0.35)
			# Submerged terrain must read as water, never as green land seen
			# through a translucent surface.
			if y < -0.02:
				c = c.lerp(Color("#0C3149"), clampf((-0.02 - y) / 0.45, 0.0, 1.0) * 0.9)
			# Rocky high ground and cliff bands.
			if y > 1.55:
				c = c.lerp(Color("#8A9098"), clampf((y - 1.55) / 1.0, 0.0, 0.75))
			if y > 2.25:
				c = c.lerp(Color("#6B727A"), clampf((y - 2.25) / 0.9, 0.0, 0.6))
			# Sandy river banks blending into grass.
			var rd := _river_dist(x, z)
			if rd < RIVER_BANK + 1.2:
				var bank := smoothstep(RIVER_BANK + 1.2, RIVER_HALF_WIDTH - 0.2, rd)
				c = c.lerp(Color("#D6BE8A"), bank * 0.9)
				if rd < RIVER_HALF_WIDTH - 0.3:
					c = c.lerp(Color("#9A855A"), 0.55)
			# Tropical flower patches on high grass.
			if y > 0.65 and n3 > 0.74:
				c = c.lerp(Color("#F28C28"), 0.20)
			if y > 0.5 and n4 > 0.82:
				c = c.lerp(Color("#E85D75"), 0.16)
			st.set_uv(uv)
			# Mesh vertex colours are linear; convert so authored hex values keep their
			# intended saturation instead of washing out to pale mint.
			st.set_color(c.srgb_to_linear())
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(x, y, z))
	for iz in range(div):
		for ix in range(div):
			var i := iz*(div+1)+ix
			st.add_index(i); st.add_index(i+1); st.add_index(i+div+1)
			st.add_index(i+1); st.add_index(i+div+2); st.add_index(i+div+1)
	st.generate_normals()
	var mesh := st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.96
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)
	# Seabed base — deep-water tone so it can never tint the ocean green.
	add_child(_box(Vector3(90, 1.4, 80), "seabed", Vector3(2, -1.45, 2), Vector3.ZERO, Vector3.ONE, false))

func _build_water() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(90, 80)
	plane.subdivide_width = 8
	plane.subdivide_depth = 8
	_water = MeshInstance3D.new()
	_water.mesh = plane
	_water.position = Vector3(2, -0.08, 2)
	_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Baked shoreline distance map: a stable, grounded depth input derived from
	# the real heightfield, so depth never depends on animated UV noise.
	_shore_map = _build_shore_distance_map()
	var shader_res := load("res://assets/shaders/water_adventure.gdshader")
	if shader_res:
		var sm := ShaderMaterial.new()
		sm.shader = shader_res
		_apply_shore_map(sm, 1.3)
		# M3.2: Tropical water color tuning (runtime uniforms, shader file unchanged).
		sm.set_shader_parameter("shallow_color", Color(0.22, 0.82, 0.78, 1.0))
		sm.set_shader_parameter("mid_color", Color(0.04, 0.48, 0.76, 1.0))
		sm.set_shader_parameter("deep_color", Color(0.01, 0.14, 0.38, 1.0))
		sm.set_shader_parameter("foam_color", Color(0.96, 0.99, 1.0, 1.0))
		sm.set_shader_parameter("surf_strength", 1.3)
		sm.set_shader_parameter("wave_speed", 0.22)
		_water.material_override = sm
	else:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.09, 0.40, 0.64, 0.94)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.08
		_water.material_override = m
	add_child(_water)

## --- Phase 5.0.1: baked shoreline depth -------------------------------------
## A single R8 texture holding "metres from the coastline" across the ocean
## plane. Sampled once at startup from the real heightfield, so the water shader
## has a stable depth input that follows the actual island silhouettes.
const SHORE_MAP_ORIGIN := Vector2(-43.0, -38.0)
const SHORE_MAP_SIZE := Vector2(90.0, 80.0)
const SHORE_MAP_STEP := 0.5
const SHORE_MAP_MAX_DIST := 16.0

var _shore_map: ImageTexture

func _apply_shore_map(sm: ShaderMaterial, surf_strength: float) -> void:
	if _shore_map == null:
		return
	sm.set_shader_parameter("shore_map", _shore_map)
	sm.set_shader_parameter("map_origin", SHORE_MAP_ORIGIN)
	sm.set_shader_parameter("map_size", SHORE_MAP_SIZE)
	sm.set_shader_parameter("shore_max_dist", SHORE_MAP_MAX_DIST)
	sm.set_shader_parameter("surf_strength", surf_strength)

func _build_shore_distance_map() -> ImageTexture:
	var w := int(SHORE_MAP_SIZE.x / SHORE_MAP_STEP) + 1
	var h := int(SHORE_MAP_SIZE.y / SHORE_MAP_STEP) + 1
	var far := SHORE_MAP_MAX_DIST * 4.0
	var dist := PackedFloat32Array()
	dist.resize(w * h)
	for iz in range(h):
		var z: float = SHORE_MAP_ORIGIN.y + float(iz) * SHORE_MAP_STEP
		for ix in range(w):
			var x: float = SHORE_MAP_ORIGIN.x + float(ix) * SHORE_MAP_STEP
			dist[iz * w + ix] = 0.0 if _height_at(x, z) > -0.06 else far
	# Chamfer distance transform (two sweeps).
	var diag := SHORE_MAP_STEP * 1.41421356
	for iz in range(h):
		for ix in range(w):
			var i := iz * w + ix
			var v: float = dist[i]
			if ix > 0: v = minf(v, dist[i - 1] + SHORE_MAP_STEP)
			if iz > 0:
				v = minf(v, dist[i - w] + SHORE_MAP_STEP)
				if ix > 0: v = minf(v, dist[i - w - 1] + diag)
				if ix < w - 1: v = minf(v, dist[i - w + 1] + diag)
			dist[i] = v
	for iz in range(h - 1, -1, -1):
		for ix in range(w - 1, -1, -1):
			var i := iz * w + ix
			var v: float = dist[i]
			if ix < w - 1: v = minf(v, dist[i + 1] + SHORE_MAP_STEP)
			if iz < h - 1:
				v = minf(v, dist[i + w] + SHORE_MAP_STEP)
				if ix < w - 1: v = minf(v, dist[i + w + 1] + diag)
				if ix > 0: v = minf(v, dist[i + w - 1] + diag)
			dist[i] = v
	var img := Image.create(w, h, false, Image.FORMAT_R8)
	for iz in range(h):
		for ix in range(w):
			var d: float = clampf(dist[iz * w + ix] / SHORE_MAP_MAX_DIST, 0.0, 1.0)
			img.set_pixel(ix, iz, Color(d, d, d, 1.0))
	return ImageTexture.create_from_image(img)

## Smooth Catmull-Rom samples through the river control points.
func _river_samples(count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var pts := RIVER_PATH
	var n := pts.size()
	for i in range(count):
		var t := float(i) / float(count - 1) * float(n - 1)
		var seg := clampi(int(t), 0, n - 2)
		var lt := t - float(seg)
		var p0: Vector2 = pts[clampi(seg - 1, 0, n - 1)]
		var p1: Vector2 = pts[seg]
		var p2: Vector2 = pts[seg + 1]
		var p3: Vector2 = pts[clampi(seg + 2, 0, n - 1)]
		var a := p1 * 2.0
		var b := (p2 - p0)
		var c := (p0 * 2.0) - (p1 * 5.0) + (p2 * 4.0) - p3
		var d := (-p0) + (p1 * 3.0) - (p2 * 3.0) + p3
		out.append((a + b * lt + c * lt * lt + d * lt * lt * lt) * 0.5)
	return out

func _build_river_channel() -> void:
	var samples := _river_samples(56)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := RIVER_HALF_WIDTH - 0.15
	var y := -0.06
	var u := 0.0
	for i in range(samples.size()):
		var p: Vector2 = samples[i]
		var prev: Vector2 = samples[maxi(0, i - 1)]
		var next: Vector2 = samples[mini(samples.size() - 1, i + 1)]
		var dir := (next - prev).normalized()
		if dir == Vector2.ZERO:
			dir = Vector2.RIGHT
		var nrm := Vector2(-dir.y, dir.x)
		var taper := 1.0
		if i == 0 or i == samples.size() - 1:
			taper = 0.55
		var w := half * taper
		st.set_uv(Vector2(0.0, u))
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(p.x - nrm.x * w, y, p.y - nrm.y * w))
		st.set_uv(Vector2(1.0, u))
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(p.x + nrm.x * w, y, p.y + nrm.y * w))
		u += prev.distance_to(p) * 0.22
	for i in range(samples.size() - 1):
		var a := i * 2
		st.add_index(a); st.add_index(a + 2); st.add_index(a + 1)
		st.add_index(a + 1); st.add_index(a + 2); st.add_index(a + 3)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "RiverWater"
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader_res := load("res://assets/shaders/water_adventure.gdshader")
	if shader_res:
		var sm := ShaderMaterial.new()
		sm.shader = shader_res
		_apply_shore_map(sm, 0.0)
		# M3.2: River water tuned lighter and more transparent than ocean.
		sm.set_shader_parameter("shallow_color", Color(0.30, 0.78, 0.82, 1.0))
		sm.set_shader_parameter("mid_color", Color(0.12, 0.55, 0.72, 1.0))
		sm.set_shader_parameter("deep_color", Color(0.06, 0.30, 0.52, 1.0))
		sm.set_shader_parameter("foam_color", Color(0.95, 0.98, 1.0, 1.0))
		sm.set_shader_parameter("surf_strength", 0.4)
		sm.set_shader_parameter("wave_speed", 0.15)
		mi.material_override = sm
	else:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.24, 0.66, 0.85, 0.86)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.06
		mi.material_override = m
	add_child(mi)
	# Foam/bank stones keep the shoreline readable from the play camera.
	var stone := SphereMesh.new(); stone.radius = 0.2; stone.height = 0.36; stone.radial_segments = 7; stone.rings = 4
	var rock_xf: Array[Transform3D] = []
	for i in range(4, samples.size() - 4, 3):
		var p: Vector2 = samples[i]
		var prev: Vector2 = samples[i - 1]
		var dir := (p - prev).normalized()
		var nrm := Vector2(-dir.y, dir.x)
		for s in [-1.0, 1.0]:
			var q: Vector2 = p + nrm * (RIVER_HALF_WIDTH + 0.25) * float(s)
			var b := Basis(Vector3.UP, randf() * TAU).scaled(Vector3(randf_range(0.8, 1.5), randf_range(0.6, 1.1), randf_range(0.8, 1.4)))
			rock_xf.append(Transform3D(b, Vector3(q.x, _height_at(q.x, q.y) + 0.05, q.y)))
	_add_multimesh(stone, _mat["rock"], rock_xf, false)

func _build_river_crossing() -> void:
	# Trail from the simile clearing down to the south beach, bridging the river.
	var spur := [Vector2(-3.8, 1.1), Vector2(-3.5, -1.6), Vector2(-3.5, -4.2),
		Vector2(-3.5, -8.4), Vector2(-4.6, -10.4)]
	for i in range(spur.size() - 1):
		var a: Vector2 = spur[i]
		var b: Vector2 = spur[i + 1]
		var midp := (a + b) * 0.5
		if _river_dist(midp.x, midp.y) < RIVER_HALF_WIDTH + 0.9:
			continue
		var ay := _height_at(a.x, a.y) + 0.04
		var by := _height_at(b.x, b.y) + 0.04
		var seg := _box(Vector3(0.9, 0.06, a.distance_to(b) + 0.1), "dirt",
			Vector3(midp.x, (ay + by) * 0.5, midp.y), Vector3.ZERO, Vector3.ONE, false)
		add_child(seg)
		seg.look_at(Vector3(b.x, seg.position.y, b.y), Vector3.UP)
	# Bridge deck perpendicular to the river at the crossing point.
	var cross := Vector2(-3.5, -5.9)
	var north := Vector2(-3.5, -3.9)
	var south := Vector2(-3.5, -7.9)
	var deck_y := 0.24
	var span := north.distance_to(south)
	var width := 2.6
	# Main deck
	var deck := _box(Vector3(width, 0.18, span + 0.2), "wood",
		Vector3(cross.x, deck_y, cross.y), Vector3.ZERO, Vector3.ONE, false)
	add_child(deck)
	# Planks
	for i in range(9):
		var z := lerpf(north.y, south.y, float(i) / 8.0)
		var plank := _box(Vector3(width + 0.15, 0.07, 0.34), "wood_d",
			Vector3(cross.x, deck_y + 0.11, z), Vector3.ZERO, Vector3.ONE, false)
		add_child(plank)
	# Cross beams underneath
	for i in range(3):
		var z := lerpf(north.y, south.y, float(i) / 2.0)
		var beam := _box(Vector3(width + 0.1, 0.12, 0.22), "wood_d",
			Vector3(cross.x, deck_y - 0.05, z), Vector3.ZERO, Vector3.ONE, false)
		add_child(beam)
	# Side rails
	for sgn in [-1.0, 1.0]:
		var rail := _box(Vector3(0.1, 0.12, span + 0.2), "wood_d",
			Vector3(cross.x + (width * 0.5 - 0.08) * sgn, deck_y + 0.72, cross.y), Vector3.ZERO, Vector3.ONE, false)
		add_child(rail)
		var rope := _box(Vector3(0.05, 0.05, span + 0.2), "wood_d",
			Vector3(cross.x + (width * 0.5 - 0.08) * sgn, deck_y + 0.86, cross.y), Vector3.ZERO, Vector3.ONE, false)
		add_child(rope)
	# Posts
	for z in [north.y, cross.y, south.y]:
		for sgn in [-1.0, 1.0]:
			add_child(_box(Vector3(0.14, 0.82, 0.14), "wood_d",
				Vector3(cross.x + (width * 0.5 - 0.08) * sgn, deck_y + 0.35, z), Vector3.ZERO, Vector3.ONE, false))
	# Stone abutments (extended to water level for natural landfall)
	var water_level := -0.06
	for z in [north.y, south.y]:
		var terrain_h := _height_at(cross.x, z)
		var base_h := maxf(terrain_h, water_level)
		var abut_h := deck_y - base_h + 0.18
		var abut_center_y := (deck_y + base_h) * 0.5
		add_child(_box(Vector3(width + 0.6, abut_h, 0.7), "rock",
			Vector3(cross.x, abut_center_y, z), Vector3.ZERO, Vector3.ONE, false))

func _build_extra_bridges() -> void:
	# Additional tropical wooden bridges connecting the archipelago islands.
	var bridges := [
		[Vector2(-3.8, 1.1), Vector2(-1.0, 2.0)],
		[Vector2(2.0, 2.8), Vector2(5.2, 5.8)],
		[Vector2(6.8, -4.0), Vector2(9.6, 5.9)],
	]
	for b in bridges:
		var a: Vector2 = b[0]; var bb: Vector2 = b[1]
		var mid := (a + bb) * 0.5
		var ay := _height_at(a.x, a.y) + 0.05
		var by := _height_at(bb.x, bb.y) + 0.05
		var deck_y := (ay + by) * 0.5
		var length := a.distance_to(bb)
		var width := 1.3
		var dir := (bb - a).normalized()
		var ang := atan2(dir.x, dir.y)
		var pitch := atan2(by - ay, length)
		var rot := Vector3(rad_to_deg(pitch), rad_to_deg(ang), 0)
		# Deck (tilted to follow terrain slope)
		var deck := _box(Vector3(width, 0.14, length + 0.2), "wood",
			Vector3(mid.x, deck_y, mid.y), rot, Vector3.ONE, false)
		add_child(deck)
		# Planks (tilted to match deck slope)
		for i in range(6):
			var t := float(i) / 5.0
			var px := lerpf(a.x, bb.x, t)
			var pz := lerpf(a.y, bb.y, t)
			var py := lerpf(ay, by, t)
			var plank := _box(Vector3(width + 0.1, 0.06, 0.3), "wood_d",
				Vector3(px, py + 0.09, pz), rot, Vector3.ONE, false)
			add_child(plank)
		# Rails (tilted to match deck slope)
		for sgn in [-1.0, 1.0]:
			var perp: Vector2 = Vector2(-dir.y, dir.x) * (width * 0.5 - 0.06) * sgn
			var rail := _box(Vector3(0.08, 0.1, length + 0.2), "wood_d",
				Vector3(mid.x + perp.x, deck_y + 0.62, mid.y + perp.y), rot, Vector3.ONE, false)
			add_child(rail)
		# Posts at ends (vertical, height from terrain to deck)
		for pt in [a, bb]:
			var pth := _height_at(pt.x, pt.y) + 0.05
			# Use terrain height at this end for post height
			var end_deck_y := ay if pt == a else by
			var actual_post_h := end_deck_y - pth + 0.05
			for sgn in [-1.0, 1.0]:
				var perp: Vector2 = Vector2(-dir.y, dir.x) * (width * 0.5 - 0.06) * sgn
				add_child(_box(Vector3(0.12, maxf(0.15, actual_post_h), 0.12), "wood_d",
					Vector3(pt.x + perp.x, pth + actual_post_h * 0.5, pt.y + perp.y), Vector3.ZERO, Vector3.ONE, false))
		# Abutments (extended from terrain to deck level)
		for pt in [a, bb]:
			var pth := _height_at(pt.x, pt.y)
			var end_deck_y := ay if pt == a else by
			var abut_h := end_deck_y - pth + 0.16
			var abut_center_y := (end_deck_y + pth) * 0.5
			add_child(_box(Vector3(width + 0.4, maxf(0.16, abut_h), 0.6), "rock",
				Vector3(pt.x, abut_center_y, pt.y), Vector3(0, rad_to_deg(ang), 0), Vector3.ONE, false))

func _build_paths() -> void:
	var pts := [
		Vector3(-7.2, 0, -3.0), Vector3(-5.4, 0, -0.8), Vector3(-3.8, 0, 1.1),
		Vector3(-1.0, 0, 2.0), Vector3(1.8, 0, 2.8), Vector3(3.6, 0, 4.1),
		Vector3(5.1, 0, 5.7), Vector3(7.4, 0, 5.8), Vector3(9.4, 0, 5.9)
	]
	for i in range(pts.size()):
		pts[i].y = _height_at(pts[i].x, pts[i].z) + 0.04
	for i in range(pts.size()-1):
		var a: Vector3 = pts[i]; var b: Vector3 = pts[i+1]
		var mid := (a+b)*0.5
		var seg := _box(Vector3(1.05, 0.06, a.distance_to(b)+0.15), "dirt2", mid, Vector3.ZERO, Vector3.ONE, false)
		add_child(seg)
		seg.look_at(Vector3(b.x, mid.y, b.z), Vector3.UP)
		for t in [0.25, 0.55, 0.85]:
			var p := a.lerp(b, t)
			var side := (b-a).cross(Vector3.UP).normalized() * 0.62
			add_child(_sph(0.1, "rock", p + side + Vector3(0,0.04,0), Vector3(1.3,0.55,1.0), 6, 4, false))
	# branch to summit
	for pair in [[Vector3(3.6,_height_at(3.6,4.1)+0.04,4.1), Vector3(5.4,_height_at(5.4,1.2)+0.04,1.2)],
				 [Vector3(5.4,_height_at(5.4,1.2)+0.04,1.2), Vector3(6.6,_height_at(6.6,-2.2)+0.04,-2.2)]]:
		var a: Vector3 = pair[0]; var b: Vector3 = pair[1]; var mid := (a+b)*0.5
		var seg := _box(Vector3(0.72, 0.06, a.distance_to(b)+0.12), "dirt", mid, Vector3.ZERO, Vector3.ONE, false)
		add_child(seg)
		seg.look_at(Vector3(b.x, mid.y, b.z), Vector3.UP)

func _add_multimesh(mesh: Mesh, mat: Material, transforms: Array[Transform3D], shadow := true) -> void:
	if transforms.is_empty(): return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
func _build_instanced_nature() -> void:
	# Task 27/Step 3: try external nature GLBs (Quaternius/CC0) via MultiMesh; fallback to procedural.if _try_build_external_nature():
	# External FBX nature loaded; secondary vegetation pass adds smaller plants on top.
	_build_secondary_vegetation()
	return
	# Varied, Android-conscious instanced nature. Avoids dense cover over landmarks/markers.
	var canopy := SphereMesh.new(); canopy.radius = 0.58; canopy.height = 1.16; canopy.radial_segments = 9; canopy.rings = 5
	var canopy2 := SphereMesh.new(); canopy2.radius = 0.46; canopy2.height = 0.92; canopy2.radial_segments = 8; canopy2.rings = 5
	var canopy_wide := SphereMesh.new(); canopy_wide.radius = 0.66; canopy_wide.height = 1.0; canopy_wide.radial_segments = 9; canopy_wide.rings = 5
	var trunk_m := CylinderMesh.new(); trunk_m.top_radius = 0.065; trunk_m.bottom_radius = 0.115; trunk_m.height = 1.2; trunk_m.radial_segments = 7
	var trunk_slim := CylinderMesh.new(); trunk_slim.top_radius = 0.05; trunk_slim.bottom_radius = 0.085; trunk_slim.height = 1.55; trunk_slim.radial_segments = 6
	var rock_m := SphereMesh.new(); rock_m.radius = 0.18; rock_m.height = 0.34; rock_m.radial_segments = 7; rock_m.rings = 4
	var bush_m := SphereMesh.new(); bush_m.radius = 0.26; bush_m.height = 0.4; bush_m.radial_segments = 7; bush_m.rings = 4
	var leaf_xf: Array[Transform3D] = []
	var leaf2_xf: Array[Transform3D] = []
	var leafw_xf: Array[Transform3D] = []
	var trunk_xf: Array[Transform3D] = []
	var trunks_xf: Array[Transform3D] = []
	var rock_xf: Array[Transform3D] = []
	var bush_xf: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new(); rng.seed = 4242
	var landmarks := [Vector3(-7.4,0,-3.2), Vector3(-3.8,0,1.1), Vector3(2.0,0,2.8), Vector3(5.2,0,5.8), Vector3(6.8,0,-4.0), Vector3(9.6,0,5.9)]
	for _i in range(96):
		var x := rng.randf_range(-13.2, 12.8)
		var z := rng.randf_range(-10.2, 10.2)
		var h := _height_at(x, z)
		if h < 0.22: continue
		if absf(z - 2.8) < 1.5 and x > -2.2 and x < 8.2 and z > 0.8: continue
		# Keep the river channel, its banks and the bridge trail clear.
		if _river_dist(x, z) < RIVER_BANK - 0.6: continue
		if absf(x + 3.5) < 1.1 and z < 1.4 and z > -10.6: continue
		var near := false
		for lp in landmarks:
			if Vector2(x - lp.x, z - lp.z).length() < 2.6: near = true; break
		if near: continue
		var s := rng.randf_range(0.68, 1.45)
		var yaw := rng.randf() * TAU
		var roll := rng.randf_range(-0.04, 0.04)
		var base := Basis(Vector3.UP, yaw).rotated(Basis(Vector3.UP, yaw).x, roll)
		var kind := rng.randf()
		if kind < 0.42:
			trunk_xf.append(Transform3D(base.scaled(Vector3(s,s*rng.randf_range(0.95,1.2),s)), Vector3(x, h + 0.55*s, z)))
			leaf_xf.append(Transform3D(Basis(Vector3.UP, yaw + rng.randf_range(-0.4,0.4)).scaled(Vector3(s*rng.randf_range(0.95,1.2), s*rng.randf_range(0.85,1.05), s*rng.randf_range(0.95,1.2))), Vector3(x, h + 1.38*s, z)))
		elif kind < 0.72:
			trunks_xf.append(Transform3D(base.scaled(Vector3(s*0.9,s*rng.randf_range(1.1,1.35),s*0.9)), Vector3(x, h + 0.72*s, z)))
			leaf2_xf.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s*0.72, s*rng.randf_range(1.05,1.35), s*0.72)), Vector3(x, h + 1.68*s, z)))
		else:
			trunk_xf.append(Transform3D(base.scaled(Vector3(s*0.85,s*0.82,s*0.85)), Vector3(x, h + 0.45*s, z)))
			leafw_xf.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s*rng.randf_range(1.05,1.3), s*rng.randf_range(0.68,0.88), s*rng.randf_range(1.05,1.3))), Vector3(x, h + 1.02*s, z)))
		if rng.randf() < 0.28:
			bush_xf.append(Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3(s*rng.randf_range(0.7,1.05), s*rng.randf_range(0.55,0.8), s*rng.randf_range(0.7,1.05))), Vector3(x+rng.randf_range(-0.45,0.45), h+0.1*s, z+rng.randf_range(-0.45,0.45))))
	for _i in range(56):
		var x := rng.randf_range(-12.0, 13.0); var z := rng.randf_range(-9.0, 9.0)
		var h := _height_at(x, z)
		if h < 0.15: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.3: continue
		var s := rng.randf_range(0.6, 1.55)
		rock_xf.append(Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3(s*rng.randf_range(0.9,1.25), s*rng.randf_range(0.38,0.68), s*rng.randf_range(0.8,1.15))), Vector3(x, h+0.07, z)))
	_add_multimesh(canopy, _mat["leaf"], leaf_xf)
	_add_multimesh(canopy2, _mat["leaf2"], leaf2_xf)
	_add_multimesh(canopy_wide, _mat["leaf3"], leafw_xf)
	_add_multimesh(trunk_m, _mat["bark"], trunk_xf)
	_add_multimesh(trunk_slim, _mat["bark2"] if _mat.has("bark2") else _mat["bark"], trunks_xf)
	_add_multimesh(bush_m, _mat["leaf3"], bush_xf, false)
	_add_multimesh(rock_m, _mat["rock"], rock_xf)

## Riverbank + beach palms and small flowering ground cover. Two MultiMeshes keep
## the draw-call cost flat on Android.
func _build_river_palms() -> void:
	var samples := _river_samples(56)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.075; trunk.bottom_radius = 0.105; trunk.height = 1.0; trunk.radial_segments = 6
	var frond := SphereMesh.new()
	frond.radius = 0.52; frond.height = 0.16; frond.radial_segments = 7; frond.rings = 4
	var trunk_xf: Array[Transform3D] = []
	var frond_xf: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new(); rng.seed = 9091
	for i in range(5, samples.size() - 6, 3):
		var p: Vector2 = samples[i]
		var prev: Vector2 = samples[i - 1]
		var dir := (p - prev).normalized()
		var nrm := Vector2(-dir.y, dir.x)
		for s in [-1.0, 1.0]:
			if rng.randf() < 0.35:
				continue
			var off := RIVER_BANK + rng.randf_range(0.1, 1.5)
			var q: Vector2 = p + nrm * off * float(s)
			var h := _height_at(q.x, q.y)
			if h < 0.2:
				continue
			var th := rng.randf_range(2.2, 2.9)
			var lean := rng.randf_range(-0.10, 0.10)
			var base := Basis(Vector3.UP, rng.randf() * TAU).rotated(Vector3.RIGHT, lean)
			trunk_xf.append(Transform3D(base.scaled(Vector3(1, th, 1)), Vector3(q.x, h + th * 0.5, q.y)))
			var top := Vector3(q.x, h + th, q.y)
			for f in range(5):
				var ang := TAU * float(f) / 5.0 + rng.randf_range(-0.15, 0.15)
				var fb := Basis(Vector3.UP, ang) * Basis(Vector3.RIGHT, -0.55)
				frond_xf.append(Transform3D(fb.scaled(Vector3(1.0, 1.0, 1.0)), top + Vector3(cos(ang) * 0.42, 0.06, sin(ang) * 0.42)))
	_add_multimesh(trunk, _mat["bark2"], trunk_xf)
	_add_multimesh(frond, _mat["palm"], frond_xf, false)
	# Flowering ground cover in warm FIGULEXORA accents.
	var flower := SphereMesh.new(); flower.radius = 0.075; flower.height = 0.09; flower.radial_segments = 6; flower.rings = 3
	var gold: Array[Transform3D] = []
	var rose: Array[Transform3D] = []
	for _i in range(70):
		var x := rng.randf_range(-12.0, 12.0)
		var z := rng.randf_range(-9.0, 9.5)
		var h := _height_at(x, z)
		if h < 0.3:
			continue
		if _river_dist(x, z) < RIVER_BANK - 0.4:
			continue
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.4)), Vector3(x, h + 0.07, z))
		if rng.randf() < 0.55:
			gold.append(xf)
		else:
			rose.append(xf)
	_add_multimesh(flower, _mat["gold"], gold, false)
	_add_multimesh(flower, _mat["red"], rose, false)

func _try_build_external_nature() -> bool:
	# Scan curated/integrated assets only (avoids loading hundreds of raw source-pack FBXs).
	var roots := ["res://assets/environments/nature", "res://assets/nature"]
	var files: Array[String] = []
	for r in roots:
		_collect_nature_files(r, files)
	if files.is_empty():
		return false
	var tree_meshes: Array[Dictionary] = []
	var rock_meshes: Array[Dictionary] = []
	for p in files:
		var res := load(p)
		if res == null:
			continue
		var inst: Node = null
		if res is PackedScene:
			inst = (res as PackedScene).instantiate()
		elif res is Mesh:
			var mi := MeshInstance3D.new(); mi.mesh = res; inst = mi
		if inst == null:
			continue
		var mi: MeshInstance3D = null
		if inst is MeshInstance3D:
			mi = inst as MeshInstance3D
		else:
			var mis := inst.find_children("*", "MeshInstance3D", true, false)
			if mis.size() > 0:
				mi = mis[0] as MeshInstance3D
		if mi and mi.mesh:
			# Quaternius FBX often uses vertex colors; ensure visible coloring.
			var mat: Material = mi.material_override if mi.material_override else mi.get_active_material(0)
			if mat is StandardMaterial3D:
				var sm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				sm.vertex_color_use_as_albedo = true
				mat = sm
			else:
				var sm2 := StandardMaterial3D.new()
				sm2.vertex_color_use_as_albedo = true
				sm2.albedo_color = Color.WHITE
				sm2.roughness = 0.9
				mat = sm2
			var pl := p.to_lower()
			var target_h := 1.8
			if pl.find("plant") != -1:
				target_h = 0.5
			elif pl.find("bush") != -1:
				target_h = 0.8
			var info := {"mesh": mi.mesh, "mat": mat, "xf": _asset_mesh_transform(inst, mi), "target_h": target_h}
			if pl.find("rock") != -1 or pl.find("stone") != -1 or pl.find("boulder") != -1:
				rock_meshes.append(info)
			elif pl.find("tree") != -1 or pl.find("pine") != -1 or pl.find("palm") != -1 or pl.find("plant") != -1 or pl.find("bush") != -1 or pl.find("grass") != -1:
				tree_meshes.append(info)
			else:
				tree_meshes.append(info)
		inst.free()
	if tree_meshes.is_empty() and rock_meshes.is_empty():
		return false
	var rng := RandomNumberGenerator.new(); rng.seed = 4242
	var landmarks := [Vector3(-7.4,0,-3.2), Vector3(-3.8,0,1.1), Vector3(2.0,0,2.8), Vector3(5.2,0,5.8), Vector3(6.8,0,-4.0), Vector3(9.6,0,5.9)]
	_scatter_external(tree_meshes, rng, landmarks, 95, false)
	_scatter_external(rock_meshes, rng, landmarks, 50, true)
	return true

func _collect_nature_files(dir_path: String, out: Array[String]) -> void:
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(dir_path)):
		return
	var da := DirAccess.open(dir_path)
	if da == null:
		return
	da.list_dir_begin()
	var n := da.get_next()
	while n != "":
		if n == "." or n == "..":
			n = da.get_next(); continue
		var full := dir_path.path_join(n)
		if da.current_is_dir():
			_collect_nature_files(full, out)
		else:
			var nl := n.to_lower()
			if nl.ends_with(".glb") or nl.ends_with(".gltf") or nl.ends_with(".fbx") or nl.ends_with(".res") or nl.ends_with(".tscn"):
				out.append(full)
		n = da.get_next()
	da.list_dir_end()

## Chain of declared node transforms from the asset root down to its mesh instance.
## These assets are authored Z-up with the cm→m factor on the mesh node itself
## (scale 100, rotation -90° about X). Copying only the ArrayMesh discards that
## chain, which lays every model on its side — so the chain is carried into the
## MultiMesh instance basis instead.
func _asset_mesh_transform(root: Node, mi: Node3D) -> Transform3D:
	var chain: Array[Node3D] = []
	var n: Node = mi
	while n != null and n != root:
		if n is Node3D:
			chain.append(n as Node3D)
		n = n.get_parent()
	var xf := Transform3D.IDENTITY
	for i in range(chain.size() - 1, -1, -1):
		xf = xf * chain[i].transform
	return xf

## Lowest reachable Y of an axis-aligned box after a rotation/scale basis, used to
## seat trunks and rocks on the terrain instead of floating or half-burying them.
func _aabb_lowest_y(box: AABB, b: Basis) -> float:
	var lo := INF
	for i in range(8):
		var c := box.position + Vector3(
			box.size.x * float(i & 1),
			box.size.y * float((i >> 1) & 1),
			box.size.z * float((i >> 2) & 1))
		lo = minf(lo, (b * c).y)
	return lo

## World units per FBX mesh-local unit. The asset's own 100× node scale is replaced
## by this design scale so trees land at ~0.8–1.7 units against 0.82-unit buildings.
const EXTERNAL_NATURE_SCALE := 28.0
## Small downward bias so trunks and rocks meet the ground rather than rest on it.
const EXTERNAL_NATURE_SINK := 0.04

func _scatter_external(mesh_infos: Array[Dictionary], rng: RandomNumberGenerator, landmarks: Array, count: int, rocks: bool) -> void:
	if mesh_infos.is_empty():
		return
	# group transforms per mesh/material bucket (simple: one bucket per info)
	for info in mesh_infos:
		var mesh: Mesh = info.get("mesh")
		var mat: Material = info.get("mat")
		if mesh == null:
			continue
		var asset: Transform3D = info.get("xf", Transform3D.IDENTITY)
		var rot := asset.basis.orthonormalized()
		var bounds: AABB = mesh.get_aabb()
		var xfs: Array[Transform3D] = []
		for _i in range(maxi(1, count / maxi(1, mesh_infos.size()))):
			var x := rng.randf_range(-13.2, 12.8)
			var z := rng.randf_range(-10.2, 10.2)
			var h := _height_at(x, z)
			if h < (0.15 if rocks else 0.22): continue
			# Keep river/path corridor and mission landmarks clear/walkable.
			if absf(z - 2.8) < 1.5 and x > -2.2 and x < 8.2 and z > 0.8: continue
			var near := false
			for lp in landmarks:
				if Vector2(x - lp.x, z - lp.z).length() < 2.6: near = true; break
			if near: continue
			# Same channel/bank clearance the procedural scatter uses, so instanced
			# models never stand in the river or on a bridge approach.
			var keep_out := RIVER_HALF_WIDTH + 0.3 if rocks else RIVER_BANK - 0.6
			if _river_dist(x, z) < keep_out: continue
			var base_s := rng.randf_range(0.75, 1.25)
			# Per-mesh scale normalization: target consistent height regardless of mesh size.
			# Z-up mesh AABB: Z dimension becomes Y-up height after rotation.
			var target_h: float = info.get("target_h", 1.8 if not rocks else 0.25)
			var mesh_h: float = maxf(0.001, bounds.size.z)
			var norm_scale := target_h / mesh_h
			var s := base_s * norm_scale
			var yaw := rng.randf() * TAU
			# Asset rotation restores Z-up→Y-up and the declared origin offset;
			# yaw then spins the model about world up.
			var b := Basis(Vector3.UP, yaw) * rot.scaled(Vector3.ONE * s)
			var o := b * asset.origin
			var ground := h - EXTERNAL_NATURE_SINK - _aabb_lowest_y(bounds, b)
			xfs.append(Transform3D(b, Vector3(x + o.x, ground, z + o.z)))
		if mat:
			_add_multimesh(mesh, mat, xfs, not rocks)
		else:
			_add_multimesh(mesh, StandardMaterial3D.new(), xfs, not rocks)


func _build_landmarks() -> void:
	_landmark_nodes["crash"] = _build_crash_site(Vector3(-7.4, _height_at(-7.4,-3.2), -3.2))
	_landmark_nodes["simile"] = _build_jungle(Vector3(-3.8, _height_at(-3.8,1.1), 1.1))
	_landmark_nodes["metaphor"] = _build_river(Vector3(2.0, _height_at(2.0,2.8), 2.8))
	_landmark_nodes["personification"] = _build_repair(Vector3(5.2, _height_at(5.2,5.8), 5.8))
	_landmark_nodes["mastery"] = _build_mastery(Vector3(6.8, _height_at(6.8,-4.0), -4.0))
	_landmark_nodes["home"] = _build_home(Vector3(9.6, _height_at(9.6,5.9), 5.9))

func _build_crash_site(p: Vector3) -> Node3D:
	# Recognizable wreckage + trail signpost; marker stays clear above.
	var base := Node3D.new(); base.name = "LandmarkCrash"; base.position = p; add_child(base)
	# scorched ground patch
	base.add_child(_cyl(1.25,1.45,0.05,"dirt", Vector3(0.15,0.03,0.05), Vector3(0,0,0), 14, false))
	# fuselage/body
	base.add_child(_box(Vector3(2.35, 0.58, 0.68), "metal", Vector3(0.25,0.52,0), Vector3(8,-24,12)))
	base.add_child(_box(Vector3(0.72, 0.34, 0.52), "metal_d", Vector3(1.55,0.48,-0.05), Vector3(4,-24,8)))
	# wings/tail fragments
	base.add_child(_box(Vector3(0.72, 0.07, 2.55), "metal_d", Vector3(-0.25,0.72,0.12), Vector3(0,-24,8)))
	base.add_child(_box(Vector3(0.62, 0.07, 1.95), "metal_d", Vector3(0.95,0.4,-0.22), Vector3(0,-24,-14)))
	base.add_child(_box(Vector3(0.1, 0.55, 0.42), "metal_d", Vector3(-0.95,0.78,0.0), Vector3(0,-24,0), Vector3.ONE, false))
	# cockpit glass
	base.add_child(_box(Vector3(0.52, 0.26, 0.46), "glass", Vector3(-0.62,0.74,0.04), Vector3(8,-24,12), Vector3.ONE, false))
	# warning signpost (clear landmark cue)
	base.add_child(_cyl(0.055,0.065,1.45,"wood_d", Vector3(-1.35,0.88,0.95), Vector3(0,0,0), 6))
	base.add_child(_box(Vector3(0.85,0.38,0.06),"wood", Vector3(-1.35,1.56,0.95), Vector3(0,10,0)))
	base.add_child(_box(Vector3(0.72,0.08,0.07),"orange", Vector3(-1.35,1.56,0.95), Vector3(0,10,0), Vector3.ONE, false))
	# Extra wreckage and jungle growth for a richer crash-site read.
	base.add_child(_box(Vector3(0.95,0.12,0.34),"metal_d", Vector3(-0.35,0.18,1.15), Vector3(0,-12,6), Vector3.ONE, false))
	base.add_child(_sph(0.34,"leaf3", Vector3(-1.9,0.35,0.35), Vector3(1.2,0.9,1.2), 8, 5, false))
	base.add_child(_sph(0.26,"leaf2", Vector3(1.65,0.28,-0.55), Vector3(1.0,0.8,1.0), 7, 4, false))
	return base

func _build_jungle(p: Vector3) -> Node3D:
	var n := Node3D.new(); n.name = "LandmarkSimile"; n.position = p; add_child(n)
	for o in [Vector3(-1.1,0,-0.7), Vector3(0.2,0,0.1), Vector3(1.2,0,-0.5), Vector3(-0.4,0,1.0), Vector3(1.0,0,0.9)]:
		var s := 1.0 + float(o.x)*0.03
		n.add_child(_cyl(0.1,0.16,1.5*s,"bark", o+Vector3(0,0.75*s,0), Vector3(0,0,0), 8))
		n.add_child(_sph(0.65*s,"leaf", o+Vector3(0,1.75*s,0), Vector3(1.05,0.92,1.05), 10, 6))
		n.add_child(_sph(0.42*s,"leaf2", o+Vector3(0.2,2.0*s,0.1), Vector3.ONE, 8, 5))
	# jungle gate marker
	n.add_child(_cyl(0.08,0.09,1.7,"wood_d", Vector3(0,1.05,0), Vector3(0,0,0), 7))
	n.add_child(_sph(0.26,"leaf3", Vector3(0,2.05,0), Vector3(1.1,0.8,1.1), 8, 5, false))
	# denser jungle vignette
	for o in [Vector3(-1.8,0,0.6), Vector3(1.6,0,1.2), Vector3(0.1,0,-1.3)]:
		n.add_child(_cyl(0.07,0.11,1.2,"bark", o+Vector3(0,0.6,0), Vector3(0,0,0), 7))
		n.add_child(_sph(0.42,"leaf", o+Vector3(0,1.35,0), Vector3(1.0,0.85,1.0), 8, 5, false))
	return n
func _build_secondary_vegetation() -> void:
	# Secondary tropical vegetation pass: ferns, small bushes, ground cover.
	# Runs after external nature scatter; preserves all corrected FBX trees/rocks.
	# Dense but controlled variety for lushness without obscuring landmarks.
	var rng := RandomNumberGenerator.new(); rng.seed = 5150
	# Fern-like vegetation (tropical filmy ferns).
	var fern := SphereMesh.new(); fern.radius = 0.16; fern.height = 0.22; fern.radial_segments = 6; fern.rings = 3
	var fern_xf: Array[Transform3D] = []
	for _i in range(60):
		var x := rng.randf_range(-13.0, 13.0)
		var z := rng.randf_range(-9.5, 9.5)
		var h := _height_at(x, z)
		if h < 0.28: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.5: continue
		var s := rng.randf_range(0.7, 1.25)
		fern_xf.append(Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3(s, s*0.6, s)), Vector3(x, h+0.08*s, z)))
	_add_multimesh(fern, _mat["leaf2"], fern_xf, false)
	# Small bush accents (low-growing, colorful).
	var bush_m := SphereMesh.new(); bush_m.radius = 0.26; bush_m.height = 0.4; bush_m.radial_segments = 7; bush_m.rings = 4
	var bush_xf2: Array[Transform3D] = []
	for _i in range(40):
		var x := rng.randf_range(-13.0, 13.0)
		var z := rng.randf_range(-9.5, 9.5)
		var h := _height_at(x, z)
		if h < 0.3: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.5: continue
		var s := rng.randf_range(0.5, 0.8)
		var yaw := rng.randf() * TAU
		bush_xf2.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s*0.7, s)), Vector3(x, h+0.1*s, z)))
	_add_multimesh(bush_m, _mat["leaf3"], bush_xf2, false)
	# Low ground cover in FIGULEXORA accent colors (warm gold/red spheres).
	var flower := SphereMesh.new(); flower.radius = 0.075; flower.height = 0.09; flower.radial_segments = 6; flower.rings = 3
	var gold_xf: Array[Transform3D] = []
	var rose_xf: Array[Transform3D] = []
	for _i in range(50):
		var x := rng.randf_range(-12.0, 12.0)
		var z := rng.randf_range(-9.0, 9.5)
		var h := _height_at(x, z)
		if h < 0.3: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.4: continue
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.4)), Vector3(x, h + 0.07, z))
		if rng.randf() < 0.55:
			gold_xf.append(xf)
		else:
			rose_xf.append(xf)
	_add_multimesh(flower, _mat["gold"], gold_xf, false)
	_add_multimesh(flower, _mat["red"], rose_xf, false)

func _build_river(p: Vector3) -> Node3D:
	var n := Node3D.new(); n.name = "LandmarkMetaphor"; n.position = p; add_child(n)
	# Keep the vignette compact: at map scale a full-size pond swamped the frame.
	n.scale = Vector3(0.45, 0.45, 0.45)
	# channel depression visual
	n.add_child(_box(Vector3(3.2,0.1,8.8),"sand", Vector3(0.7,0.02,0.5), Vector3(0,-16,0), Vector3.ONE, false))
	var river := _box(Vector3(2.6,0.14,8.2),"blue", Vector3(0.7,0.08,0.5), Vector3(0,-16,0), Vector3.ONE, false)
	river.material_override = _water.material_override if _water else _mat["blue"]
	n.add_child(river)
	# boat
	var boat := Node3D.new(); boat.position = Vector3(0.65,0.22,0.8); boat.rotation_degrees = Vector3(0,-16,0); n.add_child(boat)
	boat.add_child(_box(Vector3(1.05,0.2,0.48),"wood", Vector3.ZERO))
	boat.add_child(_box(Vector3(0.95,0.12,0.38),"wood_d", Vector3(0,0.1,0)))
	boat.add_child(_box(Vector3(0.04,0.62,0.04),"wood_d", Vector3(0,0.38,0), Vector3.ZERO, Vector3.ONE, false))
	boat.add_child(_box(Vector3(0.02,0.46,0.32),"white", Vector3(0.14,0.44,0), Vector3.ZERO, Vector3.ONE, false))
	for o in [Vector3(-0.7,0,-1.4), Vector3(1.9,0,0.0), Vector3(-0.1,0,2.3)]:
		n.add_child(_sph(0.2,"rock2", o+Vector3(0,0.14,0), Vector3(1.2,0.6,1.0), 7, 4, false))
	# Riverside props: small dock + reeds for a distinct river-home identity.
	n.add_child(_box(Vector3(1.6,0.08,0.5),"wood_d", Vector3(0.7,0.1,3.2), Vector3(0,0,0), Vector3.ONE, false))
	for r in [Vector3(-1.1,0,1.0), Vector3(1.3,0,-0.8), Vector3(0.2,0,2.6)]:
		n.add_child(_cyl(0.02,0.025,0.55,"leaf3", r+Vector3(0,0.27,0), Vector3(0,0,0), 5, false))
	return n

func _build_repair(p: Vector3) -> Node3D:
	var n := Node3D.new(); n.name = "LandmarkPersonification"; n.position = p; add_child(n)
	n.add_child(_box(Vector3(3.2,0.07,1.35),"road", Vector3(0,0.03,0), Vector3(0,10,0), Vector3.ONE, false))
	n.add_child(_box(Vector3(3.0,0.03,0.08),"white", Vector3(0,0.07,-0.3), Vector3(0,10,0), Vector3.ONE, false))
	n.add_child(_box(Vector3(3.0,0.03,0.08),"white", Vector3(0,0.07,0.3), Vector3(0,10,0), Vector3.ONE, false))
	var car := Node3D.new(); car.position = Vector3(0.05,0.24,0); car.rotation_degrees = Vector3(0,10,0); n.add_child(car)
	car.add_child(_box(Vector3(1.28,0.36,0.62),"blue", Vector3.ZERO))
	car.add_child(_box(Vector3(0.68,0.3,0.56),"blue", Vector3(-0.06,0.3,0)))
	car.add_child(_box(Vector3(0.52,0.22,0.5),"glass", Vector3(-0.06,0.31,0), Vector3.ZERO, Vector3.ONE, false))
	for wp in [Vector3(-0.42,-0.16,0.31), Vector3(0.42,-0.16,0.31), Vector3(-0.42,-0.16,-0.31), Vector3(0.42,-0.16,-0.31)]:
		car.add_child(_cyl(0.125,0.125,0.09,"metal_d", wp, Vector3(90,0,0), 10, false))
	n.add_child(_cyl(0.0,0.14,0.34,"orange", Vector3(1.05,0.2,0.5), Vector3(0,0,0), 8, false))
	n.add_child(_box(Vector3(0.42,0.14,0.26),"wood_d", Vector3(-0.95,0.1,-0.42), Vector3(0,18,0), Vector3.ONE, false))
	# Workshop clutter for a recognizable repair site.
	n.add_child(_box(Vector3(0.55,0.12,0.35),"metal", Vector3(-0.4,0.1,-0.55), Vector3(0,0,0), Vector3.ONE, false))
	n.add_child(_box(Vector3(0.3,0.28,0.3),"wood_d", Vector3(1.45,0.18,0.15), Vector3(0,12,0), Vector3.ONE, false))
	return n

func _build_mastery(p: Vector3) -> Node3D:
	var n := Node3D.new(); n.name = "LandmarkMastery"; n.position = p; add_child(n)
	# rocky summit pad
	n.add_child(_cyl(1.55,1.85,0.18,"rock", Vector3(0,0.1,0), Vector3(0,0,0), 18))
	n.add_child(_cyl(1.15,1.25,0.08,"road", Vector3(0,0.2,0), Vector3(0,0,0), 18, false))
	n.add_child(_cyl(0.0,0.13,0.65,"orange", Vector3(1.05,0.48,0.95), Vector3(0,0,0), 6, false))
	var heli := Node3D.new(); heli.position = Vector3(0,0.52,0); heli.rotation_degrees = Vector3(0,-28,0); n.add_child(heli)
	heli.add_child(_box(Vector3(1.12,0.38,0.46),"white", Vector3.ZERO))
	heli.add_child(_box(Vector3(0.62,0.28,0.42),"glass", Vector3(0.22,0.08,0), Vector3.ZERO, Vector3.ONE, false))
	heli.add_child(_box(Vector3(1.05,0.09,0.09),"metal", Vector3(-0.92,0.1,0), Vector3.ZERO, Vector3.ONE, false))
	heli.add_child(_box(Vector3(0.18,0.22,0.03),"metal", Vector3(-1.42,0.12,0), Vector3(0,0,18), Vector3.ONE, false))
	_rotor = Node3D.new(); _rotor.position = Vector3(0,0.28,0); heli.add_child(_rotor)
	_rotor.add_child(_box(Vector3(2.0,0.025,0.1),"metal_d", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false))
	_rotor.add_child(_box(Vector3(0.1,0.025,2.0),"metal_d", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false))
	var glow := _sph(0.3,"gold", Vector3(0,1.35,0), Vector3.ONE, 10, 6, false)
	n.add_child(glow)
	# Summit beacon and rocky debris for a more impressive destination.
	n.add_child(_box(Vector3(0.08,0.95,0.08),"gold", Vector3(0,0.72,0), Vector3(0,0,0), Vector3.ONE, false))
	n.add_child(_sph(0.18,"rock", Vector3(1.35,0.15,-0.85), Vector3(1.2,0.5,1.0), 7, 4, false))
	return n

func _build_home(p: Vector3) -> Node3D:
	var n := Node3D.new(); n.name = "LandmarkHome"; n.position = p; add_child(n)
	# cottage
	n.add_child(_box(Vector3(1.18,0.82,0.98),"wood", Vector3(0,0.45,0)))
	# roof (two slanted boxes)
	n.add_child(_box(Vector3(1.3,0.12,1.1),"red", Vector3(0,0.94,-0.22), Vector3(28,0,0), Vector3.ONE, false))
	n.add_child(_box(Vector3(1.3,0.12,1.1),"red", Vector3(0,0.94,0.22), Vector3(-28,0,0), Vector3.ONE, false))
	n.add_child(_box(Vector3(0.28,0.48,0.06),"wood_d", Vector3(0,0.28,0.5), Vector3.ZERO, Vector3.ONE, false))
	n.add_child(_box(Vector3(0.22,0.22,0.06),"glass", Vector3(0.32,0.52,0.5), Vector3.ZERO, Vector3.ONE, false))
	n.add_child(_cyl(0.055,0.065,1.35,"wood_d", Vector3(0.92,0.72,0), Vector3(0,0,0), 6, false))
	n.add_child(_box(Vector3(0.02,0.3,0.36),"gold", Vector3(1.08,1.22,0), Vector3.ZERO, Vector3.ONE, false))
	# Garden and fence for a welcoming home environment.
	n.add_child(_box(Vector3(1.9,0.05,1.6),"grass_c", Vector3(0,0.04,0), Vector3.ZERO, Vector3.ONE, false))
	n.add_child(_box(Vector3(0.06,0.35,1.6),"wood_d", Vector3(0.95,0.2,0), Vector3.ZERO, Vector3.ONE, false))
	return n

func _build_landmark_dressing() -> void:
	# Tropical dressing around mission destinations (rocks, flowers, bushes).
	var rng := RandomNumberGenerator.new(); rng.seed = 7777
	var landmarks := [Vector3(-7.4,0,-3.2), Vector3(-3.8,0,1.1), Vector3(2.0,0,2.8),
		Vector3(5.2,0,5.8), Vector3(6.8,0,-4.0), Vector3(9.6,0,5.9)]
	var rock := SphereMesh.new(); rock.radius = 0.22; rock.height = 0.4; rock.radial_segments = 7; rock.rings = 4
	var bush := SphereMesh.new(); bush.radius = 0.32; bush.height = 0.45; bush.radial_segments = 7; bush.rings = 4
	var flower := SphereMesh.new(); flower.radius = 0.09; flower.height = 0.11; flower.radial_segments = 6; flower.rings = 3
	var rock_xf: Array[Transform3D] = []
	var bush_xf: Array[Transform3D] = []
	var gold_xf: Array[Transform3D] = []
	var rose_xf: Array[Transform3D] = []
	for lp in landmarks:
		for _i in range(3):
			var ang := rng.randf() * TAU
			var rad := rng.randf_range(2.4, 3.6)
			var x: float = lp.x + cos(ang) * rad
			var z: float = lp.z + sin(ang) * rad
			var h := _height_at(x, z)
			if h < 0.2: continue
			var s := rng.randf_range(0.8, 1.4)
			rock_xf.append(Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3(s*rng.randf_range(0.9,1.2), s*rng.randf_range(0.4,0.7), s*rng.randf_range(0.8,1.1))), Vector3(x, h+0.08, z)))
		for _i in range(3):
			var ang := rng.randf() * TAU
			var rad := rng.randf_range(1.8, 3.0)
			var x: float = lp.x + cos(ang) * rad
			var z: float = lp.z + sin(ang) * rad
			var h := _height_at(x, z)
			if h < 0.25: continue
			var s := rng.randf_range(0.9, 1.3)
			bush_xf.append(Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3(s,s*0.7,s)), Vector3(x, h+0.15*s, z)))
		for _i in range(2):
			var ang := rng.randf() * TAU
			var rad := rng.randf_range(1.6, 3.2)
			var x: float = lp.x + cos(ang) * rad
			var z: float = lp.z + sin(ang) * rad
			var h := _height_at(x, z)
			if h < 0.3: continue
			var xf := Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3.ONE * rng.randf_range(0.9,1.3)), Vector3(x, h+0.08, z))
			if rng.randf() < 0.55:
				gold_xf.append(xf)
			else:
				rose_xf.append(xf)
	_add_multimesh(rock, _mat["rock2"], rock_xf)
	_add_multimesh(bush, _mat["leaf3"], bush_xf, false)
	_add_multimesh(flower, _mat["gold"], gold_xf, false)
	_add_multimesh(flower, _mat["red"], rose_xf, false)

func _build_ground_cover() -> void:
	# Extra tropical ground cover (ferns/small plants) for lushness.
	var rng := RandomNumberGenerator.new(); rng.seed = 5150
	var fern := SphereMesh.new(); fern.radius = 0.16; fern.height = 0.22; fern.radial_segments = 6; fern.rings = 3
	var xf: Array[Transform3D] = []
	for _i in range(60):
		var x := rng.randf_range(-13.0, 13.0)
		var z := rng.randf_range(-9.5, 9.5)
		var h := _height_at(x, z)
		if h < 0.28: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.5: continue
		var s := rng.randf_range(0.7, 1.25)
		xf.append(Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3(s, s*0.6, s)), Vector3(x, h+0.08*s, z)))
	_add_multimesh(fern, _mat["leaf2"], xf, false)

func _build_mission_trail() -> void:
	# Continuous winding adventure trail connecting mission destinations.
	var pts := [
		Vector2(-7.4, -3.2), Vector2(-6.0, -1.0), Vector2(-3.8, 1.1),
		Vector2(-1.0, 2.0), Vector2(2.0, 2.8), Vector2(3.6, 4.1),
		Vector2(5.2, 5.8), Vector2(6.0, 0.5), Vector2(6.8, -4.0),
		Vector2(8.5, 1.0), Vector2(9.6, 5.9),
	]
	# Catmull-Rom samples
	var samples: Array[Vector2] = []
	var n := pts.size()
	var count := 80
	for i in range(count):
		var t := float(i) / float(count - 1) * float(n - 1)
		var seg := clampi(int(t), 0, n - 2)
		var lt := t - float(seg)
		var p0: Vector2 = pts[clampi(seg - 1, 0, n - 1)]
		var p1: Vector2 = pts[seg]
		var p2: Vector2 = pts[seg + 1]
		var p3: Vector2 = pts[clampi(seg + 2, 0, n - 1)]
		var a := p1 * 2.0
		var b := (p2 - p0)
		var c := (p0 * 2.0) - (p1 * 5.0) + (p2 * 4.0) - p3
		var d := (-p0) + (p1 * 3.0) - (p2 * 3.0) + p3
		samples.append((a + b * lt + c * lt * lt + d * lt * lt * lt) * 0.5)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := 0.65
	var u := 0.0
	for i in range(samples.size()):
		var p: Vector2 = samples[i]
		var prev: Vector2 = samples[maxi(0, i - 1)]
		var next: Vector2 = samples[mini(samples.size() - 1, i + 1)]
		var dir := (next - prev).normalized()
		if dir == Vector2.ZERO:
			dir = Vector2.RIGHT
		var nrm := Vector2(-dir.y, dir.x)
		var y := _height_at(p.x, p.y) + 0.05
		st.set_uv(Vector2(0.0, u))
		st.set_normal(Vector3.UP)
		st.set_color(Color("#8A7A5A").srgb_to_linear())
		st.add_vertex(Vector3(p.x - nrm.x * half, y, p.y - nrm.y * half))
		st.set_uv(Vector2(1.0, u))
		st.set_normal(Vector3.UP)
		st.set_color(Color("#7A6A4A").srgb_to_linear())
		st.add_vertex(Vector3(p.x + nrm.x * half, y, p.y + nrm.y * half))
		u += prev.distance_to(p) * 0.35
	for i in range(samples.size() - 1):
		var a := i * 2
		st.add_index(a); st.add_index(a + 2); st.add_index(a + 1)
		st.add_index(a + 1); st.add_index(a + 2); st.add_index(a + 3)
	st.generate_normals()
	var mesh := st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	# Trail stones
	var stone := SphereMesh.new(); stone.radius = 0.12; stone.height = 0.2; stone.radial_segments = 6; stone.rings = 3
	var stone_xf: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new(); rng.seed = 3131
	for i in range(0, samples.size(), 4):
		var p: Vector2 = samples[i]
		var off := rng.randf_range(-0.35, 0.35)
		var nrm := Vector2(0, 0)
		if i > 0:
			var prev: Vector2 = samples[i-1]
			var dir := (p - prev).normalized()
			nrm = Vector2(-dir.y, dir.x)
		var q: Vector2 = p + nrm * off
		stone_xf.append(Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3.ONE * rng.randf_range(0.8,1.3)), Vector3(q.x, _height_at(q.x, q.y)+0.06, q.y)))
	_add_multimesh(stone, _mat["rock"], stone_xf, false)

func _build_landmark_structures() -> void:
	# Recognizable landmark structures at mission destinations.
	# Crash site: larger wreckage + tail fin
	var crash := Vector3(-7.4, _height_at(-7.4, -3.2), -3.2)
	add_child(_box(Vector3(0.4, 1.6, 0.35), "metal_d", crash + Vector3(-1.6, 0.8, 0.2), Vector3(0, -20, 12), Vector3.ONE, false))
	add_child(_box(Vector3(1.2, 0.12, 0.9), "metal", crash + Vector3(0.1, 1.15, -0.1), Vector3(0, -24, 0), Vector3.ONE, false))
	# Jungle hut at simile
	var sim := Vector3(-3.8, _height_at(-3.8, 1.1), 1.1)
	add_child(_box(Vector3(1.5, 0.9, 1.2), "wood", sim + Vector3(0, 0.45, 0)))
	add_child(_box(Vector3(1.65, 0.12, 1.35), "red", sim + Vector3(0, 0.96, -0.15), Vector3(28, 0, 0), Vector3.ONE, false))
	add_child(_box(Vector3(1.65, 0.12, 1.35), "red", sim + Vector3(0, 0.96, 0.15), Vector3(-28, 0, 0), Vector3.ONE, false))
	# River hut + dock at metaphor
	var met := Vector3(2.0, _height_at(2.0, 2.8), 2.8)
	add_child(_box(Vector3(1.4, 0.85, 1.1), "wood", met + Vector3(0.6, 0.42, 0.4)))
	add_child(_box(Vector3(1.55, 0.12, 1.25), "red", met + Vector3(0.6, 0.92, 0.25), Vector3(26, 0, 0), Vector3.ONE, false))
	add_child(_box(Vector3(1.55, 0.12, 1.25), "red", met + Vector3(0.6, 0.92, 0.55), Vector3(-26, 0, 0), Vector3.ONE, false))
	add_child(_box(Vector3(2.0, 0.08, 0.6), "wood_d", met + Vector3(0.6, 0.08, 1.6), Vector3.ZERO, Vector3.ONE, false))
	# Workshop shed at personification
	var per := Vector3(5.2, _height_at(5.2, 5.8), 5.8)
	add_child(_box(Vector3(2.0, 1.0, 1.4), "wood_d", per + Vector3(-0.3, 0.5, 0), Vector3.ZERO, Vector3.ONE, false))
	add_child(_box(Vector3(2.15, 0.1, 1.55), "metal", per + Vector3(-0.3, 1.05, 0), Vector3.ZERO, Vector3.ONE, false))
	# Mastery tower + beacon
	var mas := Vector3(6.8, _height_at(6.8, -4.0), -4.0)
	add_child(_box(Vector3(0.6, 2.2, 0.6), "rock", mas + Vector3(-2.0, 1.1, 1.2)))
	add_child(_box(Vector3(0.12, 0.12, 0.12), "gold", mas + Vector3(-2.0, 2.35, 1.2), Vector3.ZERO, Vector3.ONE, false))
	# Waterfall near mastery cliff
	add_child(_box(Vector3(0.35, 2.6, 0.12), "blue", mas + Vector3(2.2, 1.3, -1.8), Vector3.ZERO, Vector3.ONE, false))
	add_child(_box(Vector3(0.9, 0.1, 0.9), "rock", mas + Vector3(2.2, 0.05, -1.8)))
	# Home cottage garden
	var home := Vector3(9.6, _height_at(9.6, 5.9), 5.9)
	add_child(_box(Vector3(2.2, 0.06, 2.0), "grass_c", home + Vector3(0, 0.03, 0), Vector3.ZERO, Vector3.ONE, false))
	add_child(_box(Vector3(0.06, 0.4, 2.0), "wood_d", home + Vector3(1.1, 0.2, 0), Vector3.ZERO, Vector3.ONE, false))

## M3.4 — Illustrated landmark destination signboards.
## Each landmark gets one combined-mesh signboard (post + board + badge + symbol + base)
## rendered as a single MeshInstance3D (one draw call) with vertex colours, so the
## whole phase adds exactly 6 draw calls.
func _build_landmark_signboards() -> void:
	var landmarks := [
		{"pos": Vector3(-7.4, _height_at(-7.4, -3.2), -3.2), "accent": Color("#C62828"), "kind": "crash"},
		{"pos": Vector3(-3.8, _height_at(-3.8, 1.1), 1.1), "accent": Color("#673ABD"), "kind": "simile"},
		{"pos": Vector3(2.0, _height_at(2.0, 2.8), 2.8), "accent": Color("#009688"), "kind": "metaphor"},
		{"pos": Vector3(5.2, _height_at(5.2, 5.8), 5.8), "accent": Color("#FF9800"), "kind": "personification"},
		{"pos": Vector3(6.8, _height_at(6.8, -4.0), -4.0), "accent": Color("#1976D2"), "kind": "mastery"},
		{"pos": Vector3(9.6, _height_at(9.6, 5.9), 5.9), "accent": Color("#2E7D32"), "kind": "home"},
	]
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.85
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for L in landmarks:
		var p: Vector3 = L["pos"]
		var accent: Color = L["accent"]
		var kind: String = L["kind"]
		var mesh := _build_signboard_mesh(accent, kind)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		var sx: float = p.x + 1.4
		var sz: float = p.z + 1.0
		var sy: float = _height_at(sx, sz)
		mi.position = Vector3(sx, sy, sz)
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)

func _build_signboard_mesh(accent: Color, kind: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood := Color("#8A5A2B")
	var wood_d := Color("#4A2C14")
	var base_c := Color("#6B727A")
	var white := Color("#F4F1E8")
	# Base platform
	_append_box_st(st, Vector3(0.7, 0.12, 0.5), Vector3(0, 0.06, 0), Vector3.ZERO, base_c)
	# Post
	_append_cyl_st(st, 0.06, 0.07, 1.5, Vector3(0, 0.75, 0), Vector3.ZERO, 8, wood_d)
	# Board
	_append_box_st(st, Vector3(0.85, 0.42, 0.08), Vector3(0, 1.6, 0), Vector3.ZERO, wood)
	# Accent strip along top edge of board
	_append_box_st(st, Vector3(0.85, 0.06, 0.09), Vector3(0, 1.84, 0), Vector3.ZERO, accent)
	# Badge circle on board (flat cylinder)
	_append_cyl_st(st, 0.16, 0.16, 0.04, Vector3(0, 1.62, 0.06), Vector3(90, 0, 0), 12, accent)
	# Symbol on badge
	_match_signboard_symbol(st, kind, accent, white)
	# Decorative leaves at base
	_append_box_st(st, Vector3(0.18, 0.12, 0.18), Vector3(-0.25, 0.18, 0.18), Vector3.ZERO, Color("#33C46A"))
	_append_box_st(st, Vector3(0.18, 0.12, 0.18), Vector3(0.25, 0.18, -0.18), Vector3.ZERO, Color("#33C46A"))
	st.generate_normals()
	var mesh := st.commit()
	return mesh

func _match_signboard_symbol(st: SurfaceTool, kind: String, accent: Color, white: Color) -> void:
	match kind:
		"crash":
			# Tilted wreckage fragment + yellow caution stripe already implied by accent.
			_append_box_st(st, Vector3(0.14, 0.10, 0.06), Vector3(0, 1.62, 0.09), Vector3(0, 0, 22), Color("#FFEB3B"))
			_append_box_st(st, Vector3(0.06, 0.16, 0.06), Vector3(0.12, 1.66, 0.09), Vector3(0, 0, -18), accent)
		"simile":
			# Rolled parchment scroll (horizontal cylinder).
			_append_cyl_st(st, 0.07, 0.07, 0.22, Vector3(0, 1.62, 0.09), Vector3(0, 0, 90), 10, Color("#F5F5DC"))
			_append_box_st(st, Vector3(0.24, 0.04, 0.05), Vector3(0, 1.62, 0.09), Vector3.ZERO, Color("#FFD700"))
		"metaphor":
			# Compass rose: 4 points around the badge.
			_append_box_st(st, Vector3(0.04, 0.12, 0.04), Vector3(0, 1.72, 0.09), Vector3.ZERO, white)
			_append_box_st(st, Vector3(0.04, 0.12, 0.04), Vector3(0, 1.52, 0.09), Vector3.ZERO, white)
			_append_box_st(st, Vector3(0.12, 0.04, 0.04), Vector3(-0.10, 1.62, 0.09), Vector3.ZERO, white)
			_append_box_st(st, Vector3(0.12, 0.04, 0.04), Vector3(0.10, 1.62, 0.09), Vector3.ZERO, white)
		"personification":
			# Creation figurine on a small pedestal.
			_append_box_st(st, Vector3(0.10, 0.06, 0.06), Vector3(0, 1.58, 0.09), Vector3.ZERO, Color("#8A5A2B"))
			_append_box_st(st, Vector3(0.08, 0.12, 0.08), Vector3(0, 1.68, 0.09), Vector3.ZERO, accent)
		"mastery":
			# Completion monument: two pillars + top bar + gold sphere.
			_append_box_st(st, Vector3(0.04, 0.16, 0.04), Vector3(-0.08, 1.66, 0.09), Vector3.ZERO, accent)
			_append_box_st(st, Vector3(0.04, 0.16, 0.04), Vector3(0.08, 1.66, 0.09), Vector3.ZERO, accent)
			_append_box_st(st, Vector3(0.20, 0.04, 0.04), Vector3(0, 1.76, 0.09), Vector3.ZERO, Color("#FFC93C"))
			_append_box_st(st, Vector3(0.08, 0.08, 0.08), Vector3(0, 1.82, 0.09), Vector3.ZERO, Color("#FFC93C"))
		"home":
			# Home arch: two pillars + top bar + small house icon.
			_append_box_st(st, Vector3(0.04, 0.16, 0.04), Vector3(-0.08, 1.66, 0.09), Vector3.ZERO, accent)
			_append_box_st(st, Vector3(0.04, 0.16, 0.04), Vector3(0.08, 1.66, 0.09), Vector3.ZERO, accent)
			_append_box_st(st, Vector3(0.20, 0.04, 0.04), Vector3(0, 1.76, 0.09), Vector3.ZERO, accent)
			_append_box_st(st, Vector3(0.12, 0.10, 0.08), Vector3(0, 1.68, 0.09), Vector3.ZERO, white)
			_append_box_st(st, Vector3(0.14, 0.05, 0.09), Vector3(0, 1.76, 0.09), Vector3(20, 0, 0), Color("#D93B32"))

func _append_box_st(st: SurfaceTool, size: Vector3, pos: Vector3, rot_deg: Vector3, color: Color) -> void:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var c := color.srgb_to_linear()
	var corners := [
		Vector3(-hx, -hy, -hz), Vector3(hx, -hy, -hz), Vector3(hx, hy, -hz), Vector3(-hx, hy, -hz),
		Vector3(-hx, -hy, hz), Vector3(hx, -hy, hz), Vector3(hx, hy, hz), Vector3(-hx, hy, hz),
	]
	var basis := Basis.from_euler(rot_deg * (PI / 180.0))
	# Faces: each as 2 triangles (6 vertices), normal transformed.
	var faces := [
		[0, 1, 2, 3, Vector3(0, 0, -1)],
		[4, 5, 6, 7, Vector3(0, 0, 1)],
		[0, 1, 5, 4, Vector3(0, -1, 0)],
		[2, 3, 7, 6, Vector3(0, 1, 0)],
		[0, 4, 7, 3, Vector3(-1, 0, 0)],
		[1, 2, 6, 5, Vector3(1, 0, 0)],
	]
	for f in faces:
		var nrm: Vector3 = (basis * (f[4] as Vector3)).normalized()
		var i0: int = f[0]; var i1: int = f[1]; var i2: int = f[2]; var i3: int = f[3]
		for vi in [i0, i1, i2]:
			var v := basis * (corners[vi] as Vector3) + pos
			st.set_color(c)
			st.set_normal(nrm)
			st.add_vertex(v)
		for vi in [i0, i2, i3]:
			var v := basis * (corners[vi] as Vector3) + pos
			st.set_color(c)
			st.set_normal(nrm)
			st.add_vertex(v)

func _append_cyl_st(st: SurfaceTool, top_r: float, bot_r: float, h: float, pos: Vector3, rot_deg: Vector3, seg: int, color: Color) -> void:
	var c := color.srgb_to_linear()
	var basis := Basis.from_euler(rot_deg * (PI / 180.0))
	var half := h * 0.5
	# Side quads
	for i in range(seg):
		var a0 := float(i) / float(seg) * TAU
		var a1 := float(i + 1) / float(seg) * TAU
		var cos0 := cos(a0); var sin0 := sin(a0)
		var cos1 := cos(a1); var sin1 := sin(a1)
		var b0 := Vector3(cos0 * bot_r, -half, sin0 * bot_r)
		var b1 := Vector3(cos1 * bot_r, -half, sin1 * bot_r)
		var t0 := Vector3(cos0 * top_r, half, sin0 * top_r)
		var t1 := Vector3(cos1 * top_r, half, sin1 * top_r)
		var n0 := Vector3(cos0, 0, sin0)
		var n1 := Vector3(cos1, 0, sin1)
		# two triangles: b0,b1,t1 and b0,t1,t0
		for vv in [b0, b1, t1]:
			var vv3: Vector3 = vv
			var radial := Vector3(vv3.x, 0, vv3.z).normalized()
			var nrm := (basis * radial).normalized()
			var v := basis * vv3 + pos
			st.set_color(c)
			st.set_normal(nrm)
			st.add_vertex(v)
		for vv in [b0, t1, t0]:
			var vv3: Vector3 = vv
			var radial := Vector3(vv3.x, 0, vv3.z).normalized()
			var nrm := (basis * radial).normalized()
			var v := basis * vv3 + pos
			st.set_color(c)
			st.set_normal(nrm)
			st.add_vertex(v)
	# Top cap (fan) if top_r > 0
	if top_r > 0.001:
		var center_t := Vector3(0, half, 0)
		for i in range(seg):
			var a0 := float(i) / float(seg) * TAU
			var a1 := float(i + 1) / float(seg) * TAU
			var v0 := Vector3(cos(a0) * top_r, half, sin(a0) * top_r)
			var v1 := Vector3(cos(a1) * top_r, half, sin(a1) * top_r)
			for vv in [center_t, v0, v1]:
				var vv3: Vector3 = vv
				var v := basis * vv3 + pos
				st.set_color(c)
				st.set_normal((basis * Vector3.UP).normalized())
				st.add_vertex(v)
	# Bottom cap
	if bot_r > 0.001:
		var center_b := Vector3(0, -half, 0)
		for i in range(seg):
			var a0 := float(i) / float(seg) * TAU
			var a1 := float(i + 1) / float(seg) * TAU
			var v0 := Vector3(cos(a0) * bot_r, -half, sin(a0) * bot_r)
			var v1 := Vector3(cos(a1) * bot_r, -half, sin(a1) * bot_r)
			for vv in [center_b, v1, v0]:
				var vv3: Vector3 = vv
				var v := basis * vv3 + pos
				st.set_color(c)
				st.set_normal((basis * Vector3.DOWN).normalized())
				st.add_vertex(v)

func _build_rocky_coast() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 424242
	var rock := SphereMesh.new(); rock.radius = 0.28; rock.height = 0.45; rock.radial_segments = 7; rock.rings = 4
	var xf: Array[Transform3D] = []
	# M3.2: Inland rocks (existing behavior, slightly more).
	for _i in range(70):
		var x := rng.randf_range(-13.5, 13.5)
		var z := rng.randf_range(-10.0, 10.0)
		var h := _height_at(x, z)
		if h < 0.02 or h > 0.35: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.3: continue
		var s := rng.randf_range(0.7, 1.5)
		xf.append(Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3(s*rng.randf_range(0.9,1.2), s*rng.randf_range(0.45,0.75), s*rng.randf_range(0.8,1.15))), Vector3(x, h+0.06, z)))
	# M3.2: Coastal rocks at the waterline for shoreline definition.
	var coast_rock := SphereMesh.new(); coast_rock.radius = 0.22; coast_rock.height = 0.38; coast_rock.radial_segments = 6; coast_rock.rings = 3
	var cxf: Array[Transform3D] = []
	var rng2 := RandomNumberGenerator.new(); rng2.seed = 987654
	for _i in range(40):
		var x := rng2.randf_range(-13.0, 13.0)
		var z := rng2.randf_range(-9.5, 9.5)
		var h := _height_at(x, z)
		# Place rocks right at the waterline (terrain near 0).
		if h < -0.15 or h > 0.18: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.5: continue
		var s := rng2.randf_range(0.6, 1.3)
		cxf.append(Transform3D(Basis(Vector3.UP, rng2.randf()*TAU).scaled(Vector3(s*rng2.randf_range(0.8,1.1), s*rng2.randf_range(0.5,0.8), s*rng2.randf_range(0.75,1.05))), Vector3(x, h + 0.04, z)))
	_add_multimesh(rock, _mat["rock"], xf)
	_add_multimesh(coast_rock, _mat["rock2"], cxf)

func _build_palm_clusters() -> void:
	# Inland palm clusters for tropical identity.
	var rng := RandomNumberGenerator.new(); rng.seed = 2025
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.09; trunk.bottom_radius = 0.13; trunk.height = 1.0; trunk.radial_segments = 6
	var frond := SphereMesh.new()
	frond.radius = 0.50; frond.height = 0.18; frond.radial_segments = 8; frond.rings = 4
	var trunk_xf: Array[Transform3D] = []
	var frond_xf: Array[Transform3D] = []
	for _i in range(16):
		var x := rng.randf_range(-12.0, 12.0)
		var z := rng.randf_range(-9.0, 9.0)
		var h := _height_at(x, z)
		if h < 0.35: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.8: continue
		var th := rng.randf_range(2.2, 3.0)
		var lean := rng.randf_range(-0.08, 0.08)
		var base := Basis(Vector3.UP, rng.randf() * TAU).rotated(Vector3.RIGHT, lean)
		trunk_xf.append(Transform3D(base.scaled(Vector3(1, th, 1)), Vector3(x, h + th * 0.5, z)))
		var top := Vector3(x, h + th, z)
		for f in range(6):
			var ang := TAU * float(f) / 6.0 + rng.randf_range(-0.2, 0.2)
			var fb := Basis(Vector3.UP, ang) * Basis(Vector3.RIGHT, -0.6)
			frond_xf.append(Transform3D(fb.scaled(Vector3(1.0, 1.0, 1.0)), top + Vector3(cos(ang) * 0.45, 0.05, sin(ang) * 0.45)))
	_add_multimesh(trunk, _mat["bark2"], trunk_xf)
	_add_multimesh(frond, _mat["palm"], frond_xf, false)

func _build_broadleaf_clusters() -> void:
	# Broadleaf tropical canopy clusters for variety.
	var rng := RandomNumberGenerator.new(); rng.seed = 7070
	var canopy := SphereMesh.new(); canopy.radius = 0.60; canopy.height = 0.95; canopy.radial_segments = 9; canopy.rings = 5
	var trunk := CylinderMesh.new(); trunk.top_radius = 0.07; trunk.bottom_radius = 0.12; trunk.height = 1.35; trunk.radial_segments = 7
	var canopy_xf: Array[Transform3D] = []
	var trunk_xf: Array[Transform3D] = []
	for _i in range(12):
		var x := rng.randf_range(-12.5, 12.5)
		var z := rng.randf_range(-9.5, 9.5)
		var h := _height_at(x, z)
		if h < 0.3: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.6: continue
		var s := rng.randf_range(0.9, 1.4)
		var yaw := rng.randf() * TAU
		trunk_xf.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s*0.9, s*1.1, s*0.9)), Vector3(x, h + 0.8*s, z)))
		canopy_xf.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s*1.2, s*0.95, s*1.2)), Vector3(x, h + 1.9*s, z)))
	_add_multimesh(trunk, _mat["bark"], trunk_xf)
	_add_multimesh(canopy, _mat["leaf"], canopy_xf)

## M3.3: Banana plants near water bodies and in tropical areas.
func _build_banana_plants() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 8811
	var stem := CylinderMesh.new()
	stem.top_radius = 0.06; stem.bottom_radius = 0.09; stem.height = 1.0; stem.radial_segments = 6
	var leaf := SphereMesh.new()
	leaf.radius = 0.45; leaf.height = 0.12; leaf.radial_segments = 7; leaf.rings = 3
	var stem_xf: Array[Transform3D] = []
	var leaf_xf: Array[Transform3D] = []
	for _i in range(18):
		var x := rng.randf_range(-12.0, 12.0)
		var z := rng.randf_range(-9.0, 9.0)
		var h := _height_at(x, z)
		if h < 0.25: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.3: continue
		# Prefer areas near water (lower elevation) and inland tropical zones.
		if h > 1.5: continue
		var s := rng.randf_range(0.8, 1.3)
		var yaw := rng.randf() * TAU
		stem_xf.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s * 1.15, s)), Vector3(x, h + 0.5 * s, z)))
		# Banana leaves radiate from the top.
		for f in range(4):
			var ang := TAU * float(f) / 4.0 + rng.randf_range(-0.3, 0.3)
			var fb := Basis(Vector3.UP, ang) * Basis(Vector3.RIGHT, -0.5)
			leaf_xf.append(Transform3D(fb.scaled(Vector3(s * 1.1, s * 0.8, s * 1.1)), Vector3(x + cos(ang) * 0.3 * s, h + 1.3 * s, z + sin(ang) * 0.3 * s)))
	_add_multimesh(stem, _mat["bark2"], stem_xf)
	_add_multimesh(leaf, _mat["leaf2"], leaf_xf, false)

## M3.3: Coastal vegetation for beach and shoreline zones.
func _build_coastal_vegetation() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 6622
	# Beach grass and low coastal plants.
	var grass := SphereMesh.new(); grass.radius = 0.14; grass.height = 0.28; grass.radial_segments = 6; grass.rings = 3
	var bush := SphereMesh.new(); bush.radius = 0.22; bush.height = 0.32; bush.radial_segments = 7; bush.rings = 4
	var grass_xf: Array[Transform3D] = []
	var bush_xf: Array[Transform3D] = []
	for _i in range(50):
		var x := rng.randf_range(-13.0, 13.0)
		var z := rng.randf_range(-9.5, 9.5)
		var h := _height_at(x, z)
		# Coastal zone: terrain near water level (0.1 to 0.6).
		if h < 0.1 or h > 0.6: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.5: continue
		var s := rng.randf_range(0.6, 1.1)
		var yaw := rng.randf() * TAU
		if h < 0.35:
			# Very close to water: low grass.
			grass_xf.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s * 0.6, s)), Vector3(x, h + 0.06 * s, z)))
		else:
			# Slightly inland: coastal bushes.
			bush_xf.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s * 0.7, s)), Vector3(x, h + 0.12 * s, z)))
	_add_multimesh(grass, _mat["grass_b"], grass_xf, false)
	_add_multimesh(bush, _mat["leaf3"], bush_xf, false)

## M3.3: Elevated terrain vegetation for hills and highlands.
func _build_elevated_vegetation() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 4433
	# Small hardy plants on elevated terrain.
	var shrub := SphereMesh.new(); shrub.radius = 0.20; shrub.height = 0.30; shrub.radial_segments = 6; shrub.rings = 3
	var rock_plant := SphereMesh.new(); rock_plant.radius = 0.12; rock_plant.height = 0.18; rock_plant.radial_segments = 5; rock_plant.rings = 3
	var shrub_xf: Array[Transform3D] = []
	var rockplant_xf: Array[Transform3D] = []
	for _i in range(40):
		var x := rng.randf_range(-12.5, 12.5)
		var z := rng.randf_range(-9.5, 9.5)
		var h := _height_at(x, z)
		# Elevated terrain only.
		if h < 1.2: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.5: continue
		var s := rng.randf_range(0.6, 1.0)
		var yaw := rng.randf() * TAU
		if h > 1.8:
			# High elevation: small rock-hugging plants.
			rockplant_xf.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s * 0.6, s)), Vector3(x, h + 0.05 * s, z)))
		else:
			# Mid elevation: shrubs.
			shrub_xf.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s * 0.7, s)), Vector3(x, h + 0.1 * s, z)))
	_add_multimesh(shrub, _mat["leaf3"], shrub_xf, false)
	_add_multimesh(rock_plant, _mat["grass_a"], rockplant_xf, false)

## M3.3: Tropical details — more flowers, ground cover, natural accents.
func _build_tropical_details() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 9988
	var flower := SphereMesh.new(); flower.radius = 0.08; flower.height = 0.10; flower.radial_segments = 6; flower.rings = 3
	var ground_cover := SphereMesh.new(); ground_cover.radius = 0.10; ground_cover.height = 0.06; ground_cover.radial_segments = 5; ground_cover.rings = 2
	var red_xf: Array[Transform3D] = []
	var yellow_xf: Array[Transform3D] = []
	var pink_xf: Array[Transform3D] = []
	var cover_xf: Array[Transform3D] = []
	for _i in range(80):
		var x := rng.randf_range(-13.0, 13.0)
		var z := rng.randf_range(-9.5, 9.5)
		var h := _height_at(x, z)
		if h < 0.25: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.4: continue
		var s := rng.randf_range(0.7, 1.3)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, h + 0.06, z))
		var r := rng.randf()
		if r < 0.33:
			red_xf.append(xf)
		elif r < 0.66:
			yellow_xf.append(xf)
		else:
			pink_xf.append(xf)
	# Ground cover in open areas.
	for _i in range(60):
		var x := rng.randf_range(-12.0, 12.0)
		var z := rng.randf_range(-9.0, 9.0)
		var h := _height_at(x, z)
		if h < 0.3: continue
		if _river_dist(x, z) < RIVER_HALF_WIDTH + 0.5: continue
		var s := rng.randf_range(0.8, 1.2)
		cover_xf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * 0.4, s)), Vector3(x, h + 0.03, z)))
	_add_multimesh(flower, _mat["red"], red_xf, false)
	_add_multimesh(flower, _mat["gold"], yellow_xf, false)
	_add_multimesh(flower, _mat["red"], pink_xf, false)
	_add_multimesh(ground_cover, _mat["grass_c"], cover_xf, false)

## M3.3: Enhanced landmark vegetation zones with distinct micro-environments.
func _build_landmark_vegetation_zones() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 7733
	var landmarks := [Vector3(-7.4, 0, -3.2), Vector3(-3.8, 0, 1.1), Vector3(2.0, 0, 2.8),
		Vector3(5.2, 0, 5.8), Vector3(6.8, 0, -4.0), Vector3(9.6, 0, 5.9)]
	# Distinct vegetation per landmark zone.
	var bush := SphereMesh.new(); bush.radius = 0.28; bush.height = 0.40; bush.radial_segments = 7; bush.rings = 4
	var flower := SphereMesh.new(); flower.radius = 0.09; flower.height = 0.11; flower.radial_segments = 6; flower.rings = 3
	var bush_xf: Array[Transform3D] = []
	var gold_xf: Array[Transform3D] = []
	var red_xf: Array[Transform3D] = []
	for lp in landmarks:
		for _i in range(4):
			var ang := rng.randf() * TAU
			var rad := rng.randf_range(2.0, 3.5)
			var x: float = lp.x + cos(ang) * rad
			var z: float = lp.z + sin(ang) * rad
			var h := _height_at(x, z)
			if h < 0.2: continue
			var s := rng.randf_range(0.9, 1.4)
			bush_xf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * 0.7, s)), Vector3(x, h + 0.15 * s, z)))
		for _i in range(3):
			var ang := rng.randf() * TAU
			var rad := rng.randf_range(1.5, 3.0)
			var x: float = lp.x + cos(ang) * rad
			var z: float = lp.z + sin(ang) * rad
			var h := _height_at(x, z)
			if h < 0.3: continue
			var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.9, 1.3)), Vector3(x, h + 0.08, z))
			if rng.randf() < 0.5:
				gold_xf.append(xf)
			else:
				red_xf.append(xf)
	_add_multimesh(bush, _mat["leaf3"], bush_xf, false)
	_add_multimesh(flower, _mat["gold"], gold_xf, false)
	_add_multimesh(flower, _mat["red"], red_xf, false)

func _build_distant_depth() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 9090
	for _i in range(16):
		var x := rng.randf_range(-22, 24); var z := rng.randf_range(-18, 20)
		var h := _height_at(x, z)
		if h > 0.1 and rng.randf() < 0.5: continue
		add_child(_sph(rng.randf_range(1.8,3.2),"grass_b", Vector3(x, -0.2 + maxf(0.0,h*0.3), z), Vector3(1.5,0.45,1.3), 8, 5, false))
		add_child(_sph(rng.randf_range(0.7,1.2),"leaf3", Vector3(x+rng.randf_range(-0.5,0.5), 0.9, z), Vector3(1.0,0.9,1.0), 8, 5, false))

## Smoothly focus a landmark by id (crash/simile/metaphor/personification/mastery/home).
func focus_landmark(id: String) -> void:
	var target := Vector3.ZERO
	match id:
		"crash": target = Vector3(-7.4, _height_at(-7.4,-3.2), -3.2)
		"simile": target = Vector3(-3.8, _height_at(-3.8,1.1), 1.1)
		"metaphor": target = Vector3(2.0, _height_at(2.0,2.8), 2.8)
		"personification": target = Vector3(5.2, _height_at(5.2,5.8), 5.8)
		"mastery": target = Vector3(6.8, _height_at(6.8,-4.0), -4.0)
		"home": target = Vector3(9.6, _height_at(9.6,5.9), 5.9)
		_: return
	if _cam_pivot == null or _camera == null:
		return
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_cam_pivot, "position", Vector3(target.x, 0.0, target.z), 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	# M2: 36 instead of 32 — the boom is 20% longer, so the old close-up value
	# over-zoomed and crowded the opened landmark against the HUD bands.
	tw.tween_property(_camera, "fov", 36.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func(): _base_fov = 36.0)

## Return the authoritative 3D world position for a landmark id.
## Used by WorldMapScreen for marker projection (Phase 5.0.3).
func get_landmark_world_pos(id: String) -> Vector3:
	match id:
		"crash": return Vector3(-7.4, _height_at(-7.4, -3.2), -3.2)
		"simile": return Vector3(-3.8, _height_at(-3.8, 1.1), 1.1)
		"metaphor": return Vector3(2.0, _height_at(2.0, 2.8), 2.8)
		"personification": return Vector3(5.2, _height_at(5.2, 5.8), 5.8)
		"mastery": return Vector3(6.8, _height_at(6.8, -4.0), -4.0)
		"home": return Vector3(9.6, _height_at(9.6, 5.9), 5.9)
		_: return Vector3.ZERO

## Return the active World Map camera for projection (Phase 5.0.3).
func get_camera() -> Camera3D:
	return _camera

## Return to the authored default view.
func reset_view() -> void:
	if _cam_pivot == null or _camera == null:
		return
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_cam_pivot, "position", CAM_AIM, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_camera, "fov", CAM_DEFAULT_FOV, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func(): _base_fov = CAM_DEFAULT_FOV)

## Touch/keyboard camera helpers. The map keeps its authored framing as the
## default; pinch or wheel adjusts FOV and dragging slides the pivot.
func zoom_by(factor: float) -> void:
	_base_fov = clampf(_base_fov * factor, CAM_MIN_FOV, CAM_MAX_FOV)

func pan_by(pixels: Vector2) -> void:
	if _cam_pivot == null or _camera == null:
		return
	var s := _camera.fov / 820.0
	_cam_pivot.position.x = clampf(_cam_pivot.position.x - pixels.x * s, -PAN_LIMIT, PAN_LIMIT)
	_cam_pivot.position.z = clampf(_cam_pivot.position.z - pixels.y * s, -PAN_LIMIT, PAN_LIMIT)

# (reset_view already defined above)

## M2 camera rig (audit §12). The boom is authored as distance + pitch + aim instead of a
## raw local offset, so the three values cannot contradict each other: the camera always
## looks exactly at the pivot, and pitching moves it on a sphere around that aim point
## instead of sliding the view centre across the map.
const CAM_BASE_BOOM := 25.39      # measured baseline boom (audit §5)
const CAM_BOOM_SCALE := 1.20      # audit §12.1
const CAM_BOOM := CAM_BASE_BOOM * CAM_BOOM_SCALE
const CAM_PITCH_DEG := -56.0      # audit §12.3 (was −50)
const CAM_YAW_DEG := 36.0         # audit §12.4 (was 45): the landmark chain sat 19° off the
                                  # view axis and read as a narrow vertical column
## Aim point. The pre-M2 camera never looked at its pivot: with the authored offset
## (12.5, 17.5, 13.5) and pitch −50 it hit the ground at ≈(2.53, 0, 3.73), i.e. ~1.9 units
## past the pivot. This value keeps that effective aim (the composition centre the audit
## measured) while making the pivot the thing the camera actually looks at.
const CAM_AIM := Vector3(2.2, 0.0, 3.1)

func _boom_offset() -> Vector3:
	var p := deg_to_rad(CAM_PITCH_DEG)
	var y := deg_to_rad(CAM_YAW_DEG)
	# Basis.z direction for Euler (pitch, yaw, 0): putting the camera along it makes the
	# camera's forward axis point at the pivot origin.
	return Vector3(cos(p) * sin(y), -sin(p), cos(p) * cos(y)) * CAM_BOOM

func _build_camera() -> void:
	_cam_pivot = Node3D.new()
	_cam_pivot.position = CAM_AIM
	add_child(_cam_pivot)
	# Isometric/top-down presentation (PDF-aligned feel): elevated, angled view.
	_camera = Camera3D.new()
	_camera.position = _boom_offset()
	_camera.rotation_degrees = Vector3(CAM_PITCH_DEG, CAM_YAW_DEG, 0)
	_camera.fov = CAM_DEFAULT_FOV
	_camera.near = 0.15
	_camera.far = 180.0
	_camera.current = true
	_cam_pivot.add_child(_camera)
	_base_fov = CAM_DEFAULT_FOV


var _focus_tw: Tween
var _focus_cam_tw: Tween
var _landmark_nodes: Dictionary = {}

func set_landmark_unlocked(id: String, unlocked: bool) -> void:
	# Gray/un-gray a landmark group (best-effort). UI lock/padlock is primary feedback.
	if not _landmark_nodes.has(id):
		return
	var n: Node = _landmark_nodes[id]
	_apply_lock_recursive(n, unlocked)

func _apply_lock_recursive(node: Node, unlocked: bool) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if unlocked:
			# Restore original override if we stored it
			if mi.has_meta("_orig_mat"):
				mi.material_override = mi.get_meta("_orig_mat")
				mi.remove_meta("_orig_mat")
			mi.transparency = 0.0
		else:
			if not mi.has_meta("_orig_mat"):
				mi.set_meta("_orig_mat", mi.material_override)
			var src := mi.material_override as Material
			var gray := StandardMaterial3D.new()
			gray.albedo_color = Color(0.55, 0.56, 0.58, 1.0)
			gray.roughness = 0.95
			gray.metallic = 0.0
			# keep some emission cues dimmed? skip for simplicity
			mi.material_override = gray
			mi.transparency = 0.0
	for ch in node.get_children():
		_apply_lock_recursive(ch, unlocked)

func focus_figure(figure: String) -> void:
	# Smooth camera pan + slight zoom-in to selected landmark (interactive feel).
	if _camera == null or _cam_pivot == null:
		return
	var target := CAM_AIM
	var zoom := 40.0
	match figure:
		"crash", "crash_site":
			target = Vector3(-7.4, 0.0, -3.2); zoom = 40.0
		"simile":
			target = Vector3(-3.8, 0.0, 1.1); zoom = 39.5
		"metaphor":
			target = Vector3(2.0, 0.0, 2.8); zoom = 39.5
		"personification":
			target = Vector3(5.2, 0.0, 5.8); zoom = 39.5
		"mastery":
			target = Vector3(6.8, 0.0, -4.0); zoom = 39.0
		"home":
			target = Vector3(9.6, 0.0, 5.9); zoom = 40.0
	if _focus_tw: _focus_tw.kill()
	if _focus_cam_tw: _focus_cam_tw.kill()
	_focus_tw = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_focus_tw.tween_property(_cam_pivot, "position", target, 0.65)
	_base_fov = zoom
	_focus_cam_tw = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_focus_cam_tw.tween_property(_camera, "fov", zoom - 1.5, 0.42)
	_focus_cam_tw.tween_property(_camera, "fov", zoom, 0.32)
