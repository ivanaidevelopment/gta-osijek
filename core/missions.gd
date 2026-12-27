class_name MissionRunner
extends Node3D
## Plays mission files. Walk up to a mission giver to start, then do the steps
## in order. See CONTRIBUTING.md for the file format.

signal finished(mission_id: String)

const REACH := 2.5
const LINE_SECONDS := 4.0

var only := ""
var active := {}
var step := 0
var money := 0
var done := {}

var _game: Node3D
var _time_left := 0.0
var _lines: Array[String] = []
var _line_time := 0.0
var _blocked := ""

@onready var _player: Node3D = $"../Player"
@onready var _marker: MeshInstance3D = $Marker
@onready var _title: Label = $"../Hud/Title"
@onready var _task: Label = $"../Hud/Task"
@onready var _talk: Label = $"../Hud/Talk"
@onready var _arrow: Node2D = $"../Hud/Arrow"


func start(game: Node3D) -> void:
	_game = game


func _process(delta: float) -> void:
	if _game == null:
		return
	_show_lines(delta)
	if active.is_empty():
		_look_for_mission()
	else:
		_play(delta)


## The spot the player has to reach now, in city coordinates.
func target() -> Vector3:
	var now: Dictionary = active["steps"][step]
	if now["type"] == "talk_to":
		return _character_spot(now["character"])
	return _game.place(active["kvart"], now["target"])


func _look_for_mission() -> void:
	var nearest := {}
	var nearest_spot := Vector3.ZERO
	var best := INF
	for id in _game.missions:
		if done.has(id) or (only != "" and id != only):
			continue
		var spot := _character_spot(_game.missions[id]["giver"])
		var distance := _distance(spot)
		if distance > REACH * 2 and id == _blocked:
			_blocked = ""
		if distance < best:
			best = distance
			nearest = _game.missions[id]
			nearest_spot = spot
	if nearest.is_empty():
		_point_at(null)
		_title.text = "%d €" % money
		_task.text = _pick("Sve misije su gotove", "All missions are done")
		return
	_point_at(nearest_spot)
	_title.text = "%d €" % money
	_task.text = "%s: %s (%d m)" % [_pick("Sljedeća misija", "Next mission"), _game.words(nearest["title"]), best]
	if best < REACH and nearest["id"] != _blocked:
		active = nearest
		step = 0
		_say(active.get("intro", []))
		_begin_step()


func _begin_step() -> void:
	_time_left = active["steps"][step].get("time_limit", 0.0)


func _play(delta: float) -> void:
	var now: Dictionary = active["steps"][step]
	var spot := target()
	_point_at(spot)
	_title.text = _game.words(active["title"])
	_task.text = "%s (%d m)" % [_game.words(now["text"]), _distance(spot)]
	if now.has("time_limit"):
		_time_left -= delta
		_task.text += "  %d s" % ceili(maxf(_time_left, 0))
		if _time_left <= 0:
			_say([{"hr": "Prekasno! Vrati se i pokušaj ponovno.", "en": "Too late! Go back and try again."}])
			_blocked = active["id"]
			active = {}
			return
	if _distance(spot) > REACH:
		return
	_say(now.get("say", []))
	step += 1
	if step < active["steps"].size():
		_begin_step()
		return
	var id: String = active["id"]
	money += int(active["reward"].get("money", 0))
	done[id] = true
	only = ""
	_say([{"hr": "Misija gotova! +%d €" % active["reward"].get("money", 0),
		"en": "Mission complete! +%d €" % active["reward"].get("money", 0)}])
	active = {}
	finished.emit(id)


func _character_spot(id: String) -> Vector3:
	var character: Dictionary = _game.characters[id]
	return _game.place(character["kvart"], character["position"])


func _distance(spot: Vector3) -> float:
	return Vector2(spot.x - _player.position.x, spot.z - _player.position.z).length()


func _point_at(spot: Variant) -> void:
	_marker.visible = spot != null
	_arrow.visible = spot != null
	if spot != null:
		_marker.position = spot + Vector3.UP * 10
		_arrow.rotation = atan2(spot.x - _player.position.x, _player.position.z - spot.z)
		_arrow.position = Vector2(get_viewport().get_visible_rect().size.x / 2, 130)


func _say(lines: Array) -> void:
	if lines.is_empty():
		return
	for line in lines:
		_lines.append(_game.words(line))


func _show_lines(delta: float) -> void:
	_line_time -= delta
	if _line_time > 0:
		return
	_talk.text = "" if _lines.is_empty() else _lines.pop_front()
	if _talk.text != "":
		_line_time = LINE_SECONDS


func _pick(hr: String, en: String) -> String:
	return hr if _game.language == "hr" else en
