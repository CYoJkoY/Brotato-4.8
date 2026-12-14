extends AudioStreamPlayer2D
class_name RandomPitchAudio

func _ready():
	pitch_scale = randf_range(0.8, 1.2)
