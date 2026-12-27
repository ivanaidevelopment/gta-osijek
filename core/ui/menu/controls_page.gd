class_name ControlsPage
extends VBoxContainer
## Lists the keys of the game. It reads them from the project's own actions,
## so it is always right. Each action is translated by its name in hr.po.

const ROW := preload("res://core/ui/menu/text_row.tscn")
## Actions that Godot itself uses for its buttons and text fields.
const BUILT_IN_PREFIX := "ui_"

@onready var _keys: VBoxContainer = $Keys


func _ready() -> void:
	for action in InputMap.get_actions():
		if not action.begins_with(BUILT_IN_PREFIX):
			_add_row(action)


static func name_of(action: StringName) -> String:
	return String(action).capitalize()


func _add_row(action: StringName) -> void:
	var row: TextRow = ROW.instantiate()
	row.words = name_of(action)
	_keys.add_child(row)
	var keys: Array[String] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key_event: InputEventKey = event
			keys.append(OS.get_keycode_string(key_event.physical_keycode))
	row.show_value(", ".join(keys))
