class_name MiniLessonScreen
extends FigulexoraScreen
## Mini Lesson (client flow): shown before gameplay for a selected figure.
## Parameter: Flow.figure = "simile" | "metaphor" | "personification" | "mastery".
## All copy is loaded from Content (data-driven). NEXT routes to gameplay.

var _figure := "simile"

func _ready() -> void:
	super()
	_figure = Flow.figure if Flow.figure != "" else "simile"
	if _figure not in ["simile", "metaphor", "personification", "mastery"]:
		_figure = "simile"
	var env := Content.figure_environment(_figure)
	add_backdrop("res://assets/art/backgrounds/bg_map_%s.svg" % env)
	add_scrim(0.24)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_build_ui()

func _build_ui() -> void:
	var lesson: Dictionary = Content.figure_lesson(_figure)
	var title := String(lesson.get("title", Content.figure_title(_figure)))
	var definition := String(lesson.get("definition", ""))
	var example := String(lesson.get("example", ""))
	var reminder := String(lesson.get("reminder", ""))
	var accent := Content.figure_color(_figure)

	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 36)
	margin.add_theme_constant_override("margin_right", m.right + 36)
	margin.add_theme_constant_override("margin_top", m.top + 14)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 14)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var header := PanelContainer.new()
	var hst := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.82)
	hst.content_margin_left = 18
	hst.content_margin_right = 18
	hst.content_margin_top = 10
	hst.content_margin_bottom = 10
	hst.border_color = Color(1, 1, 1, 0.16)
	header.add_theme_stylebox_override("panel", hst)
	root.add_child(header)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	header.add_child(top)
	var back := UIKit.make_medallion("<", UIKit.NAVY_DEEP, 78.0)
	back.name = "BackButton"
	back.pressed.connect(func(): AudioManager.play_close(); change_scene("res://scenes/world_map/world_map.tscn"))
	top.add_child(back)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	titles.add_theme_constant_override("separation", -4)
	top.add_child(titles)
	var tt := UIKit.make_display("MINI LESSON", 30, UIKit.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	tt.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.14, 0.45))
	tt.add_theme_constant_override("outline_size", 6)
	titles.add_child(tt)
	titles.add_child(UIKit.make_label(Content.figure_title(_figure), 18, Color(1, 1, 1, 0.80), HORIZONTAL_ALIGNMENT_LEFT))
	top.add_child(UIKit.make_stat_chip_dark("★ %d" % SaveService.active_points(), UIKit.YELLOW, 18))

	# Large font setting can make the lesson card taller than the viewport. Only
	# then does the card area scroll, keeping NEXT pinned below it; the default
	# composition keeps the card vertically centred.
	var center_parent: Container = root
	if UIKit.font_scale > 1.1:
		var scroll := ScrollContainer.new()
		scroll.name = "LessonScroll"
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		root.add_child(scroll)
		center_parent = scroll
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_parent.add_child(center)
	var card := _make_lesson_card(accent)
	card.custom_minimum_size = Vector2(1280, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	center.add_child(card)
	var box: VBoxContainer = card.get_node("Box")
	(box.get_node("Kicker") as Label).text = "BEFORE YOU PLAY"
	(box.get_node("Title") as Label).text = title
	(box.get_node("Title") as Label).add_theme_color_override("font_color", accent)
	(box.get_node("Definition") as Label).text = definition
	var ex_panel := box.get_node("ExampleBox") as PanelContainer
	ex_panel.visible = example != ""
	(ex_panel.get_node("ExampleVBox/Example") as Label).text = example
	var rem := box.get_node("Reminder") as Label
	rem.text = reminder
	rem.visible = reminder != ""

	# Phase 6 — 3D educational demonstration (figure-specific, interactive).
	var demo := _build_3d_demo(_figure)
	demo.name = "Lesson3DDemo"
	demo.custom_minimum_size = Vector2(0, 220)
	box.add_child(demo)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 16)
	root.add_child(actions)
	var next_btn := UIKit.make_button("NEXT", "orange", 38)
	next_btn.name = "NextButton"
	next_btn.custom_minimum_size = Vector2(440, 120)
	next_btn.pressed.connect(_on_next)
	actions.add_child(next_btn)

