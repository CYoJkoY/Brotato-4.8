extends HBoxContainer

const ARG_PLACEHOLDER: = "{0}"

var _forced_color = null

@onready var _text_label: Label = $TextLabel
@onready var _meca_parts_icon: TextureRect = $MecaPartsIcon
@onready var _end_label: Label = $EndLabel


func _ready() -> void :
	hide()


func update_button(text: String, cost: int, forced_color = null) -> void :
	var button: Button = get_parent()
	var split_text: = text.split(ARG_PLACEHOLDER)

	button.text = ""
	_text_label.text = split_text[0] + str(cost)
	_end_label.text = split_text[1] if split_text.size() > 1 else ""
	_forced_color = forced_color

	var font: Font = button.get_theme_font("font")

	for label in [_text_label, _end_label]:
		UIService.apply_font(label, font)

	_meca_parts_icon.custom_minimum_size = Vector2(font.get_height(button.get_theme_font_size("font_size")), font.get_height(button.get_theme_font_size("font_size")))

	show()
	_update_font_color()


func _process(_delta: float) -> void :
	if visible:
		_update_font_color()


func _update_font_color() -> void :
	var button: Button = get_parent()
	var color: Color

	if _forced_color != null:
		color = _forced_color
	else:
		var color_name: = "font_color"

		if button.disabled:
			color_name = "font_disabled_color"
		elif button.pressed:
			color_name = "font_pressed_color"
		elif button.has_focus():
			color_name = "font_focus_color"
		elif button.is_hovered():
			color_name = "font_hover_color"

		color = button.get_theme_color(color_name)

	for label in [_text_label, _end_label]:
		label.add_theme_color_override("font_color", color)
