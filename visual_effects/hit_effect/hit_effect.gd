extends AnimatedSprite2D

signal effect_completed(object)



func play_effect(anim: String = "", backwards: bool = false) -> void :
	show()
	super.play(anim, backwards)


func _on_HitEffect_animation_finished() -> void :
	hide()
	stop()
	frame = 0
	emit_signal("effect_completed", self)
