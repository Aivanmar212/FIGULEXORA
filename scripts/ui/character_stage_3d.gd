extends Node3D
## 3D character presentation stage.
##
## The project ships eight rigged FBX survivors (62-bone humanoid rig, Z-up, ~18 mm
## tall, no animation clips, flat colour materials). This stage makes them presentable:
##   * detects the up axis and rotates the model into Y-up,
##   * auto-scales to a 1.72 m standing height with the feet on the podium,
##   * enables shadows and tunes the materials,
##   * drives a procedural idle (breathing, weight shift, head look, arm sway)
##     directly on the skeleton, because the assets contain no clips.
## If a rigged GLB/GLTF with an Idle clip is added later it is used unchanged.
##
## PHASE 3 animation controller: reusable procedural states (no clips exist).
## play_state("greeting" | "waving" | "pointing" | "celebrating" | "correct" |
## "incorrect" | "thinking" | "explaining" | "idle") overlays a smooth
## envelope on top of the idle base. One-shots return to idle automatically;
## state never changes gameplay. set_spin(false) keeps the character frontal
## for intro/mini-lesson use (turntable otherwise).

const TARGET_HEIGHT := 1.72

# ------------------------------------------------------------------
# Phase 3 + 6.2 procedural animation states (62-bone humanoid, no clips).
# ------------------------------------------------------------------
enum State { IDLE, GREETING, WAVING, POINTING, CELEBRATING, CORRECT, INCORRECT, THINKING, EXPLAINING, PRESENTING }
const STATE_NAMES := {
	"idle": State.IDLE,
	"greeting": State.GREETING,
	"waving": State.WAVING,
	"pointing": State.POINTING,
	"celebrating": State.CELEBRATING,
	"celebrate": State.CELEBRATING,
	"correct": State.CORRECT,
	"incorrect": State.INCORRECT,
	"thinking": State.THINKING,
	"explaining": State.EXPLAINING,
	"presenting": State.PRESENTING,
	"present": State.PRESENTING,
	"introduce": State.PRESENTING,
	"transition": State.IDLE,
}
const STATE_DURATIONS := {
	State.IDLE: 0.0,
	State.GREETING: 2.4,
	State.WAVING: 1.8,
	State.POINTING: 2.0,
	State.CELEBRATING: 2.6,
	State.CORRECT: 1.4,
	State.INCORRECT: 1.4,
	State.THINKING: 2.2,
	State.EXPLAINING: 2.4,
	State.PRESENTING: 2.8,
}

var survivor_id := ""
var _time := 0.0
var _turntable: Node3D
var _proxy: Node3D
var _model_pivot: Node3D
var _skeleton: Skeleton3D
var _base_rot: Dictionary = {}
var _rest: Dictionary = {}
var _bones: Dictionary = {}
var _ground: MeshInstance3D
var _podium: MeshInstance3D
var _podium_ring: MeshInstance3D
var _camera: Camera3D
var _key_light: DirectionalLight3D
var _fill_light: DirectionalLight3D
var _rim_light: DirectionalLight3D
var _spin := true
var _state: int = State.IDLE
var _state_t := 0.0
var _weight := 0.0
# Camera framing (portrait hero vs. standard square portrait).
var _cam_y := 1.18
var _cam_z := 3.15
var _cam_fov := 33.0
var _cam_target_y := 0.95
var _hero_framing := false
# Real-time shadow maps are the single most expensive part of this stage on
# entry-level Android GPUs. The soft contact disc under the feet keeps the
# grounding cue when the shadow map is disabled on mobile.
var _realtime_shadows := not OS.has_feature("mobile")

## Reusable entry point: play a procedural state by name (no clips needed).
func play_state(state_name: String) -> void:
	var key := state_name.to_lower().strip_edges()
	if not STATE_NAMES.has(key):
		return
	_state = int(STATE_NAMES[key])
	_state_t = 0.0
	_weight = 0.0

## Int state accessors (preserved for test/probe use).
func current_state() -> int:
	return _state

func set_spin(enabled: bool) -> void:
	_spin = enabled
	if _turntable != null:
		_turntable.rotation.y = 0.0 if not _spin else _turntable.rotation.y

