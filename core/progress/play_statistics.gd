class_name PlayStatistics
extends Node
## Counts what the player does while playing. It stops when the game is paused.

var seconds_played := 0.0
var meters_walked := 0.0
var missions_failed := 0

var _player: CharacterBody3D


func _ready() -> void:
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	seconds_played += delta
	var velocity := _player.get_real_velocity()
	meters_walked += Vector2(velocity.x, velocity.z).length() * delta


func follow(player: CharacterBody3D) -> void:
	_player = player
	set_physics_process(true)


func count_failed_mission() -> void:
	missions_failed += 1
