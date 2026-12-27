class_name TouchControls
extends CanvasLayer
## The stick and buttons on a touch screen. They press the same actions as the
## keys, so the player doesn't know the difference.

const ACTIONS: Array[StringName] = [
	&"move_left", &"move_right", &"move_forward", &"move_back", &"jump", &"sprint"
]


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		hide()
		# A finger lifted during the pause is never reported.
		for action in ACTIONS:
			Input.action_release(action)
	elif what == NOTIFICATION_UNPAUSED:
		visible = DisplayServer.is_touchscreen_available()
