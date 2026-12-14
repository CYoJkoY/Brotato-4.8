class_name UIDimScreen
extends ColorRect

func dim() -> void :
	var tween = create_tween()
	tween.tween_property(self, "color:a", 0.5, 1.0).from(0.0).set_trans(Tween.TRANS_LINEAR)


func color_for_player(player_index: int) -> void :
	var color_value: = color.v
	var player_color = CoopService.get_player_color(player_index, color_value)
	player_color.s *= 0.5
	player_color.a = color.a
	color = player_color
