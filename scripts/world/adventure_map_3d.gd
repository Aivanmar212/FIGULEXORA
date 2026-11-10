class_name AdventureMap3D
extends Node3D
## FIGULEXORA adventure world map — 3D diorama (procedural, original) for premium presentation.
## Mobile-conscious: instanced nature (MultiMesh), simple materials, optional water shader fallback.
## Retained for reuse; WorldMapScreen can host it in a SubViewport (keeps UI/marker contracts).

var _time := 0.0
var _cam_pivot: Node3D
var _camera: Camera3D
var _base_fov := 38.0
const CAM_MIN_FOV := 24.0
const CAM_MAX_FOV := 52.0
const PAN_LIMIT := 7.5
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
	_build_instanced_nature()
	_build_river_palms()
	_build_landmarks()
	_build_distant_depth()
	_build_camera()
	set_process(true)

func _process(delta: float) -> void:
	_time += delta
	if _cam_pivot:
		_cam_pivot.rotation.y = sin(_time * 0.04) * 0.09
		_cam_pivot.position.y = sin(_time * 0.12) * 0.06
	if _camera:
		_camera.fov = _base_fov + sin(_time * 0.07) * 0.35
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
	_mat_s("leaf", Color("#1F7A3A"), 0.84)
	_mat_s("leaf2", Color("#2D9B4D"), 0.82)
	_mat_s("leaf3", Color("#165C2C"), 0.88)
	_mat_s("palm", Color("#238646"), 0.8)
	_mat_s("sand", Color("#D6C38A"), 0.99)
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
	env.ambient_light_energy = 0.34 # richer, less washed-out island colour
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.92
	env.tonemap_white = 1.0
	env.fog_enabled = true
	env.fog_light_color = Color("#9FD0EE")
	env.fog_light_energy = 0.82
	env.fog_density = 0.0018
	env.fog_sky_affect = 0.35
	env.fog_aerial_perspective = 0.18
	# Glow is a full-screen post-process; skip it on Android where the diorama
	# already sits behind a bright 2D HUD and the fill-rate is precious.
	env.glow_enabled = not OS.has_feature("mobile")
	env.glow_intensity = 0.16
	env.glow_strength = 0.6
	env.glow_bloom = 0.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.08
	env.adjustment_contrast = 1.04
	we.environment = env
	add_child(we)

