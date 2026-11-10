extends Node
## FIGULEXORA content database (DOCX-derived, read-only at runtime).
## Loads all 95 PLAY questions + the 10 session records once, validates them,
## and exposes lookups and answer checking. Content is never rewritten here —
## the JSON files are the authoritative port of the client DOCX (see
## PHASE3_CONTENT_MANIFEST.md for the row-by-row audit).

const FIGURES := ["simile", "metaphor", "personification"]
const ALL_FIGURES := ["simile", "metaphor", "personification", "mastery"]
const REQUIRED_COUNTS := {"simile": 30, "metaphor": 30, "personification": 30, "mastery": 5}

var _questions: Dictionary = {}      # figure -> Array[Dictionary]
var _by_id: Dictionary = {}          # question_id -> Dictionary
var _sessions: Array = []            # Array[Dictionary] ordered by number
var _session_by_id: Dictionary = {}  # id -> Dictionary
var _load_errors: Array[String] = []

func _ready() -> void:
	_load_questions()
	_load_sessions()
	_audit()

func _load_questions() -> void:
	for figure in ALL_FIGURES:
		var path := "res://data/questions/%s.json" % figure
		var text := FileAccess.get_file_as_string(path)
		if text.is_empty():
			_load_errors.append("missing %s" % path)
			_questions[figure] = []
			continue
		var parsed: Variant = JSON.parse_string(text)
		if not (parsed is Dictionary) or not parsed.has("questions"):
			_load_errors.append("bad JSON %s" % path)
			_questions[figure] = []
			continue
		var list: Array = []
		for q in parsed["questions"]:
			if q is Dictionary:
				list.append(q)
				_by_id[String(q.get("question_id", ""))] = q
		_questions[figure] = list

func _load_sessions() -> void:
	var text := FileAccess.get_file_as_string("res://data/sessions.json")
	if text.is_empty():
		_load_errors.append("missing sessions.json")
		return
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary) or not parsed.has("sessions"):
		_load_errors.append("bad sessions.json")
		return
	_sessions = parsed["sessions"]
	for s in _sessions:
		_session_by_id[String(s.get("id", ""))] = s

func _audit() -> void:
	for figure in ALL_FIGURES:
		var expected := int(REQUIRED_COUNTS[figure])
		var actual := questions(figure).size()
		if actual != expected:
			_load_errors.append("%s has %d questions, expected %d" % [figure, actual, expected])
		for q in questions(figure):
			var qid := String(q.get("question_id", ""))
			if qid == "":
				_load_errors.append("%s contains a question without id" % figure)
			match String(q.get("type", "")):
				"mcq":
					if not q.has("choices") or not q.has("correct_answer"):
						_load_errors.append("%s mcq missing choices/answer" % qid)
				"typed", "typed2":
					if not q.has("accepted"):
						_load_errors.append("%s typed missing accepted" % qid)
				"arrange":
					if not q.has("tiles") or not q.has("answer_text"):
						_load_errors.append("%s arrange missing tiles/answer" % qid)
				_:
					_load_errors.append("%s has unknown type %s" % [qid, q.get("type", "")])
	if _sessions.size() != 10:
		_load_errors.append("expected 10 sessions, found %d" % _sessions.size())
	if not _load_errors.is_empty():
		for e in _load_errors:
			push_warning("Content: " + e)

## ------------------------------------------------------------------ queries
func questions(figure: String) -> Array:
	return _questions.get(figure, [])

func all_questions() -> Array:
	var out: Array = []
	for figure in ALL_FIGURES:
		out.append_array(questions(figure))
	return out

func question_by_id(qid: String) -> Dictionary:
	return _by_id.get(qid, {})

func question(figure: String, level: int) -> Dictionary:
	for q in questions(figure):
		if int(q.get("level", -1)) == level:
			return q
	return {}

func question_at(figure: String, index: int) -> Dictionary:
	var list := questions(figure)
	if index < 0 or index >= list.size():
		return {}
	return list[index]

func sessions() -> Array:
	return _sessions

