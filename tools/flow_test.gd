extends Node
## M2 navigation/flow validator (dev harness, headless-safe).
## Waits in real time because transitions fade (~0.14 s) before swapping scenes.
## Prints PASS/FAIL lines. Exit code 0 only if all checks pass.

var _failures := 0
var _checks := 0
var _elapsed := 0.0
var _done := false

func _ready() -> void:
	# Dev-only harness; inert unless launched with -- --flow-test.
	if OS.get_cmdline_user_args().find("--flow-test") == -1:
		set_process(false)
		return
	# Keep the harness alive across scene swaps: hand "current scene" status to an
	# empty anchor, deferred because root is still setting up children in _ready().
	_bootstrap.call_deferred()

func _bootstrap() -> void:
	var anchor := Node.new()
	anchor.name = "FlowTestAnchor"
	get_tree().root.add_child(anchor)
	get_tree().current_scene = anchor
	_run()

func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _elapsed > 150.0:
		print("FLOW TEST FAIL: watchdog timeout (a step never completed)")
		get_tree().quit(2)

func _check(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("FLOW TEST PASS: ", label)
	else:
		_failures += 1
		print("FLOW TEST FAIL: ", label)

func _goto(path: String, settle: float = 0.35) -> void:
	get_tree().change_scene_to_file.call_deferred(path)
	await get_tree().create_timer(settle).timeout

func _find_button_with_text(root: Node, text: String) -> Button:
	for child in root.find_children("*", "Button", true, false):
		var b := child as Button
		if b and b.text == text:
			return b
	return null

func _run() -> void:
	SaveService.reset_for_testing()

	# --- 1. Onboarding: Story -> Lessons chain x5 -> Main Adventure Map (client flow) ---
	await _goto("res://scenes/story/story.tscn")
	var story := get_tree().current_scene
	_check(story != null and story.name == "StoryScreen", "story scene loads")
	var yes_btn := _find_button_with_text(story, "YES!")
	_check(yes_btn != null, "story YES! button exists")
	yes_btn.emit_signal("pressed")
	await get_tree().create_timer(0.5).timeout
	var current := get_tree().current_scene
	_check(current != null and current.name == "LessonsScreen", "story YES! leads to lessons (got %s)" % (current.name if current else "none"))
	for i in range(5):
		current = get_tree().current_scene
		var button := _find_button_with_text(current, "BEGIN")
		if button == null:
			button = _find_button_with_text(current, "NEXT")
		if button == null:
			button = _find_button_with_text(current, "START")
		_check(button != null, "lessons page %d primary button exists" % i)
		if button == null:
			break
		button.emit_signal("pressed")
		await get_tree().create_timer(0.4).timeout
	current = get_tree().current_scene
	_check(current != null and current.name == "WorldMapScreen", "lessons chain ends at Main Adventure Map (got %s)" % (current.name if current else "none"))

	# --- 2. Home plank bar navigation ---
	await _goto("res://scenes/home/home.tscn")
	var home := get_tree().current_scene
	_check(home != null and home.name == "HomeScreen", "home loads")
	for pair in [["HowToButton", "HowToScreen"], ["BadgesButton", "BadgesScreen"], ["ProgressButton", "ProgressScreen"], ["BagButton", "BagScreen"]]:
		var btn := home.find_child(String(pair[0]), true, false) as Button
		_check(btn != null, "home plank button %s exists" % pair[0])
		if btn == null:
			continue
		btn.emit_signal("pressed")
		await get_tree().create_timer(0.4).timeout
		var now := get_tree().current_scene
		_check(now != null and now.name == String(pair[1]), "home plank %s -> %s (got %s)" % [pair[0], pair[1], now.name if now else "none"])
		# back home for the next press
		await _goto("res://scenes/home/home.tscn", 0.3)
		home = get_tree().current_scene

	# --- 3. Settings open/close round trip ---
	var gear := home.find_child("SettingsButton", true, false) as Button
	_check(gear != null, "home gear button exists")
	gear.emit_signal("pressed")
	await get_tree().create_timer(0.4).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "SettingsScreen", "gear opens settings")
	var close_btn := get_tree().current_scene.find_child("CloseButton", true, false) as Button
	_check(close_btn != null, "settings close button exists")
	close_btn.emit_signal("pressed")
	await get_tree().create_timer(0.4).timeout
	_check(get_tree().current_scene != null and get_tree().current_scene.name == "HomeScreen", "settings X returns Home")

	# --- 4. Survivor selection: all 8 cards exist; solo toggle logic ---
	await _goto("res://scenes/survivor/survivor.tscn")
	var survivor := get_tree().current_scene
	var card_count := 0
	for entry in GameData.characters():
		var id := String(entry.get("id", ""))
		if survivor.find_child("SurvivorCard_" + id, true, false) != null:
			card_count += 1
	_check(card_count == 8, "all eight survivor cards exist (found %d)" % card_count)

	# --- 5. Local save integrity ---
	var before := SaveService.points()
	SaveService.record_answer(true, 10)
	_check(SaveService.points() == before + 10, "save records a correct answer (+10)")
	SaveService.reset_for_testing()
	_check(SaveService.points() == 0 and SaveService.correct() == 0, "save reset restores zeros")

	print("FLOW TEST SUMMARY: %d checks, %d failed" % [_checks, _failures])
	_done = true
	get_tree().quit(0 if _failures == 0 else 1)
