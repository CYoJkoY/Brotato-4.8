@tool
class_name DartTrapEffect
extends StructureEffect

@export var nb_darts: int = 6


static func get_id() -> String:
	return "dart_trap"


func get_args(player_index: int) -> Array:
	return super.get_args(player_index) + [str(nb_darts)]


func get_args_tool() -> Array:
	return super.get_args_tool() + [str(nb_darts)]


func serialize() -> Dictionary:
	var serialized = super.serialize()

	serialized.nb_darts = nb_darts

	return serialized


func deserialize_and_merge(serialized: Dictionary) -> void :
	super.deserialize_and_merge(serialized)

	nb_darts = serialized.get("nb_darts", 6) as int
