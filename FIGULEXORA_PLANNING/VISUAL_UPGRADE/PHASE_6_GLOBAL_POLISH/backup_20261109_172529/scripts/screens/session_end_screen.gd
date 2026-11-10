class_name SessionEndScreen
extends FigulexoraScreen
## Session End (2D): congratulations + stats; story bridges; routes per client flow.
## Figure-completion transitions use AdventureTransitionModal (overlay) per client UX.

var _sess: Dictionary = {}
var _revisit := false
var _modal_layer: CanvasLayer
var _transition_modal: Control = null

func _ready() -> void:
	super()
	_sess = Flow.session()
	if _sess.is_empty():
		Flow.set_session(1)
		_sess = Flow.session()
	var sid := String(_sess.get("id", ""))
	_revisit = sid != "" and SaveService.ending_seen(sid) and SaveService.session_complete(_sess)
	var env := String(_sess.get("environment", "jungle"))
	var bg := "res://assets/art/backgrounds/bg_map_%s_v2.svg" % env
	if not ResourceLoader.exists(bg):
		bg = "res://assets/art/backgrounds/bg_map_%s.svg" % env
	if not ResourceLoader.exists(bg):
		bg = "res://assets/art/backgrounds/bg_ending_v2.svg"
	if not ResourceLoader.exists(bg):
		bg = "res://assets/art/backgrounds/bg_ending.svg"
	add_backdrop(bg)
	add_scrim(0.58)
	AudioManager.play_complete()
	if sid != "":
		SaveService.mark_ending_seen(sid)
	_modal_layer = CanvasLayer.new()
	_modal_layer.name = "ModalLayer"
	_modal_layer.layer = 20
	add_child(_modal_layer)
	_build()

func _build() -> void:
	var points_now := SaveService.active_points()
	var points_earned := maxi(0, points_now - int(Flow.session_points_start))
	var hearts_left := maxi(0, int(Flow.session_hearts_left))
	var correct_answers := maxi(0, int(Flow.session_correct))

	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 70)
	margin.add_theme_constant_override("margin_right", m.right + 70)
	margin.add_theme_constant_override("margin_top", m.top + 20)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 20)
	add_child(margin)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)

	var chip_row := HBoxContainer.new()
	chip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	chip_row.add_child(UIKit.make_chip("SESSION %d COMPLETE" % int(_sess.get("number", 1)), UIKit.YELLOW, 22))
	column.add_child(chip_row)

	var heading := "Session Complete!" if _revisit else "Amazing work, Explorer!"
	var head := UIKit.make_display(heading, 54, UIKit.WHITE)
	head.add_theme_color_override("font_outline_color", Color(0.02, 0.08, 0.18, 0.75))
	head.add_theme_constant_override("outline_size", 14)
	column.add_child(head)

	var ending: Dictionary = _sess.get("ending", {})
	var ending_title := String(ending.get("title", ""))
	if ending_title != "" and ending_title != heading:
		column.add_child(UIKit.make_label(ending_title, 28, UIKit.YELLOW))

	# Results card
	var card := UIKit.make_card(Color("transparent"), UIKit.RADIUS_LG)
	var cstyle := UIKit.style_card(UIKit.RADIUS_LG)
	cstyle.content_margin_left = 40
	cstyle.content_margin_right = 40
	cstyle.content_margin_top = 28
	cstyle.content_margin_bottom = 28
	card.add_theme_stylebox_override("panel", cstyle)
	card.custom_minimum_size = Vector2(1180, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	card.add_child(v)

	var stats := HBoxContainer.new()
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 14)
	v.add_child(stats)
	stats.add_child(_stat_tile("POINTS EARNED", "★ %d" % points_earned, UIKit.GOLD))
	stats.add_child(_stat_tile("HEARTS LEFT", "♥ %d" % hearts_left, UIKit.RED))
	stats.add_child(_stat_tile("CORRECT", str(correct_answers), UIKit.JUNGLE))
	stats.add_child(_stat_tile("TOTAL POINTS", "★ %d" % points_now, UIKit.BLUE))

	var ending_lines: Array = ending.get("lines", [])
	if not ending_lines.is_empty():
		v.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(0, 168)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		v.add_child(scroll)
		var ev := VBoxContainer.new()
		ev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ev.add_theme_constant_override("separation", 10)
		scroll.add_child(ev)
		for line in ending_lines:
			ev.add_child(UIKit.wrap_label(String(line), 23, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))

	var is_final := _is_mastery_finale()
	var next_btn := UIKit.make_button("FINISH" if is_final else "NEXT", "orange", 34)
	next_btn.name = "FinishButton" if is_final else "NextButton"
	next_btn.custom_minimum_size = Vector2(520, 100)
	next_btn.pressed.connect(_on_next)
	column.add_child(next_btn)

