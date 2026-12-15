extends Boss

@onready var _spawning_shooting_behavior = $SpawningShootingBehavior


func _ready() -> void :
	super._ready()
	_spawning_shooting_behavior.init(self)
	register_attack_behavior(_spawning_shooting_behavior)


func shoot() -> void :
	super.shoot()

	if _current_state == 0:
		_spawning_shooting_behavior.shoot()
