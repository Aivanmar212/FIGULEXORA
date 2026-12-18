extends Node
## ALL LEVELS TEST (dev/QA only). Inert unless launched with `-- --all-levels-test`.
## Requires the isolated QA profile: refusing to run without --qa-fresh-profile
## so the production save is never touched. Temporary test unlock = QA-profile
## state only (learned/explored marks + cleared prerequisites seeded in the QA
## save); production progression code is not modified.
##
## Coverage:
##  - World Map markers present; Mission Map per figure (Node1..Node10, press).
##  - Per session (1-9): Session Hub, Learn, Explore, Simulate screens open
##    with content; every PLAY level entered individually (entry_level),
##    correct question shown, correct answer accepted, feedback displayed,
##    progress persisted (is_cleared), next-level navigation verified.
##  - Per session: Session End transition (NEXT/modal primary) destination.
##  - Mastery (S10): every card opened individually via its OPEN button and
##    played; FinaleButton -> Finale -> FINISH -> Home; S10 Session End modal.
## Run:
##   Godot --headless --path D:\FIGURIXORA res://tools/all_levels_test.tscn \
##        -- --all-levels-test --qa-fresh-profile --qa-fresh-reset

var _checks := 0
var _failures := 0
var _level_total := 0
var _level_pass := 0
var _elapsed := 0.0
var _done := false

const MAP := "res://scenes/world_map/world_map.tscn"

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.find("--all-levels-test") == -1:
		set_process(false)
		return
	if args.find("--qa-fresh-profile") == -1:
		print("ALL LEVELS TEST ABORT: refusing to run without --qa-fresh-profile")
		get_tree().quit(3)
		return
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "AllLevelsAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	_run()

func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _elapsed > 1200.0:
		print("ALL LEVELS FAIL: watchdog timeout")
		get_tree().quit(2)

func _check(cond: bool, label: String) -> void:
	_checks += 1
	print(("LEVEL PASS: " if cond else "LEVEL FAIL: ") + label)
	if not cond:
		_failures += 1

func _scene_name() -> String:
	return get_tree().current_scene.name if get_tree().current_scene else "none"

func _goto(path: String, settle: float = 0.45) -> Node:
	get_tree().change_scene_to_file.call_deferred(path)
	await get_tree().create_timer(settle).timeout
	return get_tree().current_scene

func _named(n: String) -> Node:
	var root := get_tree().current_scene
	return root.find_child(n, true, false) if root else null

func _complete_q(q: Dictionary) -> void:
	SaveService._cfg.set_value(SaveService.LEVELS, str(q.get("question_id", "")),
			{"cleared": true, "attempts": 1, "stars": 5, "first_try": true})
	SaveService._flush()

func _erase_q(qid: String) -> void:
	SaveService._cfg.erase_section_key(SaveService.LEVELS, qid)
	SaveService._flush()