func _stat_tile(label_text: String, value_text: String, accent: Color) -> PanelContainer:
	var tile := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(accent.r, accent.g, accent.b, 0.10)
	box.border_color = Color(accent.r, accent.g, accent.b, 0.28)
	box.set_border_width_all(2)
	box.set_corner_radius_all(UIKit.RADIUS_MD)
	box.content_margin_left = 26
	box.content_margin_right = 26
	box.content_margin_top = 14
	box.content_margin_bottom = 14
	tile.add_theme_stylebox_override("panel", box)
	tile.custom_minimum_size = Vector2(250, 0)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)
	tile.add_child(col)
	col.add_child(UIKit.make_label(label_text, 14, accent.darkened(0.30)))
	col.add_child(UIKit.make_display(value_text, 34, accent.darkened(0.28)))
	return tile

func UIColor(c: Color) -> Color:
	return c.lerp(UIKit.MUTED, 0.25)

func _is_mastery_finale() -> bool:
	var figure := String(_sess.get("figure", ""))
	return figure == "mastery" and Progress.mission_complete("mastery")

func _transition_for_figure_completion(figure: String) -> Dictionary:
	# Returns {id, cfg, next_scene, figure_target?, session_target?} for genuine completion only.
	# Content sourced from sessions.json endings / approved story bridges (no invented copy).
	if figure == "simile" and Progress.mission_complete("simile"):
		var s3 := Content.session(3)
		var end: Dictionary = s3.get("ending", {})
		var lines: Array = end.get("lines", [])
		var body := "\n\n".join(PackedStringArray(lines)) if not lines.is_empty() else String(Content.story_intro("car_breakdown").get("body", ""))
		return {
			"id": "simile_to_metaphor",
			"next_scene": "res://scenes/world_map/world_map.tscn",
			"cfg": {
				"title": "Congratulations, Explorer!",
				"subtitle": "Simile Mission Complete",
				"banner": "JUNGLE TRAIL CLEARED",
				"body": body,
				"primary_text": String(end.get("next_label", "START METAPHOR ADVENTURE")),
				"secondary_text": "LATER",
				"show_secondary": true,
				"show_hero": "true",
			}
		}
	if figure == "metaphor" and Progress.mission_complete("metaphor"):
		var s6 := Content.session(6)
		var end: Dictionary = s6.get("ending", {})
		var lines: Array = end.get("lines", [])
		var body := "\n\n".join(PackedStringArray(lines)) if not lines.is_empty() else String(Content.story_intro("metaphor_complete").get("body", ""))
		return {
			"id": "metaphor_to_personification",
			"next_scene": "res://scenes/world_map/world_map.tscn",
			"cfg": {
				"title": "Amazing Work, Explorer!",
				"subtitle": "Metaphor Mission Complete",
				"banner": "TAGBINA RIVER CROSSED",
				"body": body,
				"primary_text": String(end.get("next_label", "START PERSONIFICATION")),
				"secondary_text": "LATER",
				"show_secondary": true,
				"show_hero": "true",
			}
		}
	if figure == "personification" and Progress.mission_complete("personification"):
		var s9 := Content.session(9)
		var end: Dictionary = s9.get("ending", {})
		var lines: Array = end.get("lines", [])
		var body := "\n\n".join(PackedStringArray(lines)) if not lines.is_empty() else String(Content.story_intro("map_damaged").get("body", ""))
		return {
			"id": "personification_to_mastery",
			"next_scene": "res://scenes/world_map/world_map.tscn",
			"cfg": {
				"title": "Fantastic, Explorer!",
				"subtitle": "Personification Mission Complete",
				"banner": "REPAIR MISSION COMPLETE",
				"body": body,
				"primary_text": String(end.get("next_label", "START MASTERY")),
				"secondary_text": "LATER",
				"show_secondary": true,
				"show_hero": "true",
			}
		}
	if figure == "mastery" and Progress.mission_complete("mastery"):
		var s10 := Content.session(10)
		var end: Dictionary = s10.get("ending", {})
		var lines: Array = end.get("lines", [])
		var body := "\n\n".join(PackedStringArray(lines)) if not lines.is_empty() else String(Content.story_intro("final_congrats").get("body", ""))
		return {
			"id": "mastery_complete",
			# Preserve existing final_congrats routing target (Home) for compatibility; finale remains available.
			"next_scene": "res://scenes/home/home.tscn",
			"cfg": {
				"title": "Congratulations, Explorer!",
				"subtitle": "The Journey Home Is Complete!",
				"banner": "TAGONGON LANGUAGE EXPLORER",
				"body": body,
				"primary_text": String(end.get("next_label", "FINISH")) if String(end.get("next_label", "")) != "" else "FINISH",
				"secondary_text": "HOME",
				"show_secondary": true,
				"show_hero": "true",
			}
		}
	return {}

