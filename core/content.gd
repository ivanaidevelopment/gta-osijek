class_name Content
extends RefCounted
## Finds every kvart, mission and character by folder, so adding one never
## means editing a shared file.

static func load_all(root: String) -> Dictionary:
	var found := {}
	_scan("res://" + root, found)
	return found


static func _scan(path: String, found: Dictionary) -> void:
	for file in DirAccess.get_files_at(path):
		if file.ends_with(".json"):
			var full := path.path_join(file)
			var data = JSON.parse_string(FileAccess.get_file_as_string(full))
			if data is Dictionary and data.has("id"):
				data["folder"] = path
				found[data["id"]] = data
			else:
				push_error("Cannot read " + full)
	for dir in DirAccess.get_directories_at(path):
		_scan(path.path_join(dir), found)
