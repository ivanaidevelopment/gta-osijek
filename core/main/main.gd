class_name Main
extends Node
## Starts the game and connects its parts. The parts don't know each other, so
## every connection between them is made here.

## Play links start this far in front of the mission giver.
const LINK_START_OFFSET := Vector3(0.0, 0.0, 6.0)

## A play link counts once. Going to the main menu then really shows it.
static var _is_link_used := false

var library: ContentLibrary
var progress := PlayerProgress.new()

var _settings := GameSettings.load_from()

@onready var world: World = $World
@onready var player: Player = $Player
@onready var mission_runner: MissionRunner = $MissionRunner
@onready var _mission_marker: MissionMarker = $MissionMarker
@onready var _clock: GameClock = $GameClock
@onready var _statistics: PlayStatistics = $PlayStatistics
@onready var _hud: Hud = $Hud
@onready var _menu: GameMenu = $GameMenu


func _ready() -> void:
	library = ContentLibrary.load_from_project()
	world.build(library)
	_dress_player()
	_connect_missions()
	_connect_screen()
	_connect_options()
	_statistics.follow(player)
	mission_runner.start(library, progress, player)
	if _follow_play_link():
		play()
	else:
		_open_title()
	print("CONTENT_OK kvarts=%d places=%d missions=%d characters=%d" % _content_counts())


func _dress_player() -> void:
	var character := library.player_character()
	if character != null and character.scene_path != "":
		var model: PackedScene = load(character.scene_path)
		player.wear(model)


## Only while playing. In the menu, the game is paused and the menu has the keys.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		pause()


## From the title screen or the pause menu into the city.
func play() -> void:
	_menu.hide()
	_hud.show()
	get_tree().paused = false


func pause() -> void:
	_stop_playing()
	var finished := progress.finished_mission_count()
	_menu.stats.show_missions(finished, library.missions.size(), _statistics.missions_failed)
	_menu.stats.show_money(progress.money)
	_menu.stats.show_walking(_statistics.meters_walked, _statistics.seconds_played)
	_menu.show_pause()


func _open_title() -> void:
	_stop_playing()
	_menu.show_title()


func _stop_playing() -> void:
	get_tree().paused = true
	_hud.hide()
	_menu.options.show_full_screen(ScreenMode.can_be_full(), ScreenMode.is_full())


func _connect_missions() -> void:
	mission_runner.objective_updated.connect(_hud.show_objective)
	mission_runner.objective_updated.connect(_menu.map.show_objective)
	mission_runner.objective_updated.connect(_mission_marker.show_objective)
	mission_runner.lines_spoken.connect(_hud.show_lines)
	mission_runner.lines_spoken.connect(_menu.brief.add_lines)
	mission_runner.mission_failed.connect(_hud.show_mission_failed)
	mission_runner.mission_failed.connect(_statistics.count_failed_mission.unbind(1))
	mission_runner.mission_completed.connect(_hud.show_mission_completed)


func _connect_screen() -> void:
	progress.money_changed.connect(_hud.show_money)
	_hud.show_money(progress.money)
	_clock.minute_passed.connect(_hud.show_time)
	_hud.show_time(_clock.minute_of_day())
	_hud.follow(player, library)
	_hud.pause_pressed.connect(pause)
	_menu.map.follow(player, library)
	_menu.play_requested.connect(play)
	_menu.title_requested.connect(get_tree().reload_current_scene)
	_menu.show_project_pages(ProjectPages.are_available())
	_menu.make_page_requested.connect(ProjectPages.open.bind(ProjectPages.MAKE_WITH_AI))
	_menu.requests_page_requested.connect(ProjectPages.open.bind(ProjectPages.REQUESTS))


func _connect_options() -> void:
	var options := _menu.options
	options.language_chosen.connect(_on_language_chosen)
	options.minimap_chosen.connect(_on_minimap_chosen)
	options.picture_detail_chosen.connect(_on_picture_detail_chosen)
	options.full_screen_chosen.connect(ScreenMode.make_full)
	options.show_options(_settings.language, _settings.shows_minimap, _settings.picture_detail)
	_apply_settings()


func _on_language_chosen(language: String) -> void:
	_settings.language = language
	_change_settings()


func _on_minimap_chosen(is_shown: bool) -> void:
	_settings.shows_minimap = is_shown
	_change_settings()


func _on_picture_detail_chosen(detail: float) -> void:
	_settings.picture_detail = detail
	_change_settings()


func _change_settings() -> void:
	_apply_settings()
	_settings.save_to()


func _apply_settings() -> void:
	TranslationServer.set_locale(_settings.language)
	_hud.show_minimap(_settings.shows_minimap)
	get_viewport().scaling_3d_scale = _settings.picture_detail


## Returns true if the game was opened with a play link.
func _follow_play_link() -> bool:
	if _is_link_used:
		return false
	_is_link_used = true
	var mission_id := PlayLink.mission_id()
	var kvart_id := PlayLink.kvart_id()
	if library.missions.has(mission_id):
		mission_runner.only_mission_id = mission_id
		var giver_id := library.missions[mission_id].giver_id
		player.stand_at(library.character_position(giver_id) + LINK_START_OFFSET)
		return true
	if library.kvarts.has(kvart_id):
		player.stand_at(library.to_city(kvart_id, Vector2.ZERO))
		return true
	return false


func _content_counts() -> Array[int]:
	return [
		library.kvarts.size(),
		library.places.size(),
		library.missions.size(),
		library.characters.size(),
	]
