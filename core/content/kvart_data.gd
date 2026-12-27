class_name KvartData
extends RefCounted
## One city/<kvart>/kvart.json file.

var id := ""
var display_name := ""
## Path of the kvart's scene, or empty while nobody has built one.
var scene_path := ""
## Where the kvart's own [0, 0] lies in the city.
var origin := Vector2.ZERO


static func from_dictionary(data: Dictionary, folder: String) -> KvartData:
	var kvart := KvartData.new()
	kvart.id = data["id"]
	kvart.display_name = data.get("name", kvart.id)
	var scene_file: String = data.get("scene", "")
	if scene_file != "":
		kvart.scene_path = folder.path_join(scene_file)
	var origin_point: Array = data["origin"]
	kvart.origin = ContentPoint.flat(origin_point)
	return kvart
