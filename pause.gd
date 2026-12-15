extends Control

enum State{READY, BOOT_SPLASH, HIDE_SCENE, PLAYING_SPLASH, CHANGE_SCENE}
var state = State.READY

var ready_for_main_menu: = false


func _init() -> void :
	if Utils.on_nintendo_nx_or_ounce:
		OS_Seaven.set_joycon_support(true)
	if ProgressData.is_node_ready():
		_on_progress_data_ready()
	else:
		ProgressData.ready.connect(_on_progress_data_ready, CONNECT_ONE_SHOT)

func _process(_delta: float) -> void:
	match state:
		State.READY:
			
			pass
		State.BOOT_SPLASH:
			if ready_for_main_menu:
				state = State.HIDE_SCENE
		State.HIDE_SCENE:
			state = State.PLAYING_SPLASH
			ProgressData._apply_sounds_settings()
			
			$AnimationPlayer.play("start")
			await $AnimationPlayer.animation_finished
			state = State.CHANGE_SCENE
		State.CHANGE_SCENE:
			ProgressData.apply_settings()
			var _error = get_tree().change_scene_to_file("res://ui/menus/title_screen/title_screen.tscn")


func _draw() -> void:
	
	if state == State.READY:
		state = State.BOOT_SPLASH


func _on_progress_data_ready() -> void :
	if not ProgressData.load_status in [LoadStatus.CORRUPTED_ALL_SAVES_EPIC, LoadStatus.CORRUPTED_ALL_SAVES_STEAM]:
		ready_for_main_menu = true
