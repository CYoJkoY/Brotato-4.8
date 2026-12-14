class_name PooledParticles
extends CPUParticles2D

@onready var _finished_timer: Timer = $"%FinishedTimer"


signal effect_completed(object)


func _ready():
	var _error: = _finished_timer.connect("timeout", Callable(self, "_on_FinishedTimer_timeout"))


func restart_effect() -> void :
	show()
	_finished_timer.start()
	super.restart()


func _on_FinishedTimer_timeout() -> void :
	emit_signal("effect_completed", self)
