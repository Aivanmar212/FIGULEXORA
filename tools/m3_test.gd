extends Node
## M3 automated harness (dev only). Inert unless launched with `-- --m3-test`.
## Exercises the content DB, save schema v2, lock chain and every M3 screen,
## including a full 10-question PLAY run driven through the real QuestionCard.
## Prints PASS/FAIL lines; exit code 0 only when every check passes.

var _checks := 0
var _failures := 0
var _elapsed := 0.0
var _done := false

func _ready() -> void:
	if OS.get_cmdline_user_args().find("--m3-test") == -1:
		set_process(false)
		return
	# Keep this harness alive across scene swaps: hand "current scene" status to
	# an empty anchor so the screens' own change_scene() calls never free us.
	# Root is still setting up children during _ready(), so defer the swap.
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "M3TestAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	_run()

func _check(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("M3 PASS: ", label)
	else:
		_failures += 1
		print("M3 FAIL: ", label)

func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _elapsed > 150.0:
		print("M3 FAIL: watchdog timeout (a step never completed)")
		get_tree().quit(2)

func _goto(path: String, settle: float = 0.32) -> Node:
	get_tree().change_scene_to_file.call_deferred(path)
	await get_tree().create_timer(settle).timeout
	return get_tree().current_scene

func _run() -> void:
	SaveService.reset_for_testing()
	await get_tree().process_frame
	_unit_content()
	_unit_save()
	_unit_progress()
	await _screens()
	await _gameplay_edges()
	await _play_run()
	await _mastery_and_finale()
	print("M3 SUMMARY: %d checks, %d failed" % [_checks, _failures])
	_done = true
	get_tree().quit(0 if _failures == 0 else 1)

## ------------------------------------------------------------------ unit
func _unit_content() -> void:
	_check(Content.load_errors().is_empty(), "content DB loads without errors (%s)" % str(Content.load_errors()))
	_check(Content.questions("simile").size() == 30, "30 simile questions")
	_check(Content.questions("metaphor").size() == 30, "30 metaphor questions")
	_check(Content.questions("personification").size() == 30, "30 personification questions")
	_check(Content.mastery_questions().size() == 5, "5 mastery questions")
	_check(Content.sessions().size() == 10, "10 sessions")

	_check(Content.normalize("  The Trees ARE as tall-as towers! ") == "the trees are as tall as towers",
		"normalize strips punctuation/case")
	var simile := Content.questions("simile")
	var mcq: Dictionary = {}
	var typed: Dictionary = {}
	var typed2: Dictionary = {}
	var arrange: Dictionary = {}
	for q in simile:
		match String(q.get("type", "")):
			"mcq":
				if mcq.is_empty():
					mcq = q
			"typed":
				if typed.is_empty():
					typed = q
			"typed2":
				if typed2.is_empty():
					typed2 = q
			"arrange":
				if arrange.is_empty():
					arrange = q
	_check(not mcq.is_empty() and Content.check_mcq(mcq, int(mcq.get("correct_answer", -1))), "mcq answer checks")
	_check(not mcq.is_empty() and not Content.check_mcq(mcq, (int(mcq.get("correct_answer", 0)) + 1) % 3), "mcq wrong option rejected")
	_check(not typed.is_empty() and Content.check_typed(typed, String(typed.get("accepted", [""])[0])), "typed answer checks")
	_check(not typed2.is_empty(), "typed2 sample found")
	var first_variant: Array = typed2.get("accepted", [[]])[0]
	_check(Content.check_typed(typed2, " and ".join(first_variant)), "typed2 accepts both things")
	_check(not Content.check_typed(typed2, "nothing relevant"), "typed2 rejects nonsense")

	var order_ok := true
	var shuffle_ok := true
	for figure in Content.ALL_FIGURES:
		for q in Content.questions(figure):
			if String(q.get("type", "")) != "arrange":
				continue
			var tiles: Array = q.get("tiles", [])
			var solved := _solve_arrange(q)
			if solved.is_empty():
				order_ok = false
			var displayed := Content.display_tiles(q)
			if displayed.size() != tiles.size():
				shuffle_ok = false
			if displayed == tiles:
				shuffle_ok = false
			var a := tiles.duplicate()
			var b := displayed.duplicate()
			a.sort()
			b.sort()
			if a != b:
				shuffle_ok = false
	_check(order_ok, "every arrange item has a solvable tile order")
	_check(shuffle_ok, "display_tiles shuffles (never stored order, same tiles)")

	var mastery_timers := true
	for q in Content.mastery_questions():
		if Content.time_limit(q) != 10.0:
			mastery_timers = false
	_check(mastery_timers, "mastery timers are all 10 s")
	_check(Content.time_limit(mcq) == 10.0, "mcq timer is 10 s")
	_check(Content.time_limit(typed) == 30.0, "typed timer is 30 s")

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

## ------------------------------------------------------------------ save
func _unit_save() -> void:
	SaveService.reset_for_testing()
	var q: Dictionary = Content.questions("simile")[0]
	var qid := String(q.get("question_id", ""))
	var r1 := SaveService.complete_level(q, true, 3.2)
	_check(int(r1.get("awarded", 0)) == int(q.get("points", 10)), "first clear awards full points")
	_check(SaveService.points() == int(q.get("points", 10)), "points saved once")
	var r2 := SaveService.complete_level(q, true, 2.0)
	_check(int(r2.get("awarded", 0)) == 0, "replaying a cleared level awards 0")
	_check(SaveService.points() == int(q.get("points", 10)), "no duplicate reward")
	_check(SaveService.is_cleared(qid), "level marked cleared")
	_check(SaveService.level_stars(qid) == 5, "first-try clear gives 5 stars")

	var q2: Dictionary = Content.questions("simile")[1]
	SaveService.mark_wrong(String(q2.get("question_id", "")))
	var r3 := SaveService.complete_level(q2, true, 5.0)
	_check(int(r3.get("awarded", 0)) == 0, "retry after a wrong answer awards 0")
	_check(SaveService.is_cleared(String(q2.get("question_id", ""))), "retried level still clears")
	_check(not SaveService.level_was_first_try(String(q2.get("question_id", ""))), "retried level is not flagged first-try")

	var sess := Content.session(1)
	for i in range(2, 10):
		SaveService.complete_level(Content.questions("simile")[i], true, 4.0)
	_check(SaveService.session_complete(sess), "session 1 completes after 10 clears")
	_check(not SaveService.ending_seen("simile_1"), "ending not yet seen")
	SaveService.mark_ending_seen("simile_1")
	_check(SaveService.ending_seen("simile_1"), "ending seen flag persists")

	# group pass-and-play scoring
	SaveService.set_identity("Adrian", "adrian", "group")
	SaveService.set_group_players([
		{"name": "Adrian", "survivor": "adrian"},
		{"name": "Ruby", "survivor": "ruby"},
		{"name": "Kai", "survivor": "kai"},
	])
	SaveService.reset_progress_keep_identity()
	var gq: Dictionary = Content.questions("simile")[0]
	var g1 := SaveService.complete_level(gq, true, 2.0)
	_check(int(g1.get("awarded", 0)) == int(gq.get("points", 10)), "group player 1 earns points")
	_check(SaveService.active_player_name() == "Adrian", "group active player is Adrian")
	SaveService.advance_active_player()
	_check(SaveService.active_player_name() == "Ruby", "pass-and-play advances to Ruby")
	var g2 := SaveService.complete_level(gq, true, 2.0)
	print("M3 DEBUG g2=", g2, " players=", SaveService.group_players())
	_check(int(g2.get("awarded", 0)) == int(gq.get("points", 10)), "group player 2 earns the same question once")
	SaveService.advance_active_player()
	var g3 := SaveService.complete_level(gq, true, 2.0)
	_check(int(g3.get("awarded", 0)) == int(gq.get("points", 10)), "group player 3 earns the same question once")
	SaveService.advance_active_player()  # back to Adrian
	var g4 := SaveService.complete_level(gq, true, 2.0)
	_check(int(g4.get("awarded", 0)) == 0, "group player cannot farm the same question")
	_check(SaveService.group_players().size() == 3, "three group players persist")

	SaveService.reset_for_testing()
	_check(SaveService.points() == 0 and SaveService.badge_earned("badge_jungle") == false, "reset clears points and badges")

## ------------------------------------------------------------------ progress
func _unit_progress() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	_check(Progress.region_unlocked("simile"), "jungle unlocked at start")
	_check(not Progress.region_unlocked("metaphor"), "river locked at start")
	_check(Progress.next_region() == "simile", "next region is the jungle")
	_check(Progress.prereq_text("metaphor") != "", "locked region explains its prerequisite")
	for q in Content.questions("simile"):
		SaveService.complete_level(q, true, 3.0)
	_check(Progress.mission_complete("simile"), "jungle complete after 30 clears")
	_check(Progress.region_unlocked("metaphor"), "river unlocks after the jungle")
	_check(Progress.next_region() == "metaphor", "next region becomes the river")
	_check(Progress.chapter_stars() == 1, "one journey star after the jungle")
	_check(SaveService.badge_earned("badge_jungle"), "Jungle Trail Explorer badge awarded")
	var record := Progress.answer_record("simile")
	_check(int(record.get("first", 0)) == 30, "answer record counts 30 first-try answers")

## ------------------------------------------------------------------ screens
func _screens() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true); SaveService.set_crash_site_seen(true)

	var world := await _goto("res://scenes/world_map/world_map.tscn")
	_check(world != null and world.name == "WorldMapScreen", "world map loads")
	if world:
		for name in ["Marker_simile", "Marker_metaphor", "Marker_personification", "Marker_mastery", "Marker_home"]:
			_check(world.find_child(name, true, false) != null, "world map marker %s" % name)
		_check(world.find_child("BagButton", true, false) != null, "world map bag shortcut")

	Flow.figure = "simile"
	var mission := await _goto("res://scenes/mission_map/mission_map.tscn")
	_check(mission != null and mission.name == "MissionMapScreen", "mission map loads")
	if mission:
		for i in range(1, 11):
			_check(mission.find_child("Node%d" % i, true, false) != null, "mission map node %d" % i)
		_check(mission.find_child("Band1", true, false) != null, "band 1 tab exists")

	Flow.set_session(1)
	Flow.entry_level = 0
	var hub := await _goto("res://scenes/session_hub/session_hub.tscn")
	_check(hub != null and hub.name == "SessionHubScreen", "session hub loads")
	if hub:
		for key in ["Stage_learn", "Stage_explore", "Stage_simulate", "Stage_play"]:
			_check(hub.find_child(key, true, false) != null, "hub stage %s" % key)

	var learn := await _goto("res://scenes/learn/learn.tscn")
	_check(learn != null and learn.name == "LearnScreen", "learn screen loads")
	if learn:
		var next := learn.find_child("NextButton", true, false) as Button
		_check(next != null, "learn next button exists")
		var guard := 0
		while next != null and next.text != "GOT IT!" and guard < 12:
			next.emit_signal("pressed")
			await get_tree().create_timer(0.12).timeout
			next = learn.find_child("NextButton", true, false) as Button
			guard += 1
		_check(next != null and next.text == "GOT IT!", "learn reaches the final page")
		if next != null:
			next.emit_signal("pressed")
			await get_tree().create_timer(0.4).timeout
		_check(SaveService.session_learned("simile_1"), "finishing LEARN marks session 1 read")

	# every explore mode builds without crashing
	for n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]:
		Flow.set_session(n)
		var ex := await _goto("res://scenes/explore/explore.tscn", 0.3)
		_check(ex != null and ex.name == "ExploreScreen", "explore scene loads for session %d" % n)

	Flow.set_session(1)
	var sim := await _goto("res://scenes/simulate/simulate.tscn")
	_check(sim != null and sim.name == "SimulateScreen", "simulate screen loads")
	if sim:
		_check(sim.find_child("HintButton", true, false) != null, "simulate hint button")
		_check(SaveService.points() == 0, "simulate awards no points")

