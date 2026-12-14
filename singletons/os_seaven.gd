extends Node

func get_controller_style(style_id: int):
	return 0

func get_controller_count() -> int:
	return Input.get_connected_joypads().size()

var _max_controllers: int = 4
var _min_controllers: int = 1

func set_min_controller_count(count: int) -> void:
	_min_controllers = count

func set_max_controller_count(count: int) -> void:
	_max_controllers = count
	_min_controllers = mini(_min_controllers, count)

func get_max_controller_count() -> int:
	return _max_controllers

func set_controller_color(_device: int, _color: int) -> void:
	pass

func show_controller_applet(_connected_controllers: int, _max_players: int) -> bool:
	return true

func is_in_editor_mode():
	return false
