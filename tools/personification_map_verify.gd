extends Node
## PERSONIFICATION MAP REDESIGN VERIFY (dev/QA only).
## Run:
##   Godot --headless --path . res://tools/personification_map_verify.tscn \
##        -- --person-map-verify --qa-fresh-profile
## Verifies destination presence/lock/glow/star states, locked-destination
## feedback, destination -> Session Hub routing (existing _on_node flow),
## mini-lesson entry, per-level nodes + band tabs, and progress-driven
## destination state changes. Refuses to run without --qa-fresh-profile.

var _checks := 0
var _failures := 0

const MAP := "res://scenes/mission_map/mission_map.tscn"
const HUB := "res://scenes/session_hub/session_hub.tscn"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.find("--person-map-verify") == -1:
		set_process(false)
		return
	if args.find("--qa-fresh-profile") == -1:
		print("PERSON MAP VERIFY ABORT: refusing to run without --qa-fresh-profile")
		get_tree().quit(3)
		return
	_bootstrap.call_deferred()


func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "PersonMapAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	_run()


func _check(cond: bool, label: String) -> void:
	_checks += 1
	print(("PERSON PASS: " if cond else "PERSON FAIL: ") + label)
	if not cond:
		_failures += 1


func _scene_name() -> String:
	return get_tree().current_scene.name if get_tree().current_scene else "none"


func _goto(path: String, settle: float = 0.9) -> Node:
	get_tree().change_scene_to_file.call_deferred(path)
	await get_tree().create_timer(settle).timeout
	return get_tree().current_scene


func _named(n: String) -> Node:
	return get_tree().current_scene.find_child(n, true, false) if get_tree().current_scene else null


func _press(n: String) -> bool:
	var b := _named(n) as Button
	if b == null:
		return false
	b.emit_signal("pressed")
	return true


func _clear_levels(figure: String, up_to_level: int) -> void:
	var qs: Array = Content.questions(figure)
	qs.sort_custom(func(a, b): return int(a.get("level", 0)) < int(b.get("level", 0)))
	for q in qs:
		if int(q.get("level", 0)) <= up_to_level:
			SaveService.complete_level(q, true, 3.4)


