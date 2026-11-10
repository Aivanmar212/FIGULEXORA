class_name Diorama
extends Node3D
## Low-poly 3D diorama backdrops (original procedural art, no external assets).
## Used behind the session hub and PLAY screens:
##   jungle  - Tagongon trail, palms, ferns, crashed plane in the distance
##   river   - Tagbina river, banks, boat, rocks, bamboo
##   repair  - jungle road, broken SUV, toolbox, repair signage
##   summit  - rocky summit with the rescue helicopter (Mastery)
## Meshes are shared primitives with simple StandardMaterial3D colours so the
## scene stays cheap on mobile GPUs. A slow camera orbit adds life.

var kind := "jungle"
var orbit := true

var _camera: Camera3D
var _yaw := 0.0
var _rotor: Node3D
var _time := 0.0
var _sway: Array[MeshInstance3D] = []

func _ready() -> void:
	_build_environment()
	match kind:
		"river":
			_build_river()
		"repair":
			_build_repair()
		"summit":
			_build_summit()
		"simile":
			_build_simile()
		"metaphor":
			_build_metaphor()
		"personification":
			_build_personification()
		_:
			_build_jungle()
	_build_camera()
	set_process(orbit)

func _process(delta: float) -> void:
	_time += delta
	_yaw += delta * 0.045
	var radius := 26.0
	_camera.position = Vector3(sin(_yaw) * radius, 9.5, cos(_yaw) * radius)
	_camera.look_at(Vector3(0.0, 1.6, 0.0), Vector3.UP)
	if _rotor:
		_rotor.rotation.y += delta * 7.0
	# Gentle foliage sway: cheap sin wobble on palm trunks (no shader cost).
	for i in range(_sway.size()):
		var m := _sway[i]
		if is_instance_valid(m):
			m.rotation.z = float(m.get_meta("lean", 0.0)) + sin(_time * 0.9 + float(i) * 0.7) * 0.025

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#8FD3F4") if kind != "summit" else Color("#7EC8F2")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#DCEFFF")
	env.ambient_light_energy = 0.72
	env.fog_enabled = true
	env.fog_light_color = Color("#BFE6FA")
	env.fog_density = 0.006
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, -38.0, 0.0)
	sun.light_energy = 1.15
	sun.light_color = Color("#FFF2CE")
	sun.shadow_enabled = false
	add_child(sun)

func _build_camera() -> void:
	_camera = Camera3D.new()
	_camera.fov = 58.0
	_camera.position = Vector3(0.0, 9.5, 26.0)
	_camera.current = true
	add_child(_camera)
	_camera.look_at(Vector3(0.0, 1.6, 0.0), Vector3.UP)

