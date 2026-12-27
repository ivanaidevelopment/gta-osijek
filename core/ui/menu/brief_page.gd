class_name BriefPage
extends ScrollContainer
## The last things people told the player, newest at the bottom.

const LINES_KEPT := 30

var _lines: Array[LocalizedText] = []

@onready var _text: Label = $Text


func _ready() -> void:
	visibility_changed.connect(_refresh)


func add_lines(lines: Array[LocalizedText]) -> void:
	_lines.append_array(lines)
	_lines = _lines.slice(-LINES_KEPT)


func _refresh() -> void:
	if _lines.is_empty():
		_text.text = tr("Nobody has told you anything yet.")
		return
	var words: Array[String] = []
	for line in _lines:
		words.append(line.current())
	_text.text = "\n".join(words)
	ensure_control_visible(_text)