## -------------------------------------------------------------- gameplay edges
func _gameplay_edges() -> void:
	# HOME — CONTINUE appears only once the briefing has been seen.
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	var home := await _goto("res://scenes/home/home.tscn")
	_check(home != null and home.name == "HomeScreen", "home loads")
	var hidden_continue: Node = null
	if home:
		hidden_continue = home.find_child("ContinueButton", true, false)
	_check(hidden_continue == null, "home hides CONTINUE before the adventure starts")
	SaveService.set_intro_seen(true)
	home = await _goto("res://scenes/home/home.tscn")
	var cont: Button = null
	if home:
		cont = home.find_child("ContinueButton", true, false) as Button
	_check(cont != null, "home shows CONTINUE once the briefing is seen")
	if cont:
		cont.emit_signal("pressed")
		await get_tree().create_timer(0.45).timeout
		_check(get_tree().current_scene != null and get_tree().current_scene.name == "WorldMapScreen",
			"CONTINUE opens the world map")

	# crash-site briefing CTA routes to the real map, never straight into PLAY
	var crash := await _goto("res://scenes/world/world.tscn", 0.65)
	_check(crash != null and crash.name == "WorldScreen", "crash-site world loads")
	var cta: Button = null
	if crash:
		cta = crash.find_child("StartMissionButton", true, false) as Button
	_check(cta != null and cta.text == "CONTINUE TO THE MAP", "crash site CTA offers the map hand-off")
	if cta:
		cta.emit_signal("pressed")
		await get_tree().create_timer(0.45).timeout
		_check(get_tree().current_scene != null and get_tree().current_scene.name == "WorldMapScreen",
			"crash site CTA opens the world map")

	# menu screens now read the live M3 save
	for pair in [["progress", "ProgressScreen"], ["badges", "BadgesScreen"], ["bag", "BagScreen"], ["settings", "SettingsScreen"]]:
		var dir := String(pair[0])
		var menu := await _goto("res://scenes/%s/%s.tscn" % [dir, dir])
		_check(menu != null and menu.name == String(pair[1]), "%s screen loads" % dir)
		if dir == "settings" and menu:
			var cat := menu.find_child("CategoryLevelsButton", true, false) as Button
			_check(cat != null, "settings shows the EDT category button")
			if cat:
				cat.emit_signal("pressed")
				await get_tree().process_frame
				_check(menu.find_child("CategoryLevelsPanel", true, false) != null,
					"settings category panel opens with live ledgers")
		if dir == "progress" and menu:
			_check(menu.find_child("BackButton", true, false) != null, "progress keeps its back button")

	# PLAY stays locked until LEARN + EXPLORE are complete
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	Flow.set_session(1)
	var gated := await _goto("res://scenes/play/play.tscn")
	_check(gated != null and gated.name == "SessionHubScreen",
		"PLAY redirects to the hub until LEARN + EXPLORE are done")

	# a correct hotspot pick counts; finishing the set marks EXPLORE done
	var ex := await _goto("res://scenes/explore/explore.tscn", 0.4)
	var first: Dictionary = {}
	if ex:
		first = ex._items[0]
		ex._selected_id = String(first.get("id", ""))
		ex._picked_signal = String(first.get("signal", ""))
		ex._picked_things = (first.get("things", []) as Array).duplicate()
		ex._check_hotspot(false)
	var hotspot_done: bool = ex != null and bool(ex._done.get(String(first.get("id", "")), false))
	_check(hotspot_done, "a correct hotspot pick is recorded")
	if ex:
		for item in ex._items:
			ex._done[String(item.get("id", ""))] = true
		ex._maybe_complete()
		await get_tree().process_frame
		_check(ex.find_child("ExploreComplete", true, false) != null,
			"clearing every hotspot shows the completion panel")
		var finish := ex.find_child("FinishExploreButton", true, false) as Button
		if finish:
			finish.emit_signal("pressed")
			await get_tree().create_timer(0.45).timeout
	_check(SaveService.session_explored("simile_1"), "explore completion marks the session explored")

	# SIMULATE is untimed practice (DOCX P0): 5 random questions, one per level/type,
	# no timer/points/progress contribution.
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	Flow.set_session(1)
	var sim := await _goto("res://scenes/simulate/simulate.tscn", 0.4)
	var sim_total := 0
	if sim:
		sim_total = sim._questions.size()
		for i in range(sim_total):
			sim._on_answered(true)
			sim._on_feedback_button()
		await get_tree().process_frame
	_check(sim != null and sim_total == 5, "simulate practice holds 5 questions (DOCX)")
	_check(SaveService.points() == 0, "simulate awards no points across a whole session")
	var sim_cleared := false
	if sim and not sim._questions.is_empty():
		sim_cleared = SaveService.is_cleared(String(sim._questions[0].get("question_id", "")))
	_check(not sim_cleared, "simulate never clears a PLAY level")
	_check(SaveService.session_simulated("simile_1"), "simulate records the practice session")