func _build_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46, 34, 0)
	sun.light_color = Color("#FFF5D8")
	sun.light_energy = 0.96 # warm key light; keeps foliage saturated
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
	fill.light_energy = 0.38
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
const RIVER_HALF_WIDTH := 2.0
const RIVER_BANK := 4.6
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
	var h := n * 0.55
	# Archipelago composition: a main island plus smaller connected islands.
	var islands := [
		# cx, cz, radius, height, ridge
		Vector4(1.5, 1.5, 15.0, 1.35),
		Vector4(-7.4, -3.2, 5.2, 1.05),
		Vector4(-3.8, 1.1, 4.6, 0.85),
		Vector4(2.0, 2.8, 4.8, 0.9),
		Vector4(5.2, 5.8, 5.0, 0.95),
		Vector4(6.8, -4.0, 4.4, 1.65),
		Vector4(9.6, 5.9, 4.6, 0.85),
		Vector4(-10.5, 4.5, 3.6, 0.7),
		Vector4(12.0, -2.0, 3.4, 0.65),
		Vector4(0.0, -9.0, 3.8, 0.6),
		Vector4(-4.0, 8.5, 3.2, 0.55),
	]
	for isl: Vector4 in islands:
		var dx := (x - isl.x) / isl.z
		var dz := (z - isl.y) / isl.z
		var d2 := dx*dx + dz*dz
		if d2 > 1.0:
			continue
		var falloff := 1.0 - d2
		falloff = falloff * falloff * (3.0 - 2.0 * falloff)
		h += falloff * isl.w
		# Elevated ridges on larger islands
		if isl.w > 1.0:
			h += falloff * 0.35 * exp(-d2 * 2.5)
	# Landmark hills
	h += 0.95 * exp(-((x+6.8)*(x+6.8) + (z+3.2)*(z+3.2)) / 12.0)
	h += 1.55 * exp(-((x-6.8)*(x-6.8) + (z+4.0)*(z+4.0)) / 10.0)
	h += 0.55 * exp(-((x-0.5)*(x-0.5) + (z-5.8)*(z-5.8)) / 14.0)
	h += 0.42 * exp(-((x+3.0)*(x+3.0) + (z-2.0)*(z-2.0)) / 9.0)
	h += 0.5 * exp(-((x-9.6)*(x-9.6) + (z-5.9)*(z-5.9)) / 10.0)
	# Cliff bands
	var cliff := smoothstep(1.85, 2.3, h)
	h += cliff * 0.4
	# Carve river channels between islands (water valleys)
	var rd := _river_dist(x, z)
	var carve := smoothstep(RIVER_BANK, RIVER_HALF_WIDTH + 0.6, rd)
	if carve > 0.001:
		h = lerp(h, -RIVER_DEPTH, carve)
	# Extra straits: lower water between some islands
	for strait in [Vector2(-1.0, -2.0), Vector2(4.0, 0.5), Vector2(8.0, 1.0)]:
		var sd := Vector2(x - strait.x, z - strait.y).length()
		if sd < 3.2:
			var sc := smoothstep(3.2, 1.2, sd)
			h = lerp(h, -0.55, sc * 0.55)
	# Beach shelf
	if h < 0.28 and h > -0.2:
		h = lerp(h, 0.06, 0.4)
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
			var c := Color("#3DA84A").lerp(Color("#176B34"), n2*0.75)
			c = c.lerp(Color("#2E8B45"), n3*0.25)
			# Sun-bleached beach ring.
			if y < 0.45: c = Color("#D8C08A").lerp(c, clampf((y + 0.2) / 0.6, 0.0, 1.0))
			# Rocky high ground and the mastery ridge.
			if y > 1.85: c = c.lerp(Color("#7C8288"), clampf((y - 1.85) / 1.1, 0.0, 0.8))
			if y > 2.5: c = c.lerp(Color("#636A72"), clampf((y - 2.5) / 0.8, 0.0, 0.6))
			# Sandy river banks blending into grass.
			var rd := _river_dist(x, z)
			if rd < RIVER_BANK + 1.2:
				var bank := smoothstep(RIVER_BANK + 1.2, RIVER_HALF_WIDTH - 0.2, rd)
				c = c.lerp(Color("#D2B884"), bank)
				if rd < RIVER_HALF_WIDTH - 0.3:
					c = c.lerp(Color("#9A855A"), 0.6)
			# Tropical flower patches on high grass.
			if y > 0.7 and n3 > 0.78:
				c = c.lerp(Color("#F28C28"), 0.18)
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
	# ocean base
	add_child(_box(Vector3(90, 1.4, 80), "grass_b", Vector3(2, -1.45, 2), Vector3.ZERO, Vector3.ONE, false))

func _build_water() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(90, 80)
	plane.subdivide_width = 8
	plane.subdivide_depth = 8
	_water = MeshInstance3D.new()
	_water.mesh = plane
	_water.position = Vector3(2, -0.08, 2)
	_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader_res := load("res://assets/shaders/water_adventure.gdshader")
	if shader_res:
		var sm := ShaderMaterial.new()
		sm.shader = shader_res
		_water.material_override = sm
	else:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.16, 0.52, 0.78, 0.78)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.08
		_water.material_override = m
	add_child(_water)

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
		# Leave the river span open for the bridge deck.
		if _river_dist(midp.x, midp.y) < RIVER_HALF_WIDTH + 0.9:
			continue
		var ay := _height_at(a.x, a.y) + 0.04
		var by := _height_at(b.x, b.y) + 0.04
		var seg := _box(Vector3(0.8, 0.06, a.distance_to(b) + 0.1), "dirt",
			Vector3(midp.x, (ay + by) * 0.5, midp.y), Vector3.ZERO, Vector3.ONE, false)
		add_child(seg)
		seg.look_at(Vector3(b.x, seg.position.y, b.y), Vector3.UP)
	# Bridge deck perpendicular to the river at the crossing point.
	var cross := Vector2(-3.5, -5.9)
	var north := Vector2(-3.5, -3.9)
	var south := Vector2(-3.5, -7.9)
	var deck_y := 0.22
	var deck := _box(Vector3(2.1, 0.16, north.distance_to(south)), "wood",
		Vector3(cross.x, deck_y, cross.y), Vector3.ZERO, Vector3.ONE, false)
	add_child(deck)
	for i in range(7):
		var z := lerpf(north.y, south.y, float(i) / 6.0)
		var plank := _box(Vector3(2.3, 0.07, 0.28), "wood_d",
			Vector3(cross.x, deck_y + 0.1, z), Vector3.ZERO, Vector3.ONE, false)
		add_child(plank)
	for s in [-1.0, 1.0]:
		var rail := _box(Vector3(0.09, 0.09, north.distance_to(south)), "wood_d",
			Vector3(cross.x + 1.02 * s, deck_y + 0.62, cross.y), Vector3.ZERO, Vector3.ONE, false)
		add_child(rail)
		for z in [north.y, cross.y, south.y]:
			add_child(_box(Vector3(0.12, 0.72, 0.12), "wood_d",
				Vector3(cross.x + 1.02 * s, deck_y + 0.28, z), Vector3.ZERO, Vector3.ONE, false))

