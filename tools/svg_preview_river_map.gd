extends SceneTree
## One-off rasterize of the metaphor-map backdrop for review.
## Run: godot --headless --path . -s res://tools/svg_preview_river_map.gd

func _init() -> void:
	var text := FileAccess.get_file_as_string("res://assets/art/backgrounds/bg_map_metaphor_storybook.svg")
	var img := Image.new()
	var err := img.load_svg_from_string(text, 1.0)
	if err != OK:
		push_error("load failed %d" % err)
	else:
		img.save_png("res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/river_map_preview.png")
		print("wrote river_map_preview.png", img.get_size())
	quit()
