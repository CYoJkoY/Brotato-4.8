extends GenerationStructure
class_name FullScreenTexture

@export var texture: Texture2D
@export var material: Material


func create_texture() -> TextureRect:
	var text: = TextureRect.new()
	text.expand = true
	text.texture = texture
	text.material = material
	return text
