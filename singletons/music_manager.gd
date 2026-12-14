extends Node

var bus = "Music"
var player: AudioStreamPlayer

@export var old_tracks: Array[Resource]
@export var new_tracks: Array[Resource]

var shuffled_tracks: = []


func _ready() -> void :
	process_mode = PROCESS_MODE_ALWAYS
	player = AudioStreamPlayer.new()
	add_child(player)
	player.bus = bus

	var _error = player.connect("finished", Callable(self, "on_track_finished"))


func _exit_tree() -> void :
	player.stop()
	player.stream = null


func on_track_finished() -> void :
	play()


func set_shuffled_tracks() -> void :
	shuffled_tracks = []

	if ProgressData.settings.streamer_mode_tracks:
		shuffled_tracks.append_array(new_tracks.duplicate())

	if ProgressData.settings.legacy_tracks:
		shuffled_tracks.append_array(old_tracks.duplicate())

	for dlc_id in ProgressData.available_dlc_ids:
		var dlc_data = ItemService.get_dlc_data_by_id(dlc_id)
		if dlc_data:
			if ProgressData.settings.deactivated_dlc_tracks.has(dlc_id):
				continue
			shuffled_tracks.append_array(dlc_data.music_tracks.duplicate())

	shuffled_tracks.shuffle()


func play(volume: float = player.volume_db) -> void :

	if shuffled_tracks.size() <= 0:

		if has_tracks_to_add():
			set_shuffled_tracks()
		else:
			player.stop()
			return

	var new_track = shuffled_tracks.pop_back()

	if new_track != player.stream:
		player.stream = new_track
	else:
		player.stream = shuffled_tracks.pop_back()

	player.volume_db = - 20
	player.play()
	tween(volume)


func has_tracks_to_add() -> bool:
	return ProgressData.settings.legacy_tracks or ProgressData.settings.streamer_mode_tracks or ProgressData.available_dlc_ids.size() > 0


func tween(to: float, from: float = player.volume_db, duration: float = 1) -> void :
	var tween = create_tween()
	tween.tween_property(player, "volume_db", to, duration).from(from).set_trans(Tween.TRANS_LINEAR)
