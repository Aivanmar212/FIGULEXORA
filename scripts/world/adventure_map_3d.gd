extends Node3D
## FIGULEXORA adventure world map — refinement pass 2 (procedural, original).
## Goal: cohesive 3D game-world feel with terrain relief, instanced vegetation,
## water shader, distinct landmarks, atmospheric lighting. Mobile-conscious.
## Used as SubViewport backdrop behind interactive 2D WorldMap markers (contracts preserved).

var _time := 0.0
var _cam_pivot: Node3D
var _camera: Camera3D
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
	_build_paths()
	_build_instanced_nature()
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
		_camera.fov = 40.0 + sin(_time * 0.07) * 0.35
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
	env.background_color = Color("#78C3EE")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#D8EEF9")
	env.ambient_light_energy = 0.88
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.08
	env.tonemap_white = 1.02
	env.fog_enabled = true
	env.fog_light_color = Color("#A9D8F2")
	env.fog_light_energy = 0.95
	env.fog_density = 0.0038
	env.fog_sky_affect = 0.4
	env.fog_aerial_perspective = 0.18
	env.glow_enabled = true
	env.glow_intensity = 0.32
	env.glow_strength = 0.72
	env.glow_bloom = 0.03
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.08
	env.adjustment_contrast = 1.04
	we.environment = env
	add_child(we)

func _build_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46, 34, 0)
	sun.light_color = Color("#FFF5D8")
	sun.light_energy = 1.55
	sun.shadow_enabled = true
	sun.shadow_bias = 0.035
	sun.shadow_normal_bias = 1.2
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 75.0
	sun.directional_shadow_blend_splits = true
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, -135, 0)
	fill.light_color = Color("#A6D4F0")
	fill.light_energy = 0.32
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

func _height_at(x: float, z: float) -> float:
	var n := _noise.get_noise_2d(x, z)
	var h := n * 1.15
	# island falloff
	var dx := (x - 1.5) / 16.0
	var dz := (z - 1.5) / 13.0
	var falloff := 1.0 - clampf(dx*dx + dz*dz, 0.0, 1.0)
	h += falloff * 1.35
	# key hills
	h += 0.9 * exp(-((x+6.8)*(x+6.8) + (z+3.2)*(z+3.2)) / 18.0) # crash/jungle ridge
	h += 1.35 * exp(-((x-6.8)*(x-6.8) + (z+4.0)*(z+4.0)) / 14.0) # mastery summit
	h += 0.45 * exp(-((x-0.5)*(x-0.5) + (z-5.8)*(z-5.8)) / 20.0)
	return h

func _build_terrain_mesh() -> void:
	# Main terrain as height-varied mesh (more natural than stacked boxes)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var size_x := 34.0
	var size_z := 28.0
	var cx := 1.5
	var cz := 1.5
	var div := 44
	for iz in range(div + 1):
		for ix in range(div + 1):
			var fx := float(ix) / float(div)
			var fz := float(iz) / float(div)
			var x := cx - size_x * 0.5 + fx * size_x
			var z := cz - size_z * 0.5 + fz * size_z
			var y := _height_at(x, z)
			var uv := Vector2(fx, fz)
			var c := Color("#3A9A4A").lerp(Color("#2A7038"), clampf(-_noise.get_noise_2d(x*1.7, z*1.7)*0.5+0.5, 0.0, 1.0))
			if y < 0.18: c = Color("#D6C38A").lerp(c, clampf((y+0.2)/0.38, 0.0, 1.0))
			st.set_uv(uv)
			st.set_color(c)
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
	for _i in range(84):
		var x := rng.randf_range(-13.2, 12.8)
		var z := rng.randf_range(-10.2, 10.2)
		var h := _height_at(x, z)
		if h < 0.22: continue
		# keep path/river corridor and landmark markers readable
		if absf(z - 2.8) < 1.5 and x > -2.2 and x < 8.2 and z > 0.8: continue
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
	for _i in range(42):
		var x := rng.randf_range(-12.0, 13.0); var z := rng.randf_range(-9.0, 9.0)
		var h := _height_at(x, z)
		if h < 0.15: continue
		var s := rng.randf_range(0.6, 1.55)
		rock_xf.append(Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3(s*rng.randf_range(0.9,1.25), s*rng.randf_range(0.38,0.68), s*rng.randf_range(0.8,1.15))), Vector3(x, h+0.07, z)))
	_add_multimesh(canopy, _mat["leaf"], leaf_xf)
	_add_multimesh(canopy2, _mat["leaf2"], leaf2_xf)
	_add_multimesh(canopy_wide, _mat["leaf3"], leafw_xf)
	_add_multimesh(trunk_m, _mat["bark"], trunk_xf)
	_add_multimesh(trunk_slim, _mat["bark"], trunks_xf)
	_add_multimesh(bush_m, _mat["leaf3"], bush_xf, false)
	_add_multimesh(rock_m, _mat["rock"], rock_xf)

