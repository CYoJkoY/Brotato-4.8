class_name ItemSetData
extends Resource

@export var my_id: String
var my_id_hash: int = Keys.empty_hash

@export var items: Array[Resource]
@export var weapons: Array[Resource]
@export var stats: Array[Resource]
@export var characters: Array[Resource]
@export var challenges: Array[Resource]

func _init() -> void :
	
	
	if my_id_hash == Keys.empty_hash:
		call_deferred("_generate_hashes")


func _generate_hashes() -> void :
	my_id_hash = Keys.generate_hash(my_id)


@warning_ignore("native_method_override")
func duplicate(subresources: = false) -> Resource:
	var duplication = super.duplicate(subresources)

	if my_id_hash == Keys.empty_hash:
		my_id_hash = Keys.generate_hash(my_id)

	duplication.my_id_hash = self.my_id_hash

	return duplication
