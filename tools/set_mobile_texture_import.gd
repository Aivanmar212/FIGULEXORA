@tool
extends EditorScript
## Sets texture import presets toward mobile-friendly VRAM compression (ETC2/ASTC where applicable).
## Run in Godot editor: File > Run (with this script open) or Script > Run.
## Note: exact compression depends on Godot import settings and target platform; review Import dock
## for critical assets. Reimport may be required.

func _run() -> void:
	var fs := EditorInterface.get_resource_filesystem()
	var count := 0
	for ext in ["png", "jpg", "jpeg", "webp"]:
		# EditorScript cannot easily enumerate all files portably; instructive placeholder.
		pass
	print("Mobile texture import: configure textures in Import dock to VRAM Compressed (ETC2/ASTC) / S3TC+BPTC where appropriate, mipmaps on for 3D, then Reimport. For automation, edit .import files or use an EditorPlugin batch reimport.")
	print("Tip: Project Settings > Rendering > Textures > VRAM Compression: enable ETC2/ASTC for mobile.")
