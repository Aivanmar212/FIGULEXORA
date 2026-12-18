extends Control
## Focused runtime test for the Simile tropical jungle map.
## Run: godot --path . res://tools/simile_tropical_test.tscn -- --qa-fresh-profile
## (QA profile isolates saves to figulexora_qa_fresh.cfg; prod save untouched.)
## Asserts node presence/states, locked toast, START/PROCEED behaviour,
## navigation Flow values, band advancement and save-count integrity.
## Navigable presses are guarded by _transitioning=true so change_scene
## returns early (Flow is still set by _on_node) and the test can continue.
## Prints PASS/FAIL lines; quits 0 on all-pass, 1 otherwise.

var _fails := 0
var _passes := 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passes += 1
		print("PASS: ", msg)
	else:
		_fails += 1
		print("FAIL: ", msg)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	SaveService.reset_for_testing()
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	SaveService.set_crash_site_seen(true)
	Flow.clear_crash_intro()
	Flow.figure = "simile"
	Flow.set_session(1)
	Flow.entry_level = 0
	var qs: Array = Content.questions("simile")
	_check(qs.size() == 30, "simile question count intact (30)")
	# Mid state: levels 1-4 cleared -> Node5 is next, Node6+ locked.
	for i in range(4):
		SaveService.complete_level(qs[i], true, 3.4)
	_check(SaveService.figure_cleared_count("simile") == 4, "setup: 4 cleared")

	var packed: PackedScene = load("res://scenes/mission_map/mission_map.tscn")
	var map := packed.instantiate()
	add_child(map)
	await get_tree().create_timer(0.6).timeout

	for n in ["BackButton", "Band1", "Band2", "Band3", "StartSign", "ProceedSign", "CompassRose", "WorldMapButton", "OpenHubButton", "BandInfo"]:
		_check(map.find_child(n, true, false) != null, "present: " + n)
	for i in range(1, 11):
		_check(map.find_child("Node%d" % i, true, false) != null, "present: Node%d" % i)

	var band3 := map.find_child("Band3", true, false) as Button
	_check(band3 != null and band3.disabled, "Band3 locked/disabled before band 2")

	# Marker visuals: cleared star, next glow, locked lock badge.
	var n1 := map.find_child("Node1", true, false)
	var n5 := map.find_child("Node5", true, false)
	var n6 := map.find_child("Node6", true, false)
	_check(n1 != null and n1.get_node_or_null("Star") != null, "Node1 cleared shows star")
	_check(n5 != null and n5.get_node_or_null("Glow") != null, "Node5 (next) shows glow")
	_check(n6 != null and n6.get_node_or_null("Lock") != null, "Node6 locked shows lock")

	# Locked node: toast only, Flow untouched.
	Flow.entry_level = 77
	(n6 as Button).emit_signal("pressed")
	await get_tree().create_timer(0.05).timeout
	_check(Flow.entry_level == 77, "locked Node6 does not navigate (Flow intact)")
	_check(map.get_node_or_null("Toast") != null, "locked Node6 shows toast")

	# START sign: toast only. (show_toast replaces the previous toast node;
	# clear it first so presence unambiguously means this press toasted.)
	var old_toast := map.get_node_or_null("Toast")
	if old_toast:
		old_toast.queue_free()
		await get_tree().process_frame
	(map.find_child("StartSign", true, false) as Button).emit_signal("pressed")
	await get_tree().create_timer(0.05).timeout
	_check(Flow.entry_level == 77, "START sign does not navigate")
	var toast_node := map.get_node_or_null("Toast")
	var toast_text := ""
	if toast_node and toast_node.get_child_count() > 0:
		toast_text = String((toast_node.get_child(0) as Label).text)
	_check(toast_text.find("Tap Level 1") != -1, "START sign shows toast (text: '%s')" % toast_text)

	# PROCEED before band complete: toast, band unchanged.
	var old_toast2 := map.get_node_or_null("Toast")
	if old_toast2:
		old_toast2.queue_free()
		await get_tree().process_frame
	(map.find_child("ProceedSign", true, false) as Button).emit_signal("pressed")
	await get_tree().create_timer(0.05).timeout
	_check(int(map.get("_band")) == 0, "PROCEED blocked before band complete (band 0)")
	var p_toast := map.get_node_or_null("Toast")
	var p_text := ""
	if p_toast and p_toast.get_child_count() > 0:
		p_text = String((p_toast.get_child(0) as Label).text)
	_check(p_text.find("Clear all ten levels") != -1, "PROCEED incomplete shows toast (text: '%s')" % p_text)

	# Guard scene swaps, then test navigation presses via Flow values.
	map.set("_transitioning", true)
	(n1 as Button).emit_signal("pressed")
	await get_tree().process_frame
	_check(Flow.figure == "simile" and Flow.session_index >= 1 and Flow.entry_level == 1,
		"cleared Node1 press sets Flow (simile, entry_level=1)")
	(n5 as Button).emit_signal("pressed")
	await get_tree().process_frame
	_check(Flow.entry_level == 5, "next Node5 press sets entry_level=5")
	_check(SaveService.figure_cleared_count("simile") == 4, "navigation preserves cleared count (4)")

	# Complete band 1; PROCEED must advance to band 2 (not leave the map).
	for i in range(4, 10):
		SaveService.complete_level(qs[i], true, 3.4)
	_check(SaveService.figure_cleared_count("simile") == 10, "setup: band 1 complete (10 cleared)")
	(map.find_child("ProceedSign", true, false) as Button).emit_signal("pressed")
	await get_tree().create_timer(0.4).timeout
	_check(int(map.get("_band")) == 1, "PROCEED after band complete advances to band 2")
	_check(map.find_child("Node1", true, false) != null, "band 2 nodes rebuilt (Node1 present)")
	var band3_after := map.find_child("Band3", true, false) as Button
	_check(band3_after != null and band3_after.disabled, "Band3 still locked on band 2")
	_check(SaveService.figure_cleared_count("simile") == 10, "save progress intact across refresh (10)")

	print("RESULT: %d passed, %d failed" % [_passes, _fails])
	get_tree().quit(1 if _fails > 0 else 0)
