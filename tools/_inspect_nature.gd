extends Node
func _ready():
    var files: Array[String] = []
    _collect("res://assets/environments/nature", files)
    for p in files:
        if not p.to_lower().ends_with(".fbx"): continue
        var res := load(p)
        if res == null:
            print("LOAD_FAIL: ", p); continue
        var inst: Node = (res as PackedScene).instantiate()
        # find first MeshInstance3D recursively
        var mis := inst.find_children("*", "MeshInstance3D", true, false)
        var mi: MeshInstance3D = null
        if inst is MeshInstance3D:
            mi = inst as MeshInstance3D
        elif mis.size() > 0:
            mi = mis[0] as MeshInstance3D
        if mi and mi.mesh:
            var mesh_aabb := mi.mesh.get_aabb()
            var node_scale := mi.scale
            var node_transform := mi.transform
            # compute effective size = mesh_aabb.size * node_scale (approx)
            var eff := mesh_aabb.size * node_scale
            var mat := mi.material_override if mi.material_override else mi.get_active_material(0)
            var matinfo := "none"
            if mat is StandardMaterial3D:
                matinfo = "StdMat albedo=" + str((mat as StandardMaterial3D).albedo_color) + " vc=" + str((mat as StandardMaterial3D).vertex_color_use_as_albedo) + " rough=" + str((mat as StandardMaterial3D).roughness)
            print("FILE: ", p.get_file())
            print("   mesh_class=", mi.mesh.get_class(), " mesh_aabb=", mesh_aabb.size, " node_scale=", node_scale, " eff_size=", eff)
            print("   node_transform_origin=", node_transform.origin, " basis_scale=", node_transform.basis.get_scale())
            print("   mat=", matinfo, " surfaces=", mi.mesh.get_surface_count())
            # print all child MeshInstance count
            print("   total_meshinstances_in_scene=", inst.find_children("*", "MeshInstance3D", true, false).size())
        else:
            print("NO_MESH: ", p)
        inst.free()
    print("INSPECT_DONE")
    get_tree().quit(0)

func _collect(dir_path: String, out: Array[String]) -> void:
    if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(dir_path)):
        return
    var da := DirAccess.open(dir_path)
    if da == null: return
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