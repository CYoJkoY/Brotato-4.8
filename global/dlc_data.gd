class_name DLCData
extends Resource

@export var my_id: String
var my_id_hash: int = Keys.empty_hash
@export var groups_in_all_zones: Array[Resource]
@export var backgrounds: Array[Resource]
@export var entities_items: Array[Resource]
@export var effect_scripts: Array[Resource] = []
@export var music_tracks: Array[Resource]
@export var title_screen_backgrounds: Array[Resource]
@export var codex_mechanics: Array[Resource]
@export var tracked_items: Dictionary
var tracked_items_hash: Dictionary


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
	duplication.tracked_items_hash = self.tracked_items_hash.duplicate()

	return duplication


func add_resources():
	_generate_hashes()
	ItemService.add_backgrounds(backgrounds)
	ItemService.title_screen_backgrounds.append_array(title_screen_backgrounds)
	ItemService.entities.append_array(entities_items)
	ItemService.effects.append_array(effect_scripts)

	for i in range(codex_mechanics.size() - 1, - 1, - 1):
		var mechanic = codex_mechanics[i]
		if not ItemService.codex_mechanics.has(mechanic):
			ItemService.codex_mechanics.push_front(mechanic)

func remove_resources():
	ItemService.remove_backgrounds(backgrounds)

	var _res

	for background in title_screen_backgrounds:
		ItemService.title_screen_backgrounds.erase(background)
	for enemy in entities_items:
		ItemService.entities.erase(enemy)
	for effect_script in effect_scripts:
		ItemService.effects.erase(effect_script)


func update_consumable_to_get(base_consumable_data: ConsumableData) -> ConsumableData:
	return base_consumable_data


func update_item_effects(item: ItemParentData, _player_index: int) -> ItemParentData:
	return item
