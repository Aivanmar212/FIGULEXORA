extends Node

func _ready() -> void:
	var s := load("res://scripts/characters/explorer_rig.gd")
	print("script resource type: ", typeof(s))
	var wrap := Control.new()
	wrap.name = "WelcomeHeroWrap"
	wrap.custom_minimum_size = Vector2(560, 620)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wrap)
	var hero: Node2D = s.new() as Node2D
	hero.name = "WelcomeHero"
	hero.position = Vector2(280, 610)
	hero.scale = Vector2(1.28, 1.28)
	wrap.add_child(hero)
	hero.play("wave")
	print("PLAY OK")
