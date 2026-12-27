class_name MissionRunner
extends Node
## Plays missions. Walk up to a mission giver to start, then do the steps in
## order. It knows nothing about the screen: it only tells others what happens.

signal objective_updated(objective: MissionObjective)
signal lines_spoken(lines: Array[LocalizedText])
signal mission_failed(mission: MissionData)
signal mission_completed(mission: MissionData)

const REACH := 2.5
## After a failed mission the player must walk this far away to try again.
const RETRY_DISTANCE := REACH * 2.0

## When set, only this mission can start. Play links use it.
var only_mission_id := ""
var active_mission: MissionData

var _library: ContentLibrary
var _progress: PlayerProgress
var _player: Node3D
var _step_index := 0
var _seconds_left := 0.0
var _failed_mission_id := ""


func _ready() -> void:
	set_process(false)


func _process(delta: float) -> void:
	if active_mission == null:
		_look_for_mission()
	else:
		_play_step(delta)


func start(library: ContentLibrary, progress: PlayerProgress, player: Node3D) -> void:
	_library = library
	_progress = progress
	_player = player
	set_process(true)


func current_step() -> MissionStepData:
	return active_mission.steps[_step_index]


## Stops the active mission. The player can start it again.
func stop_mission() -> void:
	active_mission = null


func _look_for_mission() -> void:
	var nearest: MissionData = _find_nearest_mission()
	if nearest == null:
		objective_updated.emit(MissionObjective.new())
		return
	var objective := _objective_at(_library.character_position(nearest.giver_id))
	objective.kind = MissionObjective.Kind.FIND_GIVER
	objective.mission = nearest
	objective_updated.emit(objective)
	if _failed_mission_id == nearest.id and objective.distance() > RETRY_DISTANCE:
		_failed_mission_id = ""
	if objective.distance() < REACH and nearest.id != _failed_mission_id:
		_start_mission(nearest)


func _find_nearest_mission() -> MissionData:
	var nearest: MissionData = null
	var nearest_distance := INF
	for mission: MissionData in _library.missions.values():
		if not _can_start(mission):
			continue
		var distance := _offset_to(_library.character_position(mission.giver_id)).length()
		if distance < nearest_distance:
			nearest = mission
			nearest_distance = distance
	return nearest


func _can_start(mission: MissionData) -> bool:
	if _progress.has_finished(mission.id):
		return false
	return only_mission_id == "" or mission.id == only_mission_id


func _start_mission(mission: MissionData) -> void:
	active_mission = mission
	lines_spoken.emit(mission.intro)
	_start_step(0)


func _start_step(index: int) -> void:
	_step_index = index
	_seconds_left = current_step().time_limit


func _play_step(delta: float) -> void:
	var step := current_step()
	if step.has_time_limit():
		_seconds_left = maxf(_seconds_left - delta, 0.0)
	var objective := _objective_at(_library.step_position(active_mission, step))
	objective.kind = MissionObjective.Kind.DO_STEP
	objective.mission = active_mission
	objective.step = step
	objective.seconds_left = _seconds_left
	objective_updated.emit(objective)
	if step.has_time_limit() and _seconds_left <= 0.0:
		_fail_mission()
	elif objective.distance() <= REACH:
		_finish_step()


func _finish_step() -> void:
	lines_spoken.emit(current_step().spoken_lines)
	if _step_index + 1 < active_mission.steps.size():
		_start_step(_step_index + 1)
	else:
		_complete_mission()


func _fail_mission() -> void:
	var mission := active_mission
	_failed_mission_id = mission.id
	stop_mission()
	mission_failed.emit(mission)


func _complete_mission() -> void:
	var mission := active_mission
	only_mission_id = ""
	stop_mission()
	_progress.finish_mission(mission.id, mission.reward_money)
	mission_completed.emit(mission)


func _objective_at(city_position: Vector3) -> MissionObjective:
	var objective := MissionObjective.new()
	objective.position = city_position
	objective.offset = _offset_to(city_position)
	return objective


func _offset_to(city_position: Vector3) -> Vector2:
	var difference := city_position - _player.position
	return Vector2(difference.x, difference.z)
