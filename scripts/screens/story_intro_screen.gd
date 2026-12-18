extends FigulexoraScreen
## Crash Site — "THE PLANE CRASH" (Client brief: story introduction + FIRST mini-lesson).
##
## The Crash Site is the official story introduction of FIGULEXORA and the first
## learning moment of the adventure. It is NOT a game: no quiz, no scoring, no
## mandatory challenge. It plays out as: cinematic story dialogue (narrator +
## the selected adventurer) -> integrated first language lesson (SIMILE) ->
## a completion message -> CONTINUE ADVENTURE onward to the designated next
## location (world map redirects new players into the intro curriculum).
##
## Selected character comes exclusively from the Player Character Manager, so
## the Crash Site always shows the survivor picked at Survivor Selection.
##
## Legacy bridges (car_breakdown / map_damaged / metaphor_complete /
## final_congrats and other ids) keep the previous single-panel presentation.
##
## Node contracts (story/qa harnesses): StoryIntroScreen root; BackButton
## ("BACK TO MAP"); PrevButton/NextButton; ContinueStoryButton folded into
## NextButton label; ContinueAdventureButton (terminal, gold); StoryHero;
## PageDots; LetterboxPanel (story phase) / JournalPanel (lesson+complete).

const BG := "res://assets/art/backgrounds/bg_crash_site.svg"
const BG_STORM := "res://assets/art/backgrounds/bg_story_storm.svg"
const SCRIM := 0.40

# ------------------------------------------------------------------ content
# {speaker, is_character, text, pose} — pose drives the illustrated host's
# ambient gesture (point / think / react_good). Character lines are attributed
# to the selected survivor (PlayerCharacter.title()).
const STORY_PAGES := [
	{"speaker": "CHAPTER ONE", "text": "A storm. A torn map. A valley that swallowed the sun. This is the story of the expedition that never arrived — and of the words that will guide you home.", "pose": "static", "art": "storm", "chapter": true},
	{"speaker": "NARRATOR", "text": "The forecast said clear skies. The storm had other plans. One moment you were above the clouds — the next, the valley of Tagongon swallowed your sky.", "pose": "static", "art": "storm"},
	{"speaker": "NARRATOR", "text": "The expedition plane fought the wind over the jungle of Surigao del Sur… and lost. It came down in the heart of Tagongon.", "pose": "static", "art": "storm"},
	{"speaker": "", "text": "…Everyone out! Check! …Everybody's safe. That's what matters. We made it.", "pose": "react_good", "character": true, "art": "crash"},
	{"speaker": "NARRATOR", "text": "No one was seriously hurt — but the aircraft is wrecked, the radio is dead, and the path home is far from easy.", "pose": "think", "art": "crash"},
	{"speaker": "", "text": "The map is torn. The compass spins. And this… this place doesn't appear on any chart we've ever seen.", "pose": "think", "character": true, "art": "crash"},
	{"speaker": "NARRATOR", "text": "Tagongon — steamy jungle, glassy rivers, ruins older than the roads that brought you here. The vehicle meant to carry you home is bent beyond repair.", "pose": "static", "art": "crash"},
	{"speaker": "NARRATOR", "text": "Scattered in the grass, you find the expedition's Language Guide — its cover dented, its pages intact. It may be worth more than the plane now.", "pose": "point", "art": "crash", "guide": true},
	{"speaker": "", "text": "We are not going to wait for rescue. We're going to walk out of here — one challenge at a time.", "pose": "point", "character": true, "art": "crash"},
	{"speaker": "NARRATOR", "text": "The way home winds through missions and trials — through similes, metaphors and personifications woven into the wild itself.", "pose": "static", "art": "crash"},
	{"speaker": "", "text": "Then it starts with this — the first words of the wild. SIMILE. It will make every step after this one easier.", "pose": "react_good", "character": true, "art": "crash"},
]

