class_name SpawningAttackBehavior
extends AttackBehavior

signal wanted_to_spawn_an_enemy(enemy_scene, position)

@export var enemy_to_spawn: PackedScene = null
@export var cooldown: float = 60.0
@export var max_cd_randomization: int = 10
@export var attack_anim_speed: float = 1.0
@export var nb_to_spawn: int = 1
@export var spawn_random_pos_area: int = - 1
@export var spawn_at_random_pos: bool = false
@export var spawn_at_player_range: bool = false
@export var spawn_at_player_radius: int = 250
@export var spawn_in_radius_around_unit: int = - 1
@export var max_nb_of_spawns: int = - 1
@export var max_unit_to_spawn: int = - 1

var _current_nb_of_spawns: int = 0
var _current_cd: float = cooldown


func _ready() -> void :
	_current_cd = Utils.LARGE_NUMBER as float if max_nb_of_spawns == 0 else get_cd()


func reset() -> void :
	_current_cd = get_cd()
	_current_nb_of_spawns = 0


func physics_process(delta: float) -> void :
	_current_cd = max(_current_cd - 60 * delta, 0)

	if _current_cd <= 0 and (max_nb_of_spawns == - 1 or _current_nb_of_spawns < max_nb_of_spawns):
		_parent._animation_player.playback_speed = attack_anim_speed
		_parent._animation_player.play(_parent.shoot_animation_name)


func shoot() -> void :
	var spawns = nb_to_spawn

	if _parent != null and is_instance_valid(_parent) and _parent is Boss:
		if max_unit_to_spawn != 1:
			if max_unit_to_spawn == - 1 or RunData.get_number_of_enemies() < max_unit_to_spawn:
				spawns = max(1, round(nb_to_spawn * (1.0 + RunData.sum_all_player_effects(Keys.number_of_enemies_hash) / 100.0)))

	for i in spawns:
		var pos = _parent.global_position

		if spawn_at_random_pos:
			pos = ZoneService.get_rand_pos()
		elif spawn_random_pos_area != - 1:
			pos = ZoneService.get_rand_pos_in_area(_parent.global_position, spawn_random_pos_area)
		elif spawn_at_player_range and _parent.current_target != null:
			var angle = randf_range(0.0, TAU)
			var distance = randf_range(0.0, spawn_at_player_radius)

			pos = _parent.current_target.global_position + Vector2(
				cos(angle), 
				sin(angle)
			) * distance

		elif spawn_in_radius_around_unit != - 1:
			pos = ZoneService.get_rand_pos_in_area(_parent.global_position, spawn_in_radius_around_unit)

		emit_signal("wanted_to_spawn_an_enemy", enemy_to_spawn, pos)

		_current_nb_of_spawns += 1


func animation_finished(anim_name: String) -> void :
	if _parent.is_shooting_anim(anim_name):
		if max_nb_of_spawns != - 1 and _current_nb_of_spawns >= max_nb_of_spawns:
			_current_cd = Utils.LARGE_NUMBER
		else:
			_current_cd = get_cd()


func get_cd() -> float:
	return randf_range(max(1, cooldown - max_cd_randomization), cooldown + max_cd_randomization)
