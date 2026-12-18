extends Node2D
## Temporary rig preview harness (dev only). Saves staged captures.
const OUT := "res://FIGULEXORA_PLANNING/VISUAL_UPGRADE/UI_UX_TRANSFORMATION/after/rig"

var _rig: Node2D
var _frames := 0

func _ready() -> void:
	var wd := Timer.new()
	wd.wait_time = 30.0
	wd.one_shot = true
	wd.autostart = true
	wd.timeout.connect(func(): get_tree().quit(1))
	add_child(wd)
	var back := ColorRect.new()
	back.color = Color(0.06, 0.10, 0.16)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	_rig = load("res://scripts/characters/explorer_rig.gd").new()
	_rig.name = "ExplorerRig"
	_rig.position = Vector2(640, 360)
	_rig.scale = Vector2(1.35, 1.35)
	add_child(_rig)

func _process(_delta: float) -> void:
	_frames += 1
	match _frames:
		40:
			_snap("01_idle")
		120:
			_rig.play("wave")
			_snap("02_wave")
		160:
			_snap("03_wave_hold")
		220:
			_rig.play("celebrate")
			_snap("04_celebrate")
		280:
			_snap("05_celebrate_hop")
		330:
			_rig.play("think")
			_snap("06_think")
		420:
			_snap("07_done")
			print("RIG PREVIEW DONE")
			get_tree().quit(0)

func _snap(name: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var vp := get_viewport()
	var img := vp.get_texture().get_image() if vp else null
	if img:
		var err := img.save_png("%s/%s.png" % [OUT, name])
		print("saved ", name, " err=", err)
