class_name Player
extends CharacterBody3D
## The character the player controls. The look is a placeholder.

const SPEED := 6.0
const GRAVITY := 20.0
## Height of the middle of the body when standing on the ground.
const STANDING_HEIGHT := 1.2

@onready var _touch_stick: TouchStick = $TouchStick


func _physics_process(delta: float) -> void:
	var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (keys + _touch_stick.direction).limit_length(1.0)
	velocity.x = direction.x * SPEED
	velocity.z = direction.y * SPEED
	velocity.y -= GRAVITY * delta
	move_and_slide()


## Puts the player on the ground at a point in the city.
func stand_at(ground_position: Vector3) -> void:
	position = ground_position + Vector3.UP * STANDING_HEIGHT