func session_by_id(sid: String) -> Dictionary:
	return _session_by_id.get(sid, {})

func session(number: int) -> Dictionary:
	for s in _sessions:
		if int(s.get("number", -1)) == number:
			return s
	return {}

func sessions_for_figure(figure: String) -> Array:
	var out: Array = []
	for s in _sessions:
		if String(s.get("figure", "")) == figure:
			out.append(s)
	return out

## Session that owns a global level of a figure (1..30 → session 1..3).
func session_for_level(figure: String, level: int) -> Dictionary:
	for s in sessions_for_figure(figure):
		if level >= int(s.get("level_start", 0)) and level <= int(s.get("level_end", 0)):
			return s
	return {}

func session_for_question(q: Dictionary) -> Dictionary:
	return session(int(q.get("session", 0)))

func session_questions(session_dict: Dictionary) -> Array:
	var figure := String(session_dict.get("figure", ""))
	var out: Array = []
	for q in questions(figure):
		if int(q.get("session", 0)) == int(session_dict.get("number", 0)):
			out.append(q)
	out.sort_custom(func(a, b): return int(a.get("level", 0)) < int(b.get("level", 0)))
	return out

func mastery_questions() -> Array:
	var out := questions("mastery")
	out.sort_custom(func(a, b): return int(a.get("level", 0)) < int(b.get("level", 0)))
	return out

func load_errors() -> Array[String]:
	return _load_errors

## ------------------------------------------------------------------ figures
func figure_title(figure: String) -> String:
	match figure:
		"simile": return "SIMILE"
		"metaphor": return "METAPHOR"
		"personification": return "PERSONIFICATION"
		"mastery": return "MASTERY"
	return figure.to_upper()

func figure_color(figure: String) -> Color:
	match figure:
		"simile": return Color("#3FA34D")
		"metaphor": return Color("#2E8BD0")
		"personification": return Color("#F28C28")
		"mastery": return Color("#FFC93C")
	return Color("#FFC93C")

func figure_environment(figure: String) -> String:
	match figure:
		"simile": return "jungle"
		"metaphor": return "river"
		"personification": return "repair"
		"mastery": return "summit"
	return "jungle"

func figure_area(figure: String) -> String:
	match figure:
		"simile": return "Tagongon Jungle Trail"
		"metaphor": return "Tagbina River"
		"personification": return "Tagongon Repair Site"
		"mastery": return "Great Tagongon"
	return ""

## Mini-lesson payload for a figure (data-driven from sessions.json; no hardcoded UI copy).
## Returns {title, definition, example, reminder, figure}.
func figure_lesson(figure: String) -> Dictionary:
	if figure == "mastery":
		var ms := session(10)
		var ml: Dictionary = ms.get("learn", {})
		var ex := ""
		var examples_m: Array = ml.get("examples", [])
		if not examples_m.is_empty() and examples_m[0] is Dictionary:
			ex = String(examples_m[0].get("sentence", ""))
		return {
			"figure": "mastery",
			"title": "MASTERY CHALLENGE",
			"definition": String(ml.get("lesson", "Use simile, metaphor, and personification to show what you have learned.")),
			"example": ex,
			"reminder": String(ml.get("reminder", "")),
		}
	var list := sessions_for_figure(figure)
	if list.is_empty():
		return {"figure": figure, "title": figure_title(figure), "definition": "", "example": "", "reminder": ""}
	var learn: Dictionary = list[0].get("learn", {})
	var example_text := ""
	var examples: Array = learn.get("examples", [])
	if not examples.is_empty() and examples[0] is Dictionary:
		example_text = String(examples[0].get("sentence", ""))
	return {
		"figure": figure,
		"title": figure_title(figure),
		"definition": String(learn.get("lesson", "")),
		"example": example_text,
		"reminder": String(learn.get("reminder", "")),
	}

## Pick the gameplay session for a figure: first session with remaining uncleared levels.
func next_session_for_figure(figure: String) -> Dictionary:
	if figure == "mastery":
		return session(10)
	var list := sessions_for_figure(figure)
	for s in list:
		if not SaveService.session_complete(s):
			return s
	return list.back() if not list.is_empty() else {}

