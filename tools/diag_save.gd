extends Node
## One-off diagnostic: how does THIS save resolve under the current build?
## Run: godot --headless --path . res://tools/diag_save.tscn -- --qa-fresh-profile
## (the QA profile file is a SCRATCH COPY — the production save is never loaded or written)

func _ready() -> void:
	var lines := [
		"schema: %d" % int(SaveService._cfg.get_value("meta", "schema", -1)),
		"crash_story_migrated_v3: %s" % str(SaveService._cfg.get_value("meta", SaveService.CRASH_MIGRATION_V3_KEY, "<unset>")),
		"crash_site_migrated_v4: %s" % str(SaveService._cfg.get_value("meta", SaveService.CRASH_SITE_MIGRATION_V4_KEY, "<unset>")),
		"crash_site_v4_action: %s" % str(SaveService._cfg.get_value("meta", "crash_site_v4_action", "<unset>")),
		"crash_site_migrated_v5: %s" % str(SaveService._cfg.get_value("meta", SaveService.CRASH_SITE_MIGRATION_V5_KEY, "<unset>")),
		"crash_site_v5_action: %s" % str(SaveService._cfg.get_value("meta", "crash_site_v5_action", "<unset>")),
		"intro_seen: %s" % str(SaveService.intro_seen()),
		"crash_story_seen: %s" % str(SaveService.crash_story_seen()),
		"crash_site_seen: %s" % str(SaveService.crash_site_seen()),
		"points: %d" % SaveService.points(),
		"correct: %d" % SaveService.correct(),
		"simile cleared: %d" % Progress.cleared("simile"),
	]
	for l in lines:
		print("SAVE DIAG | ", l)
	get_tree().quit(0)