## Portrait hero framing: slightly further, wider vertical field so the whole
## body, hat and podium fit inside a tall 9:16 presentation frame. No skeleton,
## material or animation state is altered.
func _apply_camera() -> void:
	if _camera != null:
		_camera.position = Vector3(0, _cam_y, _cam_z)
		_camera.look_at_from_position(_camera.position, Vector3(0, _cam_target_y, 0), Vector3.UP)
		_camera.fov = _cam_fov

func set_hero_framing(enabled: bool) -> void:
	_hero_framing = enabled
	if enabled:
		_cam_y = 1.25
		_cam_z = 3.10
		_cam_fov = 32.0
		_cam_target_y = 1.05
	else:
		_cam_y = 1.18
		_cam_z = 3.15
		_cam_fov = 33.0
		_cam_target_y = 0.95
	_apply_camera()
	# Hero staging: warmer key + brighter ambient/fill so the character reads
	# as the star against the bright intro backdrops.
	if _key_light != null:
		_key_light.light_energy = 1.32 if enabled else 1.15
	if _fill_light != null:
		_fill_light.light_energy = 0.55 if enabled else 0.45
	if _rim_light != null:
		_rim_light.light_energy = 0.85 if enabled else 0.0
	if enabled:
		for we in _find_all(self, "WorldEnvironment"):
			var world_env := we as WorldEnvironment
			if world_env != null and world_env.environment != null:
				world_env.environment.ambient_light_energy = 0.68
	else:
		for we in _find_all(self, "WorldEnvironment"):
			var world_env := we as WorldEnvironment
			if world_env != null and world_env.environment != null:
				world_env.environment.ambient_light_energy = 0.55
	# The intro supplies its own typography; hide the tiny 3D nameplate.
	for n in _find_all(self, "Label3D"):
		var lbl := n as Label3D
		if lbl != null:
			lbl.visible = not enabled

## Phase 7.1: closer cinematic framing for intro/welcome heroes (prominent focal
## character, reduced wasted space). Conservative fit for tall portrait viewports.
func set_intro_framing() -> void:
	set_hero_framing(true)
	_cam_y = 1.40
	_cam_z = 3.00
	_cam_fov = 30.0
	_cam_target_y = 1.20
	_apply_camera()

## Landscape cinematic intro: close upper-body/knees-up hero for the left pane
## of the split composition. Keeps the rig/animation intact; camera only.
func set_landscape_framing() -> void:
	set_hero_framing(true)
	_cam_y = 1.35
	_cam_z = 2.40
	_cam_fov = 29.0
	_cam_target_y = 1.18
	_apply_camera()

## World-map guide framing: full standing figure (hat to boots) so the same
## intro/welcome rig can stand on the illustrated map without the selection
## podium. Camera and visibility only; rig, materials and states untouched.
func set_map_framing() -> void:
	set_hero_framing(false)
	_cam_y = 1.06
	_cam_z = 3.30
	_cam_fov = 31.0
	_cam_target_y = 1.02
	_apply_camera()
	if _rim_light != null:
		_rim_light.light_energy = 0.30
	set_podium_visible(false)

## The selection/hero podium is presentation, not part of the model. The World
## Map hides it so the character stands on the island itself.
func set_podium_visible(visible_now: bool) -> void:
	if _podium != null:
		_podium.visible = visible_now
	if _podium_ring != null:
		_podium_ring.visible = visible_now

## Head-only close-up framing for app icon / loading screen identity.
## Frames from shoulders to top of hat with comfortable margins.
## Big head: face occupies ~60-70% of screen height.
func set_head_framing() -> void:
	set_hero_framing(true)
	_cam_y = 1.62
	_cam_z = 1.35
	_cam_fov = 26.0
	_cam_target_y = 1.60
	_apply_camera()

## Home screen character framing: larger chest-up composition with full face
## and hat visible. Keeps the rig/animation intact; camera only.
func set_home_framing() -> void:
	set_hero_framing(true)
	_cam_y = 1.50
	_cam_z = 2.00
	_cam_fov = 32.0
	_cam_target_y = 1.35
	_apply_camera()


## World-map guide framing (Phase 6.2 "hero host"): closer medium-full
## composition so face, hat, and upper-body gestures read clearly. The rig
## fills the viewport as an intentional game-host presentation — not a distant
## standing figure. Podium remains visible at the base; intro framing untouched.
func set_guide_framing() -> void:
	set_hero_framing(true)
	_cam_y = 1.02
	_cam_z = 2.38
	_cam_fov = 35.0
	_cam_target_y = 1.08
	if _camera != null:
		_camera.position = Vector3(0, _cam_y, _cam_z)
		_camera.look_at_from_position(_camera.position, Vector3(0, _cam_target_y, 0), Vector3.UP)
		_camera.fov = _cam_fov

