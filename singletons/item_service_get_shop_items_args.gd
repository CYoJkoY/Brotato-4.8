class_name ItemServiceGetShopItemsArgs
extends RefCounted

var count: int
var prev_items: = []
var locked_items: = []
var player_index: = 0
var increase_tier: = 0


var owned_and_shop_items: Array: get = _get_owned_and_shop_items
var _owned_and_shop_items: Array = []
func _get_owned_and_shop_items() -> Array:
	return _owned_and_shop_items

func _init(shop_items_by_player: Array, p_player_index: int):
	player_index = p_player_index

	count = ItemService.NB_SHOP_ITEMS
	_owned_and_shop_items = RunData.get_player_items(p_player_index)
	for shop_item in shop_items_by_player[p_player_index]:
		if shop_item[0] is ItemData:
			_owned_and_shop_items.push_back(shop_item[0])
