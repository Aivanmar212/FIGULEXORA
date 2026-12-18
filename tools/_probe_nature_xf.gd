extends Node
## Phase 5.0.2 probe (read-only): for every nature FBX, print the declared node
## transform chain, the mesh-local AABB and raw vertex bounds so orientation and
## authored size can be established from data instead of assumed.

func _ready():
	var files: Array[String] = []
	_collect("res://assets/environments/nature", files)
	files.sort()
	for p in files:
		if not p.to_lower().ends_with(".fbx"):
			continue
		var res := load(p)
		if res == null:
			print("LOAD_FAIL: ", p)
			continue
		var inst: Node = (res as PackedScene).instantiate()
		print("=== FILE: ", p.get_file())
		_dump_tree(inst, 1)
		var mi := _first_mesh(inst)
		if mi == null or mi.mesh == null:
			print("   NO_MESH")
			inst.free()
			continue
		# Accumulated transform from the scene root down to the mesh instance.
		var acc := Transform3D.IDENTITY
		var chain: Array[Node] = []
		var n: Node = mi
		while n != null and n != inst:
			chain.append(n)
			n = n.get_parent()
		for i in range(chain.size() - 1, -1, -1):
			var cn := chain[i]
			if cn is Node3D:
				acc = acc * (cn as Node3D).transform
		var e := acc.basis.get_euler()
		print("   ACC origin=", acc.origin, " scale=", acc.basis.get_scale(),
			" euler_deg=", Vector3(rad_to_deg(e.x), rad_to_deg(e.y), rad_to_deg(e.z)))
		var aabb := mi.mesh.get_aabb()
		print("   AABB pos=", aabb.position, " size=", aabb.size)
		var vmin := Vector3(INF, INF, INF)
		var vmax := Vector3(-INF, -INF, -INF)
		var vcount := 0
		for s in range(mi.mesh.get_surface_count()):
			var arr = mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			vcount += verts.size()
			for v in verts:
				vmin = vmin.min(v)
				vmax = vmax.max(v)
		print("   VERT n=", vcount, " min=", vmin, " max=", vmax, " size=", (vmax - vmin))
		print("   surfaces=", mi.mesh.get_surface_count())
		inst.free()
	print("PROBE_NATURE_XF_DONE")
	get_tree().quit(0)

func _first_mesh(inst: Node) -> MeshInstance3D:
	if inst is MeshInstance3D:
		return inst as MeshInstance3D
	var mis := inst.find_children("*", "MeshInstance3D", true, false)
	if mis.size() > 0:
		return mis[0] as MeshInstance3D
	return null

func _dump_tree(n: Node, depth: int) -> void:
	var pad := "  ".repeat(depth)
	var extra := ""
	if n is Node3D:
		var t := (n as Node3D).transform
		extra = " xf origin=" + str(t.origin) + " scale=" + str(t.basis.get_scale())
	print(pad, n.name, " <", n.get_class(), ">", extra)
	for c in n.get_children():
		_dump_tree(c, depth + 1)

func _collect(dir_path: String, out: Array[String]) -> void:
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
			_collect(full, out)
		else:
			var nl := n.to_lower()
			if nl.ends_with(".fbx") or nl.ends_with(".glb") or nl.ends_with(".gltf"):
				out.append(full)
		n = da.get_next()
	da.list_dir_end()