func has_rig() -> bool:
	return _skeleton != null

func configure(id: String) -> void:
	survivor_id = id
	_rebuild()

func _ready() -> void:
	if survivor_id != "":
		_rebuild()

func _process(delta: float) -> void:
	_time += delta
	# Animation state bookkeeping (before _idle so offsets blend in-order).
	_update_state(delta)
	if _turntable and _spin:
		_turntable.rotation.y += delta * 0.28
	if _proxy:
		var bounce := 0.0
		if _state == State.CELEBRATING and _weight > 0.0:
			bounce = absf(sin(_time * 6.0)) * 0.05 * _weight
		_proxy.position.y = 0.0 + sin(_time * 1.5) * 0.012 + bounce
	_idle(delta)
	if _camera:
		_camera.position.y = _cam_y + sin(_time * 1.5) * 0.006

# ------------------------------------------------------------------ idle rig

func _update_state(delta: float) -> void:
	if _state == State.IDLE:
		_weight = 0.0
		_state_t = 0.0
		return
	_state_t += delta
	var dur := float(STATE_DURATIONS.get(_state, 1.6))
	var t01 := clampf(_state_t / maxf(0.01, dur), 0.0, 1.0)
	# Envelope: 0.22 s in, hold, 0.30 s out (smooth, never abrupt).
	var fade_in := clampf(t01 / 0.16, 0.0, 1.0)
	var fade_out := clampf((1.0 - t01) / 0.22, 0.0, 1.0)
	_weight = minf(fade_in, fade_out)
	if _state_t >= dur:
		_state = State.IDLE
		_state_t = 0.0
		_weight = 0.0

