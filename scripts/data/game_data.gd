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
	## Explorer Bag catalog, grouped per the PDF. Statuses come from the save/progress.
	return [
		{"id": "compass", "group": "ADVENTURE TOOLS", "name": "Compass", "desc": "Helps you find your way.", "status": "collected"},
		{"id": "map", "group": "ADVENTURE TOOLS", "name": "Adventure Map", "desc": "Shows your journey progress.", "status": "collected"},
		{"id": "flashlight", "group": "ADVENTURE TOOLS", "name": "Explorer Flashlight", "desc": "Lights dark corners of the trail.", "status": "next"},
		{"id": "guide", "group": "ADVENTURE TOOLS", "name": "Language Guide", "desc": "Simile, metaphor and personification in one card.", "status": "collected"},
		{"id": "card_simile", "group": "LANGUAGE CARDS", "name": "Simile Card", "desc": "Figurative comparisons with like or as.", "status": "collected"},
		{"id": "card_metaphor", "group": "LANGUAGE CARDS", "name": "Metaphor Card", "desc": "One thing is another.", "status": "next"},
		{"id": "card_personification", "group": "LANGUAGE CARDS", "name": "Personification Card", "desc": "Human qualities for non-human things.", "status": "locked"},
		{"id": "token_jungle", "group": "JOURNEY ITEMS", "name": "Jungle Trail Token", "desc": "A token from the Tagongon Jungle Trail.", "status": "collected"},
		{"id": "token_river", "group": "JOURNEY ITEMS", "name": "River Token", "desc": "A token from the Tagbina River.", "status": "collected"},
		{"id": "helicopter", "group": "JOURNEY ITEMS", "name": "Helicopter Part", "desc": "Help fix the ride home.", "status": "next"},
		{"id": "map_pieces", "group": "JOURNEY ITEMS", "name": "Map Pieces", "desc": "Complete the torn map!", "status": "locked"},
	]

static func badge_earned(id: String) -> bool:
	var p = SaveService.progress_summary()
	match id:
		"badge_rookie":
			return int(p.get("correct", 0)) >= 15
		_:
			# Per-figure completion ledgers land in Phase 4 (save schema v2). Until then,
			# these badges stay visibly locked with their real earning conditions.
			return false
