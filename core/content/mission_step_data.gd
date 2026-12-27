class_name MissionStepData
extends RefCounted
## One step of a mission.

enum Type {
	GO_TO,
	TALK_TO,
	COLLECT,
}

var type := Type.GO_TO
var text: LocalizedText
var spoken_lines: Array[LocalizedText] = []
## The spot inside the kvart. Not used by TALK_TO, which goes to a character.
var target := Vector2.ZERO
var character_id := ""
## Zero means that the player can take as long as they like.
var time_limit := 0.0


static func from_dictionary(data: Dictionary) -> MissionStepData:
	var step := MissionStepData.new()
	var type_name: String = data["type"]
	step.type = Type[type_name.to_upper()]
	var step_text: Dictionary = data["text"]
	step.text = LocalizedText.from_dictionary(step_text)
	var lines: Array = data.get("say", [])
	step.spoken_lines = LocalizedText.list_from_array(lines)
	var point: Array = data.get("target", [0, 0])
	step.target = ContentPoint.flat(point)
	step.character_id = data.get("character", "")
	step.time_limit = data.get("time_limit", 0.0)
	return step


func has_time_limit() -> bool:
	return time_limit > 0.0