## Per-frame state offset applied on top of the idle offsets (euler deltas).
## Only verified, small-safe angles are used (arms ±1.2 rad max, head ±0.25).
func _state_offsets() -> Dictionary:
	var out: Dictionary = {}
	if _state == State.IDLE or _weight <= 0.001:
		return out
	var w := _weight
	var t := _time
	match _state:
		State.GREETING, State.WAVING:
			# Wave: right arm raises sideways, rhythmic hand wave (local Z).
			var wave := sin(t * 7.0) * 0.28
			out["UpperArm.R"] = out.get("UpperArm.R", Vector3.ZERO) + Vector3(0.0, 0.0, -1.05) * w
			out["LowerArm.R"] = out.get("LowerArm.R", Vector3.ZERO) + Vector3(0.0, 0.0, wave) * w
			out["Head"] = out.get("Head", Vector3.ZERO) + Vector3(0.06, 0.0, 0.0) * w
		State.POINTING:
			# Point forward: right arm extends ahead (local X flex).
			out["UpperArm.R"] = out.get("UpperArm.R", Vector3.ZERO) + Vector3(-1.35, 0.0, 0.0) * w
			out["LowerArm.R"] = out.get("LowerArm.R", Vector3.ZERO) + Vector3(-0.05, 0.0, 0.0) * w
			out["Chest"] = out.get("Chest", Vector3.ZERO) + Vector3(0.05, 0.0, 0.0) * w
			out["Head"] = out.get("Head", Vector3.ZERO) + Vector3(0.05, 0.0, 0.0) * w
		State.CELEBRATING:
			# Both arms up with a happy bounce (bounce handled in _process).
			out["UpperArm.L"] = out.get("UpperArm.L", Vector3.ZERO) + Vector3(0.0, 0.0, 1.25) * w
			out["UpperArm.R"] = out.get("UpperArm.R", Vector3.ZERO) + Vector3(0.0, 0.0, -1.25) * w
			out["LowerArm.R"] = out.get("LowerArm.R", Vector3.ZERO) + Vector3(-0.30, 0.0, 0.0) * w
			out["LowerArm.L"] = out.get("LowerArm.L", Vector3.ZERO) + Vector3(-0.30, 0.0, 0.0) * w
			out["Head"] = out.get("Head", Vector3.ZERO) + Vector3(-0.08, 0.0, 0.0) * w
		State.CORRECT:
			# Small confirming nod + both arms half-raise.
			out["UpperArm.L"] = out.get("UpperArm.L", Vector3.ZERO) + Vector3(0.0, 0.0, 0.45) * w
			out["UpperArm.R"] = out.get("UpperArm.R", Vector3.ZERO) + Vector3(0.0, 0.0, -0.45) * w
			out["Head"] = out.get("Head", Vector3.ZERO) + Vector3(sin(t * 5.0) * 0.07, 0.0, 0.0) * w
		State.INCORRECT:
			# Gentle correction: head shakes slowly once, arms drop slightly.
			out["Head"] = out.get("Head", Vector3.ZERO) + Vector3(0.0, sin(t * 4.0) * 0.16 * w, 0.0)
			out["UpperArm.L"] = out.get("UpperArm.L", Vector3.ZERO) + Vector3(0.08, 0.0, 0.0) * w
			out["UpperArm.R"] = out.get("UpperArm.R", Vector3.ZERO) + Vector3(0.08, 0.0, 0.0) * w
		State.THINKING:
			# Teaching-think: right hand rises, head tilts.
			out["UpperArm.R"] = out.get("UpperArm.R", Vector3.ZERO) + Vector3(-0.55, 0.0, -0.45) * w
			out["LowerArm.R"] = out.get("LowerArm.R", Vector3.ZERO) + Vector3(-0.75, 0.0, 0.0) * w
			out["Head"] = out.get("Head", Vector3.ZERO) + Vector3(-0.06, 0.0, sin(t * 1.2) * 0.04) * w
		State.EXPLAINING:
			# Alternate open-hand emphasis (left then right).
			var side := sin(t * 1.6)
			out["UpperArm.L"] = out.get("UpperArm.L", Vector3.ZERO) + Vector3(maxf(0.0, side) * -0.45, 0.0, maxf(0.0, side) * 0.55) * w
			out["UpperArm.R"] = out.get("UpperArm.R", Vector3.ZERO) + Vector3(maxf(0.0, -side) * -0.45, 0.0, -maxf(0.0, -side) * 0.55) * w
			out["Head"] = out.get("Head", Vector3.ZERO) + Vector3(0.04, sin(t * 0.8) * 0.04, 0.0) * w
		State.PRESENTING:
			# Phase 6.2 game-host presenting: open left arm toward the adventure map
			# (screen-right of the guide), slight body turn, then return attention
			# to the player. Conservative bone offsets (additive to idle/rest).
			var t01 := clampf(_state_t / 2.8, 0.0, 1.0)
			# Look toward map in the middle, return to player near end.
			var look_map := sin(clampf(t01, 0.0, 0.82) * PI)  # 0->1->0 over most of the gesture
			var return_player := clampf((t01 - 0.62) / 0.28, 0.0, 1.0)
			var yaw := 0.10 * look_map * (1.0 - 0.55 * return_player)
			out["Hips"] = out.get("Hips", Vector3.ZERO) + Vector3(0.0, yaw, 0.0) * w
			out["Abdomen"] = out.get("Abdomen", Vector3.ZERO) + Vector3(0.0, yaw * 0.75, 0.0) * w
			out["Torso"] = out.get("Torso", Vector3.ZERO) + Vector3(0.02, yaw * 0.55, 0.0) * w
			out["Chest"] = out.get("Chest", Vector3.ZERO) + Vector3(0.015, yaw * 0.35, 0.0) * w
			# Open-arm present (left arm = screen-right side, toward map).
			out["UpperArm.L"] = out.get("UpperArm.L", Vector3.ZERO) + Vector3(-0.55, 0.12, 0.78) * w
			out["LowerArm.L"] = out.get("LowerArm.L", Vector3.ZERO) + Vector3(-0.18, 0.0, 0.10) * w
			# Head: glance at map, come back to player.
			var head_yaw := 0.18 * look_map * (1.0 - 0.75 * return_player)
			out["Neck"] = out.get("Neck", Vector3.ZERO) + Vector3(0.0, head_yaw * 0.55, 0.0) * w
			out["Head"] = out.get("Head", Vector3.ZERO) + Vector3(0.03, head_yaw, 0.0) * w
	return out

