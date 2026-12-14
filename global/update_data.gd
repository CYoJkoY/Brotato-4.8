class_name UpdateData
extends Resource

enum UpdateType{
	DLC, 
	UPDATE, 
}

@export var id: String = ""
@export var name: String = ""
@export var item_set: Resource
@export var update_type := UpdateType.UPDATE
@export var icon: Texture2D
@export var color: Color
@export var baner_logo: Texture2D
@export var baner_illu: Texture2D
@export var title_screen_background_data: Resource
@export var dlc_data: Resource
