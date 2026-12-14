class_name UpgradeData
extends ItemData

@export var upgrade_id: String = ""
@export var required_item_set: String = ""
var upgrade_id_hash: int = Keys.empty_hash

@warning_ignore("native_method_override")
func duplicate(subresources: = false) -> Resource:
	var duplication = super.duplicate(subresources)
	duplication.upgrade_id_hash = upgrade_id_hash
	return duplication

func _generate_hashes() -> void :
	super._generate_hashes()
	upgrade_id_hash = Keys.generate_hash(upgrade_id)


func get_name_text() -> String:
	var tier_number = ItemService.get_tier_number(tier)
	return tr(name) + (" " + tier_number if tier_number != "" else "")
