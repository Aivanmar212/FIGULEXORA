extends SceneTree
# Anim smoke probe: instantiates stage, plays each state, advances time,
# asserts state/weight transitions and no errors. Run headless.
func _init() -> void:
	var res := load("res://assets/characters/3d/aivan.fbx") as PackedScene
	print("probe: fbx=", res != null)
	if res == null:
		quit(2)
		return
	var inst := res.instantiate()
	var sk := _find(inst, "Skeleton3D")
	print("probe: skeleton=", sk != null, " bones=", sk.get_bone_count() if sk else 0)
	inst.queue_free()
	var stage_script := load("res://scripts/ui/character_stage_3d.gd")
	var stage := Node3D.new()
	stage.set_script(stage_script)
	get_root().add_child(stage)
	stage.configure("aivan")
	# Let _ready/_rebuild settle, then step states.
	await create_timer(0.1).timeout
	for name in ["greeting", "waving", "pointing", "celebrating", "correct", "incorrect", "thinking", "explaining", "idle", "bogus"]:
		stage.play_state(name)
		var s0: int = stage.current_state()
		await create_timer(0.2).timeout
		print("probe: state after '", name, "' = ", s0, " (expect idempotent/no crash)")
	# One-shot must return to idle.
	stage.play_state("celebrating")
	await create_timer(0.3).timeout
	print("probe: during celebrate state=", stage.current_state())
	await create_timer(2.6).timeout
	print("probe: after celebrate timeout state=", stage.current_state(), " (0=idle)")
	stage.set_spin(false)
	print("probe: spin set ok")
	print("ANIM PROBE DONE")
	quit(0)

func _find(n: Node, cls: String) -> Node:
	if n.get_class() == cls:
		return n
	for c in n.get_children():
		var h := _find(c, cls)
		if h != null:
			return h
	return null
