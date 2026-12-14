extends SceneTree

var checked: int = 0
var failed: int = 0
var failed_paths: Array[String] = []

func _initialize() -> void:
	check_folder("res://")
	print("SCRIPTS CHECKED %d FAILED %d" % [checked, failed])
	for path in failed_paths:
		print("SCRIPT FAILED: " + path)
	quit(1 if failed else 0)

func check_folder(folder: String) -> void:
	for filename in DirAccess.get_files_at(folder):
		if filename.get_extension() != "gd":
			continue
		var path := folder.path_join(filename)
		checked += 1
		var script := load(path) as GDScript
		if script == null or not script.can_instantiate():
			failed += 1
			failed_paths.append(path)
			push_error("Cannot load script " + path)
	for child in DirAccess.get_directories_at(folder):
		if not child.begins_with("."):
			check_folder(folder.path_join(child))