func _idle(_delta: float) -> void:
	if _skeleton == null:
		return
	var t := _time
	# State offsets (presenting turn, etc.) compose with the idle base.
	var soff := _state_offsets()
	# Breathing: chest opens slightly, shoulders lift.
	_pose("Chest", Vector3(-0.035 + sin(t * 1.5) * 0.028, 0.0, 0.0) + soff.get("Chest", Vector3.ZERO))
	_pose("Torso", Vector3(sin(t * 1.5 + 0.4) * 0.012, sin(t * 0.45) * 0.03, 0.0) + soff.get("Torso", Vector3.ZERO))
	# Weight shift through hips.
	_pose("Hips", Vector3(0.0, sin(t * 0.55) * 0.035, sin(t * 0.55) * 0.02) + soff.get("Hips", Vector3.ZERO))
	_pose("Abdomen", Vector3(0.0, sin(t * 0.55 + 0.2) * 0.022, sin(t * 0.55) * 0.02) + soff.get("Abdomen", Vector3.ZERO))
	# Head: slow look-around, offset from body for life.
	_pose("Neck", Vector3(0.0, sin(t * 0.33) * 0.09, sin(t * 0.27) * 0.02) + soff.get("Neck", Vector3.ZERO))
	_pose("Head", Vector3(sin(t * 0.5) * 0.02, sin(t * 0.33) * 0.12, 0.0) + soff.get("Head", Vector3.ZERO))
	# Arms hang and sway with a slight elbow bend.
	var arm := sin(t * 1.5 + 0.6) * 0.035
	_pose("UpperArm.L", Vector3(arm, 0.0, 0.03 + sin(t * 0.5) * 0.02) + soff.get("UpperArm.L", Vector3.ZERO))
	_pose("UpperArm.R", Vector3(-arm, 0.0, -0.03 - sin(t * 0.5) * 0.02) + soff.get("UpperArm.R", Vector3.ZERO))
	_pose("LowerArm.L", Vector3(-0.12 + arm * 0.6, 0.0, 0.0) + soff.get("LowerArm.L", Vector3.ZERO))
	_pose("LowerArm.R", Vector3(-0.12 - arm * 0.6, 0.0, 0.0) + soff.get("LowerArm.R", Vector3.ZERO))

func _pose(bone_name: String, offset: Vector3) -> void:
	if not _bones.has(bone_name):
		return
	var idx: int = _bones[bone_name]
	if not _base_rot.has(idx):
		_base_rot[idx] = _skeleton.get_bone_pose_rotation(idx)
	var base: Quaternion = _base_rot[idx]
	var rest: Quaternion = _rest.get(bone_name, Quaternion.IDENTITY)
	_skeleton.set_bone_pose_rotation(idx, base * rest * Quaternion.from_euler(offset))

func _index_bones() -> void:
	_bones.clear()
	_base_rot.clear()
	_rest.clear()
	if _skeleton == null:
		return
	for i in range(_skeleton.get_bone_count()):
		_bones[_skeleton.get_bone_name(i)] = i
	# The assets are authored in a T-pose. Relax the arms to the sides so the
	# character reads as standing rather than as a bind-pose mannequin. The bones
	# are not consistently oriented, so convert a world-Z swing into each bone's
	# local space using its rest basis instead of assuming a local axis.
	_rest["UpperArm.L"] = _world_swing("UpperArm.L", Vector3.UP, 1.15)
	_rest["UpperArm.R"] = _world_swing("UpperArm.R", Vector3.UP, -1.15)
	_rest["LowerArm.L"] = _world_swing("LowerArm.L", Vector3.UP, 0.14)
	_rest["LowerArm.R"] = _world_swing("LowerArm.R", Vector3.UP, -0.14)

func _world_swing(bone_name: String, world_axis: Vector3, angle: float) -> Quaternion:
	if not _bones.has(bone_name):
		return Quaternion.IDENTITY
	var basis := _skeleton.get_bone_global_rest(int(_bones[bone_name])).basis
	var axis := (basis.inverse() * world_axis).normalized()
	return Quaternion(axis, angle)

# ------------------------------------------------------------------ build

