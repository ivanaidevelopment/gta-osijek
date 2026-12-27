class_name Subtitles
extends Label
## Shows spoken lines one after another.

const SECONDS_PER_LINE := 4.0

var _waiting: Array[String] = []

@onready var _timer: Timer = $Timer


func _ready() -> void:
	text = ""
	_timer.timeout.connect(_show_next)


func add_line(line: String) -> void:
	_waiting.append(line)
	if _timer.is_stopped():
		_show_next()


func _show_next() -> void:
	if _waiting.is_empty():
		text = ""
		return
	text = _waiting.pop_front()
	_timer.start(SECONDS_PER_LINE)