const EXAMPLES := [
	{"quote": "Her smile is like the sun.", "note": "A smile compared to the sun — both give warmth and light."},
	{"quote": "The river winds like a silver ribbon.", "note": "The river's shining, winding course compared to a ribbon."},
	{"quote": "He is as brave as a lion.", "note": "Courage compared to a lion — fearless and proud."},
	{"quote": "The jungle whispered like soft rain.", "note": "The forest's hush compared to gentle, steady rain."},
]

# Journal lesson pages: 0 definition · 1 characteristics · 2 examples · 3 recap
const LESSON_PAGES := 4
const RECAP_LINE := "SIMILE — comparing two different things using LIKE or AS."

# Global pager: 10 story pages -> 4 lesson pages -> complete
enum Phase { STORY, LESSON, COMPLETE }
var _phase: int = Phase.STORY
var _page := 0

var _hero: Control
var _hero_caption: Label
var _letterbox: PanelContainer
var _journal: PanelContainer
var _speaker_chip: PanelContainer
var _speaker_label: Label
var _body_label: Label
var _dots_row: HBoxContainer
var _dots: Array[PanelContainer] = []
var _prev_btn: Button
var _next_btn: Button
var _back_map: Button
var _journal_body: VBoxContainer
var _journal_prev: Button
var _journal_next: Button
var _journal_index: Label
var _backdrop: TextureRect
var _guide_overlay: Control

func _ready() -> void:
	super()
	_backdrop = add_backdrop(BG)
	add_scrim(SCRIM)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_build_header()
	_build_hero()
	_build_letterbox()
	_build_journal()
	_build_guide_overlay()
	if Flow.story_intro_id != "" and Flow.story_intro_id != "plane_crash":
		# Legacy narrative bridges keep the previous single-panel presentation.
		_build_legacy_bridge()
		return
	_show_story_page(0, true)

# ================================================================= builders
func _build_header() -> void:
	var m := safe_margins()
	var head := VBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.anchor_left = 0.0; head.anchor_top = 0.0; head.anchor_right = 0.70; head.anchor_bottom = 0.0
	head.offset_left = m.left + 22; head.offset_top = m.top + 12
	head.offset_right = -12; head.offset_bottom = m.top + 116
	head.add_theme_constant_override("separation", 3)
	add_child(head)
	var chip := UIKit.make_stat_chip_dark("CHAPTER 1 · CRASH SITE", UIKit.YELLOW, 15)
	chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	head.add_child(chip)
	var title := UIKit.make_outlined("THE PLANE CRASH", 38, UIKit.WHITE, Color(0.02, 0.08, 0.18))
	title.add_theme_constant_override("outline_size", 10)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_child(title)

func _build_hero() -> void:
	var hero := load("res://scripts/characters/illustrated_host.gd").new() as Control
	_hero = hero
	_hero.name = "StoryHero"
	_hero.anchor_left = 0.0
	_hero.anchor_top = 0.0
	_hero.anchor_right = 0.42
	_hero.anchor_bottom = 1.0
	_hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero.set_character(PlayerCharacter.id())
	add_child(_hero)
	# Selected survivor caption — the chosen adventurer stays named on screen.
	var cap := UIKit.make_stat_chip_dark(PlayerCharacter.title().to_upper(), UIKit.YELLOW, 16)
	cap.name = "SurvivorCaption"
	cap.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	cap.offset_left = 30.0
	cap.offset_top = -330.0
	cap.offset_right = 420.0
	cap.offset_bottom = -288.0
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cap)

