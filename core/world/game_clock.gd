class_name GameClock
extends Node
## The time of day in the city. One minute in the city is one real second.

signal minute_passed(minute_of_day: int)

const MINUTES_PER_SECOND := 1.0
const MINUTES_PER_DAY := 24 * 60
const START_MINUTE := 8 * 60

var _minutes := float(START_MINUTE)


func _process(delta: float) -> void:
	var minute_before := minute_of_day()
	_minutes = fposmod(_minutes + delta * MINUTES_PER_SECOND, MINUTES_PER_DAY)
	if minute_of_day() != minute_before:
		minute_passed.emit(minute_of_day())


func minute_of_day() -> int:
	return int(_minutes)
