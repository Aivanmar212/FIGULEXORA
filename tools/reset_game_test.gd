extends Control
## Global game-reset runtime test (QA profile only; production save untouched).
## Run: godot --path . res://tools/reset_game_test.tscn -- --qa-fresh-profile
## Run again (NO --qa-fresh-reset) to prove the reset persists across a
## full process restart: the second run starts in verify mode.
## Mode is chosen by the --reset-verify arg OR by finding a marker file
## written at the end of a successful reset run, so a plain second run
## also verifies. Prints PASS/FAIL; quits 0 on all-pass, 1 otherwise.
## Phase order: seed -> CANCEL preserves -> confirm via the REAL Settings
## dialog buttons' handlers (change_scene guarded) -> post-reset fresh
## assertions -> write marker. The confirm press calls change_scene to the
## splash; _transitioning is set so the fade cannot actually swap (the
## test scene must survive to assert), but reset_entire_game() runs first,
## exactly as in production.

var _fails := 0
var _passes := 0
var _verify := false
const MARKER := "user://figulexora_qa_reset_verified.marker"

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passes += 1
		print("PASS: ", msg)
	else:
		_fails += 1
		print("FAIL: ", msg)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if OS.get_cmdline_user_args().has("--reset-verify") or FileAccess.file_exists(MARKER):
		_verify = true
	if _verify:
		_run_verify()
	else:
		await _run_seed_and_reset()

func _question(figure: String, level: int) -> Dictionary:
	return Content.question(figure, level)

func _seed_progress() -> void:
	SaveService.reset_for_testing()
	SaveService.set_identity("Tester", "kate", "group")
	SaveService.set_intro_seen(true)
	SaveService.set_crash_story_seen(true)
	SaveService.set_crash_site_seen(true)
	SaveService.set_story_complete(true)
	var sim1 := _question("simile", 1)
	var sim2 := _question("simile", 2)
	var met1 := _question("metaphor", 1)
	var per1 := _question("personification", 1)
	var mas1: Dictionary = Content.mastery_questions()[0] if not Content.mastery_questions().is_empty() else {}
	SaveService.complete_level(sim1, true, 3.0)
	SaveService.complete_level(sim2, false, 4.0)
	SaveService.complete_level(met1, true, 3.0)
	SaveService.complete_level(per1, true, 3.0)
	if not mas1.is_empty():
		SaveService.complete_level(mas1, true, 3.0)
	SaveService.mark_learned("simile_1")
	SaveService.mark_explored("simile_1")
	SaveService.mark_simulated("simile_1")
	SaveService.set_practice_stars("simile_1", 4)
	SaveService.mark_ending_seen("simile_1")
	SaveService.award_badge("badge_rookie")
	SaveService.acknowledge_transition("test_transition")
	SaveService.set_group_players([{"name": "P1", "survivor": "aivan", "points": 50, "correct": 5, "wrong": 1, "answered": 6, "earned": ["x"]}])
	SaveService.set_setting("rank", "Explorer Legend")
	SaveService.set_setting("muted", true)
	SaveService.set_intro_lesson_page(2)
	SaveService.flush()

func _assert_progressive(msg_prefix: String) -> void:
	_check(SaveService.figure_cleared_count("simile") == 2, msg_prefix + ": simile cleared == 2")
	_check(SaveService.figure_cleared_count("metaphor") >= 1, msg_prefix + ": metaphor progress present")
	_check(SaveService.figure_cleared_count("personification") >= 1, msg_prefix + ": personification progress present")
	_check(SaveService.figure_cleared_count("mastery") >= 1, msg_prefix + ": mastery progress present")
	_check(SaveService.points() > 0 or SaveService.active_points() > 0, msg_prefix + ": points accumulated")
	_check(SaveService.badge_earned("badge_rookie"), msg_prefix + ": badge earned")
	_check(SaveService.session_learned("simile_1"), msg_prefix + ": session learned")
	_check(SaveService.practice_stars("simile_1") == 4, msg_prefix + ": practice stars == 4")
	_check(SaveService.has_profile(), msg_prefix + ": profile present")
	_check(SaveService.group_players().size() == 1, msg_prefix + ": group player present")
	_check(SaveService.transition_acknowledged("test_transition"), msg_prefix + ": transition ack present")
	_check(not SaveService.is_fresh(), msg_prefix + ": save is NOT fresh")

