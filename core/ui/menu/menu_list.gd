class_name MenuList
extends VBoxContainer
## A list of buttons where exactly one is lit, whether the player uses keys,
## a mouse or a finger. It remembers the last one.

var _last: Button


func _ready() -> void:
	for child in get_children():
		if child is Button:
			var button: Button = child
			button.mouse_entered.connect(button.grab_focus)
			button.focus_entered.connect(_remember.bind(button))


func start_over() -> void:
	_last = null


func light_up() -> void:
	if _last == null:
		_last = find_next_valid_focus() as Button
	if _last != null:
		_last.grab_focus()


func _remember(button: Button) -> void:
	_last = button
