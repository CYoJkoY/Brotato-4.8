class_name FireballProjectile
extends PlayerProjectile

@onready var burning_particles = $BurningParticles


func shoot() -> void :
	super.shoot()
	burning_particles.restart()


func stop(_from_screen_border: bool = false) -> void :
	super.stop(_from_screen_border)
	burning_particles.emitting = false
