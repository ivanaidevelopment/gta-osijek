class_name StatsPage
extends VBoxContainer
## What the player has done so far. Only things the game really counts.

const SECONDS_PER_MINUTE := 60
const METERS_PER_KILOMETER := 1000.0

@onready var _finished: TextRow = $Finished
@onready var _missions: TextRow = $Missions
@onready var _failed: TextRow = $Failed
@onready var _money: TextRow = $Money
@onready var _walked: TextRow = $Walked
@onready var _played: TextRow = $Played


func show_missions(finished: int, total: int, failed: int) -> void:
	var share := 0.0 if total == 0 else float(finished) / total
	_finished.show_value("%d %%" % floori(share * 100.0))
	_missions.show_value("%d / %d" % [finished, total])
	_failed.show_value(str(failed))


func show_money(money: int) -> void:
	_money.show_value("%d €" % money)


func show_walking(meters: float, seconds: float) -> void:
	_walked.show_value("%.2f km" % (meters / METERS_PER_KILOMETER))
	var minutes := floori(seconds / SECONDS_PER_MINUTE)
	_played.show_value("%d min %02d s" % [minutes, int(seconds) % SECONDS_PER_MINUTE])
