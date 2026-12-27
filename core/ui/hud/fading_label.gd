class_name FadingLabel
extends Label
## Big words that appear, stay for a moment and fade away.

const FADE_IN_SECONDS := 0.3
const FADE_OUT_SECONDS := 1.0

@export var seconds_shown := 3.5

var _fade: Tween


func _ready() -> void:
	modulate.a = 0.0


func announce(words: String) -> void:
	text = words
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 1.0, FADE_IN_SECONDS)
	_fade.tween_interval(seconds_shown)
	_fade.tween_property(self, "modulate:a", 0.0, FADE_OUT_SECONDS)
