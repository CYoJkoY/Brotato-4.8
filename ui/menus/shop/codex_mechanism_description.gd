class_name CodexMechanicDescription
extends VBoxContainer

const SCROLL_SPEED: = 600.0
const BOTTOM_MARGIN: = 60.0

var _player_index: = 0

var codex_mechanic: CodexMechanic
@onready var icon_panel: Panel = $"%IconPanel"

@onready var _scroll_container = $"%ScrollContainer" as ScrollContainer

@onready var _icon = $"%Icon" as TextureRect
@onready var _name = $"%Name"
@onready var _subtitle = $"%Category"
@onready var _description_container = $"%description_container"
@onready var _text_theme: FontFile = preload("res://resources/fonts/actual/base/font_smallest_text.tres")

func _ready() -> void :
	set_process_input(false)

func _process(delta: float) -> void :
	_scroll_container.scroll_vertical += Utils.get_player_rjoy_vector(_player_index).y * SCROLL_SPEED * delta

func _notification(what):
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		set_process(_scroll_container.visible)

func set_mechanic(codex_mechanism: CodexMechanic, player_index: int) -> void :
	codex_mechanic = codex_mechanism
	_player_index = player_index

	_name.text = tr(codex_mechanism.name)
	_icon.texture = codex_mechanism.icon
	_subtitle.text = tr(codex_mechanic.subtitle)

	for child in _description_container.get_children():
		child.queue_free()

	var max_entry: int = max(codex_mechanic.all_images.size(), codex_mechanic.all_texts.size())


	for i in max_entry:
		if codex_mechanic.all_texts.size() > i:
			var text: = RichTextLabel.new()
			_description_container.add_child(text)
			text.add_theme_font_override("normal_font", _text_theme)
			text.bbcode_enabled = true
			text.text = tr(codex_mechanic.all_texts[i])
			text.fit_content_height = true
		if codex_mechanic.all_images.size() > i:
			var image: = TextureRect.new()
			image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			image.texture = codex_mechanic.all_images[i]
			_description_container.add_child(image)

	var bottom_margin: = Control.new()
	bottom_margin.custom_minimum_size.y = BOTTOM_MARGIN
	_description_container.add_child(bottom_margin)
