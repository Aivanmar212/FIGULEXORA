extends SceneTree
## One-off: rasterize the original adventurer SVGs to PNG (overwrites rig/illustrated PNGs).
## Run: Godot --headless --path . -s res://tools/svg_to_png.gd

func _init() -> void:
	var names := ["adrian", "aivan", "dimple", "flor", "kai", "kate", "marie", "ruby"]
	var suffixes := {"": "_full", "_blink": "_blink"}
	for n in names:
		for suffix in suffixes:
			var path := "res://assets/art/characters/adventurers/%s%s.svg" % [n, suffix]
			var text := FileAccess.get_file_as_string(path)
			if text.is_empty():
				push_error("missing " + path)
				continue
			var img := Image.new()
			var err := img.load_svg_from_string(text, 2.0)
			if err != OK:
				push_error("svg load failed %s (%d)" % [path, err])
				continue
			var out := "res://assets/art/characters/rig/illustrated/%s%s.png" % [n, suffixes[suffix]]
			img.save_png(out)
			print("wrote %s (%dx%d)" % [out, img.get_width(), img.get_height()])
	quit()
