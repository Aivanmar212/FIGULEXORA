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
	# Comfortable base sizes for a 1920x1080 design space. Screens may override
	# per-label, but every unstyled control now reads clearly on a phone too.
	theme.default_font_size = 30
	theme.set_font_size("Button", "font_size", 30)
	theme.set_font_size("LineEdit", "font_size", 32)
	theme.set_font_size("PopupMenu", "font_size", 28)
	theme.set_font_size("TooltipLabel", "font_size", 24)
	get_tree().root.theme = theme
	UIKit.apply_settings()
	SaveService.apply_window_settings()