## ------------------------------------------------------------------ play run
func _play_run() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	SaveService.mark_learned("simile_1")
	SaveService.mark_explored("simile_1")
	Flow.set_session(1)
	Flow.entry_level = 0

	var play := await _goto("res://scenes/play/play.tscn")
	_check(play != null and play.name == "PlayScreen", "play screen loads when learn+explore done")
	if play == null:
		return
	var questions: Array = Content.session_questions(Content.session(1))
	var answered := 0
	for i in range(questions.size()):
		var q: Dictionary = questions[i]
		await _answer(play, q)
		answered += 1
		var fb := play.find_child("FeedbackButton", true, false) as Button
		_check(fb != null and fb.visible, "feedback shown for level %d" % int(q.get("level", i + 1)))
		if fb == null:
			break
		fb.emit_signal("pressed")
		await get_tree().create_timer(0.22).timeout
		play = get_tree().current_scene
		if play == null or play.name != "PlayScreen":
			break
		if SaveService.session_complete(Content.session(1)) and i == questions.size() - 1:
			break
	_check(answered == questions.size(), "answered all 10 session-1 challenges")
	_check(SaveService.session_complete(Content.session(1)), "session 1 fully cleared through PLAY")
	_check(SaveService.points() == 100, "10 first-try MCQ/typed awards total 100 points (got %d)" % SaveService.points())

	await get_tree().create_timer(0.4).timeout
	var ending := get_tree().current_scene
	_check(ending != null and ending.name == "SessionEndScreen", "session ending shown once after PLAY")
	_check(SaveService.ending_seen("simile_1"), "ending flag recorded")

	# replaying the session must not fire the ending again nor pay again
	var before_points := SaveService.points()
	var replay := await _goto("res://scenes/play/play.tscn")
	if replay and replay.name == "PlayScreen":
		await _answer(replay, Content.session_questions(Content.session(1))[0])
		var fb2 := replay.find_child("FeedbackButton", true, false) as Button
		if fb2:
			fb2.emit_signal("pressed")
			await get_tree().create_timer(0.4).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name != "SessionEndScreen", "cleared session does not replay the ending")
	_check(SaveService.points() == before_points, "replayed challenges award no extra points")

