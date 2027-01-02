extends Node

@export var music_player: AudioStreamPlayer
@export var global_sfx_player: AudioStreamPlayer

func _ready() -> void:
	assert(music_player != null, "%s: 'music_player' обязателен для работы!" % name)
	assert(global_sfx_player != null, "%s: 'global_sfx_player' обязателен для работы!" % name)
	
	music_player.finished.connect(_on_music_finished)

func play_music(stream: AudioStream) -> void:
	if stream == null:
		return
	if music_player.stream == stream and music_player.playing:
		return
	
	music_player.stream = stream
	music_player.play()

func stop_music() -> void:
	music_player.stop()

func play_global_sfx(stream: AudioStream) -> void:
	if stream == null:
		return
	global_sfx_player.stream = stream
	global_sfx_player.play()

func _on_music_finished() -> void:
	if music_player.stream != null:
		music_player.play()
