class_name Survivor3D
extends CharacterBody3D
## 3D survivor presentation (podium). Loads res://assets/characters/3d/<id>.glb when present.
## Optional AnimationTree/AnimationPlayer: plays "Idle"/"idle" or first clip.
## Honest fallback: procedural podium/proxy when no rigged GLB is installed (see report).

signal model_ready

@export var survivor_id: String = ""
@export var auto_rotate: bool = true
@export var rotation_speed: float = 0.55

var _time := 0.0
var _turntable: Node3D
var _model_root: Node3D
var _anim_tree: AnimationTree
var _anim_player: AnimationPlayer

func _ready() -> void:
	_ensure_env()
	if survivor_id != "":
		configure(survivor_id)

func configure(id: String) -> void:
	survivor_id = id
	_rebuild()

func _physics_process(_delta: float) -> void:
	# Inert presentation body (no gameplay physics). Keeps CharacterBody3D contract.
	velocity = Vector3.ZERO

func _process(delta: float) -> void:
	_time += delta
	if auto_rotate and _turntable:
		_turntable.rotation.y += delta * rotation_speed

func _clear() -> void:
	for c in get_children():
		c.queue_free()
	_turntable = null
	_model_root = null
	_anim_tree = null
	_anim_player = null

func _ensure_env() -> void:
	if get_node_or_null("WorldEnvironment"):
		return
	# Minimal env for SubViewport rendering; safe mobile defaults.
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.06, 0.11, 0.18, 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#D8EEF9")
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.18
	env.glow_strength = 0.6
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-38, 35, 0)
	sun.light_color = Color("#FFF6E0")
	sun.light_energy = 1.25
	sun.shadow_enabled = false # mobile-safe default
	add_child(sun)
	var fill := OmniLight3D.new()
	fill.name = "Fill"
	fill.position = Vector3(-1.8, 1.6, 2.2)
	fill.light_color = Color("#8CC8FF")
	fill.light_energy = 0.45
	fill.omni_range = 8.0
	add_child(fill)
	var cam := Camera3D.new()
	cam.name = "Camera3D"
	cam.position = Vector3(0, 1.45, 3.15)
	cam.look_at_from_position(cam.position, Vector3(0, 1.12, 0), Vector3.UP)
	cam.fov = 38.0
	cam.current = true
	add_child(cam)

func _rebuild() -> void:
	if not is_inside_tree():
		return
	_clear()
	_ensure_env()
	var entry := GameData.character(survivor_id)
	_turntable = Node3D.new()
	_turntable.name = "Turntable"
	add_child(_turntable)
	_build_podium(entry)
	_add_spotlight()
	if survivor_id != "":
		var candidates := [
			"res://assets/characters/3d/%s.glb" % survivor_id,
			"res://assets/characters/3d/%s.gltf" % survivor_id,
			"res://assets/characters/3d/%s.fbx" % survivor_id,
			"res://assets/characters/3d/%s.scn" % survivor_id,
			"res://assets/characters/3d/%s.tscn" % survivor_id,
			"res://external_assets/characters/%s.glb" % survivor_id,
			"res://external_assets/characters/%s.fbx" % survivor_id,
		]
		for path in candidates:
			if ResourceLoader.exists(path):
				var res := load(path)
				if res is PackedScene:
					_model_root = (res as PackedScene).instantiate()
					_model_root.name = "ModelRoot"
					_turntable.add_child(_model_root)
					_normalize_model_to_podium(_model_root)
					_setup_animation(_model_root)
					model_ready.emit()
					return
	_build_proxy(entry)
	model_ready.emit()

func _add_spotlight() -> void:
	# Premium character spotlight (lightweight; no shadows in SubViewport).
	var spot := SpotLight3D.new()
	spot.name = "CharacterSpot"
	spot.position = Vector3(1.1, 3.1, 1.9)
	spot.light_color = Color("#FFF6E0")
	spot.light_energy = 2.4
	spot.spot_range = 8.0
	spot.spot_angle = 30.0
	spot.spot_angle_attenuation = 0.85
	spot.shadow_enabled = false
	add_child(spot)
	spot.look_at(Vector3(0, 1.0, 0), Vector3.UP)
	var rim := OmniLight3D.new()
	rim.name = "CharacterRim"
	rim.position = Vector3(-1.3, 1.9, -1.1)
	rim.light_color = Color("#D8EEFF")
	rim.light_energy = 0.75
	rim.omni_range = 4.5
	add_child(rim)

func _normalize_model_to_podium(root: Node3D) -> void:
	# Fit imported FBX/GLB head-to-toe and place feet on podium top (y ~= 0.175).
	root.position = Vector3.ZERO
	root.rotation = Vector3.ZERO
	root.scale = Vector3.ONE
	var aabb := _combined_global_aabb(root)
	if aabb.size == Vector3.ZERO or aabb.size.y <= 0.001:
		root.position = Vector3(0, 0.18, 0)
		root.scale = Vector3(0.95, 0.95, 0.95)
		return
	var target_h := 1.62
	var s := target_h / aabb.size.y
	s = clampf(s, 0.0005, 200.0) # handle cm/mm FBX imports
	root.scale = Vector3(s, s, s)
	var aabb2 := _combined_global_aabb(root)
	var podium_top := 0.175
	# Convert global offset to turntable-local adjustment (turntable is direct parent).
	root.global_position.y += (podium_top - aabb2.position.y)
	root.global_position.x += - (aabb2.position.x + aabb2.size.x * 0.5)
	root.global_position.z += - (aabb2.position.z + aabb2.size.z * 0.5)