func _show_transition_modal(transition: Dictionary) -> void:
	if _transition_modal and is_instance_valid(_transition_modal):
		return
	var modal: Node = null
	# Prefer class_name instance; fall back to script attach.
	if ClassDB.class_exists("AdventureTransitionModal") or ResourceLoader.exists("res://scripts/ui/adventure_transition_modal.gd"):
		var scr := load("res://scripts/ui/adventure_transition_modal.gd") as GDScript
		if scr:
			modal = Control.new()
			modal.set_script(scr)
	if modal == null:
		_fallback_story_intro(String(_sess.get("figure", "")))
		return
	_transition_modal = modal as Control
	if _transition_modal.has_method("configure"):
		_transition_modal.call("configure", transition.get("cfg", {}))
	else:
		_fallback_story_intro(String(_sess.get("figure", "")))
		return
	_transition_modal.set_meta("atm_transition", transition)
	_modal_layer.add_child(_transition_modal)
	if _transition_modal.has_signal("primary_pressed"):
		_transition_modal.connect("primary_pressed", Callable(self, "_on_transition_primary"))
	if _transition_modal.has_signal("secondary_pressed"):
		_transition_modal.connect("secondary_pressed", Callable(self, "_on_transition_secondary"))
	if _transition_modal.has_signal("closed"):
		_transition_modal.connect("closed", Callable(self, "_on_transition_closed"))

func _current_transition() -> Dictionary:
	if _transition_modal and is_instance_valid(_transition_modal) and _transition_modal.has_meta("atm_transition"):
		return _transition_modal.get_meta("atm_transition")
	return {}

func _on_transition_primary() -> void:
	var t := _current_transition()
	var tid := String(t.get("id", ""))
	if tid != "":
		SaveService.acknowledge_transition(tid)
	var next := String(t.get("next_scene", "res://scenes/world_map/world_map.tscn"))
	if _transition_modal and is_instance_valid(_transition_modal):
		_transition_modal.queue_free()
	_transition_modal = null
	Flow.entry_level = 0
	Flow.clear_story_route()
	# Prepare figure/session context for next adventure when applicable.
	if tid == "simile_to_metaphor":
		Flow.figure = "metaphor"; Flow.set_session(4); Flow.entry_level = 0
	elif tid == "metaphor_to_personification":
		Flow.figure = "personification"; Flow.set_session(7); Flow.entry_level = 0
	elif tid == "personification_to_mastery":
		Flow.figure = "mastery"; Flow.set_session(10); Flow.entry_level = 0
	elif tid == "mastery_complete":
		SaveService.set_story_complete(true)
	change_scene(next)

func _on_transition_secondary() -> void:
	# Close without acknowledging the next-adventure intro; completion state remains genuine.
	# Player can return from world map/home context; modal may reappear on next eligible session-end visit.
	if _transition_modal and is_instance_valid(_transition_modal):
		_transition_modal.queue_free()
	_transition_modal = null
	Flow.entry_level = 0
	Flow.clear_story_route()
	change_scene("res://scenes/world_map/world_map.tscn")

func _on_transition_closed() -> void:
	if _transition_modal and is_instance_valid(_transition_modal):
		_transition_modal.queue_free()
	_transition_modal = null

func _fallback_story_intro(figure: String) -> void:
	# Compatibility fallback (should not trigger in normal builds).
	if figure == "mastery" and Progress.mission_complete("mastery"):
		Flow.story_intro_id = "final_congrats"; Flow.story_next_scene = "res://scenes/home/home.tscn"
	elif figure == "simile" and Progress.mission_complete("simile"):
		Flow.story_intro_id = "car_breakdown"; Flow.story_next_scene = "res://scenes/world_map/world_map.tscn"
	elif figure == "metaphor" and Progress.mission_complete("metaphor"):
		Flow.story_intro_id = "metaphor_complete"; Flow.story_next_scene = "res://scenes/world_map/world_map.tscn"
	elif figure == "personification" and Progress.mission_complete("personification"):
		Flow.story_intro_id = "map_damaged"; Flow.story_next_scene = "res://scenes/world_map/world_map.tscn"
	else:
		Flow.clear_story_route(); change_scene("res://scenes/world_map/world_map.tscn"); return
	change_scene("res://scenes/story/story_intro.tscn")

func _on_next() -> void:
	AudioManager.play_select()
	Flow.entry_level = 0
	var figure := String(_sess.get("figure", Flow.figure))
	var transition := _transition_for_figure_completion(figure)
	if not transition.is_empty():
		var tid := String(transition.get("id", ""))
		# Show modal unless already acknowledged (no repeat after ack). Genuine completion only.
		if tid != "" and not SaveService.transition_acknowledged(tid):
			_show_transition_modal(transition)
			return
		# Already acknowledged: proceed to next destination without repeating modal.
		SaveService.acknowledge_transition(tid)
		_on_transition_primary_for_data(transition)
		return
	Flow.clear_story_route()
	change_scene("res://scenes/world_map/world_map.tscn")

func _on_transition_primary_for_data(t: Dictionary) -> void:
	# Reuse navigation logic when modal is skipped due to prior acknowledgement.
	_transition_modal = Control.new() # temporary carrier for _current_transition pattern not needed
	_transition_modal.set_meta("atm_transition", t)
	_on_transition_primary()
