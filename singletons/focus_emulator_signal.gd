extends Node


var _control: Node = null
var _player_index: int = - 1


func _process(_delta: float) -> void :
	_control = null
	_player_index = - 1


func emit_signal_with_args(control: Node, signalName: String, player_index: int, argument = null) -> void :
	_control = control
	_player_index = player_index
	if argument != null:
		control.emit_signal(signalName, argument)
	else:
		control.emit_signal(signalName)


func get_player_index(expected_control: Node) -> int:
	if not RunData.is_coop_run:
		return 0
	if expected_control != _control:
		return - 1
	return _player_index


func set_expected_control(control: Node, player_index: int) -> void :
	_control = control
	_player_index = player_index
