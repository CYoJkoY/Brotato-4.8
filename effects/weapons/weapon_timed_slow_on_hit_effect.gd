@tool
class_name WeaponTimedSlowOnHitEffect
extends NullEffect

@export var duration := 1.0


static func get_id() -> String:
	return "weapon_timed_slow_on_hit"


func get_args(_player_index: int) -> Array:
	return [str(value), str(duration)]


func get_args_tool() -> Array:
	return [str(value), str(duration)]


func serialize() -> Dictionary:
	var serialized = super.serialize()

	serialized.duration = duration

	return serialized


func deserialize_and_merge(serialized: Dictionary) -> void :
	super.deserialize_and_merge(serialized)

	duration = serialized.get("duration", 1.0)
