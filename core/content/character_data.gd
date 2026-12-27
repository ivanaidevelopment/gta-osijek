class_name CharacterData
extends RefCounted
## One characters/<character>/character.json file.

const PLAYER_ROLE := "player"
const DEFAULT_COLOR := "#d9a441"

var id := ""
var display_name := ""
var role := ""
var kvart_id := ""
var position := Vector2.ZERO
var color := Color.WHITE
## Path of the character's own model scene, or empty for the simple shape.
var scene_path := ""


static func from_dictionary(data: Dictionary, folder: String) -> CharacterData:
	var character := CharacterData.new()
	character.id = data["id"]
	character.display_name = data["name"]
	character.role = data["role"]
	character.kvart_id = data["kvart"]
	var point: Array = data.get("position", [0, 0])
	character.position = ContentPoint.flat(point)
	var html_color: String = data.get("color", DEFAULT_COLOR)
	character.color = Color.html(html_color)
	var scene_file: String = data.get("scene", "")
	if scene_file != "":
		character.scene_path = folder.path_join(scene_file)
	return character


func is_player() -> bool:
	return role == PLAYER_ROLE
