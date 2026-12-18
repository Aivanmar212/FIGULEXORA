class_name LearnScreen
extends FigulexoraScreen
## LEARN — session briefing, mini lesson, worked examples, reminder.
## All copy comes verbatim from data/sessions.json (client DOCX).
## Finishing the last page marks the session briefing as read.

var _sess: Dictionary = {}
var _pages: Array = []
var _page := 0
var _panel: PanelContainer
var _body_host: VBoxContainer
var _next: Button
var _prev: Button
var _counter: PanelContainer
var _dots: HBoxContainer
var _rail: VBoxContainer
var _stage_title: Label

func _ready() -> void:
	super()
	_sess = Flow.session()
	if _sess.is_empty():
		Flow.set_session(1)
		_sess = Flow.session()
	var env := String(_sess.get("environment", "jungle"))
	var d := Diorama.new()
	d.kind = env
	add_child(d)
	move_child(d, 0)
	add_scrim(0.68)
	AudioManager.play_open()
	AudioManager.play_context("adventure")
	_build_pages()
	_build_ui()
	_show_page(0)

func _build_pages() -> void:
	var learn: Dictionary = _sess.get("learn", {})
	_pages.clear()
	var intro: Array = learn.get("intro", [])
	for paragraph in intro:
		_pages.append({"kind": "intro", "text": String(paragraph)})
	_pages.append({"kind": "lesson", "text": String(learn.get("lesson", ""))})
	var examples: Array = learn.get("examples", [])
	if not examples.is_empty():
		_pages.append({"kind": "examples", "items": examples})
	_pages.append({"kind": "reminder", "text": String(learn.get("reminder", ""))})

func _build_ui() -> void:
	var m := safe_margins()
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", m.left + 32)
	margin.add_theme_constant_override("margin_right", m.right + 32)
	margin.add_theme_constant_override("margin_top", m.top + 16)
	margin.add_theme_constant_override("margin_bottom", m.bottom + 16)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)

	# ---------------------------------------------------------------- top bar
	var top_bar := PanelContainer.new()
	var tstyle := UIKit.style_glass(UIKit.RADIUS_MD, Color(0.03, 0.09, 0.20), 0.80)
	tstyle.content_margin_top = 10
	tstyle.content_margin_bottom = 10
	top_bar.add_theme_stylebox_override("panel", tstyle)
	column.add_child(top_bar)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	top_bar.add_child(top)
	var back := UIKit.make_medallion("‹", UIKit.NAVY_DEEP, 78.0)
	back.name = "BackButton"
	back.add_theme_font_size_override("font_size", 50)
	back.pressed.connect(func():
		AudioManager.play_close()
		var target := Flow.return_scene if Flow.return_scene != "" else "res://scenes/session_hub/session_hub.tscn"
		Flow.return_scene = ""
		change_scene(target))
	top.add_child(back)
	var title_col := VBoxContainer.new()
	title_col.alignment = BoxContainer.ALIGNMENT_CENTER
	title_col.add_theme_constant_override("separation", -2)
	top.add_child(title_col)
	title_col.add_child(UIKit.make_display("LEARN · SESSION %d" % int(_sess.get("number", 1)), 32, UIKit.WHITE, HORIZONTAL_ALIGNMENT_LEFT))
	title_col.add_child(UIKit.make_label(String(_sess.get("figure_title", "")).to_upper(), 20, Color(1, 1, 1, 0.72), HORIZONTAL_ALIGNMENT_LEFT))
	top.add_child(UIKit.make_spacer_h())
	_dots = HBoxContainer.new()
	_dots.alignment = BoxContainer.ALIGNMENT_CENTER
	_dots.add_theme_constant_override("separation", 7)
	top.add_child(_dots)
	_counter = UIKit.make_stat_chip("1 / %d" % _pages.size(), UIKit.GOLD, 20)
	top.add_child(_counter)

	# ---------------------------------------------------------------- body
	var body_row := HBoxContainer.new()
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_theme_constant_override("separation", 18)
	column.add_child(body_row)

	# chapter rail
	var rail_panel := UIKit.make_game_card(UIKit.SKY, UIKit.RADIUS_LG)
	body_row.add_child(rail_panel)
	_rail = VBoxContainer.new()
	_rail.add_theme_constant_override("separation", 8)
	rail_panel.add_child(_rail)

	# lesson canvas — gold-rimmed so the reading surface reads as the hero
	_panel = UIKit.make_game_card(Color("transparent"), UIKit.RADIUS_LG)
	var pstyle := UIKit.style_card(UIKit.RADIUS_LG, UIKit.GOLD)
	pstyle.content_margin_left = 46
	pstyle.content_margin_right = 46
	pstyle.content_margin_top = 34
	pstyle.content_margin_bottom = 28
	pstyle.shadow_color = Color(0.02, 0.08, 0.16, 0.30)
	pstyle.shadow_size = 22
	pstyle.shadow_offset = Vector2(0, 10)
	_panel.add_theme_stylebox_override("panel", pstyle)
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_child(_panel)
	var canvas := VBoxContainer.new()
	canvas.add_theme_constant_override("separation", 12)
	_panel.add_child(canvas)
	# 3D educational demo viewport (figure-specific, same as mini-lesson).
	var demo := _build_learn_3d_demo(String(_sess.get("figure", "simile")))
	demo.custom_minimum_size = Vector2(0, 160)
	demo.name = "Lesson3DDemo"
	canvas.add_child(demo)
	_stage_title = UIKit.make_display("", 32, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT)
	canvas.add_child(_stage_title)
	canvas.add_child(UIKit.make_divider(Color("#EDF2F9"), 2))
	_body_host = VBoxContainer.new()
	_body_host.add_theme_constant_override("separation", 10)
	_body_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas.add_child(_body_host)

	# ---------------------------------------------------------------- footer
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 18)
	column.add_child(foot)
	_prev = UIKit.make_button("BACK", "light", 26)
	_prev.name = "PrevButton"
	_prev.custom_minimum_size = Vector2(260, 108)
	_prev.pressed.connect(_on_prev)
	foot.add_child(_prev)
	_next = UIKit.make_button("NEXT", "orange", 30)
	_next.name = "NextButton"
	_next.custom_minimum_size = Vector2(380, 120)
	_next.pressed.connect(_on_next)
	foot.add_child(_next)
	_rebuild_dots()

