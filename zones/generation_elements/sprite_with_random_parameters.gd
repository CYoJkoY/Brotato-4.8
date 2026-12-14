extends Resource
class_name SpritesWithRandomParameters

@export var all_sprites: Array # (Array, Texture2D)
@export var can_be_flip_horizontally: bool = true
@export var can_be_flip_vertically: bool = false
@export var custom_material: Material
@export var modulate_color: Color = Color.WHITE
@export var pivot: Vector2 = Vector2(0.5, 0.5)
@export var noise_material_random_wave_size: float = 0
@export var noise_material_random_wave_speed: float = 0

func _generate_a_random_sprite() -> Sprite2D:
	var sp = Sprite2D.new()
	sp.texture = all_sprites.pick_random()
	if can_be_flip_horizontally:
		sp.flip_h = [true, false].pick_random()
	if can_be_flip_vertically:
		sp.flip_v = [true, false].pick_random()
	sp.material = custom_material
	if noise_material_random_wave_size != 0 and sp.material != null:
		var wave_size = sp.material.get("shader_parameter/wave_size")
		sp.material.set("shader_parameter/wave_size", wave_size + randf_range( - noise_material_random_wave_size, noise_material_random_wave_size))
	if noise_material_random_wave_speed != 0 and sp.material != null:
		var wave_size = sp.material.get("shader_parameter/wave_speed")
		sp.material.set("shader_parameter/wave_speed", wave_size + randf_range( - noise_material_random_wave_speed, noise_material_random_wave_speed))
	sp.modulate = modulate_color
	sp.centered = false
	sp.offset = - pivot * Vector2(sp.texture.get_width(), sp.texture.get_height())
	return sp
