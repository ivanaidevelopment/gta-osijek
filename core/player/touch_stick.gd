class_name TouchStick
extends Node
## Turns dragging a finger anywhere on the screen into a walking direction.

const PIXELS_TO_FULL_SPEED := 80.0

var direction := Vector2.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		direction = (direction + drag.relative / PIXELS_TO_FULL_SPEED).limit_length(1.0)
	elif event is InputEventScreenTouch and not event.is_pressed():
		direction = Vector2.ZERO
