class_name Player
extends CharacterBody3D
## The character the player controls: walks, runs, sprints and jumps in the
## direction the camera looks. The body turns to where it goes.

const WALK_SPEED := 2.0
## The usual pace. Missions count on it for their time limits.
const SPEED := 6.0
const SPRINT_SPEED := 8.5
const JUMP_SPEED := 7.0
const GRAVITY := 20.0
## How fast the speed changes, in metres per second each second.
const GROUND_GRIP := 36.0
const AIR_GRIP := 9.0
## How quickly the body turns to a new direction.
const TURN_SHARPNESS := 12.0

@onready var _look: PlayerLook = $Look
@onready var _camera: FollowCamera = $FollowCamera


func _ready() -> void:
	_camera.ignore(self)
	_camera.jump_to(global_position)


func _physics_process(delta: float) -> void:
	var direction := _wanted_direction()
	_change_velocity(direction, delta)
	move_and_slide()
	if not direction.is_zero_approx():
		_turn_towards(direction, delta)
	_look.show_movement(get_real_velocity(), is_on_floor())
	_camera.follow(global_position, velocity, delta)


## Puts the player on the ground at a point in the city.
func stand_at(ground_position: Vector3) -> void:
	position = ground_position
	velocity = Vector3.ZERO
	_camera.jump_to(global_position)


## Gives the player the model of a character. It needs the movements in
## PlayerLook.MOVEMENTS.
func wear(model: PackedScene) -> void:
	_look.wear(model)


func _wanted_direction() -> Vector3:
	var push := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	return Vector3(push.x, 0.0, push.y).rotated(Vector3.UP, _camera.heading)


func _wanted_speed() -> float:
	if Input.is_action_pressed("walk"):
		return WALK_SPEED
	return SPRINT_SPEED if Input.is_action_pressed("sprint") else SPEED


func _change_velocity(direction: Vector3, delta: float) -> void:
	var wanted := direction * _wanted_speed()
	var grip := GROUND_GRIP if is_on_floor() else AIR_GRIP
	var along_ground := Vector3(velocity.x, 0.0, velocity.z).move_toward(wanted, grip * delta)
	velocity.x = along_ground.x
	velocity.z = along_ground.z
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_SPEED
	else:
		velocity.y -= GRAVITY * delta


func _turn_towards(direction: Vector3, delta: float) -> void:
	var goal := Vector3.FORWARD.signed_angle_to(direction, Vector3.UP)
	rotation.y = lerp_angle(rotation.y, goal, 1.0 - exp(-TURN_SHARPNESS * delta))
