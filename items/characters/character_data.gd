class_name CharacterData
extends ItemData

@export var wanted_tags: Array[String]
@export var banned_item_groups: Array[String]
@export var banned_items: Array[String]
@export var banned_upgrades: Array[String]
@export var banned_meca_stats: Array[String]
@export var banned_consumables: Array[String]
@export var starting_weapons: Array[Resource]
@export var starting_items: Array[Resource]
@export var required_item_set: String = ""


func get_category() -> int:
	return Category.CHARACTER
