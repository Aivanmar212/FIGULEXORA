extends Node
## Icon capture: renders the Explorer head on a clean blue background.
## Launch: Godot --path D:\FIGURIXORA --rendering-method gl_compatibility res://tools/icon_capture.tscn -- --icon-capture

const OUT := "res://assets/ui"

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.find("--icon-capture") == -1:
		set_process(false)
		return
	_run.call_deferred()

func _run() -> void:
	var anchor := Node.new()
	anchor.name = "IconAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor

	# Clean blue background.
	var bg := ColorRect.new()
	bg.color = Color("#1A3A5C")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Character stage with head framing.
	var stage_view := UIKit.make_stage_viewport("aivan", Vector2(512, 512))
	stage_view.set_anchors_preset(Control.PRESET_CENTER)
	stage_view.offset_left = -256
	stage_view.offset_right = 256
	stage_view.offset_top = -256
	stage_view.offset_bottom = 256
	add_child(stage_view)
	var stage := stage_view.get_node_or_null("StageViewport/CharacterStage")
	if stage != null:
		if stage.has_method("set_head_framing"):
			stage.call("set_head_framing")
		if stage.has_method("set_spin"):
			stage.call("set_spin", false)
		if stage.has_method("play_state"):
			stage.call("play_state", "greeting")

	await get_tree().create_timer(3.0).timeout

	# Capture at 512x512.
	var vp := get_viewport()
	if vp != null and vp.get_texture() != null:
		var img := vp.get_texture().get_image()
		if img != null:
			# Save full 512x512.
			img.save_png(OUT + "/app_icon_512.png")
			print("ICON: saved 512x512")
			# Save 192x192.
			var img192 := img.duplicate()
			img192.resize(192, 192, Image.INTERPOLATE_LANCZOS)
			img192.save_png(OUT + "/app_icon_192.png")
			print("ICON: saved 192x192")
			# Save 432x432 foreground.
			var img432 := img.duplicate()
			img432.resize(432, 432, Image.INTERPOLATE_LANCZOS)
			img432.save_png(OUT + "/app_icon_432.png")
			print("ICON: saved 432x432")

	get_tree().quit(0)