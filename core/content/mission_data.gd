class_name MissionData
extends RefCounted
## One missions/<kvart>/<mission>/mission.json file.

var id := ""
var title: LocalizedText
var kvart_id := ""
var giver_id := ""
var intro: Array[LocalizedText] = []
var steps: Array[MissionStepData] = []
var reward_money := 0


static func from_dictionary(data: Dictionary) -> MissionData:
	var mission := MissionData.new()
	mission.id = data["id"]
	var title_text: Dictionary = data["title"]
	mission.title = LocalizedText.from_dictionary(title_text)
	mission.kvart_id = data["kvart"]
	mission.giver_id = data["giver"]
	var lines: Array = data.get("intro", [])
	mission.intro = LocalizedText.list_from_array(lines)
	for step: Dictionary in data["steps"]:
		mission.steps.append(MissionStepData.from_dictionary(step))
	var reward: Dictionary = data["reward"]
	mission.reward_money = reward.get("money", 0)
	return mission
