class_name KvartName
extends FadingLabel
## Says the name of a kvart when the player walks into it.

var _library: ContentLibrary
var _player: Node3D
var _current_id := ""


func _ready() -> void:
	super()
	set_process(false)


func _process(_delta: float) -> void:
	var kvart := _library.nearest_kvart(_player.global_position)
	if kvart != null and kvart.id != _current_id:
		_current_id = kvart.id
		announce(kvart.display_name)


func follow(player: Node3D, library: ContentLibrary) -> void:
	_player = player
	_library = library
	set_process(true)
