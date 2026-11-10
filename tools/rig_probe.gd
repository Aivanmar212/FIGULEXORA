extends SceneTree
# Rig probe: loads each survivor FBX, dumps Skeleton3D bone names/count,
# AnimationPlayer presence + animation list. Run:
# godot --headless --path D:\FIGURIXORA --script tools/rig_probe.gd
func _init() -> void:
	var ids := ["aivan", "adrian", "ruby", "kai", "dimple", "flor", "kate", "marie"]
	for id in ids:
		var path := "res://assets/characters/3d/%s.fbx" % id
		print("=== ", id, " ", path, " exists=", ResourceLoader.exists(path))
		if not ResourceLoader.exists(path):
			continue
		var res := load(path)
		print("  res class=", res.get_class() if res else "null")
		if res is PackedScene:
			var inst := (res as PackedScene).instantiate()
			print("  root=", inst.get_class(), " name=", inst.name)
			_walk(inst, 0)
			var sk := _find(inst, "Skeleton3D")
			if sk:
				print("  Skeleton3D bones=", sk.get_bone_count())
				var names: Array[String] = []
				for i in range(sk.get_bone_count()):
					names.append(sk.get_bone_name(i))
				print("  names=", ",".join(names))
			else:
				print("  NO Skeleton3D")
			var ap := _find(inst, "AnimationPlayer")
			if ap:
				print("  AnimationPlayer anims=", ",".join(ap.get_animation_list()))
			else:
				print("  NO AnimationPlayer")
			print("  children=", inst.get_child_count())
			inst.queue_free()
	print("PROBE DONE")
	quit(0)

func _find(n: Node, cls: String) -> Node:
	if n.get_class() == cls:
		return n
	for c in n.get_children():
		var h := _find(c, cls)
		if h != null:
			return h
	return null

func _walk(n: Node, depth: int) -> void:
	if depth > 4:
		return
	for c in n.get_children():
		print("  ", " ".repeat(depth + 1), c.get_class(), " ", c.name)
		_walk(c, depth + 1)
