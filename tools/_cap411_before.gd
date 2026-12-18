extends Node
const OUT := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/PHASE_4_11_SCREENSHOTS"
func _ready():
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
    _bootstrap.call_deferred()
func _bootstrap():
    var anchor := Node.new(); anchor.name="Cap411B"; get_tree().root.add_child(anchor); get_tree().current_scene = anchor
    await _run()
func _wait(n):
    for _i in range(n): await get_tree().process_frame
func _capture(name):
    var vp=get_viewport(); var tex=vp.get_texture() if vp else null; var img=tex.get_image() if tex else null
    if img==null: print("null ",name); return
    var err=img.save_png(OUT+"/"+name+".png"); print("saved ",OUT+"/"+name+".png err=",err)
func _setup():
    SaveService.reset_for_testing(); SaveService.set_intro_seen(true); SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true); SaveService.set_intro_lesson_page(0)
    Flow.clear_crash_intro(); Flow.figure="simile"; Flow.set_session(1)
func _run():
    _setup()
    get_tree().change_scene_to_file("res://scenes/world_map/world_map.tscn")
    await _wait(150)
    await _capture("01_full_world_map_overview_before")
    var m = get_tree().current_scene.get("_map3d")
    if m and m.has_method("focus_landmark"):
        m.focus_landmark("simile"); await _wait(50); await _capture("02_main_island_vegetation_before")
        m.reset_view(); await _wait(40)
        m.focus_landmark("personification"); await _wait(50); await _capture("03_secondary_island_vegetation_before")
        m.reset_view(); await _wait(40)
        m.focus_landmark("simile"); await _wait(50); await _capture("04_tree_foliage_details_before")
        m.reset_view(); await _wait(40)
        await _capture("05_beach_to_vegetation_transitions_before")
        m.focus_landmark("metaphor"); await _wait(50); await _capture("06_river_and_landmark_vegetation_before")
        m.reset_view(); await _wait(40)
    DisplayServer.window_set_size(Vector2i(1080,1920)); await _wait(40)
    _setup(); get_tree().change_scene_to_file("res://scenes/world_map/world_map.tscn"); await _wait(150)
    await _capture("07_portrait_mobile_composition_before")
    DisplayServer.window_set_size(Vector2i(1920,1080))
    print("PHASE411 BEFORE CAPTURE DONE"); get_tree().quit(0)