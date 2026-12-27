extends SceneTree
## Walks with the keyboard and with a finger, and reads the screen in both
## languages. Run: godot --headless --script tests/play_controls.gd

const MAIN_SCENE := preload("res://core/main/main.tscn")
const WALK_FRAMES := 20

var _game: Main
var _problems: Array[String] = []


func _initialize() -> void:
	_game = MAIN_SCENE.instantiate()
	root.add_child(_game)
	await _wait()
	_game.play()
	for key: Key in [KEY_W, KEY_UP]:
		await _check_walk(_key(key, true), _key(key, false), "key " + OS.get_keycode_string(key))
	var drag := InputEventScreenDrag.new()
	drag.relative = Vector2(0, -200)
	var release := InputEventScreenTouch.new()
	await _check_walk(drag, release, "finger")
	await _check_language("hr", "Sljedeća misija")
	await _check_language("en", "Next mission")
	for problem in _problems:
		printerr("CONTROLS PROBLEM ", problem)
	if _problems.is_empty():
		print("CONTROLS_OK")
	quit(0 if _problems.is_empty() else 1)


func _check_walk(press: InputEvent, release: InputEvent, what: String) -> void:
	_game.player.stand_at(Vector3.ZERO)
	Input.parse_input_event(press)
	await _wait()
	if _game.player.position.z > -1.0:
		_problems.append(what + " does not walk forward")
	Input.parse_input_event(release)
	await _wait()
	if not is_zero_approx(_game.player.velocity.z):
		_problems.append(what + " does not stop walking")


func _check_language(language: String, expected: String) -> void:
	TranslationServer.set_locale(language)
	await _wait()
	var task: Label = _game.get_node("Hud/TaskBox/Rows/Task")
	if not task.text.begins_with(expected):
		_problems.append("in %s the screen says: %s" % [language, task.text])


func _key(key: Key, is_pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = is_pressed
	return event


func _wait() -> void:
	for i in WALK_FRAMES:
		await physics_frame
		await process_frame
