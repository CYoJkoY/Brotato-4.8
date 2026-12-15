extends SceneTree

const CALLBACKS: Array[String] = [
	"_enter_tree",
	"_exit_tree",
	"_ready",
	"_process",
	"_physics_process",
	"_input",
	"_unhandled_input",
	"_unhandled_key_input",
	"_shortcut_input",
	"_gui_input",
	"_draw",
	"_integrate_forces",
	"_notification",
]

var _scripts: Dictionary = {}
var _by_class: Dictionary = {}
var _checked: int = 0
var _failed: int = 0


func _initialize() -> void:
	_collect("res://")
	for path in _scripts:
		_check(path)
		_checked += _count_checked(path)
	print("Virtual overrides checked %d, failed %d" % [_checked, _failed])
	quit(1 if _failed else 0)


func _collect(folder: String) -> void:
	for filename in DirAccess.get_files_at(folder):
		if filename.get_extension() != "gd":
			continue
		var path := folder.path_join(filename)
		var script := load(path) as GDScript
		if script == null:
			continue
		var source := FileAccess.get_file_as_string(path)
		var base := script.get_base_script()
		var extends_class := ""
		if base != null:
			extends_class = base.get_global_name()
		_scripts[path] = {
			"class": _declared_name(source),
			"extends": extends_class,
			"source": source,
		}
		_scripts[path]["defines"] = _defines(_scripts[path].source)
		_scripts[path]["supers"] = _supers(_scripts[path].source)
		var declared := _declared_name(source)
		if not declared.is_empty():
			_by_class[declared] = path
	for child in DirAccess.get_directories_at(folder):
		if not child.begins_with("."):
			_collect(folder.path_join(child))


func _defines(source: String) -> Dictionary:
	var result := {}
	for callback in CALLBACKS:
		if RegEx.create_from_string("(?m)^func " + callback + "\\(").search(source) != null:
			result[callback] = true
	return result


func _declared_name(source: String) -> String:
	var match := RegEx.create_from_string("(?m)^class_name (\\w+)").search(source)
	return match.get_string(1) if match != null else ""


func _supers(source: String) -> Dictionary:
	var result := {}
	for callback in CALLBACKS:
		var body := _function_body(source, callback)
		if not body.is_empty() and body.contains("super." + callback + "("):
			result[callback] = true
	return result


func _function_body(source: String, callback: String) -> String:
	var regex := RegEx.create_from_string("(?ms)^func " + callback + "\\([^)]*\\)[^\\n]*\\n(.*?)(?=^func |\\z)")
	var match := regex.search(source)
	return match.get_string(1) if match != null else ""


func _check(path: String) -> void:
	var info: Dictionary = _scripts[path]
	var defines: Dictionary = info.defines
	var supers: Dictionary = info.supers
	for callback in CALLBACKS:
		if not defines.has(callback) or supers.has(callback):
			continue
		var ancestor: String = info.extends
		var seen := {}
		while not ancestor.is_empty() and _by_class.has(ancestor) and not seen.has(ancestor):
			seen[ancestor] = true
			var ancestor_info: Dictionary = _scripts[_by_class[ancestor]]
			if ancestor_info.defines.has(callback):
				_checked += 1
				_failed += 1
				push_error("%s overrides %s from %s without calling super.%s()" % [path, callback, ancestor, callback])
				break
			ancestor = ancestor_info.extends


func _count_checked(path: String) -> int:
	var info: Dictionary = _scripts[path]
	var total: int = 0
	for callback in info.defines:
		var ancestor: String = info.extends
		var seen := {}
		while not ancestor.is_empty() and _by_class.has(ancestor) and not seen.has(ancestor):
			seen[ancestor] = true
			var ancestor_info: Dictionary = _scripts[_by_class[ancestor]]
			if ancestor_info.defines.has(callback):
				total += 1
				break
			ancestor = ancestor_info.extends
	return total
