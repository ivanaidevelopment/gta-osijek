class_name ContentLibrary
extends RefCounted
## Everything contributors have added, read from the content folders.
##
## Content is found by folder, so adding some never means editing a shared
## file. This is the only place that reads content files. The rest of the game
## works with the typed classes in this folder.

var kvarts: Dictionary[String, KvartData] = {}
var places: Dictionary[String, PlaceData] = {}
var characters: Dictionary[String, CharacterData] = {}
var missions: Dictionary[String, MissionData] = {}


static func load_from_project() -> ContentLibrary:
	var library := ContentLibrary.new()
	for path in _find_files("res://city"):
		var kvart := KvartData.from_dictionary(_read(path), path.get_base_dir())
		library.kvarts[kvart.id] = kvart
	for path in _find_files("res://places"):
		var place := PlaceData.from_dictionary(_read(path))
		library.places[place.id] = place
	for path in _find_files("res://characters"):
		var character := CharacterData.from_dictionary(_read(path), path.get_base_dir())
		library.characters[character.id] = character
	for path in _find_files("res://missions"):
		var mission := MissionData.from_dictionary(_read(path))
		library.missions[mission.id] = mission
	return library


static func _find_files(folder: String) -> PackedStringArray:
	var paths := PackedStringArray()
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() == "json":
			paths.append(folder.path_join(file))
	for subfolder in DirAccess.get_directories_at(folder):
		paths.append_array(_find_files(folder.path_join(subfolder)))
	return paths


static func _read(path: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(data is Dictionary, "Not a content file: " + path)
	return data


## Turns a point inside a kvart into a point in the whole city.
func to_city(kvart_id: String, point: Vector2) -> Vector3:
	var in_city := kvarts[kvart_id].origin + point
	return Vector3(in_city.x, 0.0, in_city.y)


## The kvart whose middle is closest. Kvarts have no exact borders yet.
func nearest_kvart(city_position: Vector3) -> KvartData:
	var nearest: KvartData = null
	var nearest_distance := INF
	for kvart: KvartData in kvarts.values():
		var distance := to_city(kvart.id, Vector2.ZERO).distance_to(city_position)
		if distance < nearest_distance:
			nearest = kvart
			nearest_distance = distance
	return nearest


## The character people play, or null when there is none.
func player_character() -> CharacterData:
	for character: CharacterData in characters.values():
		if character.is_player():
			return character
	return null


func character_position(character_id: String) -> Vector3:
	var character := characters[character_id]
	return to_city(character.kvart_id, character.position)


## Where the player has to go for a step.
func step_position(mission: MissionData, step: MissionStepData) -> Vector3:
	if step.type == MissionStepData.Type.TALK_TO:
		return character_position(step.character_id)
	return to_city(mission.kvart_id, step.target)
