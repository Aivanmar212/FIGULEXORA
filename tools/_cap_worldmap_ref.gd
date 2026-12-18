extends Node
## Reference-reconstruction screenshots at the three review resolutions.
## Each pass renders the World Map in its own SubViewport so the window size of
## the dev machine cannot letterbox or clamp the captured image.
## Run with: --qa-fresh-profile --qa-fresh-reset

const OUT := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/WORLD_MAP_RECONSTRUCTION/after_ref"
const RESOLUTIONS := [Vector2i(1920, 1080), Vector2i(1600, 900), Vector2i(2340, 1080)]

func _ready() -> void:
	var wd := Timer.new()
	wd.wait_time = 120.0
	wd.one_shot = true
	wd.autostart = true
	wd.timeout.connect(func(): print("CAP WATCHDOG"); get_tree().quit(2))
	add_child(wd)
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "CapAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for res in RESOLUTIONS:
		await _shot(res)
	print("WORLD MAP REFERENCE CAPTURE DONE")
	get_tree().quit(0)

func _setup() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService.set_intro_lesson_page(0)
	# Reference state: Simile, Metaphor and Personification cleared, Mastery next.
	for fig in ["simile", "metaphor", "personification"]:
		for q in Content.questions(fig):
			SaveService.complete_level(q, true, 12.0)
	SaveService._flush()
	Flow.clear_crash_intro()
	Flow.figure = "mastery"
	Flow.set_session(10)

func _shot(res: Vector2i) -> void:
	_setup()
	var sv := SubViewport.new()
	sv.name = "MapCapture"
	sv.size = res
	sv.size_2d_override = res
	sv.size_2d_override_stretch = false
	sv.transparent_bg = false
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.handle_input_locally = false
	add_child(sv)
	var packed: PackedScene = load("res://scenes/world_map/world_map.tscn")
	var scene := packed.instantiate()
	sv.add_child(scene)
	await get_tree().create_timer(1.6).timeout
	_force_alpha(scene)
	for _i in range(3):
		await get_tree().process_frame
	var img: Image = sv.get_texture().get_image()
	var tag := "%dx%d" % [res.x, res.y]
	var path := "%s/world_map_%s.png" % [OUT, tag]
	print("saved ", path, " err=", img.save_png(path), " size=", img.get_size())
	sv.queue_free()
	for _i in range(2):
		await get_tree().process_frame

func _force_alpha(node: Node) -> void:
	if node is CanvasItem:
		if node is Control:
			var c := node as Control
			if c.modulate.a < 1.0:
				c.modulate.a = 1.0
	for child in node.get_children():
		_force_alpha(child)
