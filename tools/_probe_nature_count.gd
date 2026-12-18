extends Node
## Phase 5.0.2 measurement probe (read-only). Loads the real world map, then reports
## for every MultiMeshInstance3D: instance count, world-space bounds, grounding error
## against the terrain heightfield, and clearance from mission landmarks.

const LANDMARKS := [Vector3(-7.4, 0, -3.2), Vector3(-3.8, 0, 1.1), Vector3(2.0, 0, 2.8),
	Vector3(5.2, 0, 5.8), Vector3(6.8, 0, -4.0), Vector3(9.6, 0, 5.9)]

func _ready():
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService.set_intro_lesson_page(0)
	Flow.clear_crash_intro()
	Flow.figure = "simile"
	Flow.set_session(1)
	_bootstrap.call_deferred()

func _bootstrap():
	var anchor := Node.new()
	anchor.name = "ProbeNatureCount"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	await _run()

func _wait(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _run():
	get_tree().change_scene_to_file("res://scenes/world_map/world_map.tscn")
	await _wait(120)
	var map = get_tree().current_scene.get("_map3d")
	if map == null:
		print("NO_MAP")
		get_tree().quit(1)
		return
	print("=== MULTIMESH INVENTORY map_global=", (map as Node3D).global_transform)
	var total := 0
	var tree_count := 0
	for c in map.get_children():
		if not (c is MultiMeshInstance3D):
			continue
		var mmi := c as MultiMeshInstance3D
		if mmi.multimesh == null:
			continue
		var mm := mmi.multimesh
		var mesh_aabb := mm.mesh.get_aabb()
		var lo := Vector3(INF, INF, INF)
		var hi := Vector3(-INF, -INF, -INF)
		var max_ground_err := 0.0
		var max_landmark_pen := 0.0
		var min_clearance := INF
		var sample_xf := Transform3D.IDENTITY
		for i in range(mm.instance_count):
			var xf := mm.get_instance_transform(i)
			var w := mmi.global_transform * xf
			for k in range(8):
				var corner := mesh_aabb.position + Vector3(
					mesh_aabb.size.x * float(k & 1),
					mesh_aabb.size.y * float((k >> 1) & 1),
					mesh_aabb.size.z * float((k >> 2) & 1))
				var p := w * corner
				lo = lo.min(p)
				hi = hi.max(p)
			# Grounding: compare the lowest built vertex against terrain height at the trunk.
			var g := float(map.call("_height_at", xf.origin.x, xf.origin.z))
			var lowest := INF
			for k2 in range(8):
				var c2 := mesh_aabb.position + Vector3(
					mesh_aabb.size.x * float(k2 & 1),
					mesh_aabb.size.y * float((k2 >> 1) & 1),
					mesh_aabb.size.z * float((k2 >> 2) & 1))
				lowest = minf(lowest, (xf * c2).y)
			max_ground_err = maxf(max_ground_err, absf(lowest - g))
			for lp in LANDMARKS:
				var d := Vector2(xf.origin.x - lp.x, xf.origin.z - lp.z).length()
				min_clearance = minf(min_clearance, d)
				if d < 2.6:
					max_landmark_pen = maxf(max_landmark_pen, 2.6 - d)
		var world_size := hi - lo
		print("  debug fmt=", mm.transform_format, " node_xf=", mmi.transform, " node_global=", mmi.global_transform)
		if mm.instance_count > 0:
			print("  debug inst0=", mm.get_instance_transform(0))
		print(mmi.name, " | instances=", mm.instance_count,
			" | mesh_aabb=", mesh_aabb.size,
			" | world_size=", world_size,
			" | y_range=", lo.y, "..", hi.y,
			" | ground_err_max=", snappedf(max_ground_err, 0.001),
			" | min_landmark_dist=", snappedf(min_clearance, 0.01),
			" | landmark_penetration=", snappedf(max_landmark_pen, 0.01))
		total += mm.instance_count
		tree_count += 1
	print("=== TOTALS multimsh_nodes=", tree_count, " total_instances=", total)
	print("PROBE_NATURE_COUNT_DONE")
	get_tree().quit(0)