## ---------------------------------------------------------------- helpers
func _mat(color: Color, rough: float = 0.9, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metallic
	return m

func _box(size: Vector3, color: Color, pos: Vector3, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	add_child(mi)
	return mi

func _cyl(top_r: float, bottom_r: float, height: float, color: Color, pos: Vector3, segments: int = 12) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bottom_r
	mesh.height = height
	mesh.radial_segments = segments
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	add_child(mi)
	return mi

func _sphere(radius: float, color: Color, pos: Vector3, scale_v := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 14
	mesh.rings = 8
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	mi.scale = scale_v
	add_child(mi)
	return mi

func _ground(size: float, color: Color, y: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(size, size)
	mi.mesh = mesh
	mi.material_override = _mat(color, 1.0)
	mi.position = Vector3(0.0, y, 0.0)
	add_child(mi)
	return mi

func _palm(x: float, z: float, lean: float, scale_v: float) -> void:
	var trunk := _cyl(0.28 * scale_v, 0.46 * scale_v, 7.0 * scale_v, Color("#6B4220"), Vector3(x, 3.5 * scale_v, z), 8)
	trunk.rotation_degrees = Vector3(0.0, 0.0, lean)
	trunk.set_meta("lean", deg_to_rad(lean))
	_sway.append(trunk)
	var top := Vector3(x + sin(deg_to_rad(lean)) * 3.5 * scale_v, 6.9 * scale_v, z)
	for i in range(7):
		var angle := TAU * float(i) / 7.0
		var frond := _box(Vector3(0.3, 0.1, 3.8 * scale_v), Color("#1B5E3A") if i % 2 == 0 else Color("#237347"),
			top + Vector3(cos(angle) * 1.5, 0.2, sin(angle) * 1.5))
		frond.rotation_degrees = Vector3(0.0, -rad_to_deg(angle), 22.0)
	_sphere(0.6 * scale_v, Color("#8A5A2B"), top + Vector3(0.0, -0.15, 0.0), Vector3(1.0, 0.8, 1.0))

func _bush(x: float, z: float, r: float, color: Color) -> void:
	_sphere(r, color, Vector3(x, r * 0.72, z), Vector3(1.25, 0.8, 1.25))
	_sphere(r * 0.72, color.lightened(0.12), Vector3(x + r * 0.8, r * 0.58, z - r * 0.4), Vector3(1.1, 0.8, 1.1))

func _rock(x: float, z: float, r: float) -> void:
	_sphere(r, Color("#8D99A4"), Vector3(x, r * 0.55, z), Vector3(1.1, 0.7, 0.95))

func _tree_row(count: int, z_base: float, spread: float, color: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(z_base * 13.0) + count
	for i in range(count):
		var x := rng.randf_range(-spread, spread)
		var z := z_base + rng.randf_range(-3.0, 3.0)
		_bush(x, z, rng.randf_range(1.4, 2.6), color)

## ---------------------------------------------------------------- variants
func _build_jungle() -> void:
	_ground(90.0, Color("#2E7D4F"), -0.02)
	_ground(18.0, Color("#3FA34D"), 0.0)
	_box(Vector3(3.6, 0.04, 40.0), Color("#8A5A2B"), Vector3(0.0, 0.02, 2.0))
	_tree_row(9, -10.0, 18.0, Color("#1E5C34"))
	_tree_row(7, 11.0, 16.0, Color("#237347"))
	for i in range(6):
		_palm(-13.0 + i * 5.2, -7.0 + (i % 2) * 3.0, -6.0 + i * 2.4, 0.9 + (i % 3) * 0.12)
	# crashed plane in the distance (original blocky art)
	_box(Vector3(2.4, 2.4, 8.0), Color("#E8E4D6"), Vector3(-7.0, 1.2, -13.0), Vector3(12.0, 26.0, 4.0))
	_box(Vector3(6.0, 0.24, 2.0), Color("#C9C5B5"), Vector3(-10.0, 1.7, -13.2), Vector3(0.0, 26.0, 16.0))
	_box(Vector3(6.0, 0.24, 2.0), Color("#C9C5B5"), Vector3(-4.0, 0.8, -12.6), Vector3(0.0, 26.0, -12.0))
	# trail gate
	_cyl(0.2, 0.24, 3.2, Color("#5C3A1E"), Vector3(-2.6, 1.6, 6.0), 8)
	_cyl(0.2, 0.24, 3.2, Color("#5C3A1E"), Vector3(2.6, 1.6, 6.0), 8)
	_box(Vector3(5.6, 0.34, 0.3), Color("#8A5A2B"), Vector3(0.0, 3.2, 6.0))
	for i in range(4):
		_rock(-9.0 + i * 6.0, 8.0, 0.7 + (i % 2) * 0.3)

func _build_river() -> void:
	_ground(90.0, Color("#3FA34D"), -0.02)
	# water band
	var water := _box(Vector3(26.0, 0.06, 90.0), Color("#2E8BD0"), Vector3(0.0, 0.02, 0.0))
	water.material_override = _mat(Color("#2E8BD0"), 0.12, 0.45)
	# banks
	_box(Vector3(80.0, 0.5, 16.0), Color("#2C7F43"), Vector3(0.0, 0.12, -22.0))
	_box(Vector3(80.0, 0.5, 16.0), Color("#2C7F43"), Vector3(0.0, 0.12, 22.0))
	# boat
	_box(Vector3(2.4, 0.7, 5.2), Color("#A0622D"), Vector3(-1.0, 0.5, 0.0), Vector3(0.0, 12.0, 0.0))
	_box(Vector3(2.8, 0.5, 1.2), Color("#8A5A2B"), Vector3(-1.0, 0.95, 0.0), Vector3(0.0, 12.0, 0.0))
	_cyl(0.07, 0.07, 4.0, Color("#6B4220"), Vector3(-1.0, 2.5, 0.4), 6)
	_box(Vector3(0.06, 2.2, 2.4), Color("#F7E1B8"), Vector3(-0.9, 2.6, 1.6), Vector3(0.0, 12.0, 0.0))
	for i in range(7):
		_rock(-10.0 + i * 3.6, -6.0 + (i % 3) * 5.0, 0.6 + (i % 2) * 0.4)
	# bamboo / reeds
	for i in range(6):
		_cyl(0.1, 0.12, 5.0, Color("#237347"), Vector3(-18.0 + i * 7.2, 2.5, -17.0), 6)
		_cyl(0.1, 0.12, 5.0, Color("#1E5C34"), Vector3(-16.0 + i * 7.2, 2.5, 17.0), 6)
	_tree_row(6, -18.0, 20.0, Color("#1E5C34"))
	_tree_row(6, 18.0, 20.0, Color("#237347"))

func _build_repair() -> void:
	_ground(90.0, Color("#3FA34D"), -0.02)
	# dirt road
	_box(Vector3(60.0, 0.05, 9.0), Color("#8A5A2B"), Vector3(0.0, 0.03, 4.0), Vector3(0.0, -6.0, 0.0))
	# broken SUV (blocky, original)
	var body := _box(Vector3(5.4, 1.6, 9.0), Color("#3D6BA8"), Vector3(0.0, 1.5, 0.0))
	body.rotation_degrees = Vector3(0.0, 14.0, 0.0)
	_box(Vector3(4.6, 1.2, 4.6), Color("#24457A"), Vector3(-0.2, 2.8, -0.6), Vector3(0.0, 14.0, 0.0))
	_box(Vector3(4.2, 0.9, 0.14), Color("#BFE6FA"), Vector3(-0.2, 2.9, 1.7), Vector3(0.0, 14.0, 0.0))
	for z in [-2.8, 2.6]:
		_cyl(0.9, 0.9, 0.5, Color("#2A2418"), Vector3(-2.8, 0.75, z), 14).rotation_degrees = Vector3(0.0, 0.0, 90.0)
		_cyl(0.9, 0.9, 0.5, Color("#2A2418"), Vector3(2.8, 0.75, z), 14).rotation_degrees = Vector3(0.0, 0.0, 90.0)
	# open hood + engine
	_box(Vector3(3.2, 0.18, 2.4), Color("#2E8BD0"), Vector3(-3.4, 2.4, -3.4), Vector3(0.0, 14.0, -38.0))
	_box(Vector3(2.0, 0.9, 1.8), Color("#4A4740"), Vector3(-2.4, 1.9, -3.0), Vector3(0.0, 14.0, 0.0))
	# toolbox
	_box(Vector3(2.2, 1.1, 1.2), Color("#D93B32"), Vector3(-8.0, 0.6, 6.0))
	_box(Vector3(0.8, 0.3, 0.2), Color("#4A2C14"), Vector3(-8.0, 1.3, 6.0))
	# signpost
	_cyl(0.18, 0.2, 4.0, Color("#6B4220"), Vector3(9.0, 2.0, -5.0), 8)
	_box(Vector3(4.0, 1.2, 0.2), Color("#B07B3F"), Vector3(9.0, 3.6, -5.0))
	_tree_row(8, -14.0, 20.0, Color("#1E5C34"))
	for i in range(5):
		_palm(-16.0 + i * 8.0, -10.0 + (i % 2) * 2.0, -4.0 + i * 2.0, 0.9)

func _build_summit() -> void:
	_ground(90.0, Color("#7F8B98"), -0.02)
	_ground(26.0, Color("#9AA6B2"), 0.0)
	# rocky peak
	for i in range(6):
		var rock := _cyl(0.2, 5.0 - i * 0.6, 3.0 + i * 1.1, Color("#8D99A4"), Vector3(-6.0 + i * 2.4, 1.5 + i * 0.5, -8.0 + (i % 2) * 2.0), 5)
		rock.rotation_degrees = Vector3(0.0, i * 24.0, 0.0)
	# helicopter (blocky original)
	var heli := Node3D.new()
	heli.position = Vector3(0.0, 2.6, 2.0)
	heli.rotation_degrees = Vector3(0.0, 18.0, 0.0)
	add_child(heli)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(3.0, 2.2, 5.4)
	cabin.mesh = cabin_mesh
	cabin.material_override = _mat(Color("#D94F45"))
	heli.add_child(cabin)
	var glass := MeshInstance3D.new()
	var glass_mesh := BoxMesh.new()
	glass_mesh.size = Vector3(2.4, 1.3, 1.4)
	glass.mesh = glass_mesh
	glass.material_override = _mat(Color("#BFE6FA"), 0.1, 0.5)
	glass.position = Vector3(0.0, 0.35, -3.0)
	heli.add_child(glass)
	var tail := MeshInstance3D.new()
	var tail_mesh := BoxMesh.new()
	tail_mesh.size = Vector3(0.5, 0.5, 4.0)
	tail.mesh = tail_mesh
	tail.material_override = _mat(Color("#D94F45"))
	tail.position = Vector3(0.0, 0.3, 4.4)
	heli.add_child(tail)
	var skid_l := MeshInstance3D.new()
	var skid_mesh := BoxMesh.new()
	skid_mesh.size = Vector3(0.24, 0.24, 4.2)
	skid_l.mesh = skid_mesh
	skid_l.material_override = _mat(Color("#394852"))
	skid_l.position = Vector3(-1.2, -1.3, 0.0)
	heli.add_child(skid_l)
	var skid_r := skid_l.duplicate() as MeshInstance3D
	skid_r.position = Vector3(1.2, -1.3, 0.0)
	heli.add_child(skid_r)
	_rotor = Node3D.new()
	_rotor.position = Vector3(0.0, 1.35, 0.0)
	heli.add_child(_rotor)
	for i in range(2):
		var blade := MeshInstance3D.new()
		var blade_mesh := BoxMesh.new()
		blade_mesh.size = Vector3(8.0, 0.12, 0.6)
		blade.mesh = blade_mesh
		blade.material_override = _mat(Color("#394852"))
		blade.rotation_degrees = Vector3(0.0, i * 90.0, 0.0)
		_rotor.add_child(blade)
	# windsock + crates
	_cyl(0.12, 0.14, 5.0, Color("#6B4220"), Vector3(8.0, 2.5, -2.0), 6)
	_box(Vector3(1.6, 1.2, 1.2), Color("#B07B3F"), Vector3(8.0, 4.6, -2.0))
	_box(Vector3(2.0, 1.0, 1.4), Color("#8A5A2B"), Vector3(-9.0, 0.6, 6.0))
	for i in range(4):
		_rock(-10.0 + i * 6.0, 9.0, 1.0 + (i % 2) * 0.5)

## ---------------------------------------------------------------- simile
func _build_simile() -> void:
	_build_jungle()
	# Prominent "LIKE / AS" signpost and comparison arch.
	_cyl(0.16, 0.18, 4.0, Color("#6B4220"), Vector3(-4.0, 2.0, 2.0), 8)
	_box(Vector3(4.5, 1.0, 0.2), Color("#B07B3F"), Vector3(-4.0, 3.4, 2.0))
	_box(Vector3(4.5, 0.3, 0.2), Color("#8A5A2B"), Vector3(-4.0, 3.8, 2.0))
	# Archway made of two pillars and a lintel.
	_cyl(0.35, 0.4, 3.5, Color("#5C3A1E"), Vector3(2.0, 1.75, -4.0), 8)
	_cyl(0.35, 0.4, 3.5, Color("#5C3A1E"), Vector3(6.0, 1.75, -4.0), 8)
	_box(Vector3(4.8, 0.5, 0.6), Color("#8A5A2B"), Vector3(4.0, 3.5, -4.0))
	# A "like" comparator orb.
	_sphere(0.6, Color("#FFC93C"), Vector3(4.0, 2.8, -4.0), Vector3(1.0, 1.0, 1.0))
	# Secondary "as" orb.
	_sphere(0.6, Color("#FFC93C"), Vector3(4.0, 1.6, -4.0), Vector3(1.0, 1.0, 1.0))
	# Trail marker plaque.
	_box(Vector3(2.0, 1.2, 0.1), Color("#F7E1B8"), Vector3(-4.0, 2.8, 2.0))
	# Extra ferns to mark the simile clearing.
	for i in range(5):
		_bush(-6.0 + i * 2.5, 0.0 + (i % 2) * 1.5, 0.7 + (i % 2) * 0.3, Color("#2D9B4D"))

## ---------------------------------------------------------------- metaphor
func _build_metaphor() -> void:
	_build_river()
	# Prominent "IS" signpost on the bank.
	_cyl(0.16, 0.18, 4.0, Color("#6B4220"), Vector3(-12.0, 2.0, 0.0), 8)
	_box(Vector3(3.5, 1.0, 0.2), Color("#B07B3F"), Vector3(-12.0, 3.4, 0.0))
	# Direct comparison bridge (stone arch).
	_box(Vector3(2.0, 0.2, 2.0), Color("#8A8A8A"), Vector3(-3.5, 0.3, -5.9), Vector3(0.0, 0.0, 0.0))
	_box(Vector3(2.0, 0.2, 2.0), Color("#8A8A8A"), Vector3(-3.5, 0.3, -3.9), Vector3(0.0, 0.0, 0.0))
	_box(Vector3(2.0, 0.2, 2.0), Color("#8A8A8A"), Vector3(-3.5, 0.3, -7.9), Vector3(0.0, 0.0, 0.0))
	# Metaphor boat with a "is" sail.
	_box(Vector3(2.4, 0.7, 5.2), Color("#A0622D"), Vector3(-1.0, 0.5, 0.0), Vector3(0.0, 12.0, 0.0))
	_box(Vector3(2.8, 0.5, 1.2), Color("#8A5A2B"), Vector3(-1.0, 0.95, 0.0), Vector3(0.0, 12.0, 0.0))
	_cyl(0.07, 0.07, 4.0, Color("#6B4220"), Vector3(-1.0, 2.5, 0.4), 6)
	_box(Vector3(0.06, 2.2, 2.4), Color("#F7E1B8"), Vector3(-0.9, 2.6, 1.6), Vector3(0.0, 12.0, 0.0))
	# River reeds on both banks.
	for i in range(4):
		_cyl(0.1, 0.12, 5.0, Color("#237347"), Vector3(-18.0 + i * 7.2, 2.5, -17.0), 6)
		_cyl(0.1, 0.12, 5.0, Color("#1E5C34"), Vector3(-16.0 + i * 7.2, 2.5, 17.0), 6)

## ---------------------------------------------------------------- personification
func _build_personification() -> void:
	_build_repair()
	# Prominent "HUMAN ACTION" signpost.
	_cyl(0.16, 0.18, 4.0, Color("#6B4220"), Vector3(9.0, 2.0, -5.0), 8)
	_box(Vector3(4.0, 1.0, 0.2), Color("#B07B3F"), Vector3(9.0, 3.4, -5.0))
	# Broken vehicle with animated hood (static tilt).
	_box(Vector3(3.2, 0.18, 2.4), Color("#2E8BD0"), Vector3(-3.4, 2.4, -3.4), Vector3(0.0, 14.0, -38.0))
	_box(Vector3(2.0, 0.9, 1.8), Color("#4A4740"), Vector3(-2.4, 1.9, -3.0), Vector3(0.0, 14.0, 0.0))
	# Toolbox with "human" handprints (represented by small spheres).
	_box(Vector3(2.2, 1.1, 1.2), Color("#D93B32"), Vector3(-8.0, 0.6, 6.0))
	_box(Vector3(0.8, 0.3, 0.2), Color("#4A2C14"), Vector3(-8.0, 1.3, 6.0))
	_sphere(0.25, Color("#FFD23F"), Vector3(-8.3, 1.35, 6.0))
	_sphere(0.25, Color("#FFD23F"), Vector3(-7.7, 1.35, 6.0))
	# Wind / breath gust (billboarded soft spheres).
	for i in range(6):
		var t := float(i) / 6.0
		_sphere(0.5 + t * 0.8, Color("#A6D4F0"), Vector3(4.0 + t * 6.0, 1.5 + t * 2.0, -8.0 + t * 1.5), Vector3(1.0, 1.2, 1.0))
