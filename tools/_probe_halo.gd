extends SceneTree
## One-off probe (deleted after use): renders UIKit.make_intro_hero on a black
## background and samples pixels to verify the HeroHalo actually draws.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var sv := SubViewport.new()
	sv.name = "HaloProbe"
	sv.size = Vector2i(400, 400)
	sv.transparent_bg = false
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var black := ColorRect.new()
	black.color = Color(0, 0, 0, 1)
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	sv.add_child(black)
	var hero: Control = UIKit.make_intro_hero("aivan", Vector2(260, 300))
	hsv_set_center(hero, sv)
	sv.add_child(hero)
	for _i in range(45):
		await process_frame
	var img := sv.get_texture().get_image()
	var samples := [
		["center (behind character)", Vector2i(200, 200)],
		["halo upper-left", Vector2i(70, 80)],
		["halo upper-right", Vector2i(330, 80)],
		["halo lower-left", Vector2i(70, 320)],
		["halo edge-mid", Vector2i(200, 30)],
		["corner outside", Vector2i(15, 15)],
		["ground pool", Vector2i(200, 330)],
	]
	for s in samples:
		print("PROBE ", s[0], " -> ", img.get_pixelv(s[1]))
	quit(0)

func hsv_set_center(hero: Control, sv: SubViewport) -> void:
	hero.anchor_left = 0.5
	hero.anchor_right = 0.5
	hero.anchor_top = 0.5
	hero.anchor_bottom = 0.5
	hero.offset_left = -130
	hero.offset_right = 130
	hero.offset_top = -150
	hero.offset_bottom = 150
