extends SceneTree

var checked: int = 0
var failed: int = 0

func _initialize() -> void:
	check_folder("res://")
	print("Checked %d resources, %d failed" % [checked, failed])
	quit(1 if failed or not checked else 0)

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
	for child in DirAccess.get_directories_at(folder):
		if not child.begins_with("."):
			check_folder(folder.path_join(child))
