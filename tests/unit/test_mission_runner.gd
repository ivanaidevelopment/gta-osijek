extends UnitTest
## The rules of playing a mission, without a screen or a real city.

const GIVER_SPOT := Vector2(10, 0)
const TARGET_SPOT := Vector2(50, 0)

var _progress := PlayerProgress.new()
var _player := Node3D.new()
var _runner := MissionRunner.new()
var _events: Array[String] = []


func _init() -> void:
	_runner.mission_failed.connect(_on_mission_failed)
	_runner.mission_completed.connect(_on_mission_completed)
	_runner.start(_library_with_one_mission(), _progress, _player)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_runner.free()
		_player.free()


func test_mission_starts_only_near_its_giver() -> void:
	_walk_to(Vector2.ZERO)
	expect(_runner.active_mission == null, "must not start 10 metres away")
	_walk_to(GIVER_SPOT)
	expect(_runner.active_mission != null, "must start next to the giver")


func test_finished_mission_pays_once() -> void:
	_walk_to(GIVER_SPOT)
	_walk_to(TARGET_SPOT)
	expect_equal(_events, ["completed"] as Array[String], "events")
	expect_equal(_progress.money, 30, "money")
	_walk_to(GIVER_SPOT)
	expect(_runner.active_mission == null, "a finished mission must not start again")


func test_failed_mission_can_be_tried_again() -> void:
	_walk_to(GIVER_SPOT)
	_runner._process(11.0)
	expect_equal(_events, ["failed"] as Array[String], "events")
	_walk_to(GIVER_SPOT)
	expect(_runner.active_mission == null, "must not restart while the player stands there")
	_walk_to(Vector2.ZERO)
	_walk_to(GIVER_SPOT)
	expect(_runner.active_mission != null, "must start after walking away and back")
	expect_equal(_progress.money, 0, "money")


func _on_mission_failed(_mission: MissionData) -> void:
	_events.append("failed")


func _on_mission_completed(_mission: MissionData) -> void:
	_events.append("completed")


func _walk_to(spot: Vector2) -> void:
	_player.position = Vector3(spot.x, 0, spot.y)
	_runner._process(0.1)


func _library_with_one_mission() -> ContentLibrary:
	var library := ContentLibrary.new()
	library.kvarts["k"] = KvartData.from_dictionary({"id": "k", "origin": [0, 0]}, "")
	var giver := CharacterData.new()
	giver.id = "giver"
	giver.kvart_id = "k"
	giver.position = GIVER_SPOT
	library.characters["giver"] = giver
	var step := MissionStepData.new()
	step.target = TARGET_SPOT
	step.time_limit = 10.0
	var mission := MissionData.new()
	mission.id = "k.test"
	mission.kvart_id = "k"
	mission.giver_id = "giver"
	mission.reward_money = 30
	mission.steps.append(step)
	library.missions[mission.id] = mission
	return library