func _rebuild() -> void:
	if not is_inside_tree():
		return
	for c in get_children():
		c.queue_free()
	_turntable = null
	_proxy = null
	_model_pivot = null
	_skeleton = null
	_bones.clear()
	_base_rot.clear()
	_build_env()
	if survivor_id != "":
		for path in [
			"res://assets/characters/3d/%s.glb" % survivor_id,
			"res://assets/characters/3d/%s.gltf" % survivor_id,
			"res://assets/characters/3d/%s.fbx" % survivor_id,
			"res://assets/characters/3d/%s.tscn" % survivor_id,
		]:
			if ResourceLoader.exists(path):
				var res := load(path)
				if res is PackedScene:
					_place_model((res as PackedScene).instantiate())
					return
	_build_fallback(GameData.character(survivor_id))

func _build_env() -> void:
	# Read the desired staging NOW so the environment is built correctly no
	# matter when set_hero_framing() was called (it may run before this node
	# enters the tree, i.e. before lights exist).
	var hot := _hero_framing
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#DCEFFB")
	env.ambient_light_energy = 0.68 if hot else 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	we.environment = env
	add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-28, 24, 0)
	key.light_color = Color("#FFF3DC")
	key.light_energy = 1.32 if hot else 1.15
	key.shadow_enabled = _realtime_shadows
	key.shadow_blur = 1.4
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	key.directional_shadow_max_distance = 6.0
	add_child(key)
	_key_light = key

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-12, -140, 0)
	fill.light_color = Color("#9FD2FF")
	fill.light_energy = 0.55 if hot else 0.45
	add_child(fill)
	_fill_light = fill

	# Warm rim from behind-top so the silhouette pops off dark backgrounds
	# (only for hero staging; no shadows — cheap and soft).
	var rim := DirectionalLight3D.new()
	rim.name = "HeroRimLight"
	rim.rotation_degrees = Vector3(-38, 158, 0)
	rim.light_color = Color("#FFE9B8")
	rim.light_energy = 0.85 if hot else 0.0
	rim.shadow_enabled = false
	add_child(rim)
	_rim_light = rim

	var cam := Camera3D.new()
	cam.position = Vector3(0, _cam_y, _cam_z)
	cam.look_at_from_position(cam.position, Vector3(0, _cam_target_y, 0), Vector3.UP)
	cam.fov = _cam_fov
	cam.current = true
	add_child(cam)
	_camera = cam

func _place_model(root: Node) -> void:
	# Soft contact shadow under the feet (cheap, no shadow-map dependency).
	var disc := CylinderMesh.new()
	disc.top_radius = 0.46
	disc.bottom_radius = 0.52
	disc.height = 0.02
	disc.radial_segments = 24
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.03, 0.09, 0.16, 0.30)
	dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var dmi := MeshInstance3D.new()
	dmi.mesh = disc
	dmi.material_override = dm
	dmi.position = Vector3(0, 0.011, 0)
	add_child(dmi)

	_turntable = Node3D.new()
	add_child(_turntable)
	_model_pivot = Node3D.new()
	_turntable.add_child(_model_pivot)
	_model_pivot.add_child(root)

	# Detect the authored up axis: this FBX set is Z-up.
	var raw := _model_aabb()
	var is_z_up := raw.size.z > raw.size.y * 1.2
	if is_z_up:
		_model_pivot.rotation_degrees = Vector3(-90, 0, 0)
	# Recompute after the rotation so scaling and grounding use world axes.
	var box := _model_aabb()
	var height := maxf(0.0001, box.size.y)
	var s := TARGET_HEIGHT / height
	_model_pivot.scale = Vector3.ONE * s
	# Ground the feet and centre the model on the podium.
	_model_pivot.position = Vector3(-box.get_center().x * s, -box.position.y * s, -box.get_center().z * s)

	_skeleton = _find_first(root, "Skeleton3D") as Skeleton3D
	_index_bones()
	_tune_meshes(root)
	_play_idle(root)
	_build_podium_base(GameData.character(survivor_id))
	_proxy = _model_pivot

func _model_aabb() -> AABB:
	var box := AABB()
	var first := true
	for mi in _find_all(_model_pivot, "MeshInstance3D"):
		var m := mi as MeshInstance3D
		if m.mesh == null or not m.is_visible_in_tree():
			continue
		var local := _relative_transform(m)
		var b: AABB = local * m.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box

