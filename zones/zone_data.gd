class_name ZoneData
extends Resource

@export var my_id = 0 # (int, 0, 9999)
@export var dlc_id: String = ""
@export var unlocked_by_default: bool = false
@export var name: String = ""
@export var icon: Resource = null
@export var width: int = 32
@export var height: int = 24
@export var waves_data: Array[Resource]

@export var loot_alien_groups: Array[Resource]
@export var groups_data_in_all_waves: Array[Resource]
@export var horde_groups: Array[Resource]
@export var endless_enemy_scenes: Array[Resource]
@export var endless_nightmare_enemy_scenes: Array[Resource]
@export var bosses: Array[Resource]
@export var elites: Array[Resource]
@export var meca_elites: Array[Resource] = []
@export var mutant_elites: Array[Resource] = []
@export var default_backgrounds: Array[Resource] = []
@export var ui_background: Texture2D
