extends Node
## Debug probe: instantiate the illustrated host in isolation.

func _ready() -> void:
	var host := load("res://scripts/characters/illustrated_host.gd").new() as Control
	if host == null:
		print("host failed to load")
		get_tree().quit(1)
		return
	print("host class: ", host.get_class())
	add_child(host)
	host.name = "DebugHost"
	host.set_character("aivan")
	host.custom_minimum_size = Vector2(384, 512)
	host.position = Vector2(200, 20)
	# inspect after a frame
	await get_tree().process_frame
	print("host size: ", host.size)
	var body = host.get_node_or_null("Body")
	if body:
		print("body size: ", body.size, " texture: ", body.texture)
		print("body rect: ", body.get_rect())
	else:
		print("NO body child")
	var blink = host.get_node_or_null("Body/Blink")
	if blink:
		print("blink: ", blink.size if blink else "null")
	get_tree().quit(0)