func _relative_transform(node: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n := node
	while n != null and n != _model_pivot:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t

func _tune_meshes(root: Node) -> void:
	for mi in _find_all(root, "MeshInstance3D"):
		var m := mi as MeshInstance3D
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _realtime_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if m.mesh == null:
			continue
		for si in range(m.mesh.get_surface_count()):
			var mat := m.mesh.surface_get_material(si) as BaseMaterial3D
			if mat == null:
				continue
			var tuned := mat.duplicate() as BaseMaterial3D
			tuned.roughness = 0.72
			tuned.metallic_specular = 0.28
			tuned.rim_enabled = true
			tuned.rim = 0.35
			tuned.rim_tint = 0.6
			m.mesh.surface_set_material(si, tuned)

func _play_idle(root: Node) -> void:
	var ap := _find_first(root, "AnimationPlayer") as AnimationPlayer
	if ap == null:
		return
	for n in ["Idle", "idle", "IDLE", "Idle_A", "Standing Idle"]:
		if ap.has_animation(n):
			ap.play(n)
			return
	for an in ap.get_animation_list():
		if String(an).to_lower().find("idle") != -1:
			ap.play(an)
			return
	if ap.get_animation_list().size() > 0:
		ap.play(ap.get_animation_list()[0])

func _build_podium_base(entry: Dictionary) -> void:
	var accent := Color(String(entry.get("color", "#2E8BD0")))
	var pod := CylinderMesh.new()
	pod.top_radius = 0.55
	pod.bottom_radius = 0.62
	pod.height = 0.10
	pod.radial_segments = 32
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color("#F4F7FC")
	pm.roughness = 0.45
	var pmi := MeshInstance3D.new()
	pmi.mesh = pod
	pmi.material_override = pm
	pmi.position = Vector3(0, 0.05, 0)
	pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pmi.name = "PodiumBase"
	add_child(pmi)
	_podium = pmi

	var ring := TorusMesh.new()
	ring.inner_radius = 0.56
	ring.outer_radius = 0.60
	ring.rings = 32
	ring.ring_segments = 10
	var rm := StandardMaterial3D.new()
	rm.albedo_color = accent
	rm.emission_enabled = true
	rm.emission = accent
	rm.emission_energy_multiplier = 0.35
	var rmi := MeshInstance3D.new()
	rmi.mesh = ring
	rmi.material_override = rm
	rmi.position = Vector3(0, 0.105, 0)
	rmi.name = "PodiumRing"
	add_child(rmi)
	_podium_ring = rmi

# ------------------------------------------------------------------ fallback

func _build_fallback(entry: Dictionary) -> void:
	var accent := Color(String(entry.get("color", "#2E8BD0")))
	_build_podium_base(entry)
	_turntable = Node3D.new()
	add_child(_turntable)
	_proxy = Node3D.new()
	_proxy.position = Vector3(0, 1.0, 0)
	_turntable.add_child(_proxy)
	var quad := QuadMesh.new()
	quad.size = Vector2(1.15, 1.4)
	var qm := StandardMaterial3D.new()
	qm.albedo_color = Color.WHITE
	qm.roughness = 0.55
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	var tex_path := String(entry.get("portrait", ""))
	if tex_path != "" and ResourceLoader.exists(tex_path):
		qm.albedo_texture = load(tex_path)
	var qmi := MeshInstance3D.new()
	qmi.mesh = quad
	qmi.material_override = qm
	_proxy.add_child(qmi)
	var label := Label3D.new()
	label.text = String(entry.get("name", survivor_id)).to_upper()
	label.font_size = 42
	label.modulate = Color("#FFF3D6")
	label.outline_size = 10
	label.outline_modulate = Color("#2A1808")
	label.position = Vector3(0, -0.95, 0.02)
	_proxy.add_child(label)
	var role := Label3D.new()
	role.text = String(entry.get("role", ""))
	role.font_size = 22
	role.modulate = Color("#D8EEFF")
	role.outline_size = 6
	role.position = Vector3(0, -1.15, 0.02)
	_proxy.add_child(role)
	# Turn the turntable so the camera sees the portrait.
	_turntable.rotation.y = PI

# ------------------------------------------------------------------ utils

func _find_first(node: Node, cls: String) -> Node:
	if node.get_class() == cls:
		return node
	for c in node.get_children():
		var hit := _find_first(c, cls)
		if hit:
			return hit
	return null

func _find_all(node: Node, cls: String) -> Array:
	var out: Array = []
	if node.get_class() == cls:
		out.append(node)
	for c in node.get_children():
		out.append_array(_find_all(c, cls))
	return out
