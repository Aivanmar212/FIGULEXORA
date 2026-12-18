extends Node
## Dev-only: capture the redesigned main menu for visual review.

func _ready() -> void:
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "ShotAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor

	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	get_tree().change_scene_to_file("res://scenes/home/home.tscn")
	await get_tree().create_timer(2.0).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var out := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/home_redesign.png"
	img.save_png(out)
	print("wrote ", out, " ", img.get_width(), "x", img.get_height())
	get_tree().quit()
