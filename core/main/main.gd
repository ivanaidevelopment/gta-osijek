class_name Main
extends Node
## Starts the game and connects its parts. The parts don't know each other, so
## every connection between them is made here.

## Play links start this far in front of the mission giver.
const LINK_START_OFFSET := Vector3(0.0, 0.0, 6.0)

var library: ContentLibrary
var progress := PlayerProgress.new()

@onready var world: World = $World
@onready var player: Player = $Player
@onready var mission_runner: MissionRunner = $MissionRunner
@onready var _mission_marker: MissionMarker = $MissionMarker
@onready var _hud: Hud = $Hud


func _ready() -> void:
	GameLanguage.apply_device_language()
	library = ContentLibrary.load_from_project()
	world.build(library)
	_dress_player()
	_connect_parts()
	_follow_play_link()
	mission_runner.start(library, progress, player)
	print("CONTENT_OK kvarts=%d places=%d missions=%d characters=%d" % _content_counts())


func _dress_player() -> void:
	var character := library.player_character()
	if character != null and character.scene_path != "":
		var model: PackedScene = load(character.scene_path)
		player.wear(model)


func _connect_parts() -> void:
	progress.money_changed.connect(_hud.show_money)
	mission_runner.objective_updated.connect(_hud.show_objective)
	mission_runner.objective_updated.connect(_mission_marker.show_objective)
	mission_runner.lines_spoken.connect(_hud.show_lines)
	mission_runner.mission_failed.connect(_hud.show_mission_failed)
	mission_runner.mission_completed.connect(_hud.show_mission_completed)


func _follow_play_link() -> void:
	var mission_id := PlayLink.mission_id()
	var kvart_id := PlayLink.kvart_id()
	if library.missions.has(mission_id):
		mission_runner.only_mission_id = mission_id
		var giver_id := library.missions[mission_id].giver_id
		player.stand_at(library.character_position(giver_id) + LINK_START_OFFSET)
	elif library.kvarts.has(kvart_id):
		player.stand_at(library.to_city(kvart_id, Vector2.ZERO))


func _content_counts() -> Array[int]:
	return [
		library.kvarts.size(),
		library.places.size(),
		library.missions.size(),
		library.characters.size(),
	]
