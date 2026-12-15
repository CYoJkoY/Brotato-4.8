extends HBoxContainer

@onready var _text_label: Label = $TextLabel
@onready var _materials_label: Label = $MaterialsLabel
@onready var _materials_icon: TextureRect = $MaterialsIcon
@onready var _meca_parts_label: Label = $MecaPartsLabel
@onready var _meca_parts_icon: TextureRect = $MecaPartsIcon


func _ready() -> void :
	_materials_icon.modulate = Utils.GOLD_COLOR
	hide()


func update_button(text: String, materials: int, meca_parts: int) -> void :
	var button: Button = get_parent()

	button.text = ""
	_text_label.text = text
	_materials_label.text = "+" + str(materials)
	_meca_parts_label.text = "+" + str(meca_parts)
	_meca_parts_label.visible = meca_parts > 0
	_meca_parts_icon.visible = meca_parts > 0

	var font: Font = button.get_theme_font("font")
	var icon_size: = Vector2(font.get_height(button.get_theme_font_size("font_size")), font.get_height(button.get_theme_font_size("font_size")))

	for label in [_text_label, _materials_label, _meca_parts_label]:
		UIService.apply_font(label, font)

	for icon in [_materials_icon, _meca_parts_icon]:
		icon.custom_minimum_size = icon_size

	show()
	_update_font_color()


func _process(_delta: float) -> void :
	if visible:
		_update_font_color()


func _update_font_color() -> void :
	var button: Button = get_parent()
	var color_name: = "font_color"

	if button.disabled:
		color_name = "font_disabled_color"
	elif button.pressed:
		color_name = "font_pressed_color"
	elif button.has_focus():
		color_name = "font_focus_color"
	elif button.is_hovered():
		color_name = "font_hover_color"

	var color: Color = button.get_theme_color(color_name)

	for label in [_text_label, _materials_label, _meca_parts_label]:
		label.add_theme_color_override("font_color", color)
