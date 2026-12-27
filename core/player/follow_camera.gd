class_name FollowCamera
extends SpringArm3D
## The camera behind the player. The mouse or a finger turns it, it swings
## behind the player by itself while walking, and it stays out of walls.

const EYE_HEIGHT := 1.65
const TURN_PER_PIXEL := 0.0035
const TURN_PER_TOUCH_PIXEL := 0.007
const LOWEST_PITCH := deg_to_rad(-65.0)
const HIGHEST_PITCH := deg_to_rad(25.0)
## After looking around, the camera waits this long before it swings back.
const SECONDS_BEFORE_SWING := 1.5
## Turning speed of the swing, for each metre per second of walking.
const SWING_RATE := 0.3
## Hides the small jumps when the player steps on a kerb.
const HEIGHT_SHARPNESS := 12.0

## Where the camera looks along the ground, in radians. 0 is north.
var heading := 0.0

var _pitch := deg_to_rad(-12.0)
var _seconds_since_look := SECONDS_BEFORE_SWING
var _had_mouse := false


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_had_mouse = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		if _had_mouse:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif what == NOTIFICATION_UNPAUSED and _had_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		_look_around(drag.relative * TURN_PER_TOUCH_PIXEL)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion: InputEventMouseMotion = event
		_look_around(motion.relative * TURN_PER_PIXEL)
	elif event is InputEventMouseButton and event.is_pressed():
		# Godot also turns every touch into a click. Only a real mouse is caught.
		if event.device != InputEvent.DEVICE_ID_EMULATION:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## The camera moves through this body instead of stopping at it.
func ignore(body: CollisionObject3D) -> void:
	add_excluded_object(body.get_rid())


## Goes to the player at once, for example after a new start.
func jump_to(ground_position: Vector3) -> void:
	global_position = ground_position + Vector3.UP * EYE_HEIGHT
	_apply_rotation()


func follow(ground_position: Vector3, velocity: Vector3, delta: float) -> void:
	_seconds_since_look += delta
	if _seconds_since_look >= SECONDS_BEFORE_SWING:
		heading += swing(heading, velocity) * delta
	var goal := ground_position + Vector3.UP * EYE_HEIGHT
	goal.y = lerpf(global_position.y, goal.y, 1.0 - exp(-HEIGHT_SHARPNESS * delta))
	global_position = goal
	_apply_rotation()


## How fast the camera turns to get behind someone who moves, in radians per
## second. Walking straight to or from the camera doesn't turn it.
static func swing(from_heading: float, velocity: Vector3) -> float:
	var sideways := velocity.dot(Vector3.LEFT.rotated(Vector3.UP, from_heading))
	return sideways * SWING_RATE


func _look_around(turn: Vector2) -> void:
	heading = wrapf(heading - turn.x, -PI, PI)
	_pitch = clampf(_pitch - turn.y, LOWEST_PITCH, HIGHEST_PITCH)
	_seconds_since_look = 0.0


func _apply_rotation() -> void:
	global_rotation = Vector3(_pitch, heading, 0.0)