## How To Play steps (client PDF p3, 7 steps) — data-driven for UI.
## Tagline: "Learn the language, help the survivors, and find the way home."
func how_to_steps() -> Array:
	return [
		{"n": "1", "title": "Choose a Game Mode", "body": "Pick SOLO to learn at your own pace, or GROUP to play and learn with friends."},
		{"n": "2", "title": "Choose the Survivor", "body": "Select your survivor character to join the Great Language Adventure."},
		{"n": "3", "title": "Opt for the Adventure", "body": "Get ready for the journey and begin the Great Language Adventure."},
		{"n": "4", "title": "Walk the Paths", "body": "Follow the adventure path through the jungle, river, and repair missions."},
		{"n": "5", "title": "Complete the Mission", "body": "Answer challenges to complete missions and help the survivors move forward."},
		{"n": "6", "title": "Learn and Have Fun", "body": "Practice Simile, Metaphor, and Personification while you play and learn."},
		{"n": "7", "title": "Find the Way Home", "body": "Finish the Mastery challenge and help the survivors find their way home."},
	]

func how_to_tagline() -> String:
	return "Learn the language, help the survivors, and find the way home."

## Story intro payloads (client narrative bridges). Data-driven for UI.
func story_intro(id: String) -> Dictionary:
	match id:
		"plane_crash":
			return {
				"id": "plane_crash",
				"title": "THE PLANE CRASH",
				"body": "Welcome, Explorer! You and your friends were traveling over Tagongon, Tagbina, Surigao del Sur, when suddenly... CRASH! Everyone is safe, but the aircraft is badly damaged and the survivors cannot go home yet. The only way to safety is to travel through Tagongon and complete the Figures of Speech challenges. Your mission: help the survivors find their way home.",
				"button": "YES",
				"background": "res://assets/art/backgrounds/bg_map_jungle.svg",
			}
		"metaphor_complete":
			# Story bridge after Metaphor mission complete -> Personification (Repair Site) begins.
			return {
				"id": "metaphor_complete",
				"title": "THE JOURNEY CONTINUES",
				"body": "Amazing work, Explorer! You caught all 10 fish and successfully completed the Metaphor Mission. Your efforts helped the survivors safely cross the Tagbina River. But just when the journey seemed easier... something surprising happens! A broken car appears near the riverbank. The car could help the survivors travel farther, but it is very broken and some of its parts are missing. Every missing car part has a Personification Challenge. Your next mission is PERSONIFICATION. Keep going, Explorer! The survivors are counting on you!",
				"button": "NEXT",
				"background": "res://assets/art/backgrounds/bg_map_repair.svg",
			}
		"car_breakdown":
			# Story bridge after Simile mission complete -> Metaphor (Tagbina River) begins.
			return {
				"id": "car_breakdown",
				"title": "THE JOURNEY CONTINUES",
				"body": "Great job, Explorer! You completed the Simile mission and the path through the Tagongon Jungle Trail is now clear. But your journey is not over yet. A river appears ahead, and the only way to cross it is by boat. Your next mission is METAPHOR at the Tagbina River. Are you ready to continue the adventure?",
				"button": "NEXT",
				"background": "res://assets/art/backgrounds/bg_map_river.svg",
			}
		"map_damaged":
			# Story bridge after Personification mission complete -> Mastery (torn map) begins.
			return {
				"id": "map_damaged",
				"title": "THE MAP IS TORN!",
				"body": "Fantastic, Explorer! You repaired all 10 car parts and the car is finally ready to drive. But suddenly... Oh no! The map is torn! Without the map, the survivors cannot find the right route home. Complete the final challenges and fix the map. Are you ready to finish the journey?",
				"button": "NEXT",
				"background": "res://assets/art/backgrounds/bg_mastery.svg",
			}
		"simile_intro":
			return {
				"id": "simile_intro",
				"title": "JUNGLE MISSION: SIMILE",
				"body": "Welcome to the Jungle Trail, Explorer! Help the survivors by learning about similes. A simile compares two things using \"like\" or \"as\". Get ready for your mini lesson!",
				"button": "NEXT",
				"background": "res://assets/art/backgrounds/bg_map_jungle.svg",
			}
		"metaphor_intro":
			return {
				"id": "metaphor_intro",
				"title": "RIVER HUNT: METAPHOR",
				"body": "The adventure continues at the river! A metaphor compares two things by saying one thing is another. Learn the lesson, then help the survivors move forward.",
				"button": "NEXT",
				"background": "res://assets/art/backgrounds/bg_map_river.svg",
			}
		"personification_intro":
			return {
				"id": "personification_intro",
				"title": "REPAIR MISSION: PERSONIFICATION",
				"body": "At the repair site, the survivors need your help! Personification gives human actions or feelings to things. Study the mini lesson and begin the mission.",
				"button": "NEXT",
				"background": "res://assets/art/backgrounds/bg_map_repair.svg",
			}
		"mastery_intro":
			return {
				"id": "mastery_intro",
				"title": "MASTERY CHALLENGE",
				"body": "This is it, Explorer! Use everything you know about similes, metaphors, and personification to complete the final challenge and guide the survivors home.",
				"button": "NEXT",
				"background": "res://assets/art/backgrounds/bg_mastery.svg",
			}
		"final_congrats":
			return {
				"id": "final_congrats",
				"title": "JOURNEY COMPLETE",
				"body": "Congratulations, Explorer! You did it! You completed the Great Tagongon Language Adventure and successfully helped the survivors find their way home. Throughout your journey, you showed what you have learned: Simile, Metaphor, and Personification. Because of your hard work, the survivors can finally go home. You are now a Tagongon Language Explorer!",
				"button": "FINISH",
				"background": "res://assets/art/backgrounds/bg_ending.svg",
			}
		_:
			return {
				"id": id,
				"title": "ADVENTURE STORY",
				"body": "Your adventure continues, Explorer!",
				"button": "NEXT",
				"background": "res://assets/art/backgrounds/bg_world_map.svg",
			}

