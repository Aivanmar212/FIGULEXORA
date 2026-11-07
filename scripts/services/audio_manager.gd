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

## Music (Phase 6). Accepts an AudioStream path once licensed assets land.
func play_music(stream_path: String, loop: bool = true, volume_db: float = -6.0) -> void:
	var stream := load(stream_path) as AudioStream
	if stream == null:
		push_warning("AudioManager: music not found %s" % stream_path)
		return
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = wav.data.size() / 2
	stop_music()
	_music_player = AudioStreamPlayer.new()
	_music_player.stream = stream
	_music_player.bus = "Music"
	_music_player.volume_db = volume_db
	add_child(_music_player)
	_music_player.play()

func stop_music() -> void:
	if _music_player and _music_player.playing:
		_music_player.stop()
	if _music_player:
		_music_player.queue_free()
	_music_player = null