## Drive the real QuestionCard with the correct answer for q.
func _answer(screen: Node, q: Dictionary) -> void:
	var card := screen.find_child("AnswerTray", true, false)
	var card_node: Node = null
	for child in screen.find_children("*", "VBoxContainer", true, false):
		if child.has_method("configure") and child.has_signal("answered"):
			card_node = child
			break
	if card_node == null:
		_check(false, "question card present for %s" % String(q.get("question_id", "")))
		return
	match String(q.get("type", "")):
		"mcq":
			card_node._on_mcq(int(q.get("correct_answer", 0)))
		"typed":
			var accepted: Array = q.get("accepted", [])
			card_node._field.text = String(accepted[0]) if not accepted.is_empty() else String(q.get("answer_text", ""))
			card_node._submit_typed()
		"typed2":
			var variants: Array = q.get("accepted", [])
			var phrase := String(q.get("answer_text", ""))
			if not variants.is_empty() and variants[0] is Array:
				phrase = " and ".join(variants[0])
			card_node._field.text = phrase
			card_node._submit_typed()
		"arrange":
			card_node._ordered = _solve_arrange(q)
			card_node._check_arrange()
		_:
			_check(false, "unknown question type %s" % String(q.get("type", "")))
	await get_tree().create_timer(0.12).timeout

