extends Control
## FIGULEXORA — Illustrated explorer host (full-body illustrated PNG).
##
## Replaces the rejected segmented puppet with a single illustrated sprite,
## plus a blink overlay shown a few times a second and a subtle idle sway.
## Node contract: characters live at "GuideCharacter"/"ExplorerHost"/"SplashHero"/
## named with {id}_full; the blink overlay is a child Sprite2D at layer 2.

const ART_DIR := "res://assets/art/characters/rig/illustrated/"
const CHARS := ["aivan", "adrian", "kai", "ruby", "dimple", "flor", "kate", "marie"]

var _body: TextureRect
var _blink: TextureRect
var _state := "idle"
var _wave_tween: Tween
var _sway_tween: Tween
var _character_id := ""

func set_character(id: String) -> void:
	_character_id = id
	var body_path := ART_DIR + id + "_full.png"
	var blink_path := ART_DIR + id + "_blink.png"
	if _body == null:
		# called before the host enters the tree — textures attach in _ready()
		return
	_body.texture = load(body_path) as Texture2D
	_blink.texture = load(blink_path) as Texture2D

func _ready() -> void:
	# body
	_body = TextureRect.new()
	_body.name = "Body"
	_body.anchor_left = 0.0
	_body.anchor_top = 0.0
	_body.anchor_right = 1.0
	_body.anchor_bottom = 1.0
	_body.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_body.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_body)
	# blink overlay (same extent, hidden by default)
	_blink = TextureRect.new()
	_blink.name = "Blink"
	_blink.anchor_left = 0.0
	_blink.anchor_top = 0.0
	_blink.anchor_right = 1.0
	_blink.anchor_bottom = 1.0
	_blink.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_blink.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_blink.visible = false
	_blink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.add_child(_blink)
	# default to aivan (matching SaveService default)
	if _character_id == "":
		_character_id = "aivan"
	set_character(_character_id)
	# start animations
	_start_sway()
	_blink_loop()

func _start_sway() -> void:
	var tw := create_tween().set_loops()
	tw.tween_property(self, "scale", Vector2(1.012, 0.995), 1.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "scale", Vector2.ONE, 1.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_sway_tween = tw

func _blink_loop() -> void:
	while is_inside_tree():
		var delay := randf_range(2.4, 5.8)
		await get_tree().create_timer(delay).timeout
		if not is_inside_tree():
			return
		_blink.visible = true
		var tw := create_tween()
		tw.tween_interval(0.09)
		tw.tween_callback(func(): _blink.visible = false)
		await tw.finished

## Wave: sweep the sprite to greet (splash/welcome) — a side-to-side rock.
func play_wave() -> void:
	if _state == "wave":
		return
	_state = "wave"
	if _wave_tween:
		_wave_tween.kill()
	var tw := create_tween()
	for r in [ -0.11, 0.12, -0.08, 0.09, -0.04, 0.0 ]:
		tw.tween_property(self, "rotation", r, 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): _state = "idle")
	_wave_tween = tw

## Small correct-answer hop (play/screens).
func play_react_good() -> void:
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.04, 0.94), 0.08).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "scale", Vector2(0.97, 1.06), 0.16).set_trans(Tween.TRANS_BACK)
	tw.tween_property(self, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE)

## Small incorrect-answer shake (play/screens).
func play_react_bad() -> void:
	var tw := create_tween()
	for r in [ -0.06, 0.07, -0.05, 0.045, -0.03, 0.0 ]:
		tw.tween_property(self, "rotation", r, 0.055).set_trans(Tween.TRANS_SINE)

func play_think() -> void:
	var tw := create_tween()
	tw.tween_property(self, "rotation", 0.10, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "position:y", position.y - 6.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func play_point() -> void:
	if _state == "wave":
		return
	_state = "point"
	var tw := create_tween()
	tw.tween_property(self, "rotation", -0.055, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.8)
	tw.tween_property(self, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): _state = "idle")

func wave_once() -> void:
	play_wave()

func party_reset(id: String) -> void:
	_character_id = id
	set_character(id)

func get_character_id() -> String:
	return _character_id
