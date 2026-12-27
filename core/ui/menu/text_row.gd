class_name TextRow
extends HBoxContainer
## A name on the left and its value on the right.

@export var words := ""

@onready var _name: Label = $Name
@onready var _value: Label = $Value


func _ready() -> void:
	_name.text = words


func show_value(value: String) -> void:
	_value.text = value
