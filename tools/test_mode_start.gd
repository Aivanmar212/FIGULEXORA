extends FigulexoraScreen
## FIGULEXORA TESTING MODE launcher (QA profile only — never touches the
## production save). Launch with:
##   Godot --path D:\FIGURIXORA res://tools/test_mode_start.tscn \
##        -- --qa-fresh-profile --qa-unlock-all
## (The bundled engine in this repo: .\.tools\Godot_v4.7.2-stable_win64.exe)
##
## What it does:
##  - Refuses to seed unless the isolated QA profile is active.
##  - Seeds the QA save so EVERYTHING is openable for exploration: intro +
##    Crash Site seen, every session LEARN/EXPLORE gate passed, all 95 levels
##    cleared via the real SaveService.complete_level() (points + badges
##    evaluated by the game itself), plus every catalog badge awarded.
##  - Shows a TEST MODE status panel; the World Map profile panel also shows
##    a "TEST MODE — ALL UNLOCKED" chip while the QA profile is active.
## Normal (production) progression code and save data are not modified:
## without --qa-fresh-profile this launcher is inert, and all unlocks live
## only in user://figulexora_qa_fresh.cfg.

var _status_label: Label = null
var _buttons: Array[Button] = []


func _ready() -> void:
	super()
	add_backdrop("res://assets/art/backgrounds/bg_fantasy_page.svg")
	add_scrim(0.35)
	AudioManager.play_open()
	AudioManager.play_context("menu")

	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 40)
	margin.add_theme_constant_override("margin_right", m.right + 40)
	margin.add_theme_constant_override("margin_top", m.top + 24)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 24)
	add_child(margin)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_child(center)
	var panel := UIKit.make_game_card(UIKit.GOLD, UIKit.RADIUS_LG)
	panel.custom_minimum_size = Vector2(920, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)

	box.add_child(UIKit.make_display("FIGULEXORA — TESTING MODE", 34, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(UIKit.make_label("QA profile only · production save untouched · everything unlocked for exploration", 18, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))

	var qa_active := SaveService.is_qa_profile()
	if not qa_active:
		box.add_child(UIKit.make_label("QA profile is NOT active — relaunch with:\n--qa-fresh-profile --qa-unlock-all", 20, UIKit.RED, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		_seed_test_profile()
	box.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))

	_status_label = UIKit.wrap_label(_status_text(), 20, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(_status_label)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	_add_button(row, "ENTER WORLD MAP — ALL UNLOCKED", "res://scenes/world_map/world_map.tscn", qa_active)
	_add_button(row, "START AT SPLASH (FULL FLOW)", "res://scenes/splash/splash.tscn", qa_active)

	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 14)
	box.add_child(row2)
	var reset_btn := UIKit.make_button("RESET TEST PROFILE & RESEED", "light", 20)
	reset_btn.name = "ResetTestButton"
	reset_btn.disabled = not qa_active
	reset_btn.pressed.connect(_on_reset)
	row2.add_child(reset_btn)
	_buttons.append(reset_btn)

	box.add_child(UIKit.wrap_label("In test mode every mission map, session hub, level, badge and menu is open. Replay any level from its mission map node. The World Map profile panel shows a TEST MODE chip while this profile is active.", 18, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))


func _add_button(parent: Container, text: String, target: String, enabled: bool) -> void:
	var b := UIKit.make_button(text, "orange", 22)
	b.name = "EnterButton_" + target.get_file().get_basename()
	b.custom_minimum_size = Vector2(430, 104)
	b.disabled = not enabled
	b.pressed.connect(func(): change_scene(target))
	parent.add_child(b)
	_buttons.append(b)


func _on_reset() -> void:
	AudioManager.play_select()
	SaveService.reset_for_testing()
	_seed_test_profile()
	if _status_label:
		_status_label.text = _status_text()
	show_toast("Test profile reset and reseeded — everything unlocked again.")


func _status_text() -> String:
	if not SaveService.is_qa_profile():
		return "Status: QA profile inactive (production mode)."
	var cleared := Progress.total_cleared()
	var total := Progress.total_questions()
	var earned := 0
	for b in GameData.badges():
		if SaveService.badge_earned(String(b.get("id", ""))):
			earned += 1
	return "Status: TEST MODE ACTIVE\nLevels cleared: %d / %d · Badges earned: %d / %d · Points: %d" % [
		cleared, total, earned, GameData.badges().size(), SaveService.active_points()]


## Idempotent full-unlock seed for the QA profile only. The same seed also
## runs automatically at boot (SaveService) whenever the game is launched
## with --qa-fresh-profile --qa-unlock-all, from any entry scene.
func _seed_test_profile() -> void:
	SaveService.seed_qa_unlock_all()
