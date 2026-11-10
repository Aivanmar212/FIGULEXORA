extends Node
## FIGULEXORA audio manager (offline, licensed-or-original assets only).
## Buses are created at runtime to stay renderer/version agnostic: Master -> Music, SFX.
## SFX are original synthesized WAVs (tools/audio_gen). Music assets are added in Phase 6.

const SFX_PATHS := {
	"click": "res://assets/audio/sfx/click.wav",
	"open": "res://assets/audio/sfx/open.wav",
	"close": "res://assets/audio/sfx/close.wav",
	"select": "res://assets/audio/sfx/select.wav",
	"correct": "res://assets/audio/sfx/correct.wav",
	"wrong": "res://assets/audio/sfx/wrong.wav",
	"unlock": "res://assets/audio/sfx/unlock.wav",
	"star": "res://assets/audio/sfx/star.wav",
	"transition": "res://assets/audio/sfx/transition.wav",
	"complete": "res://assets/audio/sfx/complete.wav",
}

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer = null

func _ready() -> void:
	_ensure_buses()
	_load_sfx()
	SaveService.apply_audio_settings()

func _ensure_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")

func _load_sfx() -> void:
	for key in SFX_PATHS:
		var stream: AudioStream = load(SFX_PATHS[key]) as AudioStream
		if stream:
			_streams[key] = stream
		else:
			push_warning("AudioManager: missing SFX %s" % SFX_PATHS[key])

func _free_player() -> AudioStreamPlayer:
	for p in _players:
		if not p.playing:
			return p
	var p := AudioStreamPlayer.new()
	p.bus = "SFX"
	add_child(p)
	_players.append(p)
	return p

func play(name: String, pitch_scale: float = 1.0, volume_db: float = 0.0) -> void:
	if not SaveService.sfx_on():
		return
	var stream: AudioStream = _streams.get(name) as AudioStream
	if stream == null:
		return
	var p := _free_player()
	p.stream = stream
	p.pitch_scale = pitch_scale
	p.volume_db = volume_db
	p.play()

func play_click() -> void: play("click")
func play_open() -> void: play("open")
func play_close() -> void: play("close")
func play_select() -> void: play("select")
func play_correct() -> void: play("correct")
func play_wrong() -> void: play("wrong")
func play_unlock() -> void: play("unlock")
func play_star() -> void: play("star")
func play_transition() -> void: play("transition")
func play_complete() -> void: play("complete")

const MUSIC := {
	"menu": "res://assets/audio/music/menu_theme.wav",
	"adventure": "res://assets/audio/music/adventure_theme.wav",
	"mastery": "res://assets/audio/music/mastery_theme.wav",
}
const AMBIENCE := {
	"jungle": "res://assets/audio/ambience/jungle_ambience.wav",
	"river": "res://assets/audio/ambience/river_ambience.wav",
}

var _music_path := ""
var _ambience_player: AudioStreamPlayer = null
var _ambience_path := ""

## Context-aware music for M6 (original synthesized loops, documented in asset credits).
func play_context(context: String) -> void:
	match context:
		"menu", "home", "support":
			play_music(MUSIC["menu"], true, -10.0)
			stop_ambience()
		"adventure", "jungle", "repair":
			play_music(MUSIC["adventure"], true, -11.0)
			play_ambience(AMBIENCE.get("jungle", ""))
		"river":
			play_music(MUSIC["adventure"], true, -11.0)
			play_ambience(AMBIENCE.get("river", ""))
		"mastery", "finale":
			play_music(MUSIC["mastery"], true, -10.0)
			stop_ambience()
		"silent":
			stop_music()
			stop_ambience()
		_:
			play_music(MUSIC["menu"], true, -10.0)
			stop_ambience()

## Frame-accurate loop end for the bundled WAVs. They are imported as QOA
## (compressed), so data.size() is NOT a frame count; using it truncated the
## music to a small fraction of the track. get_length() is format-independent.
func _loop_end_frames(wav: AudioStreamWAV) -> int:
	var frames := int(round(wav.get_length() * float(wav.mix_rate)))
	if frames <= 0:
		frames = int(wav.data.size() / 2)
	return maxi(1, frames)

func _configure_loop(wav: AudioStreamWAV, loop: bool) -> void:
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = _loop_end_frames(wav)
	else:
		wav.loop_mode = AudioStreamWAV.LOOP_DISABLED

func play_music(stream_path: String, loop: bool = true, volume_db: float = -8.0) -> void:
	if stream_path == "" or not SaveService.music_on():
		if _music_player == null or not _music_player.playing:
			_music_path = stream_path
		return
	if _music_path == stream_path and _music_player != null and _music_player.playing:
		return
	var stream := load(stream_path) as AudioStream
	if stream == null:
		push_warning("AudioManager: music not found %s" % stream_path)
		return
	if stream is AudioStreamWAV:
		_configure_loop(stream as AudioStreamWAV, loop)
	stop_music_player()
	_music_player = AudioStreamPlayer.new()
	_music_player.stream = stream
	_music_player.bus = "Music"
	_music_player.volume_db = volume_db
	add_child(_music_player)
	_music_player.play()
	_music_path = stream_path

func play_ambience(stream_path: String, volume_db: float = -16.0) -> void:
	if stream_path == "" or not SaveService.music_on():
		stop_ambience()
		return
	if _ambience_path == stream_path and _ambience_player != null and _ambience_player.playing:
		return
	var stream := load(stream_path) as AudioStream
	if stream == null:
		return
	if stream is AudioStreamWAV:
		_configure_loop(stream as AudioStreamWAV, true)
	stop_ambience()
	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.stream = stream
	_ambience_player.bus = "Music"
	_ambience_player.volume_db = volume_db
	add_child(_ambience_player)
	_ambience_player.play()
	_ambience_path = stream_path

func stop_music_player() -> void:
	if _music_player and is_instance_valid(_music_player):
		_music_player.stop()
		_music_player.queue_free()
	_music_player = null
	_music_path = ""

func stop_music() -> void:
	stop_music_player()
	stop_ambience()

func stop_ambience() -> void:
	if _ambience_player and is_instance_valid(_ambience_player):
		_ambience_player.stop()
		_ambience_player.queue_free()
	_ambience_player = null
	_ambience_path = ""
