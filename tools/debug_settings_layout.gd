class_name DebugSettingsLayout
extends SceneTree

func _init() -> void:
	print("DEBUG: starting")
	var scene: PackedScene = load("res://scenes/settings/settings.tscn")
	var inst = scene.instantiate()
	root.add_child(inst)
	await create_timer(0.5).timeout
	_dump(inst)
	quit()

func _dump(inst: Control) -> void:
	var scroll: ScrollContainer = null
	for n in inst.get_children(true):
		if n is ScrollContainer:
			scroll = n
			break
	if scroll == null:
		for n in inst.find_children("*", "ScrollContainer", true, false):
			scroll = n as ScrollContainer
			break
	if scroll == null:
		print("DEBUG: no ScrollContainer found")
		return
	print("DEBUG scroll global_rect=", scroll.get_global_rect(), " scroll_vertical=", scroll.scroll_vertical, " size=", scroll.size)
	var list: VBoxContainer = scroll.get_child(0) as VBoxContainer
	if list:
		print("DEBUG list global_rect=", list.get_global_rect(), " size=", list.size, " child_count=", list.get_child_count())
		for i in range(mini(6, list.get_child_count())):
			var c: Control = list.get_child(i)
			print("DEBUG child[", i, "] name=", c.name, " rect=", c.get_global_rect())
			if c.get_child_count() > 0:
				var v: Control = c.get_child(0)
				print("DEBUG   grandchild rect=", v.get_global_rect())