# ------------------------------------------- floating Language Guide overlay
func _build_guide_overlay() -> void:
	var card := PanelContainer.new()
	card.name = "GuideOverlay"
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.offset_left = -160
	card.offset_top = -190
	card.offset_right = 160
	card.offset_bottom = -10
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#FFF6DE")
	st.border_color = Color("#C9A24B")
	st.set_border_width_all(4)
	st.set_corner_radius_all(18)
	st.shadow_color = Color(1.0, 0.85, 0.35, 0.75)
	st.shadow_size = 46
	st.content_margin_left = 26; st.content_margin_right = 26
	st.content_margin_top = 18; st.content_margin_bottom = 18
	card.add_theme_stylebox_override("panel", st)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 4)
	card.add_child(col)
	col.add_child(UIKit.make_display("◆", 30, Color("#C9A24B"), HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.make_display("THE LANGUAGE", 24, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.make_display("GUIDE", 24, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.make_label("WORDS THAT OPEN EVERY DOOR", 13, Color("#B07A12"), HORIZONTAL_ALIGNMENT_CENTER))
	_guide_overlay = card
	add_child(_guide_overlay)
	_guide_overlay.visible = false
	var tw := create_tween().set_loops()
	tw.tween_property(card, "position:y", 10.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(card, "position:y", 0.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _set_backdrop(which: String) -> void:
	if _backdrop == null:
		return
	var path := BG_STORM if which == "storm" else BG
	if ResourceLoader.exists(path):
		_backdrop.texture = load(path)

# ------------------------------------------------ letterbox (story phase)
func _build_letterbox() -> void:
	var m := safe_margins()
	_letterbox = PanelContainer.new()
	_letterbox.name = "LetterboxPanel"
	_letterbox.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_letterbox.offset_left = m.left + 14.0
	_letterbox.offset_right = -m.right - 14.0
	_letterbox.offset_top = -288.0
	_letterbox.offset_bottom = -m.bottom - 16.0
	_letterbox.mouse_filter = Control.MOUSE_FILTER_STOP
	_letterbox.add_theme_stylebox_override("panel", _cream_panel(30))
	add_child(_letterbox)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	_letterbox.add_child(col)

	# speaker row + dots
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	col.add_child(row)
	_speaker_chip = PanelContainer.new()
	var sstyle := StyleBoxFlat.new()
	sstyle.set_corner_radius_all(999)
	sstyle.content_margin_left = 18
	sstyle.content_margin_right = 18
	sstyle.content_margin_top = 6
	sstyle.content_margin_bottom = 6
	sstyle.bg_color = Color("#1B2B3C")
	sstyle.border_color = Color("#E2B96B")
	sstyle.set_border_width_all(2)
	_speaker_chip.add_theme_stylebox_override("panel", sstyle)
	_speaker_label = UIKit.make_display("NARRATOR", 17, Color("#FFE9B8"))
	_speaker_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_speaker_chip.add_child(_speaker_label)
	row.add_child(_speaker_chip)
	row.add_child(UIKit.make_spacer_h())
	_dots_row = HBoxContainer.new()
	_dots_row.name = "PageDots"
	_dots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_dots_row.add_theme_constant_override("separation", 7)
	row.add_child(_dots_row)
	for i in STORY_PAGES.size():
		var dot := PanelContainer.new()
		dot.custom_minimum_size = Vector2(14, 14)
		var dd := StyleBoxFlat.new()
		dd.bg_color = Color("#3E5265")
		dd.set_corner_radius_all(999)
		dot.add_theme_stylebox_override("panel", dd)
		_dots.append(dot)
		_dots_row.add_child(dot)

	_body_label = UIKit.wrap_label("", 22, UIKit.INK)
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_body_label)

	# controls
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 14)
	col.add_child(bottom)
	_back_map = UIKit.make_button("BACK TO MAP", "light", 19)
	_back_map.name = "BackButton"
	_back_map.custom_minimum_size = Vector2(220, 96)
	_back_map.pressed.connect(_on_back_to_map)
	bottom.add_child(_back_map)
	bottom.add_child(UIKit.make_spacer_h())
	_prev_btn = UIKit.make_button("‹  PREVIOUS", "light", 20)
	_prev_btn.name = "PrevButton"
	_prev_btn.custom_minimum_size = Vector2(220, 100)
	_prev_btn.pressed.connect(_on_prev)
	bottom.add_child(_prev_btn)
	_next_btn = UIKit.make_button("NEXT  ›", "orange", 24)
	_next_btn.name = "NextButton"
	_next_btn.custom_minimum_size = Vector2(340, 112)
	_next_btn.pressed.connect(_on_next)
	bottom.add_child(_next_btn)

# ------------------------------------------------ journal (lesson phase)
func _build_journal() -> void:
	var m := safe_margins()
	_journal = PanelContainer.new()
	_journal.name = "JournalPanel"
	_journal.anchor_left = 0.385
	_journal.anchor_top = 0.055
	_journal.anchor_right = 1.0
	_journal.anchor_bottom = 1.0
	_journal.offset_left = 0.0
	_journal.offset_top = 0.0
	_journal.offset_right = -(m.right + 18.0)
	_journal.offset_bottom = -(m.bottom + 18.0)
	_journal.mouse_filter = Control.MOUSE_FILTER_STOP
	_journal.add_theme_stylebox_override("panel", _cream_panel(34))
	add_child(_journal)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_journal.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	col.add_child(head)
	var chip := UIKit.make_stat_chip("MINI LESSON · FIRST WORDS", UIKit.YELLOW, 15)
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(chip)
	head.add_child(UIKit.make_spacer_h())
	_journal_index = UIKit.make_label("1 / 4", 17, UIKit.MUTED)
	_journal_index.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(_journal_index)
	col.add_child(UIKit.make_divider(Color(0.79, 0.70, 0.53, 0.65), 2))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	_journal_body = VBoxContainer.new()
	_journal_body.name = "JournalBody"
	_journal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_journal_body.add_theme_constant_override("separation", 12)
	scroll.add_child(_journal_body)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 12)
	col.add_child(bottom)
	var jback := UIKit.make_button("BACK TO MAP", "light", 17)
	jback.name = "BackButton"
	jback.custom_minimum_size = Vector2(200, 96)
	jback.pressed.connect(_on_back_to_map)
	bottom.add_child(jback)
	bottom.add_child(UIKit.make_spacer_h())
	_journal_prev = UIKit.make_button("‹  BACK", "light", 19)
	_journal_prev.name = "PrevButton"
	_journal_prev.custom_minimum_size = Vector2(200, 100)
	_journal_prev.pressed.connect(_on_prev)
	bottom.add_child(_journal_prev)
	_journal_next = UIKit.make_button("NEXT  ›", "orange", 22)
	_journal_next.name = "NextButton"
	_journal_next.custom_minimum_size = Vector2(280, 108)
	_journal_next.pressed.connect(_on_next)
	bottom.add_child(_journal_next)

	_journal.visible = false
	_letterbox.visible = true

func _cream_panel(pad: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1.0, 0.992, 0.965, 0.97)
	st.border_color = Color(0.12, 0.23, 0.37, 0.28)
	st.set_border_width_all(3)
	st.set_corner_radius_all(22)
	st.shadow_color = Color(0.02, 0.07, 0.15, 0.45)
	st.shadow_size = 30
	st.shadow_offset = Vector2(0, 16)
	st.content_margin_left = pad
	st.content_margin_right = pad
	st.content_margin_top = 20
	st.content_margin_bottom = 18
	return st

# ================================================================= flow
func _global_step() -> int:
	match _phase:
		Phase.STORY: return _page
		Phase.LESSON: return STORY_PAGES.size() + _page
		_: return STORY_PAGES.size() + LESSON_PAGES

func _go_to_step(s: int) -> void:
	if s < STORY_PAGES.size():
		_phase = Phase.STORY
		_page = s
		_show_story_page(_page)
	elif s < STORY_PAGES.size() + LESSON_PAGES:
		_phase = Phase.LESSON
		_page = s - STORY_PAGES.size()
		_show_lesson_page(_page)
	else:
		_phase = Phase.COMPLETE
		_page = 0
		_show_complete()

func _on_prev() -> void:
	var s := _global_step()
	if s <= 0:
		return
	AudioManager.play_click()
	_go_to_step(s - 1)

func _on_next() -> void:
	var s := _global_step()
	if s >= STORY_PAGES.size() + LESSON_PAGES:
		return
	AudioManager.play_select()
	_go_to_step(s + 1)

func _on_back_to_map() -> void:
	AudioManager.play_close()
	# Leaving before the ending does NOT mark the crash story seen —
	# the Crash Site re-opens the next time it is tapped.
	Flow.clear_story_route()
	change_scene("res://scenes/world_map/world_map.tscn")

func _on_continue_adventure() -> void:
	AudioManager.play_complete()
	var sid := Flow.story_intro_id if Flow.story_intro_id != "" else "plane_crash"
	if sid == "plane_crash":
		SaveService.set_crash_site_seen(true)
		SaveService.set_crash_story_seen(true)
	var dest := Flow.story_next_scene if Flow.story_next_scene != "" else "res://scenes/world_map/world_map.tscn"
	Flow.clear_story_route()
	if not ResourceLoader.exists(dest):
		dest = "res://scenes/world_map/world_map.tscn"
	change_scene(dest)

# ================================================================= story
func _show_story_page(idx: int, instant: bool = false) -> void:
	_letterbox.visible = true
	_journal.visible = false
	_page_apply_visibility(_letterbox, instant)
	var page: Dictionary = STORY_PAGES[idx]
	_set_backdrop(String(page.get("art", "crash")))
	if _guide_overlay:
		_guide_overlay.visible = bool(page.get("guide", false))
	var is_character := bool(page.get("character", false))
	var is_chapter := bool(page.get("chapter", false))
	var speaker := String(page.get("speaker", "NARRATOR")) if not is_character else PlayerCharacter.title().to_upper()
	_speaker_label.text = speaker
	_style_speaker(is_character or is_chapter)
	_body_label.text = String(page.get("text", ""))
	# cinematic page fade-in
	_body_label.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_body_label, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE)
	# progress dots
	for i in _dots.size():
		var active := i <= idx
		var st := _dots[i].get_theme_stylebox("panel") as StyleBoxFlat
		st.bg_color = Color("#E2B96B") if active else Color("#3E5265")
	# buttons
	_prev_btn.disabled = idx == 0
	_prev_btn.modulate.a = 0.45 if idx == 0 else 1.0
	_next_btn.text = "CONTINUE STORY  ›" if idx == STORY_PAGES.size() - 1 else "NEXT  ›"
	_back_map.visible = idx == 0
	# character gesture
	var pose := String(page.get("pose", "static"))
	match pose:
		"point": _hero.call_deferred("play_point")
		"think": _hero.call_deferred("play_think")
		"react_good": _hero.call_deferred("play_react_good")
		_: pass

func _style_speaker(is_character: bool) -> void:
	var st := _speaker_chip.get_theme_stylebox("panel") as StyleBoxFlat
	if is_character:
		st.bg_color = Color("#E2B96B")
		st.border_color = Color("#8A5A08")
		_speaker_label.add_theme_color_override("font_color", Color("#3A2604"))
	else:
		st.bg_color = Color("#1B2B3C")
		st.border_color = Color("#E2B96B")
		_speaker_label.add_theme_color_override("font_color", Color("#FFE9B8"))

# ================================================================= lesson
func _show_lesson_page(idx: int) -> void:
	_letterbox.visible = false
	_journal.visible = true
	_refresh_journal_buttons(idx)
	_page_apply_visibility(_journal, false)
	for child in _journal_body.get_children():
		_journal_body.remove_child(child)
		child.queue_free()
	_journal_index.text = "%d / %d" % [idx + 1, LESSON_PAGES]
	match idx:
		0: _build_lesson_definition()
		1: _build_lesson_characteristics()
		2: _build_lesson_examples()
		_: _build_lesson_recap()

func _refresh_journal_buttons(idx: int) -> void:
	_journal_next.text = "CONTINUE  ›" if idx < LESSON_PAGES - 1 else "THE ENDING  ›"
	_journal_prev.text = "‹  BACK"

func _page_apply_visibility(panel: Control, instant: bool) -> void:
	if instant:
		panel.modulate.a = 1.0
		panel.scale = Vector2.ONE
		return
	panel.modulate.a = 0.0
	panel.scale = Vector2(0.965, 0.965)
	panel.pivot_offset = panel.size * 0.5
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(panel, "modulate:a", 1.0, 0.26).set_trans(Tween.TRANS_SINE)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _build_lesson_definition() -> void:
	_journal_body.add_child(UIKit.wrap_label("The Language Guide falls open to its first page — the words of the wild begin here.", 19, Color("#3E5265")))
	_journal_body.add_child(UIKit.make_display("SIMILE", 58, UIKit.NAVY))
	_journal_body.add_child(UIKit.make_label("comparing — with LIKE or AS", 21, Color("#B07A12")))
	var def := UIKit.make_card(Color("transparent"), UIKit.RADIUS_MD)
	var ds := def.get_theme_stylebox("panel") as StyleBoxFlat
	if ds:
		ds = ds.duplicate()
		ds.bg_color = Color("#FFF6DE")
		ds.border_color = Color("#E5C86A")
		ds.set_border_width_all(2)
		ds.content_margin_left = 20; ds.content_margin_right = 20
		ds.content_margin_top = 14; ds.content_margin_bottom = 14
		def.add_theme_stylebox_override("panel", ds)
	_journal_body.add_child(def)
	var dcol := VBoxContainer.new()
	dcol.add_theme_constant_override("separation", 6)
	def.add_child(dcol)
	dcol.add_child(UIKit.make_label("THE DEFINITION", 14, Color("#7A5208")))
	dcol.add_child(UIKit.wrap_label("A simile is a figure of speech that compares two different things using the words like or as.", 24, UIKit.INK))
	_journal_body.add_child(UIKit.make_label("WHY IT MATTERS", 14, Color("#7A5208")))
	_journal_body.add_child(UIKit.wrap_label("Similes turn a plain description into a picture. Compare the wild itself to things you know, and the unknown stops looking so strange. This is the first step to mastering the language of Tagongon — and the way home.", 20, UIKit.INK))

func _build_lesson_characteristics() -> void:
	_journal_body.add_child(UIKit.make_display("WHAT MAKES A SIMILE", 34, UIKit.NAVY))
	for point in [
		"It uses like or as — if neither word is there, it is not a simile.",
		"It compares two different things that share one striking quality.",
		"It paints a vivid picture — it shows the reader, it does not just tell.",
	]:
		var row := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#FBF3DC")
		st.border_color = Color("#E5C86A")
		st.set_border_width_all(2)
		st.set_corner_radius_all(16)
		st.content_margin_left = 18; st.content_margin_right = 18
		st.content_margin_top = 12; st.content_margin_bottom = 12
		row.add_theme_stylebox_override("panel", st)
		_journal_body.add_child(row)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 14)
		row.add_child(hb)
		var glyph := UIKit.make_display("◆", 22, Color("#C9A24B"))
		glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hb.add_child(glyph)
		var body := UIKit.wrap_label(point, 21, UIKit.INK)
		body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(body)
	_journal_body.add_child(UIKit.wrap_label("Field rule: find LIKE or AS first — the comparison is hiding right there.", 19, Color("#3E5265")))