func _build_landmarks() -> void:
	_build_crash_site(Vector3(-7.4, _height_at(-7.4,-3.2), -3.2))
	_build_jungle(Vector3(-3.8, _height_at(-3.8,1.1), 1.1))
	_build_river(Vector3(2.0, _height_at(2.0,2.8), 2.8))
	_build_repair(Vector3(5.2, _height_at(5.2,5.8), 5.8))
	_build_mastery(Vector3(6.8, _height_at(6.8,-4.0), -4.0))
	_build_home(Vector3(9.6, _height_at(9.6,5.9), 5.9))

func _build_crash_site(p: Vector3) -> void:
	# Recognizable wreckage + trail signpost; marker stays clear above.
	var base := Node3D.new(); base.position = p; add_child(base)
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

func _build_jungle(p: Vector3) -> void:
	var n := Node3D.new(); n.position = p; add_child(n)
	for o in [Vector3(-1.1,0,-0.7), Vector3(0.2,0,0.1), Vector3(1.2,0,-0.5), Vector3(-0.4,0,1.0), Vector3(1.0,0,0.9)]:
		var s := 1.0 + float(o.x)*0.03
		n.add_child(_cyl(0.1,0.16,1.5*s,"bark", o+Vector3(0,0.75*s,0), Vector3(0,0,0), 8))
		n.add_child(_sph(0.65*s,"leaf", o+Vector3(0,1.75*s,0), Vector3(1.05,0.92,1.05), 10, 6))
		n.add_child(_sph(0.42*s,"leaf2", o+Vector3(0.2,2.0*s,0.1), Vector3.ONE, 8, 5))
	# jungle gate marker
	n.add_child(_cyl(0.08,0.09,1.7,"wood_d", Vector3(0,1.05,0), Vector3(0,0,0), 7))
	n.add_child(_sph(0.26,"leaf3", Vector3(0,2.05,0), Vector3(1.1,0.8,1.1), 8, 5, false))

func _build_river(p: Vector3) -> void:
	var n := Node3D.new(); n.position = p; add_child(n)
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

func _build_repair(p: Vector3) -> void:
	var n := Node3D.new(); n.position = p; add_child(n)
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

func _build_mastery(p: Vector3) -> void:
	var n := Node3D.new(); n.position = p; add_child(n)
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

func _build_home(p: Vector3) -> void:
	var n := Node3D.new(); n.position = p; add_child(n)
	# cottage
	n.add_child(_box(Vector3(1.18,0.82,0.98),"wood", Vector3(0,0.45,0)))
	# roof (two slanted boxes)
	n.add_child(_box(Vector3(1.3,0.12,1.1),"red", Vector3(0,0.94,-0.22), Vector3(28,0,0), Vector3.ONE, false))
	n.add_child(_box(Vector3(1.3,0.12,1.1),"red", Vector3(0,0.94,0.22), Vector3(-28,0,0), Vector3.ONE, false))
	n.add_child(_box(Vector3(0.28,0.48,0.06),"wood_d", Vector3(0,0.28,0.5), Vector3.ZERO, Vector3.ONE, false))
	n.add_child(_box(Vector3(0.22,0.22,0.06),"glass", Vector3(0.32,0.52,0.5), Vector3.ZERO, Vector3.ONE, false))
	n.add_child(_cyl(0.055,0.065,1.35,"wood_d", Vector3(0.92,0.72,0), Vector3(0,0,0), 6, false))
	n.add_child(_box(Vector3(0.02,0.3,0.36),"gold", Vector3(1.08,1.22,0), Vector3.ZERO, Vector3.ONE, false))

func _build_distant_depth() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 9090
	for _i in range(16):
		var x := rng.randf_range(-22, 24); var z := rng.randf_range(-18, 20)
		var h := _height_at(x, z)
		if h > 0.1 and rng.randf() < 0.5: continue
		add_child(_sph(rng.randf_range(1.8,3.2),"grass_b", Vector3(x, -0.2 + maxf(0.0,h*0.3), z), Vector3(1.5,0.45,1.3), 8, 5, false))
		add_child(_sph(rng.randf_range(0.7,1.2),"leaf3", Vector3(x+rng.randf_range(-0.5,0.5), 0.9, z), Vector3(1.0,0.9,1.0), 8, 5, false))

func _build_camera() -> void:
	_cam_pivot = Node3D.new()
	_cam_pivot.position = Vector3(1.0, 0.0, 1.4)
	add_child(_cam_pivot)
	_camera = Camera3D.new()
	_camera.position = Vector3(0, 14.5, 17.5)
	_camera.rotation_degrees = Vector3(-37, 0, 0)
	_camera.fov = 40.0
	_camera.near = 0.15
	_camera.far = 180.0
	_camera.current = true
	_cam_pivot.add_child(_camera)
