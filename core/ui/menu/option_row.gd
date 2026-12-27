class_name OptionRow
extends Button
## One option. Pressing it, or the left and right keys, goes to the next value.

signal value_chosen(index: int)

var _values: Array[String] = []
var _index := 0

@onready var _value: Label = $Value


func _ready() -> void:
	pressed.connect(_step.bind(1))


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right"):
		_step(1)
		accept_event()
	elif event.is_action_pressed("ui_left"):
		_step(-1)
		accept_event()


func show_values(values: Array[String], chosen_index: int) -> void:
	_values = values
	_index = chosen_index
	_value.text = _values[_index]


func _step(by: int) -> void:
	_index = posmod(_index + by, _values.size())
	_value.text = _values[_index]
	value_chosen.emit(_index)
