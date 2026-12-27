class_name PlayerLook
extends Node3D
## What the player looks like, and which movement the body shows.

## Every model for the player has these. The number is the speed, in metres per
## second, at which the feet don't slide.
const MOVEMENTS: Dictionary[StringName, float] = {
	&"idle": 0.0,
	&"walk": 2.0,
	&"run": 6.0,
	&"sprint": 8.5,
	&"jump": 0.0,
	&"fall": 0.0,
}
const STANDING_BELOW := 0.3
const WALKING_BELOW := 3.2
const RUNNING_BELOW := 7.2
const BLEND_SECONDS := 0.18
const SLOWEST_STEPS := 0.5
const FASTEST_STEPS := 1.4

var _animations: AnimationPlayer

@onready var _simple_body: MeshInstance3D = $SimpleBody


## Which movement fits a velocity.
static func movement_for(velocity: Vector3, is_on_ground: bool) -> StringName:
	if not is_on_ground:
		return &"jump" if velocity.y > 0.0 else &"fall"
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed < STANDING_BELOW:
		return &"idle"
	if speed < WALKING_BELOW:
		return &"walk"
	return &"run" if speed < RUNNING_BELOW else &"sprint"


## Replaces the simple shape with a character's model.
func wear(model: PackedScene) -> void:
	var body := model.instantiate()
	add_child(body)
	_animations = body.get_node("AnimationPlayer")
	_simple_body.hide()


func show_movement(velocity: Vector3, is_on_ground: bool) -> void:
	if _animations == null:
		return
	var movement := movement_for(velocity, is_on_ground)
	_animations.play(movement, BLEND_SECONDS)
	_animations.speed_scale = _step_rate(movement, velocity)


func _step_rate(movement: StringName, velocity: Vector3) -> float:
	var natural_speed := MOVEMENTS[movement]
	if is_zero_approx(natural_speed):
		return 1.0
	var speed := Vector2(velocity.x, velocity.z).length()
	return clampf(speed / natural_speed, SLOWEST_STEPS, FASTEST_STEPS)
