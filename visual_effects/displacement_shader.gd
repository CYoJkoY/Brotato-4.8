@tool
extends Shader


func _init() -> void:
	set_default_texture_parameter(&"tex_frg_4", preload("res://visual_effects/displacement_noise.png"))
