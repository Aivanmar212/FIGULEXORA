extends Node
## Milestone 1.1 runtime verification (dev harness, read-only).
## Headless launch with an isolated QA save profile:
##   Godot --headless --path <project> res://tools/milestone1_runtime_verify.tscn -- --m1-runtime --qa-fresh-profile --qa-fresh-reset
## Never run without --qa-fresh-profile: the gameplay section writes progress.

var _checks := 0
var _failures := 0
var _notes: Array[String] = []

const L10_SIMILE := "Which sentence uses the word as to form a simile?"

func _ready() -> void:
	if OS.get_cmdline_user_args().find("--m1-runtime") == -1:
		set_process(false)
		return
	_run.call_deferred()

func _check(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("M1 PASS: ", label)
	else:
		_failures += 1
		print("M1 FAIL: ", label)

func _run() -> void:
	print("=== A. PROJECT / AUTOLOAD INTEGRITY ===")
	_check(get_tree().root.has_node("Content"), "Content autoload registered")
	_check(get_tree().root.has_node("SaveService"), "SaveService autoload registered")
	_check(get_tree().root.has_node("ThemeBootstrap"), "ThemeBootstrap autoload registered")
	_check(get_tree().root.has_node("AudioManager"), "AudioManager autoload registered")
	_check(SaveService.is_qa_profile(), "isolated QA save profile active")
	_check(SaveService.save_file_path().find("figulexora_qa_fresh") != -1, "QA save path isolated (%s)" % SaveService.save_file_path())

	var content: Node = get_tree().root.get_node("Content")
	var load_errors: Array = content.load_errors()
	_check(load_errors.is_empty(), "Content reports no load/audit errors (%d)" % load_errors.size())
	for e in load_errors:
		print("  content error: ", e)

	print("")
	print("=== B. EDUCATIONAL CONTENT ===")
	var all: Array = content.all_questions()
	_check(all.size() == 95, "95 questions loaded (got %d)" % all.size())
	var expected := {"simile": 30, "metaphor": 30, "personification": 30, "mastery": 5}
	for fig in expected.keys():
		var n: int = content.questions(fig).size()
		_check(n == int(expected[fig]), "%s count %d/%d" % [fig, n, expected[fig]])

	var sessions: Array = content.sessions()
	_check(sessions.size() == 10, "10 sessions loaded (got %d)" % sessions.size())
	var session_ids: Array[String] = []
	for s in sessions:
		var sid := String(s.get("id", ""))
		session_ids.append(sid)
		var lo := int(s.get("level_start", -1))
		var hi := int(s.get("level_end", -1))
		var qs: Array = content.session_questions(s)
		var want := 5 if int(s.get("number", 0)) == 10 else 10
		_check(qs.size() == want, "%s has %d questions (expected %d)" % [sid, qs.size(), want])
		var levels_ok := qs.size() == want
		for i in range(qs.size()):
			if int(qs[i].get("level", -1)) != lo + i:
				levels_ok = false
		_check(levels_ok and hi == lo + want - 1, "%s levels %d..%d contiguous" % [sid, lo, hi])

	var field_problems := 0
	var time_problems := 0
	for q in all:
		for f in ["question_id", "figure", "session", "level", "type", "prompt"]:
			if not q.has(f) or str(q.get(f, "")).strip_edges() == "":
				field_problems += 1
		if int(q.get("time_limit", 0)) <= 0:
			time_problems += 1
	_check(field_problems == 0, "required fields populated on all 95 items (%d issues)" % field_problems)
	_check(time_problems == 0, "time_limit set on all 95 items (%d issues)" % time_problems)

	_check(String(content.question("simile", 10).get("prompt", "")) == L10_SIMILE,
		"Simile L10 prompt remains verbatim DOCX text")

	print("")
	print("=== C. ANSWER VALIDATION (all 95) ===")
	var pos_fail: Array[String] = []
	var neg_fail: Array[String] = []
	for q in all:
		var qid := String(q.get("question_id", "?"))
		var kind := String(q.get("type", ""))
		if kind == "mcq":
			var idx := int(q.get("correct_answer", -1))
			if not Content.check_mcq(q, idx):
				pos_fail.append(qid)
			var wrong := (idx + 1) % int(q.get("choices", ["", "", ""]).size())
			if Content.check_mcq(q, wrong):
				neg_fail.append(qid)
		elif kind == "typed" or kind == "typed2":
			var accepted: Variant = q.get("accepted", [])
			var answer := ""
			if accepted is Array and not accepted.is_empty():
				if accepted[0] is Array:
					answer = " ".join(PackedStringArray(accepted[0]))
				else:
					answer = String(accepted[0])
			if answer.is_empty() or not Content.check_typed(q, answer):
				pos_fail.append(qid)
			if Content.check_typed(q, "zzzz wrong"):
				neg_fail.append(qid)
		elif kind == "arrange":
			var text := String(q.get("answer_text", ""))
			if text.is_empty() or not Content.check_arrange(q, [text]):
				pos_fail.append(qid)
			if Content.check_arrange(q, ["zzzz wrong"]):
				neg_fail.append(qid)
		else:
			pos_fail.append(qid + "(unknown type)")
	_check(pos_fail.is_empty(), "canonical answer accepted for all items (%s)" % str(pos_fail))
	_check(neg_fail.is_empty(), "wrong answer rejected for all items (%s)" % str(neg_fail))

	print("")
	print("=== D. SESSION ENDINGS (all 10) ===")
	var end_scene: PackedScene = load("res://scenes/session_end/session_end.tscn")
	_check(end_scene != null, "session_end scene loads")
	for s in sessions:
		var sn := int(s.get("number", 0))
		Flow.set_session(sn)
		Flow.session_points_start = SaveService.active_points()
		Flow.session_correct = 10
		var node: Node = end_scene.instantiate()
		add_child(node)
		await get_tree().process_frame
		await get_tree().process_frame
		var ending: Dictionary = s.get("ending", {})
		var labels := _texts(node, "Label")
		var buttons := _texts(node, "Button")
		var visible_text := " | ".join(labels + buttons)
		var title := String(ending.get("title", ""))
		var missing: Array[String] = []
		if title != "" and visible_text.find(title) == -1:
			missing.append("title")
		for line in ending.get("lines", []):
			if visible_text.find(String(line)) == -1:
				missing.append("line")
		# The shipped Session End screen intentionally keeps a short consistent
		# CTA ("NEXT" / "FINISH") — the narrative next_label lives in the
		# story-intro acknowledgment modals instead. Assert the shipped contract.
		var has_cta := buttons.any(func(t): return t == "NEXT" or t == "FINISH")
		if not has_cta:
			missing.append("cta(NEXT|FINISH)")
		_check(missing.is_empty(), "session %d ending renders title/lines/cta (%s)" % [sn, str(missing)])
		node.queue_free()
		await get_tree().process_frame

	print("")
	print("=== E. GAMEPLAY: PLAY SCREEN (live scene) ===")
	SaveService.reset_for_testing()
	SaveService.set_identity("M1Tester", "aivan", "solo")
	var play_scene: PackedScene = load("res://scenes/play/play.tscn")
	_check(play_scene != null, "play scene loads")
	var s1: Dictionary = content.session(1)
	SaveService.mark_learned(String(s1.get("id", "")))
	SaveService.mark_explored(String(s1.get("id", "")))
	Flow.figure = "simile"
	Flow.set_session(1)
	Flow.session_points_start = SaveService.active_points()
	Flow.session_correct = 0
	var play: Node = play_scene.instantiate()
	add_child(play)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(play.get("_questions").size() == 10, "session 1 loads 10 questions into PLAY")
	_check(int(play.get("_index")) == 0, "PLAY starts at level 1")
	var card: Node = play.get_node_or_null("QuestionCard")
	if card == null:
		card = play.find_child("QuestionCard", true, false)
	_check(card != null, "QuestionCard instantiated")
	var q0: Dictionary = content.session_questions(s1)[0]
	if card:
		var card_text := _texts(card, "Label")
		_check(card_text.has(String(q0.get("prompt", ""))), "level 1 prompt rendered on card")
		_check(_texts(card, "Button").size() >= 3, "level 1 MCQ answer buttons rendered")

	var points0 := SaveService.active_points()
	play.call("_on_answered", true)
	await get_tree().process_frame
	_check(SaveService.active_points() == points0 + 10, "correct first-try answer awards +10 (now %d)" % SaveService.active_points())
	_check(String(play.get("_feedback_title").text) == "Correct!  +10 ★", "correct feedback heading shown")
	_check(String(play.get("_feedback_button").text) == "CONTINUE", "correct feedback offers CONTINUE")
	play.call("_on_feedback_button")
	await get_tree().process_frame
	_check(int(play.get("_index")) == 1, "CONTINUE advances to level 2")

	var points1 := SaveService.active_points()
	var wrong0 := SaveService.wrong()
	play.call("_on_answered", false)
	await get_tree().process_frame
	_check(SaveService.active_points() == points1, "wrong answer does not deduct points")
	_check(SaveService.wrong() == wrong0 + 1, "wrong answer recorded in save")
	_check(String(play.get("_feedback_button").text) == "TRY AGAIN", "wrong feedback offers TRY AGAIN")
	_check(int(play.get("_index")) == 1, "wrong answer keeps the same level")
	play.call("_on_feedback_button")
	await get_tree().process_frame
	_check(int(play.get("_index")) == 1 and not bool(play.get("_pending_retry")), "TRY AGAIN re-arms the same question")
	play.queue_free()
	await get_tree().process_frame

	print("")
	print("=== F. SAVE / MODE REGRESSION ===")
	SaveService.set_identity("M1Tester", "aivan", "solo")
	var pts := SaveService.active_points()
	SaveService.record_answer(true, 10)
	SaveService.record_answer(false, 0)
	SaveService._flush()
	_check(SaveService.active_points() == pts + 10, "save records answers and flushes")
	var cfg := ConfigFile.new()
	var err: int = cfg.load(SaveService.save_file_path())
	_check(err == OK, "QA save file reloads from disk (err=%d)" % err)
	_check(int(cfg.get_value(SaveService.PROGRESS, "points", -1)) == pts + 10, "persisted points match in-memory value")
	_check(cfg.get_value(SaveService.PROFILE, "name", "") == "M1Tester", "persisted player name matches")
	SaveService.set_identity("M1Tester", "aivan", "group")
	_check(SaveService.mode() == "group", "group mode can be selected")
	_check(SaveService.active_player_name() != "", "group active player resolves (%s)" % SaveService.active_player_name())
	SaveService.set_identity("M1Tester", "aivan", "solo")

	print("")
	print("M1 RUNTIME SUMMARY: %d checks, %d failed" % [_checks, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _texts(parent: Node, cls: String) -> Array[String]:
	var out: Array[String] = []
	for c in parent.find_children("*", cls, true, false):
		var text := String(c.get("text"))
		if text != "":
			out.append(text)
	return out