func _reset_profile() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("LevelTester", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	SaveService.set_crash_site_seen(true)
	SaveService.set_intro_lesson_page(0)
	Flow.clear_crash_intro()
	Flow.story_intro_id = ""

# ------------------------------------------------------------------ helpers
func _find_card(screen: Node) -> Node:
	if screen == null:
		return null
	for child in screen.find_children("*", "VBoxContainer", true, false):
		if child.has_method("configure") and child.has_signal("answered"):
			return child
	return null

func _solve_arrange(q: Dictionary) -> Array:
	var tiles: Array = q.get("tiles", []).duplicate()
	var out: Array = []
	_permute(tiles, [], out, q)
	return out

func _permute(remaining: Array, prefix: Array, out: Array, q: Dictionary) -> void:
	if not out.is_empty():
		return
	if remaining.is_empty():
		if Content.check_arrange(q, prefix):
			out.append_array(prefix)
		return
	for i in range(remaining.size()):
		var next_remaining := remaining.duplicate()
		var tile = next_remaining.pop_at(i)
		var next_prefix := prefix.duplicate()
		next_prefix.append(tile)
		_permute(next_remaining, next_prefix, out, q)

func _answer_card(card: Node, q: Dictionary) -> void:
	match str(q.get("type", "")):
		"mcq":
			card._on_mcq(int(q.get("correct_answer", 0)))
		"typed":
			var accepted: Array = q.get("accepted", [])
			card._field.text = str(accepted[0]) if not accepted.is_empty() else str(q.get("answer_text", ""))
			card._submit_typed()
		"typed2":
			var variants: Array = q.get("accepted", [])
			var phrase := str(q.get("answer_text", ""))
			if not variants.is_empty() and variants[0] is Array:
				var v: Array = variants[0]
				phrase = "%s and %s" % [str(v[0]), str(v[1])]
			card._field.text = phrase
			card._submit_typed()
		"arrange":
			card._ordered = _solve_arrange(q)
			card._check_arrange()
	await get_tree().create_timer(0.12).timeout

func _prompt_shown(card: Node, q: Dictionary) -> bool:
	var want := str(q.get("prompt", ""))
	if want == "":
		return false
	for l in card.find_children("*", "Label", true, false):
		var lab := l as Label
		if lab and lab.visible and lab.text == want:
			return true
	return false

func _any_visible_text(root: Node) -> bool:
	if root == null:
		return false
	for l in root.find_children("*", "Label", true, false):
		var lab := l as Label
		if lab and lab.visible and lab.text.strip_edges() != "":
			return true
	return false

## Test ONE play level individually. Returns true when every per-level check
## passed; appends failure reasons to `reasons`.
func _test_play_level(sess_num: int, q: Dictionary, next_qid: String, reasons: Array) -> bool:
	var ok := true
	Flow.set_session(sess_num)
	Flow.entry_level = int(q.get("level", 1))
	var play := await _goto("res://scenes/play/play.tscn", 0.45)
	if play == null or play.name != "PlayScreen":
		reasons.append("play did not open (got %s)" % _scene_name())
		return false
	var card := _find_card(play)
	if card == null:
		reasons.append("no question card")
		return false
	var shown_qid := str(card.get("q").get("question_id", "")) if card.get("q") is Dictionary else ""
	if shown_qid != str(q.get("question_id", "")):
		reasons.append("wrong question shown (%s)" % shown_qid)
		ok = false
	if not _prompt_shown(card, q):
		reasons.append("prompt text not shown")
		ok = false
	await _answer_card(card, q)
	await get_tree().create_timer(0.35).timeout
	var fb := play.find_child("FeedbackButton", true, false) as Button
	if fb == null or not fb.visible:
		reasons.append("no feedback shown after correct answer")
		ok = false
	if not SaveService.is_cleared(str(q.get("question_id", ""))):
		reasons.append("progress not saved (is_cleared false)")
		ok = false
	if fb:
		fb.emit_signal("pressed")
		await get_tree().create_timer(0.45).timeout
		if next_qid == "":
			if _scene_name() != "SessionEndScreen":
				reasons.append("last level did not reach Session End (got %s)" % _scene_name())
				ok = false
		else:
			var cur := get_tree().current_scene
			var ncard := _find_card(cur) if cur else null
			var nid := str(ncard.get("q").get("question_id", "")) if ncard and ncard.get("q") is Dictionary else ""
			if _scene_name() != "PlayScreen" or nid != next_qid:
				reasons.append("next-level navigation broken (scene=%s next=%s)" % [_scene_name(), nid])
				ok = false
	return ok

func _session_end_transition(expect_scene: String) -> bool:
	var btn := _named("NextButton") as Button
	if btn == null:
		btn = _named("FinishButton") as Button
	if btn == null:
		return false
	btn.emit_signal("pressed")
	await get_tree().create_timer(0.5).timeout
	var tm := _named("AdventureTransitionModal")
	if tm:
		var pb := tm.find_child("PrimaryButton", true, false) as Button
		if pb:
			pb.emit_signal("pressed")
			await get_tree().create_timer(0.7).timeout
	return _scene_name() == expect_scene

# ------------------------------------------------------------------ run
func _run() -> void:
	_check(SaveService.is_qa_profile(), "profile: QA isolated save active (production untouched)")
	_reset_profile()

	# ---- World Map markers + Mission Maps (fresh state) ----
	await _goto(MAP)
	var markers_ok := true
	for id in ["simile", "metaphor", "personification", "mastery", "home"]:
		if _named("Marker_" + id) == null:
			markers_ok = false
	if _named("LandmarkCrash") == null:
		markers_ok = false
	_check(markers_ok and _scene_name() == "WorldMapScreen", "map: all mission markers present on World Map")

	for fig in ["simile", "metaphor", "personification"]:
		var first_sess := 1
		if fig == "metaphor":
			first_sess = 4
		elif fig == "personification":
			first_sess = 7
		Flow.set_session(first_sess)
		var mm := await _goto("res://scenes/mission_map/mission_map.tscn", 0.5)
		var nodes_ok := mm != null and mm.name == "MissionMapScreen"
		for i in range(1, 11):
			if _named("Node%d" % i) == null:
				nodes_ok = false
		_check(nodes_ok, "missionmap[%s]: screen loads with Node1..Node10" % fig)
		if fig == "simile":
			var n1 := _named("Node1") as Button
			if n1:
				n1.emit_signal("pressed")
				await get_tree().create_timer(0.6).timeout
			_check(_scene_name() == "SessionHubScreen", "missionmap[simile]: Node1 opens Session Hub")
		else:
			var n1b := _named("Node1") as Button
			if n1b:
				n1b.emit_signal("pressed")
				await get_tree().create_timer(0.5).timeout
			_check(_scene_name() == "MissionMapScreen", "missionmap[%s]: Node1 locked before prerequisites (stays, toast)" % fig)

	# ---- Sessions 1-9: hub + learn/explore/simulate + every PLAY level ----
	for n in range(1, 10):
		var sess := Content.session(n)
		var sid := str(sess.get("id", ""))
		var fig := str(sess.get("figure", ""))
		SaveService.mark_learned(sid)
		SaveService.mark_explored(sid)

		Flow.set_session(n)
		var hub := await _goto("res://scenes/session_hub/session_hub.tscn", 0.45)
		var hub_ok := hub != null and hub.name == "SessionHubScreen" and _named("Stage_learn") != null and _named("Stage_play") != null
		_check(hub_ok, "S%d hub: SessionHubScreen loads with Stage_learn/Stage_play" % n)
		var stage_learn := _named("Stage_learn") as Button
		if stage_learn:
			stage_learn.emit_signal("pressed")
			await get_tree().create_timer(0.55).timeout
		_check(_scene_name() == "LearnScreen", "S%d hub: Stage_learn opens Learn" % n)

		for pair in [["res://scenes/learn/learn.tscn", "LearnScreen", "learn"],
				["res://scenes/explore/explore.tscn", "ExploreScreen", "explore"],
				["res://scenes/simulate/simulate.tscn", "SimulateScreen", "simulate"]]:
			Flow.set_session(n)
			var scr := await _goto(str(pair[0]), 0.45)
			_check(scr != null and scr.name == str(pair[1]) and _any_visible_text(scr),
				"S%d %s: opens with content" % [n, str(pair[2])])

		var qs: Array = Content.session_questions(sess)
		for qi in range(qs.size()):
			var q: Dictionary = qs[qi]
			SaveService.mark_learned(sid)
			SaveService.mark_explored(sid)
			var next_qid := ""
			if qi < qs.size() - 1:
				next_qid = str(qs[qi + 1].get("question_id", ""))
			var reasons: Array = []
			var ok := await _test_play_level(n, q, next_qid, reasons)
			_level_total += 1
			if ok:
				_level_pass += 1
			var label := "S%d L%s %s (%s)" % [n, str(int(q.get("level", 0))), str(q.get("question_id", "?")), str(q.get("type", "?"))]
			if not ok:
				label += " FAIL: " + "; ".join(PackedStringArray(reasons.map(func(r): return str(r))))
			_check(ok, label)

		_check(SaveService.session_complete(sess), "S%d: session complete + progression saved" % n)
		var dest_ok := await _session_end_transition("WorldMapScreen")
		_check(dest_ok, "S%d: Session End continues to World Map (return works)" % n)

	# ---- Mastery (S10): close->map, every card individually, finale, S10 end ----
	Flow.set_session(10)
	var mastery_scr := await _goto("res://scenes/mastery/mastery.tscn", 0.5)
	_check(mastery_scr != null and mastery_scr.name == "MasteryScreen", "mastery: screen loads")
	var close_btn := _named("WorldMapButton") as Button
	if close_btn:
		close_btn.emit_signal("pressed")
		await get_tree().create_timer(0.6).timeout
	_check(_scene_name() == "WorldMapScreen", "mastery: close returns to World Map")

	var mqs: Array = Content.mastery_questions()
	for i in range(mqs.size()):
		var q: Dictionary = mqs[i]
		for qq in mqs:
			_erase_q(str(qq.get("question_id", "")))
		for j in range(i):
			_complete_q(mqs[j])
		SaveService._flush()
		var mscr := await _goto("res://scenes/mastery/mastery.tscn", 0.45)
		var ok := mscr != null and mscr.name == "MasteryScreen"
		var reasons: Array = []
		var open_btn := _named("OpenPiece%d" % (i + 1)) as Button
		if open_btn == null:
			reasons.append("card OPEN button missing/locked")
			ok = false
		_level_total += 1
		if ok and open_btn:
			Flow.set_session(10)
			Flow.entry_level = int(q.get("level", i + 1))
			open_btn.emit_signal("pressed")
			await get_tree().create_timer(0.6).timeout
			var play := get_tree().current_scene
			var card := _find_card(play) if play else null
			if play == null or play.name != "PlayScreen" or card == null:
				reasons.append("card did not open Play (got %s)" % _scene_name())
				ok = false
			else:
				var shown := str(card.get("q").get("question_id", "")) if card.get("q") is Dictionary else ""
				if shown != str(q.get("question_id", "")):
					reasons.append("wrong question shown (%s)" % shown)
					ok = false
				await _answer_card(card, q)
				await get_tree().create_timer(0.35).timeout
				var fb := play.find_child("FeedbackButton", true, false) as Button
				if fb == null or not fb.visible:
					reasons.append("no feedback after correct answer")
					ok = false
				if not SaveService.is_cleared(str(q.get("question_id", ""))):
					reasons.append("progress not saved")
					ok = false
				if fb:
					fb.emit_signal("pressed")
					await get_tree().create_timer(0.45).timeout
					if i < mqs.size() - 1:
						var nc := _find_card(get_tree().current_scene)
						var nid := str(nc.get("q").get("question_id", "")) if nc and nc.get("q") is Dictionary else ""
						if _scene_name() != "PlayScreen" or nid != str(mqs[i + 1].get("question_id", "")):
							reasons.append("next-piece navigation broken (got %s/%s)" % [_scene_name(), nid])
							ok = false
					elif _scene_name() != "SessionEndScreen":
						reasons.append("last piece did not reach Session End (got %s)" % _scene_name())
						ok = false
		if ok:
			_level_pass += 1
		var label := "S10 L%s %s (%s) via Mastery card" % [str(int(q.get("level", 0))), str(q.get("question_id", "?")), str(q.get("type", "?"))]
		if not ok:
			label += " FAIL: " + "; ".join(PackedStringArray(reasons.map(func(r): return str(r))))
		_check(ok, label)

	for qq in mqs:
		_complete_q(qq)
	SaveService._flush()
	var mfin := await _goto("res://scenes/mastery/mastery.tscn", 0.45)
	var fb2 := _named("FinaleButton") as Button
	_check(mfin != null and mfin.name == "MasteryScreen" and fb2 != null, "mastery: NEXT -> FINALE button present at 5/5")
	if fb2:
		fb2.emit_signal("pressed")
		await get_tree().create_timer(0.6).timeout
	_check(_scene_name() == "FinaleScreen", "mastery: continues to Finale")
	var fin_next := _named("FinaleButton") as Button
	if fin_next:
		fin_next.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
	var fin_ok := _scene_name() == "FinaleScreen"
	var fin_next2 := _named("FinaleButton") as Button
	if fin_next2:
		fin_next2.emit_signal("pressed")
		await get_tree().create_timer(0.7).timeout
	_check(fin_ok and _scene_name() == "HomeScreen" and SaveService.story_complete(),
		"mastery: Finale FINISH -> Home Screen, story_complete saved")

	Flow.set_session(10)
	await _goto("res://scenes/session_end/session_end.tscn", 0.5)
	_check(await _session_end_transition("HomeScreen"), "S10: Session End modal continues to Home (Mastery -> Home in gameplay)")

	print("ALL LEVELS SUMMARY: levels %d/%d passed, checks %d, failures %d" % [_level_pass, _level_total, _checks, _failures])
	_done = true
	get_tree().quit(0 if _failures == 0 else 1)
