extends SceneTree
## One-off rasterize of the crash-site backdrop for review.
## godot --headless --path . -s res://tools/svg_preview_crash.gd

func _init() -> void:
	var text := FileAccess.get_file_as_string("res://assets/art/backgrounds/bg_story_storm.svg")
	var img := Image.new()
	var err := img.load_svg_from_string(text, 1.0)
	if err != OK:
		push_error("load failed %d" % err)
	else:
		img.save_png("res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/story_storm_preview.png")
		print("wrote story_storm_preview.png", img.get_size())
	quit()
