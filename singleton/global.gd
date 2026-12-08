extends Node

signal score_update

var player

var score:= 0:
	set(value):
		score = value
		score_update.emit(value)
		
func play_sound(stream: AudioStream, volume_db := 0.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = randf_range(0.9, 1.1)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
