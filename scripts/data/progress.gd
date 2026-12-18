class_name Progress
extends RefCounted
## Progress helpers layered on SaveService + Content. Read-only.
## Lock chain (client mission order):
##   Jungle Trail (Simile) -> Tagbina River (Metaphor) -> Repair Site
##   (Personification) -> Mastery cockpit -> Home / finale.

const CHAPTERS := ["simile", "metaphor", "personification", "mastery"]

static func total(figure: String) -> int:
	if figure == "mastery":
		return Content.mastery_questions().size()
	return Content.questions(figure).size()

static func cleared(figure: String) -> int:
	return SaveService.figure_cleared_count(figure)

static func mission_complete(figure: String) -> bool:
	var t := total(figure)
	return t > 0 and cleared(figure) >= t

static func region_unlocked(figure: String) -> bool:
	if SaveService.is_testing_unlock_active():
		return true
	match figure:
		"simile":
			return true
		"metaphor":
			return mission_complete("simile")
		"personification":
			return mission_complete("metaphor")
		"mastery":
			return mission_complete("personification")
		"home":
			return mission_complete("mastery")
	return false

static func region_state(figure: String) -> String:
	if mission_complete(figure):
		return "complete"
	if region_unlocked(figure):
		return "open"
	return "locked"

static func prereq_text(figure: String) -> String:
	match figure:
		"metaphor":
			return "Clear all 30 Simile levels in the Jungle Trail to unlock the river."
		"personification":
			return "Catch all 30 Metaphor fish on the Tagbina River to unlock the repair site."
		"mastery":
			return "Repair all 30 Personification parts to unlock the Mastery cockpit."
		"home":
			return "Complete all 5 Mastery map pieces to unlock the way home."
	return ""

static func next_region() -> String:
	for figure in ["simile", "metaphor", "personification", "mastery", "home"]:
		if region_unlocked(figure) and not mission_complete(figure):
			return figure
	return ""

static func total_cleared() -> int:
	var n := 0
	for figure in CHAPTERS:
		n += cleared(figure)
	return n

static func total_questions() -> int:
	var n := 0
	for figure in CHAPTERS:
		n += total(figure)
	return n

## ---------------------------------------------------------------- sessions
static func session_unlocked(sess: Dictionary) -> bool:
	if SaveService.is_testing_unlock_active():
		return true
	var number := int(sess.get("number", 1))
	if number <= 1:
		return true
	var prev := Content.session(number - 1)
	if prev.is_empty():
		return true
	if String(prev.get("figure", "")) != String(sess.get("figure", "")):
		return true
	return SaveService.session_complete(prev)

static func session_done(sess: Dictionary) -> bool:
	return SaveService.session_complete(sess)

## 1..10 node state inside the current session tab.
static func node_state(q: Dictionary) -> String:
	var qid := String(q.get("question_id", ""))
	if SaveService.is_cleared(qid):
		return "cleared"
	if SaveService.is_testing_unlock_active():
		return "next"
	var figure := String(q.get("figure", ""))
	if int(q.get("level", -1)) == SaveService.next_level(figure) \
			and region_unlocked(figure):
		return "next"
	return "locked"

## Stars shown in the journey ribbon: completed chapters.
static func chapter_stars() -> int:
	var n := 0
	for figure in CHAPTERS:
		if mission_complete(figure):
			n += 1
	return n

## Answer-record buckets derived from per-question attempts.
## Returns {first:int, second:int, third:int, unresolved:int, attempts:int}
static func answer_record(figure: String) -> Dictionary:
	var out := {"first": 0, "second": 0, "third": 0, "unresolved": 0, "attempts": 0}
	var list: Array = Content.mastery_questions() if figure == "mastery" else Content.questions(figure)
	for q in list:
		var qid := String(q.get("question_id", ""))
		var st: Dictionary = SaveService.level_state(qid)
		var attempts := int(st.get("attempts", 0))
		out["attempts"] = int(out["attempts"]) + attempts
		if not bool(st.get("cleared", false)):
			out["unresolved"] = int(out["unresolved"]) + 1
		elif bool(st.get("first_try", false)):
			out["first"] = int(out["first"]) + 1
		elif attempts <= 2:
			out["second"] = int(out["second"]) + 1
		else:
			out["third"] = int(out["third"]) + 1
	return out