func _make_lesson_card(accent: Color) -> PanelContainer:
	var panel := UIKit.make_game_card(accent, UIKit.RADIUS_LG)
	var st := UIKit.style_card(UIKit.RADIUS_LG, accent)
	st.content_margin_left = 36
	st.content_margin_right = 36
	st.content_margin_top = 26
	st.content_margin_bottom = 26
	st.shadow_color = Color(0.02, 0.08, 0.16, 0.30)
	st.shadow_size = 22
	st.shadow_offset = Vector2(0, 10)
	panel.add_theme_stylebox_override("panel", st)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var kicker := UIKit.make_eyebrow("")
	kicker.name = "Kicker"
	box.add_child(kicker)
	var title := UIKit.make_display("", 48, accent)
	title.name = "Title"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(title)
	var defn := UIKit.wrap_label("", 30, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	defn.name = "Definition"
	box.add_child(defn)
	var ex_box := PanelContainer.new()
	ex_box.name = "ExampleBox"
	var est := StyleBoxFlat.new()
	est.bg_color = Color("#F1F7FF")
	est.set_corner_radius_all(16)
	est.content_margin_left = 20
	est.content_margin_right = 20
	est.content_margin_top = 10
	est.content_margin_bottom = 10
	ex_box.add_theme_stylebox_override("panel", est)
	var ev := VBoxContainer.new()
	ev.name = "ExampleVBox"
	ev.add_theme_constant_override("separation", 4)
	ex_box.add_child(ev)
	ev.add_child(UIKit.make_eyebrow("EXAMPLE", UIKit.BLUE))
	var ex := UIKit.make_label("", 32, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	ex.name = "Example"
	ex.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ev.add_child(ex)
	box.add_child(ex_box)
	box.add_child(UIKit.make_eyebrow("REMEMBER"))
	var rem := UIKit.wrap_label("", 24, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER)
	rem.name = "Reminder"
	box.add_child(rem)
	return panel

## Phase 6 — 3D educational demonstration (figure-specific, interactive).
func _build_3d_demo(figure: String) -> Control:
	var wrap := SubViewportContainer.new()
	wrap.stretch = true
	wrap.custom_minimum_size = Vector2(0, 220)
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vp := SubViewport.new()
	vp.size = Vector2i(512, 220)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	wrap.add_child(vp)
	var root := Node3D.new()
	vp.add_child(root)
	var cam := Camera3D.new()
	cam.look_at_from_position(Vector3(0, 1.5, 4.0), Vector3(0, 0.5, 0), Vector3.UP)
	cam.fov = 45.0
	vp.add_child(cam)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, -30, 0)
	light.light_energy = 1.2
	vp.add_child(light)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.1, 0.15, 0.25, 0.8)
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	match figure:
		"simile":
			# Two objects connected by "like/as" bridge.
			var a := MeshInstance3D.new()
			var am := SphereMesh.new(); am.radius = 0.4; am.height = 0.8
			a.mesh = am
			var amat := StandardMaterial3D.new(); amat.albedo_color = Color("#FFD23F")
			a.material_override = amat
			a.position = Vector3(-1.2, 0.5, 0)
			root.add_child(a)
			var b := MeshInstance3D.new()
			var bm := BoxMesh.new(); bm.size = Vector3(0.8, 0.8, 0.8)
			b.mesh = bm
			var bmat := StandardMaterial3D.new(); bmat.albedo_color = Color("#2E8BD0")
			b.material_override = bmat
			b.position = Vector3(1.2, 0.5, 0)
			root.add_child(b)
			# Bridge (like/as)
			var bridge := MeshInstance3D.new()
			var brm := CylinderMesh.new(); brm.top_radius = 0.05; brm.bottom_radius = 0.05; brm.height = 2.4
			bridge.mesh = brm
			var brmat := StandardMaterial3D.new(); brmat.albedo_color = Color("#FF8A3D"); brmat.emission_enabled = true; brmat.emission = Color("#FF8A3D"); brmat.emission_energy_multiplier = 0.8
			bridge.material_override = brmat
			bridge.position = Vector3(0, 0.5, 0)
			bridge.rotation_degrees = Vector3(0, 0, 90)
			root.add_child(bridge)
		"metaphor":
			# One object becomes another (stone heart).
			var heart := MeshInstance3D.new()
			var hm := SphereMesh.new(); hm.radius = 0.5; hm.height = 1.0
			heart.mesh = hm
			var hmat := StandardMaterial3D.new(); hmat.albedo_color = Color("#8A8A8A"); hmat.metallic = 0.3; hmat.roughness = 0.8
			heart.material_override = hmat
			heart.position = Vector3(0, 0.5, 0)
			root.add_child(heart)
			# Glow to show transformation.
			var glow := MeshInstance3D.new()
			var gm := SphereMesh.new(); gm.radius = 0.7; gm.height = 1.4
			glow.mesh = gm
			var gmat := StandardMaterial3D.new(); gmat.albedo_color = Color("#FFD23F"); gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gmat.albedo_color.a = 0.25; gmat.emission_enabled = true; gmat.emission = Color("#FFD23F"); gmat.emission_energy_multiplier = 0.5
			glow.material_override = gmat
			glow.position = Vector3(0, 0.5, 0)
			root.add_child(glow)
		"personification":
			# Wind gust (moving spheres).
			for i in range(5):
				var t := float(i) / 5.0
				var puff := MeshInstance3D.new()
				var pm := SphereMesh.new(); pm.radius = 0.25 + t * 0.15; pm.height = pm.radius * 2
				puff.mesh = pm
				var pmat := StandardMaterial3D.new(); pmat.albedo_color = Color("#A6D4F0"); pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; pmat.albedo_color.a = 0.6 - t * 0.4
				puff.material_override = pmat
				puff.position = Vector3(-1.5 + t * 3.0, 0.5 + t * 0.5, 0)
				root.add_child(puff)
			# A "walking" stick figure (simple blocks).
			var body := MeshInstance3D.new()
			var bm := BoxMesh.new(); bm.size = Vector3(0.3, 0.8, 0.2)
			body.mesh = bm
			var bmat := StandardMaterial3D.new(); bmat.albedo_color = Color("#FF8A3D")
			body.material_override = bmat
			body.position = Vector3(0, 0.4, 0)
			root.add_child(body)
			var head := MeshInstance3D.new()
			var hm := SphereMesh.new(); hm.radius = 0.2; hm.height = 0.4
			head.mesh = hm
			var hmat := StandardMaterial3D.new(); hmat.albedo_color = Color("#E8B98A")
			head.material_override = hmat
			head.position = Vector3(0, 0.95, 0)
			root.add_child(head)
		_:
			var box := MeshInstance3D.new()
			var bm := BoxMesh.new(); bm.size = Vector3(0.8, 0.8, 0.8)
			box.mesh = bm
			var bmat := StandardMaterial3D.new(); bmat.albedo_color = Color("#5CB860")
			box.material_override = bmat
			box.position = Vector3(0, 0.4, 0)
			root.add_child(box)
	# Slow rotation for the demo.
	var tween := root.create_tween().set_loops()
	tween.tween_property(root, "rotation:y", TAU, 8.0).set_trans(Tween.TRANS_LINEAR)
	return wrap

func _on_next() -> void:
	AudioManager.play_select()
	_start_gameplay()

func _start_gameplay() -> void:
	var sess: Dictionary = Content.next_session_for_figure(_figure)
	if sess.is_empty():
		change_scene("res://scenes/world_map/world_map.tscn")
		return
	Flow.figure = String(sess.get("figure", _figure))
	Flow.set_session(int(sess.get("number", 1)))
	Flow.entry_level = 0
	# Do not force LEARN/EXPLORE completion flags here (audit F1): the learner
	# must complete the intended session requirements through the Session Hub.
	if String(sess.get("figure", "")) == "mastery":
		change_scene("res://scenes/mastery/mastery.tscn")
		return
	Flow.return_scene = "res://scenes/world_map/world_map.tscn"
	change_scene("res://scenes/session_hub/session_hub.tscn")
