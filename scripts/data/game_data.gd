extends RefCounted
class_name GameData
## Thin typed access to FIGULEXORA content data (characters; more in Phase 4).
## TAGORA_dev's game_data.gd carried the same role; this is the FIGULEXORA port-lite.

static func characters() -> Array:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
	if data is Dictionary and data.has("characters"):
		return data["characters"]
	return []

static func character(id: String) -> Dictionary:
	for entry in characters():
		if String(entry.get("id", "")) == id:
			return entry
	return {}

static func badges() -> Array:
	## Badge catalog (PDF names, D-11). Status is computed from the save, not stored here.
	return [
		{"id": "badge_jungle", "name": "Jungle Trail Explorer", "condition": "Finish every Simile level (30).", "color": "#3FA34D"},
		{"id": "badge_river", "name": "River Routine Explorer", "condition": "Finish every Metaphor level (30).", "color": "#2E8BD0"},
		{"id": "badge_rookie", "name": "Rookie Helper", "condition": "Answer 15 challenges correctly.", "color": "#FFC93C"},
		{"id": "badge_mapmaster", "name": "Map Master", "condition": "Finish all three adventure missions (90 levels).", "color": "#8B5CC7"},
		{"id": "badge_homehero", "name": "Journey Home Hero", "condition": "Complete the Mastery challenge (5/5).", "color": "#F28C28"},
	]

static func bag_items() -> Array:
	## Explorer Bag catalog, grouped per the PDF. Statuses are derived from the
	## live save: "collected" = earned, "next" = available now, "locked" = later.
	var simile := Progress.cleared("simile")
	var metaphor := Progress.cleared("metaphor")
	var person := Progress.cleared("personification")
	var mastery := Progress.cleared("mastery")
	var started := SaveService.intro_seen() or Progress.total_cleared() > 0
	return [
		{"id": "compass", "group": "ADVENTURE TOOLS", "name": "Compass", "desc": "Helps you find your way.", "status": "collected"},
		{"id": "map", "group": "ADVENTURE TOOLS", "name": "Adventure Map", "desc": "Shows your journey progress.", "status": "collected" if started else "next"},
		{"id": "flashlight", "group": "ADVENTURE TOOLS", "name": "Explorer Flashlight", "desc": "Lights dark corners of the trail.", "status": _bag_status(simile, 10, simile > 0 or started)},
		{"id": "guide", "group": "ADVENTURE TOOLS", "name": "Language Guide", "desc": "Simile, metaphor and personification in one card.", "status": "collected"},
		{"id": "card_simile", "group": "LANGUAGE CARDS", "name": "Simile Card", "desc": "Figurative comparisons with like or as.", "status": _bag_status(simile, 30, true)},
		{"id": "card_metaphor", "group": "LANGUAGE CARDS", "name": "Metaphor Card", "desc": "One thing is another.", "status": _bag_status(metaphor, 30, Progress.region_unlocked("metaphor"))},
		{"id": "card_personification", "group": "LANGUAGE CARDS", "name": "Personification Card", "desc": "Human qualities for non-human things.", "status": _bag_status(person, 30, Progress.region_unlocked("personification"))},
		{"id": "token_jungle", "group": "JOURNEY ITEMS", "name": "Jungle Trail Token", "desc": "A token from the Tagongon Jungle Trail.", "status": _bag_status(simile, 30, started)},
		{"id": "token_river", "group": "JOURNEY ITEMS", "name": "River Token", "desc": "A token from the Tagbina River.", "status": _bag_status(metaphor, 30, Progress.region_unlocked("metaphor"))},
		{"id": "helicopter", "group": "JOURNEY ITEMS", "name": "Helicopter Part", "desc": "Help fix the ride home.", "status": _bag_status(person, 30, Progress.region_unlocked("personification"))},
		{"id": "map_pieces", "group": "JOURNEY ITEMS", "name": "Map Pieces", "desc": "Complete the torn map!", "status": _bag_status(mastery, 5, Progress.region_unlocked("mastery"))},
	]

static func _bag_status(cleared: int, target: int, available: bool) -> String:
	if cleared >= target:
		return "collected"
	return "next" if available else "locked"

static func badge_earned(id: String) -> bool:
	return SaveService.badge_earned(id)