## ------------------------------------------------------------------ mastery + finale
func _mastery_and_finale() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Explorer", "aivan", "solo")
	# unlock the chain up to mastery
	for q in Content.questions("simile") + Content.questions("metaphor") + Content.questions("personification"):
		SaveService.complete_level(q, true, 3.0)
	Flow.figure = "mastery"
	var mastery := await _goto("res://scenes/mastery/mastery.tscn")
	_check(mastery != null and mastery.name == "MasteryScreen", "mastery cockpit loads")
	if mastery:
		for i in range(1, 6):
			_check(mastery.find_child("MasteryCard%d" % i, true, false) != null, "mastery card %d" % i)
		_check(mastery.find_child("OpenPiece1", true, false) != null, "first mastery piece is open")
		_check(mastery.find_child("OpenPiece5", true, false) == null, "fifth mastery piece locked at first")

	# clear the five mastery items, then open the finale
	for q in Content.mastery_questions():
		SaveService.complete_level(q, true, 4.0)
	_check(Progress.mission_complete("mastery"), "mastery complete after 5 pieces")
	_check(Progress.region_unlocked("home"), "way home unlocks after mastery")

	var finale := await _goto("res://scenes/finale/finale.tscn")
	_check(finale != null and finale.name == "FinaleScreen", "finale loads")
	if finale:
		var btn := finale.find_child("FinaleButton", true, false) as Button
		_check(btn != null and btn.text == "NEXT", "finale stage one shows NEXT")
		var lines_one: int = finale._body.get_child_count()
		btn.emit_signal("pressed")
		await get_tree().create_timer(0.2).timeout
		_check(btn.text == "FINISH", "finale stage two shows FINISH")
		_check(finale._body.get_child_count() != lines_one, "finale stage two swaps copy")
		btn.emit_signal("pressed")
		await get_tree().create_timer(0.4).timeout
		_check(SaveService.story_complete(), "finishing the finale marks the story complete")
		_check(SaveService.badge_earned("badge_homehero"), "Journey Home Hero badge awarded")
		_check(get_tree().current_scene != null and get_tree().current_scene.name == "HomeScreen", "finale returns to Home")
