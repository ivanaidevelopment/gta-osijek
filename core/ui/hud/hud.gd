class_name Hud
extends CanvasLayer
## Everything written over the game. It only shows what others tell it and
## never changes the game itself.

var _money := 0

@onready var _title: Label = $Title
@onready var _task: Label = $Task
@onready var _arrow: Node2D = $ArrowPlace/Arrow
@onready var _subtitles: Subtitles = $Subtitles


func show_money(money: int) -> void:
	_money = money


func show_objective(objective: MissionObjective) -> void:
	_arrow.visible = objective.has_position()
	_arrow.rotation = Vector2.UP.angle_to(objective.offset)
	match objective.kind:
		MissionObjective.Kind.ALL_DONE:
			_title.text = _money_text()
			_task.text = tr("All missions are done")
		MissionObjective.Kind.FIND_GIVER:
			_title.text = _money_text()
			_task.text = _next_mission_text(objective)
		MissionObjective.Kind.DO_STEP:
			_title.text = objective.mission.title.current()
			_task.text = _step_text(objective)


func show_lines(lines: Array[LocalizedText]) -> void:
	for line in lines:
		_subtitles.add_line(line.current())


func show_mission_failed(_mission: MissionData) -> void:
	_subtitles.add_line(tr("Too late! Go back and try again."))


func show_mission_completed(mission: MissionData) -> void:
	_subtitles.add_line(tr("Mission complete! +{money} €").format({"money": mission.reward_money}))


func _money_text() -> String:
	return "%d €" % _money


func _next_mission_text(objective: MissionObjective) -> String:
	return tr("Next mission: {title} ({meters} m)").format(
		{"title": objective.mission.title.current(), "meters": int(objective.distance())}
	)


func _step_text(objective: MissionObjective) -> String:
	var words := "%s (%d m)" % [objective.step.text.current(), objective.distance()]
	if objective.step.has_time_limit():
		words += "  %d s" % ceili(objective.seconds_left)
	return words