func _build_extra_bridges() -> void:
	# Additional natural bridges connecting the archipelago islands.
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
		var deck_y := maxf(ay, by) + 0.12
		var seg := _box(Vector3(1.6, 0.12, a.distance_to(bb) + 0.2), "wood",
			Vector3(mid.x, deck_y, mid.y), Vector3.ZERO, Vector3.ONE, false)
		add_child(seg)
		seg.look_at(Vector3(bb.x, deck_y, bb.y), Vector3.UP)
		for i in range(5):
			var z := lerpf(a.y, bb.y, float(i) / 4.0)
			var x := lerpf(a.x, bb.x, float(i) / 4.0)
			add_child(_box(Vector3(1.7, 0.06, 0.24), "wood_d", Vector3(x, deck_y + 0.08, z), Vector3.ZERO, Vector3.ONE, false))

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
	# Task 27/Step 3: try external nature GLBs (Quaternius/CC0) via MultiMesh; fallback to procedural.
	if _try_build_external_nature():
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
	for _i in range(118):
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
			if Vector2(x - lp.x, z - lp.z).length() < 2.15: near = true; break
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
	for _i in range(58):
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
	for _i in range(90):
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
			var info := {"mesh": mi.mesh, "mat": mat}
			var pl := p.to_lower()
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

const EXTERNAL_NATURE_SCALE := 0.85 # Quaternius FBX scale tuning for this map (1u~1m assets)

func _scatter_external(mesh_infos: Array[Dictionary], rng: RandomNumberGenerator, landmarks: Array, count: int, rocks: bool) -> void:
	if mesh_infos.is_empty():
		return
	# group transforms per mesh/material bucket (simple: one bucket per info)
	for info in mesh_infos:
		var mesh: Mesh = info.get("mesh")
		var mat: Material = info.get("mat")
		if mesh == null:
			continue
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
				if Vector2(x - lp.x, z - lp.z).length() < 2.2: near = true; break
			if near: continue
			var base_s := rng.randf_range(0.55, 1.25) if rocks else rng.randf_range(0.65, 1.35)
			var s := base_s * EXTERNAL_NATURE_SCALE
			var yaw := rng.randf() * TAU
			xfs.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s,s,s)), Vector3(x, h, z)))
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
	tw.tween_property(_camera, "fov", 32.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func(): _base_fov = 32.0)

## Return to the authored default view.
func reset_view() -> void:
	if _cam_pivot == null or _camera == null:
		return
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_cam_pivot, "position", Vector3(1.0, 0.0, 1.4), 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_camera, "fov", 42.0, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func(): _base_fov = 42.0)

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

func _build_camera() -> void:
	_cam_pivot = Node3D.new()
	_cam_pivot.position = Vector3(1.0, 0.0, 1.4)
	add_child(_cam_pivot)
	# Isometric/top-down presentation (PDF-aligned feel): elevated, angled view.
	# Mobile-tuned: slightly closer + wider FOV so landmarks fill a 6" phone
	# landscape viewport without making the diorama feel tiny.
	_camera = Camera3D.new()
	_camera.position = Vector3(11.8, 16.2, 12.2)
	_camera.rotation_degrees = Vector3(-48, 46, 0)
	_camera.fov = 40.0
	_camera.near = 0.15
	_camera.far = 180.0
	_camera.current = true
	_cam_pivot.add_child(_camera)
	_base_fov = 42.0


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
	var target := Vector3(1.0, 0.0, 1.4)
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
