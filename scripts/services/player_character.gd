extends Node
## FIGULEXORA — Player Character Manager ("the selected survivor").
##
## The single source of truth for which adventurer the player is using right
## now. Persistence lives in SaveService (the `survivor` profile key, default
## "aivan"); content data lives in GameData (data/characters.json). Every
## screen that shows the hero — splash, welcome, home, world map, survivor
## selection, name entry, lessons, finale portraits and the HUD avatar —
## resolves the character through this service instead of hardcoding art.
##
## API
##   id()              → String  persisted survivor id, always valid
##   info()            → Dictionary (id, name, role, description, portrait, color)
##   character_name()  → String  e.g. "Aivan"
##   role()            → String  e.g. "Gear Master"
##   title()           → String  e.g. "Aivan the Gear Master"
##   accent()          → Color   roster accent from characters.json
##   full_body()       → String  res:// path to the full-body illustrated PNG
##   portrait()        → String  res:// path to the card/portrait art
##   select(next_id)   → void    persist a new choice (solo tapping, etc.)
##   art_for(id)       → String  full-body path for any roster id
##   art_for_blink(id) → String  blink-overlay path for any roster id

const DEFAULT_ID := "aivan"
const FULL_ART := "res://assets/art/characters/rig/illustrated/%s_full.png"
const BLINK_ART := "res://assets/art/characters/rig/illustrated/%s_blink.png"
const FALLBACK_FULL := "res://assets/art/characters/explorer_hero.svg"

func id() -> String:
	var candidate := SaveService.survivor()
	if GameData.character(candidate).is_empty():
		return DEFAULT_ID
	return candidate

func info() -> Dictionary:
	var entry := GameData.character(id())
	if entry.is_empty():
		entry = GameData.character(DEFAULT_ID)
	return entry

func character_name() -> String:
	return String(info().get("name", "Aivan"))

func role() -> String:
	return String(info().get("role", "Gear Master"))

func title() -> String:
	return "%s the %s" % [character_name(), role()]

func accent() -> Color:
	return Color.from_string(String(info().get("color", "#3FA34D")), Color("#3FA34D"))

func full_body() -> String:
	return art_for(id())

func portrait() -> String:
	var p := String(info().get("portrait", ""))
	if ResourceLoader.exists(p):
		return p
	return art_for(id())

func art_for(id_: String) -> String:
	var p := FULL_ART % id_
	if ResourceLoader.exists(p):
		return p
	return FALLBACK_FULL

func art_for_blink(id_: String) -> String:
	var p := BLINK_ART % id_
	if ResourceLoader.exists(p):
		return p
	return art_for(id_)

func select(next_id: String) -> void:
	if GameData.character(next_id).is_empty():
		return
	SaveService.set_survivor(next_id)