func _rebuild_dots() -> void:
	for child in _dots.get_children():
		child.queue_free()
	for i in range(_pages.size()):
		var dot := PanelContainer.new()
		var ds := StyleBoxFlat.new()
		ds.set_corner_radius_all(999)
		ds.set_border_width_all(0)
		ds.bg_color = UIKit.YELLOW if i == _page else Color(1, 1, 1, 0.28)
		var pad := 6 if i != _page else 8
		ds.content_margin_left = pad
		ds.content_margin_right = pad
		ds.content_margin_top = pad
		ds.content_margin_bottom = pad
		dot.add_theme_stylebox_override("panel", ds)
		_dots.add_child(dot)

func _page_label(kind: String) -> String:
	match kind:
		"lesson": return "MINI LESSON"
		"examples": return "WORKED EXAMPLES"
		"reminder": return "REMEMBER"
		_: return "BRIEFING"

func _rebuild_rail() -> void:
	if _rail == null:
		return
	for child in _rail.get_children():
		child.queue_free()
	var header := UIKit.make_label("YOUR BRIEFING", 16, Color("#3E5265"), HORIZONTAL_ALIGNMENT_LEFT)
	_rail.add_child(header)
	var seen := {}
	for i in range(_pages.size()):
		var kind := String((_pages[i] as Dictionary).get("kind", "intro"))
		var label := _page_label(kind)
		if seen.has(label):
			continue
		seen[label] = true
		var active := String((_pages[_page] as Dictionary).get("kind", "intro")) == kind
		var item := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1, 1, 1, 0.95) if active else Color(0.08, 0.14, 0.20, 0.06)
		style.border_color = UIKit.GOLD if active else Color(1, 1, 1, 0.0)
		style.set_border_width_all(4 if active else 0)
		style.set_corner_radius_all(UIKit.RADIUS_SM)
		style.content_margin_left = 16
		style.content_margin_right = 16
		style.content_margin_top = 12
		style.content_margin_bottom = 12
		style.shadow_color = Color(0.02, 0.05, 0.12, 0.30 if active else 0.0)
		style.shadow_size = 10 if active else 0
		style.shadow_offset = Vector2(0, 4) if active else Vector2.ZERO
		item.add_theme_stylebox_override("panel", style)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		item.add_child(row)
		var mark := UIKit.make_label("●" if active else "○", 20, UIKit.GOLD if active else Color("#7A8B99"))
		row.add_child(mark)
		row.add_child(UIKit.make_label(label, 20, UIKit.NAVY if active else Color("#3E5265"), HORIZONTAL_ALIGNMENT_LEFT))
		_rail.add_child(item)
	var tip := UIKit.make_spacer_v()
	_rail.add_child(tip)
	var hint := UIKit.make_label("Read each page, then continue. You can come back any time.", 18, Color("#3E5265"))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rail.add_child(hint)

