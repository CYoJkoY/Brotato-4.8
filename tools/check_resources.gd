extends SceneTree

var checked: int = 0
var failed: int = 0

func _initialize() -> void:
	check_folder("res://")
	check_displacement_shader("res://visual_effects/shader_noise_displacement.tres")
	check_displacement_shader("res://visual_effects/shader_noise_displacement_add.tres")
	print("Checked %d resources, %d failed" % [checked, failed])
	quit(1 if failed or not checked else 0)

func check_displacement_shader(path: String) -> void:
	var shader := load(path) as Shader
	var noise: Texture2D = shader.get_default_texture_parameter(&"tex_frg_4") if shader else null
	if noise == null or noise.get_size() != Vector2(512, 512):
		push_error("Missing 512 × 512 displacement noise for " + path)
		failed += 1

func check_folder(folder: String) -> void:
	for filename in DirAccess.get_files_at(folder):
		if filename.get_extension().to_lower() not in ["gd", "tscn", "tres", "gdshader", "translation", "png", "wav", "mp3", "ogg", "otf", "ttf"]:
			continue
		var path := folder.path_join(filename)
		var resource := load(path)
		checked += 1
		if resource == null or (resource is GDScript and not resource.can_instantiate()):
			push_error("Cannot load " + path)
			failed += 1
		elif resource is PackedScene and FileAccess.get_file_as_string(path).contains("\nnext/"):
			check_scene(path, resource)
	for child in DirAccess.get_directories_at(folder):
		if not child.begins_with("."):
			check_folder(folder.path_join(child))

func check_scene(path: String, scene: PackedScene) -> void:
	var instance := scene.instantiate()
	for animation_player in instance.find_children("*", "AnimationPlayer", true, false):
		var animations: PackedStringArray = animation_player.get_animation_list()
		for property in animation_player.get_property_list():
			var property_name: String = property.name
			if property_name.begins_with("next/"):
				var target: StringName = animation_player.get(property_name)
				if not animations.has(target):
					push_error("%s: AnimationPlayer %s has %s -> missing animation %s" % [path, animation_player.name, property_name, target])
					failed += 1
	instance.free()
