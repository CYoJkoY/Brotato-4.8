class_name MyMenuButton
extends MyMenuButtonParent


func _ready() -> void :
	super._ready()
	var _error_focus = connect("focus_entered", Callable(self, "on_focus_entered"))
	var _error_unfocus = connect("focus_exited", Callable(self, "on_focus_exited"))
	var _error_press = connect("pressed", Callable(self, "on_pressed"))
	var _error_mouse = connect("mouse_entered", Callable(self, "on_mouse_entered"))
