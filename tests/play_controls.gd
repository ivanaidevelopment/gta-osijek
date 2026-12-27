extends SceneTree
## Walks, sprints, jumps and looks around with keys and fingers, and reads the
## screen in both languages. Run: godot --headless --script tests/play_controls.gd

const MAIN_SCENE := preload("res://core/main/main.tscn")
const WALK_FRAMES := 20
const STICK_SPOT := Vector2(120, 500)
const STICK_PULL := Vector2(0, -150)
const LOOK_SPOT := Vector2(600, 250)
const BUTTON_MIDDLE := Vector2(64, 64)

var _game: Main
var _problems: Array[String] = []


func _initialize() -> void:
	# Makes Godot say that there is a touch screen, so the stick shows.
	Input.emulate_touch_from_mouse = true
	_game = MAIN_SCENE.instantiate()
	root.add_child(_game)
	await _wait()
	_game.play()
	for key: Key in [KEY_W, KEY_UP]:
		await _check_walk(_key(key, true), _key(key, false), "key " + OS.get_keycode_string(key))
	await _check_walk(
		_finger_down(STICK_SPOT), _finger_up(STICK_SPOT), "finger", _drag(STICK_SPOT, STICK_PULL)
	)
	await _check_sprint()
	await _check_jump(_key(KEY_SPACE, true), _key(KEY_SPACE, false), "key Space")
	var jump_button: TouchScreenButton = _game.player.get_node("TouchControls/Corner/Jump")
	var jump_spot := jump_button.get_global_transform_with_canvas() * BUTTON_MIDDLE
	await _check_jump(_finger_down(jump_spot), _finger_up(jump_spot), "jump button")
	await _check_turning()
	await _check_language("hr", "Sljedeća misija")
	await _check_language("en", "Next mission")
	for problem in _problems:
		printerr("CONTROLS PROBLEM ", problem)
	if _problems.is_empty():
		print("CONTROLS_OK")
	quit(0 if _problems.is_empty() else 1)


func _check_walk(
	press: InputEvent, release: InputEvent, what: String, pull: InputEvent = null
) -> void:
	_game.player.stand_at(Vector3.ZERO)
	Input.parse_input_event(press)
	if pull != null:
		Input.parse_input_event(pull)
	await _wait()
	if _game.player.position.z > -1.0:
		_problems.append(what + " does not walk forward")
	Input.parse_input_event(release)
	await _wait()
	if not is_zero_approx(_game.player.velocity.z):
		_problems.append(what + " does not stop walking")


func _check_sprint() -> void:
	Input.parse_input_event(_key(KEY_SHIFT, true))
	Input.parse_input_event(_key(KEY_W, true))
	await _wait()
	if absf(_game.player.velocity.z) <= Player.SPEED:
		_problems.append("key Shift does not sprint")
	Input.parse_input_event(_key(KEY_W, false))
	Input.parse_input_event(_key(KEY_SHIFT, false))
	await _wait()


func _check_jump(press: InputEvent, release: InputEvent, what: String) -> void:
	_game.player.stand_at(Vector3.ZERO)
	await _wait()
	Input.parse_input_event(press)
	await _wait()
	if _game.player.position.y < 0.5:
		_problems.append(what + " does not jump")
	Input.parse_input_event(release)
	await _wait()
	await _wait()
	if not _game.player.is_on_floor():
		_problems.append(what + " does not land again")


func _check_turning() -> void:
	var camera: FollowCamera = _game.player.get_node("FollowCamera")
	var before := camera.heading
	Input.parse_input_event(_finger_down(LOOK_SPOT))
	Input.parse_input_event(_drag(LOOK_SPOT, Vector2(100, 0)))
	Input.parse_input_event(_finger_up(LOOK_SPOT))
	await _wait()
	if camera.heading >= before:
		_problems.append("dragging does not look around")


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


func _finger_down(spot: Vector2) -> InputEventScreenTouch:
	var event := InputEventScreenTouch.new()
	event.position = root.get_final_transform() * spot
	event.pressed = true
	return event


func _finger_up(spot: Vector2) -> InputEventScreenTouch:
	var event := _finger_down(spot)
	event.pressed = false
	return event


func _drag(from: Vector2, relative: Vector2) -> InputEventScreenDrag:
	var event := InputEventScreenDrag.new()
	event.position = root.get_final_transform() * (from + relative)
	event.relative = root.get_final_transform().basis_xform(relative)
	return event


func _wait() -> void:
	for i in WALK_FRAMES:
		await physics_frame
		await process_frame
