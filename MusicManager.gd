extends Node

var music_player: AudioStreamPlayer
var active_tween: Tween = null
var is_stopping := false

# Music Fades In From Initial to Final, Fades Out From Final to Initial
const INITIAL_VOLUME = -50
const FINAL_VOLUME = -10
const FADE_TIME = 1.0

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	music_player.bus = "Music"

func play_track(stream: AudioStream, fade_time: float = FADE_TIME) -> void:
	# If already playing the same track, does not restart
	if not is_stopping and music_player.stream == stream and music_player.playing:
		return
	
	is_stopping = false
	
	if active_tween and active_tween.is_valid():
		active_tween.kill()
		active_tween = null
	
	if music_player.playing:
		# Switching from one track to another
		# Fades out first
		active_tween = create_tween()
		active_tween.tween_property(music_player, "volume_db", INITIAL_VOLUME, fade_time)
		# After Fade out, then Fades in new track
		active_tween.tween_callback(func():
			music_player.stream = stream
			music_player.play()
			active_tween = create_tween()
			active_tween.tween_property(music_player, "volume_db", FINAL_VOLUME, fade_time)
		)
	else:
		# If no music was previously playing
		music_player.volume_db = INITIAL_VOLUME
		music_player.stream = stream
		music_player.play()
		# Fades in 
		active_tween = create_tween()
		active_tween.tween_property(music_player, "volume_db", FINAL_VOLUME, fade_time)
	

func stop_track(fade_time: float = FADE_TIME) -> void:
	if not music_player.playing:
		return
	
	is_stopping = true
	
	# Kills any active fade out or fade in
	if active_tween and active_tween.is_valid():
		active_tween.kill()
		active_tween = null
	
	# Fade out
	active_tween = create_tween()
	active_tween.tween_property(music_player, "volume_db", INITIAL_VOLUME, fade_time)
	active_tween.tween_callback(func():
		music_player.stop()
		active_tween = null
		is_stopping = false
	)