func _show_page(index: int) -> void:
	_page = clampi(index, 0, _pages.size() - 1)
	var page: Dictionary = _pages[_page]
	for child in _body_host.get_children():
		_body_host.remove_child(child)
		child.queue_free()
	var kind := String(page.get("kind", "intro"))
	var learn: Dictionary = _sess.get("learn", {})
	_stage_title.text = _page_label(kind) if kind != "intro" else String(learn.get("title", "BRIEFING"))
	_stage_title.add_theme_color_override("font_color", UIKit.NAVY)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body_host.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 16)
	scroll.add_child(content)
	var demo := _panel.find_child("Lesson3DDemo", true, false)
	if demo != null:
		demo.visible = kind != "intro"

	match kind:
		"intro":
			content.add_child(UIKit.make_eyebrow("WELCOME, EXPLORER"))
			var intro_text := UIKit.wrap_label(String(page.get("text", "")), 34, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
			content.add_child(intro_text)
		"lesson":
			content.add_child(UIKit.make_label("WHAT YOU NEED TO KNOW", 19, UIKit.SKY))
			content.add_child(UIKit.wrap_label(String(page.get("text", "")), 31, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT))
		"examples":
			content.add_child(UIKit.make_label("SEE IT IN ACTION", 19, UIKit.ORANGE))
			_add_examples(content, page.get("items", []))
		"reminder":
			content.add_child(UIKit.make_spacer_v(0.4))
			var reminder_card := UIKit.make_ribbon_card(UIKit.JUNGLE, UIKit.RADIUS_LG)
			reminder_card.custom_minimum_size = Vector2(0, 180)
			content.add_child(reminder_card)
			var reminder_body := reminder_card.get_node("CardRoot/CardBody")
			reminder_body.alignment = BoxContainer.ALIGNMENT_CENTER
			var reminder := UIKit.wrap_label(String(page.get("text", "")), 34, UIKit.JUNGLE_DEEP, HORIZONTAL_ALIGNMENT_CENTER)
			reminder_body.add_child(reminder)
			content.add_child(UIKit.make_spacer_v(0.4))

	_prev.disabled = _page == 0
	var last := _page == _pages.size() - 1
	_next.text = "GOT IT!" if last else "NEXT"
	var kind_name := "green" if last else "orange"
	_next.add_theme_stylebox_override("normal", UIKit.style_primary(kind_name))
	_next.add_theme_stylebox_override("hover", UIKit.style_primary(kind_name))
	_next.add_theme_stylebox_override("pressed", UIKit._button_style(kind_name, true))
	_counter.get_child(0).text = "%d / %d" % [_page + 1, _pages.size()]
	_rebuild_dots()
	_rebuild_rail()

func _add_examples(host: VBoxContainer, examples: Array) -> void:
	for entry in examples:
		if not (entry is Dictionary):
			continue
		var card := UIKit.make_game_card(Color("transparent"), UIKit.RADIUS_MD)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 8)
		card.add_child(box)
		box.add_child(UIKit.make_display("“%s”" % String(entry.get("sentence", "")), 30, UIKit.NAVY, HORIZONTAL_ALIGNMENT_LEFT))
		var q := String(entry.get("question", ""))
		if q != "":
			box.add_child(UIKit.wrap_label(q, 20, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
		var answer := String(entry.get("answer", ""))
		if answer != "":
			box.add_child(UIKit.make_label("ANSWER:  %s" % answer, 23, UIKit.JUNGLE_DEEP, HORIZONTAL_ALIGNMENT_LEFT))
		if entry.has("comparison"):
			box.add_child(UIKit.make_label("COMPARED:  %s" % String(entry.get("comparison", "")), 19, UIKit.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
		host.add_child(card)

func _build_learn_3d_demo(figure: String) -> Control:
	var wrap := SubViewportContainer.new()
	wrap.stretch = true
	wrap.custom_minimum_size = Vector2(0, 160)
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vp := SubViewport.new()
	vp.size = Vector2i(512, 160)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	wrap.add_child(vp)
	var root := Node3D.new()
	vp.add_child(root)
	var cam := Camera3D.new()
	cam.look_at_from_position(Vector3(0, 1.2, 3.5), Vector3(0, 0.4, 0), Vector3.UP)
	cam.fov = 48.0
	vp.add_child(cam)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, -30, 0)
	light.light_energy = 1.2
	vp.add_child(light)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.12, 0.20, 0.9)
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	match figure:
		"simile":
			var a := MeshInstance3D.new()
			var am := SphereMesh.new(); am.radius = 0.35; am.height = 0.7
			a.mesh = am
			var amat := StandardMaterial3D.new(); amat.albedo_color = Color("#FFD23F")
			a.material_override = amat
			a.position = Vector3(-1.0, 0.4, 0)
			root.add_child(a)
			var b := MeshInstance3D.new()
			var bm := BoxMesh.new(); bm.size = Vector3(0.6, 0.6, 0.6)
			b.mesh = bm
			var bmat := StandardMaterial3D.new(); bmat.albedo_color = Color("#2E8BD0")
			b.material_override = bmat
			b.position = Vector3(1.0, 0.4, 0)
			root.add_child(b)
			var bridge := MeshInstance3D.new()
			var brm := CylinderMesh.new(); brm.top_radius = 0.04; brm.bottom_radius = 0.04; brm.height = 2.0
			bridge.mesh = brm
			var brmat := StandardMaterial3D.new(); brmat.albedo_color = Color("#FF8A3D"); brmat.emission_enabled = true; brmat.emission = Color("#FF8A3D"); brmat.emission_energy_multiplier = 0.6
			bridge.material_override = brmat
			bridge.position = Vector3(0, 0.4, 0)
			bridge.rotation_degrees = Vector3(0, 0, 90)
			root.add_child(bridge)
		"metaphor":
			var heart := MeshInstance3D.new()
			var hm := SphereMesh.new(); hm.radius = 0.45; hm.height = 0.9
			heart.mesh = hm
			var hmat := StandardMaterial3D.new(); hmat.albedo_color = Color("#8A8A8A"); hmat.metallic = 0.3; hmat.roughness = 0.8
			heart.material_override = hmat
			heart.position = Vector3(0, 0.4, 0)
			root.add_child(heart)
			var glow := MeshInstance3D.new()
			var gm := SphereMesh.new(); gm.radius = 0.6; gm.height = 1.2
			glow.mesh = gm
			var gmat := StandardMaterial3D.new(); gmat.albedo_color = Color("#FFD23F"); gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gmat.albedo_color.a = 0.2; gmat.emission_enabled = true; gmat.emission = Color("#FFD23F"); gmat.emission_energy_multiplier = 0.4
			glow.material_override = gmat
			glow.position = Vector3(0, 0.4, 0)
			root.add_child(glow)
		"personification":
			for i in range(4):
				var t := float(i) / 4.0
				var puff := MeshInstance3D.new()
				var pm := SphereMesh.new(); pm.radius = 0.2 + t * 0.1; pm.height = pm.radius * 2
				puff.mesh = pm
				var pmat := StandardMaterial3D.new(); pmat.albedo_color = Color("#A6D4F0"); pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; pmat.albedo_color.a = 0.5 - t * 0.3
				puff.material_override = pmat
				puff.position = Vector3(-1.2 + t * 2.4, 0.4 + t * 0.3, 0)
				root.add_child(puff)
			var body := MeshInstance3D.new()
			var bm := BoxMesh.new(); bm.size = Vector3(0.25, 0.7, 0.15)
			body.mesh = bm
			var bmat := StandardMaterial3D.new(); bmat.albedo_color = Color("#FF8A3D")
			body.material_override = bmat
			body.position = Vector3(0, 0.35, 0)
			root.add_child(body)
			var head := MeshInstance3D.new()
			var hm := SphereMesh.new(); hm.radius = 0.15; hm.height = 0.3
			head.mesh = hm
			var hmat := StandardMaterial3D.new(); hmat.albedo_color = Color("#E8B98A")
			head.material_override = hmat
			head.position = Vector3(0, 0.8, 0)
			root.add_child(head)
		_:
			var box := MeshInstance3D.new()
			var bm := BoxMesh.new(); bm.size = Vector3(0.6, 0.6, 0.6)
			box.mesh = bm
			var bmat := StandardMaterial3D.new(); bmat.albedo_color = Color("#5CB860")
			box.material_override = bmat
			box.position = Vector3(0, 0.4, 0)
			root.add_child(box)
	var tween := root.create_tween().set_loops()
	tween.tween_property(root, "rotation:y", TAU, 6.0).set_trans(Tween.TRANS_LINEAR)
	return wrap

func _on_prev() -> void:
	if _page <= 0:
		return
	AudioManager.play_click()
	_show_page(_page - 1)

func _on_next() -> void:
	if _page < _pages.size() - 1:
		AudioManager.play_click()
		_show_page(_page + 1)
		return
	AudioManager.play_complete()
	SaveService.mark_learned(String(_sess.get("id", "")))
	change_scene("res://scenes/session_hub/session_hub.tscn")
