class_name MenuRetryWave
extends VBoxContainer

const INPUT_LOCK_DURATION: = 0.3
const LOCKED_BASE_ACTIONS: = ["ui_up", "ui_down", "ui_left", "ui_right", "ui_accept"]
const DPAD_BUTTONS: = [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]

var confirm_button_pressed = false
var cancel_button_pressed = false

var _input_locked: = false
var _input_lock_time: = 0.0
var _locked_actions: = []

@onready var _focus_emulator = $FocusEmulator
@onready var _confirm_button = $"%ConfirmButton"
@onready var _label_number_retry = $"%Label_number_retry"
@onready var _retry_wave_container = $"%Retry_WaveContainer" as Container
@onready var _ok_button = $"%OkButton" as Button


func _ready() -> void :
	_ok_button.visible = not ProgressData.settings.retry_wave
	_retry_wave_container.visible = ProgressData.settings.retry_wave
	_focus_emulator.set_process_input(false)
	set_process(false)
	set_process_input(false)


func show_retry() -> void :
	super.show()
	if ProgressData.settings.retry_wave:
		_label_number_retry.text = Text.text("RETRY_NUMBER", [str(RunData.retries)])
		_confirm_button.grab_focus()
	else:
		_ok_button.grab_focus()
	_lock_input()


func _lock_input() -> void :
	_locked_actions = _get_locked_actions()
	_input_locked = true
	_input_lock_time = 0.0
	set_process(true)
	set_process_input(true)


func _unlock_input() -> void :
	_input_locked = false
	set_process(false)
	set_process_input(false)
	_focus_emulator.set_process_input(true)


func _process(delta: float) -> void :
	_input_lock_time += delta
	if _input_lock_time >= INPUT_LOCK_DURATION and not _is_any_locked_input_held():
		_unlock_input()


func _input(event: InputEvent) -> void :
	if not _input_locked:
		return
	for action in _locked_actions:
		if event.is_action(action):
			get_viewport().set_input_as_handled()
			return


func _get_locked_actions() -> Array:
	var actions: = []
	for action in InputMap.get_actions():
		for base_action in LOCKED_BASE_ACTIONS:
			if action == base_action or (action.begins_with(base_action + "_") and action.trim_prefix(base_action + "_").is_valid_int()):
				actions.append(action)
				break
	return actions


func _is_any_locked_input_held() -> bool:
	var joypads: = Input.get_connected_joypads()
	for device in joypads:
		for axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
			if abs(Input.get_joy_axis(device, axis)) > InputService.joystick_deadzone:
				return true
		for button in DPAD_BUTTONS:
			if Input.is_joy_button_pressed(device, button):
				return true
	for base_action in LOCKED_BASE_ACTIONS:
		for event in InputMap.action_get_events(base_action):
			if _is_physical_event_held(event, joypads):
				return true
	return false


func _is_physical_event_held(event: InputEvent, joypads: Array) -> bool:
	if event is InputEventKey:
		return (event.keycode != 0 and Input.is_key_pressed(event.keycode)) or (event.physical_keycode != 0 and Input.is_physical_key_pressed(event.physical_keycode))
	if event is InputEventJoypadButton:
		for device in joypads:
			if Input.is_joy_button_pressed(device, event.button_index):
				return true
	elif event is InputEventJoypadMotion:
		for device in joypads:
			if Input.get_joy_axis(device, event.axis) * sign(event.axis_value) > InputService.joystick_deadzone:
				return true
	return false


func _on_CancelButton_pressed() -> void :
	if cancel_button_pressed:
		return
	cancel_button_pressed = true
	DebugService.log_data("end run...")
	var scene = RunData.get_end_run_scene_path()
	_change_scene(scene)


func _on_ConfirmButton_pressed() -> void :
	if confirm_button_pressed:
		return
	confirm_button_pressed = true

	RunData.reset_to_start_wave_state()
	RunData.retries += 1
	_change_scene(MenuData.game_scene)


func _change_scene(path: String) -> void :
	var _error = get_tree().change_scene_to_file(path)
