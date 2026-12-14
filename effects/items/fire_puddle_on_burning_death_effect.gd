@tool
class_name FirePuddleOnBurningDeathEffect
extends FireTrailEffect

@export var chance := 50


static func get_id() -> String:
	return "fire_puddle_on_burning_death"


func get_args(player_index: int) -> Array:
	var args = super.get_args(player_index)
	args.push_front(str(chance))
	return args


func get_args_tool() -> Array:
	var args = super.get_args_tool()
	args.push_front(str(chance))
	return args


func serialize() -> Dictionary:
	var serialized = super.serialize()
	serialized.chance = chance
	return serialized


func deserialize_and_merge(serialized: Dictionary) -> void :
	super.deserialize_and_merge(serialized)
	chance = serialized.get("chance", 50) as int
