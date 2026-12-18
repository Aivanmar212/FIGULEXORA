extends Node
## Runtime performance probe for the illustrated World Map.
## Windowed run (needs a real renderer):
##   Godot --path D:\FIGURIXORA res://tools/world_map_perf.tscn -- --qa-fresh-profile --qa-perf
## Prints per-resolution FPS / draw-call / primitive / memory samples.

var _failures := 0
var _done := false
var _elapsed := 0.0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.find("--qa-perf") == -1 or args.find("--qa-fresh-profile") == -1:
		set_process(false)
		return
	_bootstrap.call_deferred()


func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "WorldMapPerfAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	_run()


func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _elapsed > 120.0:
		print("PERF FAIL: watchdog timeout")
		get_tree().quit(2)


func _wait(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame


func _setup() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("QAPerf", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)
	SaveService.set_intro_lesson_page(0)
	for q in Content.questions("simile"):
		SaveService.complete_level(q, true, 12.0)
	var qs := Content.questions("metaphor")
	for i in range(12):
		if i < qs.size():
			SaveService.complete_level(qs[i], true, 14.0)
	Flow.clear_crash_intro()
	Flow.figure = "simile"
	Flow.set_session(1)


func _sample(label: String, frames: int = 90) -> Dictionary:
	var fps := []
	var draws := []
	var objs := []
	var prims := []
	for _i in range(frames):
		await get_tree().process_frame
		fps.append(Performance.get_monitor(Performance.TIME_FPS))
		draws.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		objs.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)))
		prims.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	fps.sort()
	draws.sort()
	objs.sort()
	var avg := func(a: Array) -> float:
		var s := 0.0
		for v in a:
			s += float(v)
		return s / max(1, a.size())
	print("PERF %s: fps_avg=%.1f fps_min=%d draws_avg=%.0f draws_max=%d objs_avg=%.0f prims_avg=%.0f static_mem_mb=%.2f tex_mem_mb=%.2f" % [
		label, avg.call(fps), fps[0], avg.call(draws), draws[-1], avg.call(objs), avg.call(prims),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0,
	])
	return {"fps_avg": avg.call(fps), "fps_min": fps[0]}


func _run() -> void:
	_setup()
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await _wait(30)
	get_tree().change_scene_to_file("res://scenes/world_map/world_map.tscn")
	await _wait(240)
	var a: Dictionary = await _sample("1920x1080")
	DisplayServer.window_set_size(Vector2i(1600, 900))
	await _wait(60)
	var b: Dictionary = await _sample("1600x900")
	var ok: bool = a["fps_avg"] >= 30.0 and b["fps_avg"] >= 30.0
	if not ok:
		_failures += 1
	print("PERF SUMMARY: 1920x1080 fps_avg=%.1f fps_min=%d | 1600x900 fps_avg=%.1f fps_min=%d | failures=%d" % [
		a["fps_avg"], a["fps_min"], b["fps_avg"], b["fps_min"], _failures])
	_done = true
	get_tree().quit(0 if _failures == 0 else 1)
