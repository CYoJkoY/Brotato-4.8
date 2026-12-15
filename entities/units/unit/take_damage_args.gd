class_name TakeDamageArgs
extends RefCounted

var from_player_index: int: get = _get_from_player_index
func _get_from_player_index() -> int:
	return _from_player_index

var hitbox: Hitbox: get = _get_hitbox
func _get_hitbox() -> Hitbox:
	return _hitbox

var _from_player_index: int
var _hitbox: Hitbox

var from = null
var dodgeable: bool = true
var armor_applied: bool = true
var custom_sound: Resource = null
var base_effect_scale: float = 1.0
var bypass_invincibility: bool = false
var is_burning: bool = false
var hide_feedback: bool = false


func _init(_from_player_index: int, _hitbox: Hitbox = null) -> void :
	self._from_player_index = _from_player_index
	self._hitbox = _hitbox


func get_effect_scale() -> float:
	return hitbox.effect_scale if hitbox else base_effect_scale