func _build_lesson_examples() -> void:
	_journal_body.add_child(UIKit.make_display("HEARD ON THE TRAIL", 34, UIKit.NAVY))
	_journal_body.add_child(UIKit.make_label("Four similes you will meet along the way — each explained.", 18, UIKit.MUTED))
	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 12)
	_journal_body.add_child(grid)
	for pair in [ [0, 1], [2, 3] ]:
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.size_flags_stretch_ratio = 1.0
		col.add_theme_constant_override("separation", 12)
		grid.add_child(col)
		for i in pair:
			var ex: Dictionary = EXAMPLES[i]
			col.add_child(_example_card(ex))

func _example_card(ex: Dictionary) -> PanelContainer:
	var card := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#FFF6DE")
	st.border_color = Color("#C9A24B")
	st.set_border_width_all(2)
	st.set_corner_radius_all(16)
	st.content_margin_left = 16; st.content_margin_right = 16
	st.content_margin_top = 12; st.content_margin_bottom = 12
	st.shadow_color = Color(0.02, 0.07, 0.15, 0.22)
	st.shadow_size = 8
	st.shadow_offset = Vector2(0, 4)
	card.add_theme_stylebox_override("panel", st)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	card.add_child(col)
	var tag := UIKit.make_stat_chip("SIMILE", UIKit.YELLOW, 13)
	tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(tag)
	col.add_child(UIKit.wrap_label("“%s”" % String(ex.get("quote", "")), 22, UIKit.NAVY))
	col.add_child(UIKit.wrap_label(String(ex.get("note", "")), 17, UIKit.INK))
	return card

