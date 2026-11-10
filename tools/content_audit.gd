extends SceneTree
## Content audit (dev). Prints a 10-session structure summary and validates counts.
## Usage (headless):
##   Godot --headless --path <project> --script res://tools/content_audit.gd
## Exit 0 when counts match expected structure (95 questions: 30/30/30/5, 10 per mission session).

const EXPECTED_TOTAL := 95

func _init() -> void:
	var sessions_path := "res://data/sessions.json"
	var q_paths := {
		"simile": "res://data/questions/simile.json",
		"metaphor": "res://data/questions/metaphor.json",
		"personification": "res://data/questions/personification.json",
		"mastery": "res://data/questions/mastery.json",
	}
	var failures := 0

	var sd := _read_json(sessions_path)
	var sessions: Array = sd.get("sessions", [])
	print("=== CONTENT AUDIT: 10 SESSIONS (%s) ===" % sessions_path)
	print("Session count: %d (expected 10)" % sessions.size())
	if sessions.size() != 10:
		failures += 1

	var by_session: Dictionary = {}
	var totals: Dictionary = {}
	var total := 0
	for fig in q_paths.keys():
		var qd := _read_json(q_paths[fig])
		var qs: Array = qd.get("questions", [])
		totals[fig] = qs.size()
		total += qs.size()
		for q in qs:
			var sn := int(q.get("session", 0))
			by_session[sn] = int(by_session.get(sn, 0)) + 1
	print("")
	for i in range(sessions.size()):
		var s: Dictionary = sessions[i]
		var sid := str(s.get("id", ""))
		var title := str(s.get("title", ""))
		var fig := str(s.get("figure", ""))
		var sn := int(s.get("number", i + 1))
		var qn := int(by_session.get(sn, 0))
		var has_learn: bool = s.has("learn") and typeof(s.get("learn")) == TYPE_DICTIONARY and not (s.get("learn") as Dictionary).is_empty()
		var has_ending: bool = s.has("ending") and typeof(s.get("ending")) == TYPE_DICTIONARY and not (s.get("ending") as Dictionary).is_empty()
		var expected_q := 5 if sn == 10 else 10
		var ok := qn == expected_q and has_learn and has_ending
		if not ok:
			failures += 1
		print("%2d. %-22s | %-15s | %-24s | questions=%2d (expected %d) | learn=%-5s | ending=%-5s %s" % [
			sn, sid, fig.to_upper(), title, qn, expected_q, str(has_learn), str(has_ending), "OK" if ok else "FAIL"
		])

	print("")
	print("=== QUESTION FILES ===")
	var expected_files := {"simile": 30, "metaphor": 30, "personification": 30, "mastery": 5}
	for fig in ["simile", "metaphor", "personification", "mastery"]:
		var n := int(totals.get(fig, 0))
		var ex := int(expected_files[fig])
		if n != ex:
			failures += 1
		print("%-18s total=%2d (expected %d)  path=%s" % [fig, n, ex, q_paths[fig]])
	print("")
	print("TOTAL=%d (expected %d)  %s" % [total, EXPECTED_TOTAL, "OK" if total == EXPECTED_TOTAL else "FAIL"])
	if total != EXPECTED_TOTAL:
		failures += 1
	print("")
	print("Narrative beat checks (presence):")
	_check_narrative(sessions, "simile_1 learn intro mentions crash/adventure", func(s): return str(s.get("id")) == "simile_1" and _text_has(s, ["crash", "adventure", "tagongon"]))
	_check_narrative(sessions, "metaphor_3 ending mentions car/repair", func(s): return str(s.get("id")) == "metaphor_3" and _text_has(s, ["car", "repair", "broken"]))
	_check_narrative(sessions, "mastery_1 / personification_3 path mentions map torn/fix", func(s): return str(s.get("id")) in ["personification_3", "mastery_1"] and _text_has(s, ["map", "torn"]))
	print("")
	print("CONTENT AUDIT %s (%d issue(s))" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(0 if failures == 0 else 1)

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Missing: %s" % path)
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Cannot open: %s" % path)
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed
	return {}

func _flatten(v: Variant) -> String:
	if typeof(v) == TYPE_STRING:
		return v
	if typeof(v) == TYPE_ARRAY:
		var parts: Array[String] = []
		for x in v:
			parts.append(_flatten(x))
		return " ".join(parts)
	if typeof(v) == TYPE_DICTIONARY:
		var parts: Array[String] = []
		for k in (v as Dictionary).keys():
			parts.append(_flatten((v as Dictionary)[k]))
		return " ".join(parts)
	return str(v)

func _text_has(session: Dictionary, needles: Array) -> bool:
	var hay := _flatten(session).to_lower()
	for n in needles:
		if hay.find(str(n).to_lower()) == -1:
			return false
	return true

func _check_narrative(sessions: Array, label: String, pred: Callable) -> void:
	var ok := false
	for s in sessions:
		if typeof(s) == TYPE_DICTIONARY and pred.call(s):
			ok = true
			break
	print("  [%s] %s" % ["OK" if ok else "WARN", label])
