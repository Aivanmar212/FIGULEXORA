extends Node3D
## 3D character presentation stage (integrated in-game).
## If `res://assets/characters/3d/<id>.glb` exists, instances it and plays Idle.
## Otherwise renders an enhanced 3D fallback (lit podium + rotating portrait card proxy).
## Honest status: fallback is NOT a final rigged client character model.

var survivor_id := ""
var _time := 0.0
var _turntable: Node3D
var _proxy: Node3D
var _glb_root: Node3D

func configure(id: String) -> void:
	survivor_id = id
	_rebuild()

func _ready() -> void:
	if survivor_id != "":
		_rebuild()

func _process(delta: float) -> void:
	_time += delta
	if _turntable:
		_turntable.rotation.y += delta * 0.55
	if _proxy:
		_proxy.position.y = 1.15 + sin(_time * 1.4) * 0.03

func _clear_children(n: Node) -> void:
	for c in n.get_children():
		c.queue_free()

func _rebuild() -> void:
	if not is_inside_tree():
		return
	for c in get_children():
		c.queue_free()
	_turntable = null
	_proxy = null
	_glb_root = null
	_build_env()
	var glb_path := "res://assets/characters/3d/%s.glb" % survivor_id
	if survivor_id != "" and ResourceLoader.exists(glb_path):
		var scene := load(glb_path) as PackedScene
		if scene:
			_glb_root = scene.instantiate()
			add_child(_glb_root)
			_play_idle(_glb_root)
			_build_podium_base(GameData.character(survivor_id))
			return
	_build_fallback(GameData.character(survivor_id))

func _play_idle(root: Node) -> void:
	var ap := root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap and ap.has_animation("Idle"):
		ap.play("Idle")
	elif ap and ap.get_animation_list().size() > 0:
		ap.play(ap.get_animation_list()[0])

func _build_env() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.14, 0.22, 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#D8EEF9")
	env.ambient_light_energy = 0.75
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 35, 0)
	sun.light_color = Color("#FFF6E0")
	sun.light_energy = 1.35
	sun.shadow_enabled = false
	add_child(sun)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-1.8, 1.6, 2.2)
	fill.light_color = Color("#8CC8FF")
	fill.light_energy = 0.55
	fill.omni_range = 8.0
	add_child(fill)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.45, 3.2)
	cam.look_at_from_position(cam.position, Vector3(0, 1.15, 0), Vector3.UP)
	cam.fov = 38.0
	cam.current = true
	add_child(cam)

func _build_podium_base(entry: Dictionary) -> void:
	var accent := Color(String(entry.get("color", "#2E8BD0")))
	var pod := CylinderMesh.new(); pod.top_radius = 0.72; pod.bottom_radius = 0.82; pod.height = 0.18; pod.radial_segments = 24
	var pm := StandardMaterial3D.new(); pm.albedo_color = Color("#5C3A1E"); pm.roughness = 0.7
	var pmi := MeshInstance3D.new(); pmi.mesh = pod; pmi.material_override = pm; pmi.position = Vector3(0, 0.09, 0)
	add_child(pmi)
	var ring := TorusMesh.new(); ring.inner_radius = 0.68; ring.outer_radius = 0.78; ring.rings = 24; ring.ring_segments = 12
	var rm := StandardMaterial3D.new(); rm.albedo_color = accent; rm.emission_enabled = true; rm.emission = accent; rm.emission_energy_multiplier = 0.45
	var rmi := MeshInstance3D.new(); rmi.mesh = ring; rmi.material_override = rm; rmi.position = Vector3(0, 0.19, 0)
	add_child(rmi)

func _build_fallback(entry: Dictionary) -> void:
	var accent := Color(String(entry.get("color", "#2E8BD0")))
	_build_podium_base(entry)
	_turntable = Node3D.new()
	add_child(_turntable)
	_proxy = Node3D.new()
	_proxy.position = Vector3(0, 1.15, 0)
	_turntable.add_child(_proxy)
	# portrait card in 3D (proxy presentation, not a rigged character)
	var quad := QuadMesh.new(); quad.size = Vector2(1.45, 1.75)
	var qm := StandardMaterial3D.new()
	qm.albedo_color = Color.WHITE
	qm.roughness = 0.55
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	var tex_path := String(entry.get("portrait", ""))
	if tex_path != "" and ResourceLoader.exists(tex_path):
		qm.albedo_texture = load(tex_path)
	qm.emission_enabled = true
	qm.emission = Color(0.12, 0.12, 0.12)
	var qmi := MeshInstance3D.new(); qmi.mesh = quad; qmi.material_override = qm
	_proxy.add_child(qmi)
	# frame
	var frame := BoxMesh.new(); frame.size = Vector3(1.55, 1.85, 0.06)
	var fm := StandardMaterial3D.new(); fm.albedo_color = accent; fm.roughness = 0.35; fm.metallic = 0.15
	var fmi := MeshInstance3D.new(); fmi.mesh = frame; fmi.material_override = fm; fmi.position = Vector3(0,0,-0.04)
	_proxy.add_child(fmi)
	# nameplate
	var label := Label3D.new()
	label.text = String(entry.get("name", survivor_id)).to_upper()
	label.font_size = 42
	label.modulate = Color("#FFF3D6")
	label.outline_size = 10
	label.outline_modulate = Color("#2A1808")
	label.position = Vector3(0, -1.05, 0.02)
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	_proxy.add_child(label)
	var role := Label3D.new()
	role.text = String(entry.get("role", ""))
	role.font_size = 22
	role.modulate = Color("#D8EEFF")
	role.outline_size = 6
	role.position = Vector3(0, -1.28, 0.02)
	role.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	_proxy.add_child(role)