class_name Hud
extends CanvasLayer
## Everything written over the game while playing. It only shows what others
## tell it and never changes the game itself.

signal pause_pressed

const MINUTES_PER_HOUR := 60

@onready var _title: Label = $TaskBox/Rows/Title
@onready var _task: Label = $TaskBox/Rows/Task
@onready var _clock: Label = $Numbers/Clock
@onready var _money: Label = $Numbers/Money
@onready var _minimap: Minimap = $Minimap
@onready var _announcement: FadingLabel = $Announcement
@onready var _kvart_name: KvartName = $KvartName
@onready var _subtitles: Subtitles = $Subtitles
@onready var _pause_button: Button = $PauseButton


func _ready() -> void:
	_pause_button.pressed.connect(pause_pressed.emit)


func follow(player: Node3D, library: ContentLibrary) -> void:
	_minimap.follow(player)
	_kvart_name.follow(player, library)


func show_minimap(is_shown: bool) -> void:
	_minimap.visible = is_shown


func show_time(minute_of_day: int) -> void:
	var hour := floori(float(minute_of_day) / MINUTES_PER_HOUR)
	_clock.text = "%02d:%02d" % [hour, minute_of_day % MINUTES_PER_HOUR]


func show_money(money: int) -> void:
	_money.text = "%08d €" % money


func show_objective(objective: MissionObjective) -> void:
	_minimap.show_objective(objective)
	_title.visible = objective.kind == MissionObjective.Kind.DO_STEP
	match objective.kind:
		MissionObjective.Kind.ALL_DONE:
			_task.text = tr("All missions are done")
		MissionObjective.Kind.FIND_GIVER:
			_task.text = _next_mission_text(objective)
		MissionObjective.Kind.DO_STEP:
			_title.text = objective.mission.title.current()
			_task.text = _step_text(objective)


func show_lines(lines: Array[LocalizedText]) -> void:
	for line in lines:
		_subtitles.add_line(line.current())


func show_mission_failed(_mission: MissionData) -> void:
	_announcement.announce(tr("Mission failed"))
	_subtitles.add_line(tr("Too late! Go back and try again."))


func show_mission_completed(mission: MissionData) -> void:
	_announcement.announce(
		tr("Mission complete! +{money} €").format({"money": mission.reward_money})
	)


func _next_mission_text(objective: MissionObjective) -> String:
	return tr("Next mission: {title} ({meters} m)").format(
		{"title": objective.mission.title.current(), "meters": int(objective.distance())}
	)


func _step_text(objective: MissionObjective) -> String:
	var words := "%s (%d m)" % [objective.step.text.current(), objective.distance()]
	if objective.step.has_time_limit():
		words += "  %d s" % ceili(objective.seconds_left)
	return words
