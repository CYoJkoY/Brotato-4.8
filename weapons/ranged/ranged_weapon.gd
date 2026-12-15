class_name RangedWeapon
extends Weapon

@export var throwned_projectile_texture: Texture2D
@export var throwned_projectile_hide: Array[NodePath]
@export var throwned_texture_duration: float = 0.5

@onready var not_throwned_projectile_texture: Texture2D = sprite.texture


func _ready() -> void :
	super._ready()
	var _projectile_shot = _shooting_behavior.connect("projectile_shot", Callable(self, "on_projectile_shot"))


func on_projectile_shot(projectile: Node2D) -> void :
	if not is_instance_valid(projectile):
		return

	if effects.size() > 0 or RunData.get_player_effect(Keys.gain_stat_when_attack_killed_enemies_hash, player_index).size() > 0:
		if not projectile.killed_something_connected:
			var _killed_sthing = projectile._hitbox.connect("killed_something", Callable(self, "on_killed_something").bind(projectile._hitbox))
			projectile.killed_something_connected = true

	if not projectile.hit_something_connected:
		var _hit_sthing = projectile.connect("hit_something", Callable(self, "on_weapon_hit_something").bind(projectile._hitbox))
		projectile.hit_something_connected = true

	if not projectile.critically_hit_something_connected:
		var _crit_hit_sthing = projectile.connect("critically_hit_something", Callable(self, "_on_weapon_critically_hit_something"))
		projectile.critically_hit_something_connected = true

	if throwned_projectile_texture != null:
		sprite.texture = throwned_projectile_texture
		for object in throwned_projectile_hide:
			get_node(object).hide()
		await get_tree().create_timer(throwned_texture_duration).timeout
		sprite.texture = not_throwned_projectile_texture
		for object in throwned_projectile_hide:
			get_node(object).show()