func _build_lesson_recap() -> void:
	_journal_body.add_child(UIKit.make_display("EXPLORER'S FIELD NOTES", 34, UIKit.NAVY))
	for point in [
		"Find the words LIKE or AS.",
		"Find the two different things being compared.",
		"Imagine the picture they paint together.",
	]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var glyph := UIKit.make_display("✦", 20, Color("#C9A24B"))
		glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(glyph)
		row.add_child(UIKit.wrap_label(point, 21, UIKit.INK))
		_journal_body.add_child(row)
	_journal_body.add_child(UIKit.make_divider(Color(0.79, 0.70, 0.53, 0.65), 2))
	_journal_body.add_child(UIKit.wrap_label("You will need this on the trail — every mission along the river tests what you already suspect is true about words.", 19, Color("#3E5265")))

# ================================================================= complete
func _show_complete() -> void:
	_letterbox.visible = false
	_journal.visible = true
	_page_apply_visibility(_journal, false)
	for child in _journal_body.get_children():
		_journal_body.remove_child(child)
		child.queue_free()
	_journal_index.text = "END"
	_journal_prev.visible = false
	_journal_next.queue_free()
	_journal_next = null

	var star := UIKit.make_display("✦", 74, Color("#C9A24B"))
	star.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_journal_body.add_child(star)
	var chip := UIKit.make_stat_chip("CHAPTER 1 · COMPLETE", UIKit.YELLOW, 16)
	chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_journal_body.add_child(chip)
	var headline := UIKit.make_display("Your journey has\nonly just begun, Explorer!", 40, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER)
	_journal_body.add_child(headline)
	_journal_body.add_child(UIKit.wrap_label("The world ahead is full of mysteries, and the knowledge you have gained will guide your way.", 22, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER))
	_journal_body.add_child(UIKit.make_divider(Color(0.79, 0.70, 0.53, 0.65), 2))
	var recap := UIKit.wrap_label(RECAP_LINE, 20, Color("#B07A12"), HORIZONTAL_ALIGNMENT_CENTER)
	_journal_body.add_child(recap)

	var spacer := _spacer(0.35)
	_journal_body.add_child(spacer)

	var cont := UIKit.make_button("CONTINUE ADVENTURE", "orange", 28)
	cont.name = "ContinueAdventureButton"
	cont.custom_minimum_size = Vector2(0, 112)
	cont.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cont.pressed.connect(_on_continue_adventure)
	_journal_body.add_child(cont)
	UIKit.add_pulse(cont)

func _spacer(ratio: float) -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

# ================================================================= legacy
func _build_legacy_bridge() -> void:
	# Keep the previous narrative-bridge presentation for the other
	# story ids (car_breakdown / map_damaged / metaphor_complete /
	# final_congrats) — one panel, one Continue button.
	_letterbox.visible = false
	_journal.visible = true
	_journal_prev.queue_free()
	_journal_prev = null
	_journal_next.queue_free()
	_journal_next = null
	var data: Dictionary = Content.story_intro(Flow.story_intro_id)
	var panel := _journal
	for child in _journal_body.get_children():
		_journal_body.remove_child(child)
		child.queue_free()
	_journal_index.text = "STORY"
	_journal_body.add_child(UIKit.wrap_label(String(data.get("body", "")), 24, UIKit.INK))
	var btn := UIKit.make_button(String(data.get("button", "CONTINUE")), "orange", 28)
	btn.name = "StoryNextButton"
	btn.custom_minimum_size = Vector2(0, 104)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(_on_continue_adventure)
	_journal_body.add_child(btn)
