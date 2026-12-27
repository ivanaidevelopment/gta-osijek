class_name PlayerProgress
extends RefCounted
## What the player has earned and finished. Saved games will store this.

signal money_changed(money: int)

var money := 0

var _finished_mission_ids: Dictionary[String, bool] = {}


func finish_mission(mission_id: String, reward_money: int) -> void:
	_finished_mission_ids[mission_id] = true
	money += reward_money
	money_changed.emit(money)


func has_finished(mission_id: String) -> bool:
	return _finished_mission_ids.has(mission_id)


func finished_mission_count() -> int:
	return _finished_mission_ids.size()
