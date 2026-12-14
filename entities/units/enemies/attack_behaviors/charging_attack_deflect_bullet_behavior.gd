class_name ChargingAttackDeflectBulletBehavior
extends ChargingAttackBehavior

@export var deflect_stop_before_CD: float = 20.0

func reset() -> void :
	super.reset()
	_parent._is_during_deflect_charge = false

func physics_process(delta: float) -> void :
	super.physics_process(delta)
	if _current_cd <= deflect_stop_before_CD:
		_parent._is_during_deflect_charge = false

func shoot() -> void :

	super.shoot()
	_parent._is_during_deflect_charge = true