func _combined_global_aabb(node: Node) -> AABB:
	var found := false
	var out := AABB()
	if node is VisualInstance3D:
		out = _node_global_aabb(node as VisualInstance3D)
		if out.size != Vector3.ZERO:
			found = true
	for child in node.get_children():
		var ca := _combined_global_aabb(child)
		if ca.size != Vector3.ZERO:
			if not found:
				out = ca; found = true
			else:
				out = out.merge(ca)
	return out if found else AABB()

func _node_global_aabb(vi: VisualInstance3D) -> AABB:
	var a: AABB = vi.get_aabb()
	if a.size == Vector3.ZERO:
		return AABB()
	var xf: Transform3D = vi.global_transform
	var p0: Vector3 = a.position
	var p1: Vector3 = a.position + a.size
	var corners: Array[Vector3] = [
		Vector3(p0.x,p0.y,p0.z), Vector3(p1.x,p0.y,p0.z), Vector3(p0.x,p1.y,p0.z), Vector3(p0.x,p0.y,p1.z),
		Vector3(p1.x,p1.y,p0.z), Vector3(p1.x,p0.y,p1.z), Vector3(p0.x,p1.y,p1.z), Vector3(p1.x,p1.y,p1.z),
	]
	var minp: Vector3 = xf * corners[0]
	var maxp: Vector3 = minp
	for c: Vector3 in corners:
		var w: Vector3 = xf * c
		minp = minp.min(w)
		maxp = maxp.max(w)
	return AABB(minp, maxp - minp)

func _setup_animation(root: Node) -> void:
	_anim_player = root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_anim_tree = root.find_child("AnimationTree", true, false) as AnimationTree
	if _anim_tree:
		_anim_tree.active = true
	if _anim_player == null:
		# No AnimationPlayer: keep subtle podium turntable rotation (auto_rotate) for life.
		return
	# Quaternius/FBX imports may vary; explicitly prefer Idle-like clips and loop them.
	var preferred := ["Idle", "idle", "IDLE", "Idle_A", "Idle_B", "Idle_01", "Standing Idle", "Standing", "mixamo_com", "Armature|mixamo.com|Layer0"]
	for n in preferred:
		if _anim_player.has_animation(n):
			_play_loop(n); return
	var list := _anim_player.get_animation_list()
	for an in list:
		var al := String(an).to_lower()
		if al.find("idle") != -1 or al.find("stand") != -1 or al.find("breath") != -1:
			_play_loop(String(an)); return
	if list.size() > 0:
		_play_loop(String(list[0]))

func _play_loop(anim_name: String) -> void:
	if _anim_player == null or not _anim_player.has_animation(anim_name):
		return
	var anim := _anim_player.get_animation(anim_name)
	if anim:
		anim.loop_mode = Animation.LOOP_LINEAR
	_anim_player.play(anim_name)

func _build_podium(entry: Dictionary) -> void:
	var accent := Color(String(entry.get("color", "#2E8BD0")))
	var pod := CylinderMesh.new(); pod.top_radius = 0.72; pod.bottom_radius = 0.82; pod.height = 0.18; pod.radial_segments = 24
	var pm := StandardMaterial3D.new(); pm.albedo_color = Color("#5C3A1E"); pm.roughness = 0.72
	var pmi := MeshInstance3D.new(); pmi.mesh = pod; pmi.material_override = pm; pmi.position = Vector3(0, 0.09, 0)
	_turntable.add_child(pmi)
	var ring := TorusMesh.new(); ring.inner_radius = 0.68; ring.outer_radius = 0.78; ring.rings = 24; ring.ring_segments = 12
	var rm := StandardMaterial3D.new(); rm.albedo_color = accent; rm.emission_enabled = true; rm.emission = accent; rm.emission_energy_multiplier = 0.35
	var rmi := MeshInstance3D.new(); rmi.mesh = ring; rmi.material_override = rm; rmi.position = Vector3(0, 0.19, 0)
	_turntable.add_child(rmi)

func _build_proxy(entry: Dictionary) -> void:
	# Honest proxy when rigged Quaternius/Mixamo GLB is not installed.
	var accent := Color(String(entry.get("color", "#2E8BD0")))
	var proxy := Node3D.new(); proxy.name = "Proxy"; proxy.position = Vector3(0, 1.15, 0)
	_turntable.add_child(proxy)
	var body := CapsuleMesh.new(); body.radius = 0.28; body.height = 1.05
	var bm := StandardMaterial3D.new(); bm.albedo_color = accent.lightened(0.1); bm.roughness = 0.55
	var bmi := MeshInstance3D.new(); bmi.mesh = body; bmi.material_override = bm; bmi.position = Vector3(0, 0.0, 0)
	proxy.add_child(bmi)
	var head := SphereMesh.new(); head.radius = 0.2; head.height = 0.4
	var hm := StandardMaterial3D.new(); hm.albedo_color = Color("#F2D3B5"); hm.roughness = 0.6
	var hmi := MeshInstance3D.new(); hmi.mesh = head; hmi.material_override = hm; hmi.position = Vector3(0, 0.72, 0)
	proxy.add_child(hmi)
	var label := Label3D.new()
	label.text = String(entry.get("name", survivor_id)).to_upper()
	label.font_size = 40; label.modulate = Color("#FFF3D6"); label.outline_size = 10
	label.position = Vector3(0, -0.95, 0.02); label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	proxy.add_child(label)
