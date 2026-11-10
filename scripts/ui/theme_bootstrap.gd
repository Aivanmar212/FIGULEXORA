extends Node
## Applies the FIGULEXORA typography to the whole UI tree.
## Baloo 2 (display / wood signs / buttons) + Nunito (body), both SIL OFL.
## Fonts are bundled with their license files in assets/fonts/.

const DISPLAY_PATH := "res://assets/fonts/Baloo2-Variable.ttf"
const BODY_PATH := "res://assets/fonts/Nunito-Variable.ttf"

var display_font: FontFile
var body_font: FontFile

func _ready() -> void:
	display_font = load(DISPLAY_PATH) as FontFile
	body_font = load(BODY_PATH) as FontFile
	var theme := Theme.new()
	theme.default_font = body_font
	theme.default_font_size = 24
	get_tree().root.theme = theme
	UIKit.apply_settings()
