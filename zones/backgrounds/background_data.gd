class_name BackgroundData
extends Resource

@export var name: String = ""
@export var icon: Resource = null
@export var outline_color: Color = Color.WHITE
@export var tiles_sprite: Resource = null
@export var structures_generation: Array[Resource]
@export var ambient_stream: AudioStream
@export var ambient_volume_db := 0.0
@export var fruit_sprite: Texture2D
@export var item_box_sprite: Texture2D
@export var legendary_box_sprite: Texture2D


func get_tiles_sprite() -> Resource:
	return SkinManager.get_skin(tiles_sprite)

func get_zone_consumable_sprite(consumable: ConsumableData) -> Texture2D:
	var sprite: Texture2D

	match consumable.my_id_hash:
		Keys.consumable_fruit_hash:
			sprite = fruit_sprite
		Keys.consumable_item_box_hash:
			sprite = item_box_sprite
		Keys.consumable_legendary_item_box_hash:
			sprite = legendary_box_sprite
		_:
			sprite = consumable.icon

	return sprite if sprite != null else consumable.icon