func _run() -> void:
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	SaveService.set_crash_site_seen(true)
	Flow.clear_crash_intro()
	# Real progression gate: Personification region unlocks after Metaphor.
	_clear_levels("metaphor", 30)
	Flow.figure = "personification"
	Flow.set_session(7)
	Flow.entry_level = 0

	var mm := await _goto(MAP)
	_check(mm != null and mm.name == "MissionMapScreen", "personification map loads")
	for i in range(1, 6):
		_check(_named("Destination%d" % i) != null, "Destination%d present" % i)
	for i in range(1, 11):
		_check(_named("Node%d" % i) != null, "Node%d present (band contract)" % i)
	for i in range(1, 4):
		_check(_named("Band%d" % i) != null, "Band%d tab present" % i)
	_check(_named("PersonificationBanner") != null, "Personification banner present")
	_check(_named("BackButton") != null, "BackButton present")
	_check(_named("BandInfo") != null, "BandInfo present")

	var d1 := _named("Destination1")
	_check(d1 != null and d1.get_node_or_null("Glow") != null, "Destination1 (Whispering Forest) is current (glow, fresh)")
	_check(d1 != null and d1.get_node_or_null("Lock") == null, "Destination1 unlocked")
	for i in range(2, 6):
		var d := _named("Destination%d" % i)
		_check(d != null and d.get_node_or_null("Lock") != null, "Destination%d locked (fresh)" % i)

	# Locked destination tap: feedback, stays on map.
	_press("Destination3")
	await get_tree().create_timer(0.6).timeout
	_check(_scene_name() == "MissionMapScreen", "locked Destination3 stays on map")

	# Locked numbered node tap: stays on map (existing _on_node guard).
	_press("Node2")
	await get_tree().create_timer(0.6).timeout
	_check(_scene_name() == "MissionMapScreen", "locked Node2 stays on map")

	# Band 2 tab disabled until band 1 complete (existing session lock chain).
	var band2 := _named("Band2") as Button
	_check(band2 != null and band2.disabled, "Band2 disabled before band 1 complete")

	# Destination1 tap -> Session Hub at level 1 of session 7 (existing flow).
	_press("Destination1")
	await get_tree().create_timer(1.2).timeout
	_check(_scene_name() == "SessionHubScreen", "Destination1 opens Session Hub (got %s)" % _scene_name())
	_check(Flow.session_index == 7 and Flow.entry_level == 1,
		"Destination1 routes session=7 entry_level=1 (got %d/%d)" % [Flow.session_index, Flow.entry_level])

	# Hub -> Mini Lesson entry exists and opens.
	_check(_named("Stage_learn") != null, "Session Hub Stage_learn present")
	if _press("Stage_learn"):
		await get_tree().create_timer(1.2).timeout
	_check(_scene_name() != "SessionHubScreen" and _scene_name() != "none",
		"Stage_learn leaves hub toward mini lesson (got %s)" % _scene_name())
	print("PERSON INFO: after Stage_learn scene = %s" % _scene_name())

	# Progress: clear destination 1 levels (1-6); map states must follow.
	_clear_levels("personification", 6)
	mm = await _goto(MAP)
	_check(mm != null and mm.name == "MissionMapScreen", "map reloads after clearing destination 1")
	var d1b := _named("Destination1")
	_check(d1b != null and d1b.get_node_or_null("StarBadge") != null, "Destination1 complete shows StarBadge")
	_check(d1b != null and d1b.get_node_or_null("Lock") == null, "Destination1 complete has no lock")
	var d2b := _named("Destination2")
	_check(d2b != null and d2b.get_node_or_null("Glow") != null, "Destination2 (Singing River) becomes current")
	_check(d2b != null and d2b.get_node_or_null("Lock") == null, "Destination2 unlocked after destination 1 cleared")

	# Cleared node replays through existing flow.
	_press("Node1")
	await get_tree().create_timer(1.2).timeout
	_check(_scene_name() == "SessionHubScreen" and Flow.entry_level == 1,
		"cleared Node1 replays into Session Hub (got %s entry=%d)" % [_scene_name(), Flow.entry_level])

	# Destination2 tap enters at its first uncleared level (7), same session.
	await _goto(MAP, 0.9)
	_press("Destination2")
	await get_tree().create_timer(1.2).timeout
	_check(_scene_name() == "SessionHubScreen" and Flow.session_index == 7 and Flow.entry_level == 7,
		"Destination2 routes entry_level=7 (got %s/%d/%d)" % [_scene_name(), Flow.session_index, Flow.entry_level])

	# Complete band 1 (levels 7-10): Band2 tab unlocks, nodes rebuild per band.
	_clear_levels("personification", 10)
	await _goto(MAP, 0.9)
	var band2b := _named("Band2") as Button
	_check(band2b != null and not band2b.disabled, "Band2 unlocked after band 1 complete")
	_press("Band2")
	await get_tree().create_timer(0.8).timeout
	_check(_scene_name() == "MissionMapScreen" and _named("Node1") != null and _named("Node10") != null,
		"Band2 shows its Node1..Node10 (levels 11-20)")
	# Level 11 is still in Destination2 (7-12); clearing through 12 makes
	# Destination3 (13-18, Dancing Meadow) the current destination.
	_clear_levels("personification", 12)
	await _goto(MAP, 0.9)
	_press("Band2")
	await get_tree().create_timer(0.8).timeout
	var d3 := _named("Destination3")
	_check(d3 != null and d3.get_node_or_null("Glow") != null, "Destination3 (Dancing Meadow) current after level 12")

	# Footer actions still wired.
	_check(_named("WorldMapButton") != null and _named("OpenHubButton") != null, "footer buttons present")

	print("PERSON MAP VERIFY: %d checks, %d failures" % [_checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)
