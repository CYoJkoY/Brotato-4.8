class_name Narwhal
extends Enemy

@onready var _charging_shoot_projectiles_behavior = $ChargingShootProjectilesBehavior

var shot = false

func _ready() -> void :
	super._ready()
	_charging_shoot_projectiles_behavior.init(self)
	register_attack_behavior(_charging_shoot_projectiles_behavior)


func respawn() -> void :
	super.respawn()
	shot = false


func _physics_process(_delta: float) -> void :
	super._physics_process(_delta)
	if _move_locked and not shot and not dead:
		shot = true
		_charging_shoot_projectiles_behavior.shoot()
	elif not _move_locked:
		shot = false
