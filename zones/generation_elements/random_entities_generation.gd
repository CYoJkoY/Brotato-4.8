extends RandomGenerationParent
class_name RandomEntitiesGeneration

@export var scene_to_instance: PackedScene

func _generate_element():
	return scene_to_instance.instantiate()
