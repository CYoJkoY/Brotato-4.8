@tool
extends RefCounted

signal log_message(msg)


func export_folder(folder_path: String, output_path: String) -> int:
	var data = {}
	var files = _find_tres_files(folder_path)

	emit_signal("log_message", "🔍 %d fichiers super.tres trouvés" % files.size())

	for path in files:
		var res = load(path)
		if res == null:
			emit_signal("log_message", "⚠️ Échec chargement : " + path)
			continue
		var rel_path = path.replace(folder_path, "").trim_prefix("/")
		data[rel_path] = _resource_to_dict(res)

	
	var out_folder = output_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(out_folder):
		DirAccess.make_dir_recursive_absolute(out_folder)

	var f := FileAccess.open(output_path, FileAccess.WRITE)
	if f == null:
		emit_signal("log_message", "❌ Erreur ouverture : %s" % output_path)
		return 0
	f.store_string(JSON.stringify(data, "  "))
	f.close()

	return files.size()


func _find_tres_files(path: String) -> Array:
	var result = []
	var dir := DirAccess.open(path)
	if dir == null:
		emit_signal("log_message", "❌ Dossier introuvable : " + path)
		return result

	dir.list_dir_begin()
	var name = dir.get_next()
	while name != "":
		var full = path.path_join(name)
		if dir.current_is_dir():
			result += _find_tres_files(full)
		elif name.ends_with(".tres"):
			result.append(full)
		name = dir.get_next()
	dir.list_dir_end()
	return result


func _resource_to_dict(res: Resource) -> Dictionary:
	var dict = {
		"__type__": res.get_class(), 
		"__script__": "", 
		"__path__": res.resource_path, 
	}

	
	var script = res.get_script()
	if script != null:
		dict["__script__"] = script.resource_path

	for prop in res.get_property_list():
		
		if not (prop.usage & PROPERTY_USAGE_STORAGE):
			continue
		var key = prop.name
		
		if key in ["resource_path", "resource_name", "resource_local_to_scene", "script"]:
			continue
		var value = res.get(key)
		dict[key] = _serialize_value(value)

	return dict

func _serialize_value(value):
	match typeof(value):
		TYPE_NIL:
			return null
		TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING:
			return value
		TYPE_VECTOR2:
			return {"__t__": "Vector2", "x": value.x, "y": value.y}
		TYPE_VECTOR3:
			return {"__t__": "Vector3", "x": value.x, "y": value.y, "z": value.z}
		TYPE_RECT2:
			return {"__t__": "Rect2", 
				"x": value.position.x, "y": value.position.y, 
				"w": value.size.x, "h": value.size.y}
		TYPE_COLOR:
			return {"__t__": "Color", "r": value.r, "g": value.g, "b": value.b, "a": value.a}
		TYPE_NODE_PATH:
			return {"__t__": "NodePath", "path": String(value)}
		TYPE_ARRAY:
			var out = []
			for v in value:
				out.append(_serialize_value(v))
			return out
		TYPE_DICTIONARY:
			var out = {}
			for k in value:
				out[str(k)] = _serialize_value(value[k])
			return out
		TYPE_OBJECT:
			if value is Resource:
				
				if value.resource_path != "":
					return {"__t__": "ResourceRef", "path": value.resource_path}
				else:
					
					return {"__t__": "ResourceInline", "data": _resource_to_dict(value)}
			return null
	return null