## ------------------------------------------------------------------ answers
static func normalize(text: String) -> String:
	var s := text.to_lower()
	s = s.replace("’", "'").replace("‘", "'")
	s = s.replace("“", "\"").replace("”", "\"")
	s = s.replace("–", "-").replace("—", "-")
	var out := ""
	for i in range(s.length()):
		var c := s[i]
		if c == " " or c == "'" or c == "-":
			out += c
		elif (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			out += c
		else:
			out += " "
	out = out.replace("-", " ").replace("'", "")
	while out.contains("  "):
		out = out.replace("  ", " ")
	return out.strip_edges()

static func _tokens(text: String) -> PackedStringArray:
	var norm := normalize(text)
	if norm.is_empty():
		return PackedStringArray()
	return norm.split(" ", false)

static func check_mcq(q: Dictionary, index: int) -> bool:
	return index == int(q.get("correct_answer", -1))

func check_typed(q: Dictionary, answer: String) -> bool:
	var given := normalize(answer)
	if given.is_empty():
		return false
	var accepted: Variant = q.get("accepted", [])
	if accepted is Array:
		# typed2: array of arrays of required tokens (order-insensitive, all must appear)
		if not accepted.is_empty() and accepted[0] is Array:
			var given_tokens := _tokens(answer)
			for variant in accepted:
				if not (variant is Array):
					continue
				var ok := true
				for token in variant:
					if not _contains_token(given_tokens, normalize(String(token))):
						ok = false
						break
				if ok:
					return true
			# also accept the canonical answer_text
			var canonical := normalize(String(q.get("answer_text", "")))
			return not canonical.is_empty() and given == canonical
		for variant in accepted:
			if given == normalize(String(variant)):
				return true
	var canonical_text := normalize(String(q.get("answer_text", "")))
	return not canonical_text.is_empty() and given == canonical_text

static func _contains_token(tokens: PackedStringArray, phrase: String) -> bool:
	if phrase.is_empty():
		return true
	var phrase_tokens := phrase.split(" ", false)
	if phrase_tokens.is_empty():
		return true
	# sliding window match over the answer tokens
	for i in range(0, tokens.size() - phrase_tokens.size() + 1):
		var hit := true
		for j in range(phrase_tokens.size()):
			if tokens[i + j] != phrase_tokens[j]:
				hit = false
				break
		if hit:
			return true
	return false

func check_arrange(q: Dictionary, ordered_tiles: Array) -> bool:
	var joined := ""
	for i in range(ordered_tiles.size()):
		if i > 0:
			joined += " "
		joined += String(ordered_tiles[i])
	var given := normalize(joined)
	if given.is_empty():
		return false
	var accepted_texts: Variant = q.get("accepted_texts", [])
	if accepted_texts is Array:
		for variant in accepted_texts:
			if given == normalize(String(variant)):
				return true
	return given == normalize(String(q.get("answer_text", "")))

## Presentation normalization for arrange items (D-22, approved):
## source tiles are sometimes stored in answer order. We shuffle tiles for
## display only, seeded by question id so the UI is stable, and the original
## JSON is never modified. The correct ANSWER is untouched.
static func display_tiles(q: Dictionary) -> Array:
	var tiles: Array = q.get("tiles", []).duplicate()
	if tiles.size() < 2:
		return tiles
	var seed_value := 0
	for c in String(q.get("question_id", "")):
		seed_value = (seed_value * 31 + c.unicode_at(0)) & 0x7fffffff
	if seed_value == 0:
		seed_value = 7
	# Deterministic Fisher–Yates that is guaranteed NOT to return answer order.
	var ordered := tiles.duplicate()
	var out := tiles.duplicate()
	for attempt in range(6):
		out = tiles.duplicate()
		var state := seed_value + attempt * 9973
		for i in range(out.size() - 1, 0, -1):
			state = (state * 1103515245 + 12345) & 0x7fffffff
			var j := state % (i + 1)
			var tmp = out[i]
			out[i] = out[j]
			out[j] = tmp
		if out != ordered:
			return out
	# Last resort: rotate by one (never equal to the stored order).
	var rotated := tiles.duplicate()
	rotated.push_back(rotated.pop_front())
	return rotated

## Timer seconds for a question. Mastery is 10 s for all five items (D-12).
func time_limit(q: Dictionary) -> float:
	if String(q.get("figure", "")) == "mastery":
		return 10.0
	return float(q.get("time_limit", 10))

func points(q: Dictionary) -> int:
	return int(q.get("points", 10))

## Answer display string used by feedback and reviews (never the option letter only).
func answer_text(q: Dictionary) -> String:
	match String(q.get("type", "")):
		"mcq":
			var choices: Array = q.get("choices", [])
			var idx := int(q.get("correct_answer", 0))
			if idx >= 0 and idx < choices.size():
				return String(choices[idx])
			return ""
		_:
			return String(q.get("answer_text", ""))

## DOCX SIMULATE selection (P0, client-authorized): 5 random questions from the
## session pool, one per level using that level's question type. S1-S9 sessions
## have 10 questions (one per level in the band's level range) — pick 5 distinct
## levels at random and return those questions in level order. S10 (mastery) has
## 5 questions total — return all 5 in random order (DOCX S10 specifies 5 from
## combined pool with 4 sentence construction + L4 MCQ; the app's mastery session
## already matches this structure). Interpretation documented in
## POST_AUDIT_IMPLEMENTATION_REPORT.md.
func simulate_questions(session_dict: Dictionary) -> Array:
	var pool: Array = session_questions(session_dict)
	if pool.is_empty():
		return []
	var num := int(session_dict.get("number", 0))
	if num == 10 or pool.size() <= 5:
		var out := pool.duplicate()
		out.shuffle()
		return out
	# S1-S9: 10 questions, one per level — select 5 distinct levels at random.
	var picks := pool.duplicate()
	picks.shuffle()
	picks = picks.slice(0, 5)
	picks.sort_custom(func(a, b): return int(a.get("level", 0)) < int(b.get("level", 0)))
	return picks
