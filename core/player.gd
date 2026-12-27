extends CharacterBody3D
## Placeholder main character: walk with WASD, arrows or by dragging a finger.

const SPEED := 6.0
const GRAVITY := 20.0

var drag := Vector2.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		drag = (drag + event.relative / 80.0).limit_length(1.0)
	elif event is InputEventScreenTouch and not event.pressed:
		drag = Vector2.ZERO


func _physics_process(delta: float) -> void:
	var input := Vector2(
		float(_down(KEY_D, KEY_RIGHT)) - float(_down(KEY_A, KEY_LEFT)),
		float(_down(KEY_S, KEY_DOWN)) - float(_down(KEY_W, KEY_UP)))
	input = (input + drag).limit_length(1.0)
	velocity.x = input.x * SPEED
	velocity.z = input.y * SPEED
	velocity.y -= GRAVITY * delta
	move_and_slide()


func _down(a: Key, b: Key) -> bool:
	return Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)
