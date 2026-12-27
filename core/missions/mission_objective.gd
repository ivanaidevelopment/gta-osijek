class_name MissionObjective
extends RefCounted
## What the player should do right now. The mission runner fills it in, and the
## screen and the marker show it.

enum Kind {
	ALL_DONE,
	FIND_GIVER,
	DO_STEP,
}

var kind := Kind.ALL_DONE
var mission: MissionData
var step: MissionStepData
var position := Vector3.ZERO
## From the player to the position, along the ground.
var offset := Vector2.ZERO
var seconds_left := 0.0


func has_position() -> bool:
	return kind != Kind.ALL_DONE


func distance() -> float:
	return offset.length()
