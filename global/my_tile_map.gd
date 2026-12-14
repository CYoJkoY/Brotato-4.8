class_name MyTileMap
extends TileMap

@onready var outline = $Outline
var _weighted_tiles: Array[Vector2i] = []


func init(zone: ZoneData) -> void :
	var atlas := tile_set.get_source(0) as TileSetAtlasSource
	_weighted_tiles.clear()
	for index in atlas.get_tiles_count():
		var coords := atlas.get_tile_id(index)
		for weight in int(atlas.get_tile_data(coords, 0).probability):
			_weighted_tiles.append(coords)
	clear()
	outline.size = Vector2(Utils.TILE_SIZE * (zone.width + 2), Utils.TILE_SIZE * (zone.height + 2))
	for i in zone.width:
		for j in zone.height:
			my_set_cell(i, j)


func my_set_cell(x: int, y: int) -> void :
	set_cell(0, Vector2i(x, y), 0, _weighted_tiles[Utils.randi() % _weighted_tiles.size()])
