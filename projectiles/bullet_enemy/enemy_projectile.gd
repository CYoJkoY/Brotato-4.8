class_name EnemyProjectile
extends Projectile

var _has_custom_material: = false


func _ready() -> void :
	super._ready()
	shoot()


func shoot() -> void :
	super.shoot()

	if not _has_custom_material:
		_sprite.material = Utils.projectile_outline_petrol_shadermat if evolution_puddle_type == EVOLUTION_PUDDLE_PETROL else Utils.projectile_outline_shadermat
	if ProgressData.settings.projectile_highlighting:
		_sprite.material.set_shader_parameter("texture_size", _sprite.texture.get_size())
		_sprite.material.set_shader_parameter("outline_color_0", Color.BLACK)
	else:
		_sprite.material.set_shader_parameter("texture_size", Vector2(0, 0))
		_sprite.material.set_shader_parameter("outline_color_0", Color(0, 0, 0, 0))


func set_sprite_material(material: ShaderMaterial) -> void :
	super.set_sprite_material(material)
	_has_custom_material = true


func _get_time_factor() -> float:
	return _get_enemy_time_factor()


func _return_to_pool() -> void :
	super._return_to_pool()
	_has_custom_material = false


func _on_Hitbox_hit_something(_thing_hit: Node, _damage_dealt: int) -> void :
	stop()

func stop(_from_screen_border: bool = false) -> void :
	super.stop(_from_screen_border)
	if _from_screen_border:
		return
	spawn_evolution_puddle(global_position)
