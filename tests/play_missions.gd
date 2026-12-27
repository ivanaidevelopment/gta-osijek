extends SceneTree
## Plays every mission in the real game, from start to finish, without a screen.
## Run: godot --headless --script tests/play_missions.gd

const MAIN_SCENE := preload("res://core/main/main.tscn")
const FRAMES_TO_SETTLE := 4
## A time limit must leave this much more than the straight walk needs.
const TIME_RESERVE := 1.2
const CHEST_HEIGHT := 1.5

var _game: Main
var _problems: Array[String] = []


func _initialize() -> void:
	_game = MAIN_SCENE.instantiate()
	root.add_child(_game)
	await _settle()
	_game.play()
	for mission: MissionData in _game.library.missions.values():
		await _play(mission)
	for character: CharacterData in _game.library.characters.values():
		if not character.is_player():
			var spot := _game.library.character_position(character.id)
			_check_free(spot, "character " + character.id)
	for problem in _problems:
		printerr("MISSION PROBLEM ", problem)
	if _problems.is_empty():
		print("MISSIONS_OK ", _game.library.missions.size())
	quit(0 if _problems.is_empty() else 1)


func _play(mission: MissionData) -> void:
	var runner := _game.mission_runner
	var start := _game.library.character_position(mission.giver_id)
	_check_free(start, mission.id + ": the mission giver")
	runner.only_mission_id = mission.id
	_game.player.stand_at(start + Vector3.RIGHT)
	await _settle()
	if runner.active_mission != mission:
		_problems.append(mission.id + ": did not start next to its giver")
		return
	for index in mission.steps.size():
		var step := mission.steps[index]
		var goal := _game.library.step_position(mission, step)
		var step_name := "%s: step %d" % [mission.id, index + 1]
		_check_free(goal, step_name)
		_check_time(step, start.distance_to(goal), step_name)
		_game.player.stand_at(goal)
		start = goal
		await _settle()
	if _game.progress.has_finished(mission.id):
		print("Played ", mission.id)
	else:
		_problems.append(mission.id + ": did not finish")
		runner.stop_mission()


func _settle() -> void:
	for i in FRAMES_TO_SETTLE:
		await physics_frame
		await process_frame


func _check_time(step: MissionStepData, meters: float, step_name: String) -> void:
	var walk_seconds := meters / Player.SPEED
	if step.has_time_limit() and step.time_limit < walk_seconds * TIME_RESERVE:
		_problems.append(
			(
				"%s: %d s is too short, walking takes %d s"
				% [step_name, step.time_limit, ceili(walk_seconds)]
			)
		)


func _check_free(spot: Vector3, what: String) -> void:
	var query := PhysicsPointQueryParameters3D.new()
	query.position = spot + Vector3.UP * CHEST_HEIGHT
	query.exclude = [_game.player.get_rid()]
	var space := _game.world.get_world_3d().direct_space_state
	if not space.intersect_point(query).is_empty():
		_problems.append(what + " is inside a wall or building")