func _assert_fresh(msg_prefix: String) -> void:
	_check(SaveService.figure_cleared_count("simile") == 0, msg_prefix + ": simile cleared == 0")
	_check(SaveService.figure_cleared_count("metaphor") == 0, msg_prefix + ": metaphor cleared == 0")
	_check(SaveService.figure_cleared_count("personification") == 0, msg_prefix + ": personification cleared == 0")
	_check(SaveService.figure_cleared_count("mastery") == 0, msg_prefix + ": mastery cleared == 0")
	_check(SaveService.points() == 0 and SaveService.correct() == 0 and SaveService.wrong() == 0 and SaveService.answered() == 0, msg_prefix + ": progress counters zero")
	_check(SaveService.session_hearts() == 3, msg_prefix + ": session hearts default (3)")
	_check(SaveService.active_points() == 0, msg_prefix + ": active points zero")
	_check(not SaveService.badge_earned("badge_rookie") and not SaveService.badge_earned("badge_jungle"), msg_prefix + ": badges gone")
	_check(not SaveService.session_learned("simile_1") and not SaveService.session_explored("simile_1") and not SaveService.session_simulated("simile_1"), msg_prefix + ": session flags cleared")
	_check(SaveService.practice_stars("simile_1") == 0, msg_prefix + ": practice stars zero")
	_check(not SaveService.ending_seen("simile_1"), msg_prefix + ": ending flag cleared")
	_check(not SaveService.has_profile(), msg_prefix + ": no profile (fresh install)")
	_check(SaveService.player_name() == "Explorer", msg_prefix + ": default name Explorer")
	_check(SaveService.survivor() == "aivan", msg_prefix + ": default survivor aivan")
	_check(SaveService.mode() == "solo", msg_prefix + ": default mode solo")
	_check(not SaveService.intro_seen() and not SaveService.crash_story_seen() and not SaveService.crash_site_seen() and not SaveService.story_complete(), msg_prefix + ": story/intro flags cleared")
	_check(SaveService.intro_lesson_page() == 0, msg_prefix + ": intro lesson page 0")
	_check(SaveService.group_players().is_empty(), msg_prefix + ": group cleared")
	_check(not SaveService.transition_acknowledged("test_transition"), msg_prefix + ": transitions cleared")
	_check(String(SaveService.setting("rank")) == "Safe", msg_prefix + ": rank back to Safe")
	_check(SaveService.muted() == false, msg_prefix + ": muted back to default false")
	_check(SaveService.is_fresh(), msg_prefix + ": is_fresh() true")
	_check(SaveService.figure_total("simile") == 30 and Content.questions("simile").size() == 30, msg_prefix + ": simile content intact (30 questions)")
	_check(Content.questions("metaphor").size() == 30, msg_prefix + ": metaphor content intact (30)")
	_check(Content.questions("personification").size() == 30, msg_prefix + ": personification content intact (30)")

func _run_seed_and_reset() -> void:
	_seed_progress()
	_assert_progressive("seeded")
	# Open the REAL Settings screen and drive its reset-game dialog.
	var packed: PackedScene = load("res://scenes/settings/settings.tscn")
	var screen = packed.instantiate()
	add_child(screen)
	await get_tree().create_timer(0.6).timeout
	var reset_btn := screen.find_child("ResetGameButton", true, false) as Button
	_check(reset_btn != null, "settings: ResetGameButton present")
	if reset_btn == null:
		_finish()
		return
	reset_btn.emit_signal("pressed")
	await get_tree().create_timer(0.5).timeout
	var panel := screen.find_child("ResetGamePanel", true, false)
	_check(panel != null, "dialog: ResetGamePanel opens on press")
	var cancel_btn := screen.find_child("ResetGameCancelButton", true, false) as Button
	var confirm_btn := screen.find_child("ResetGameConfirmButton", true, false) as Button
	_check(cancel_btn != null and confirm_btn != null, "dialog: CANCEL and RESET GAME buttons present")
	# CANCEL must preserve everything.
	if cancel_btn != null:
		cancel_btn.emit_signal("pressed")
		await get_tree().create_timer(0.5).timeout
		_check(screen.find_child("ResetGamePanel", true, false) == null, "cancel: panel closes")
		_assert_progressive("after cancel")
	# Reopen and CONFIRM via the real button. Guard the scene swap so the
	# test scene survives; reset_entire_game() runs before change_scene.
	reset_btn.emit_signal("pressed")
	await get_tree().create_timer(0.5).timeout
	var confirm2 := screen.find_child("ResetGameConfirmButton", true, false) as Button
	_check(confirm2 != null, "dialog: confirm button present on second open")
	if confirm2 != null:
		screen.set("_transitioning", true)
		confirm2.emit_signal("pressed")
		await get_tree().create_timer(0.3).timeout
	_assert_fresh("after confirm")
	# Flow transient state cleared by the confirm handler.
	_check(Flow.figure == "simile" and Flow.session_index == 1 and Flow.entry_level == 0 and not Flow.crash_intro_pending, "flow: transient navigation reset")
	# Persist the verify marker so the next process run verifies restart.
	var f := FileAccess.open(MARKER, FileAccess.WRITE)
	if f:
		f.store_string("reset done\n")
		f.close()
	_finish()

func _run_verify() -> void:
	# Fresh process, QA profile, NO --qa-fresh-reset: state must be fresh
	# purely from what is on disk.
	_assert_fresh("after restart")
	_finish()

func _finish() -> void:
	print("RESULT: %d passed, %d failed" % [_passes, _fails])
	get_tree().quit(1 if _fails > 0 else 0)
