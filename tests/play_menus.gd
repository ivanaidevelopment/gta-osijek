extends SceneTree
## Uses the menus of the real game with keys, a mouse and fingers.
## Run: godot --headless --script tests/play_menus.gd

const MAIN_SCENE := preload("res://core/main/main.tscn")
const FRAMES_TO_SETTLE := 4
const PAGES := "GameMenu/Margin/Rows/Pages/"

var _game: Main
var _menu: GameMenu
var _hud: Hud
var _problems: Array[String] = []


func _initialize() -> void:
	var settings_before := GameSettings.load_from()
	_game = MAIN_SCENE.instantiate()
	root.add_child(_game)
	_menu = _game.get_node("GameMenu")
	_hud = _game.get_node("Hud")
	await _settle()
	await _check_title()
	await _check_pausing()
	await _check_every_page()
	await _check_map()
	await _check_options()
	await _check_statistics()
	settings_before.save_to()
	for problem in _problems:
		printerr("MENU PROBLEM ", problem)
	if _problems.is_empty():
		print("MENUS_OK")
	quit(0 if _problems.is_empty() else 1)


func _check_title() -> void:
	_expect(_menu.visible and paused and not _hud.visible, "the game must open on its title")
	await _press(KEY_ESCAPE)
	_expect(_menu.visible, "Escape must not leave the title screen")
	await _press(KEY_ENTER)
	_expect(not _menu.visible and not paused and _hud.visible, "Enter must start the game")


func _check_pausing() -> void:
	await _press(KEY_ESCAPE)
	_expect(_menu.visible and paused, "Escape must pause")
	await _press(KEY_ESCAPE)
	_expect(not _menu.visible and not paused, "Escape must go on")
	await _tap("Hud/PauseButton")
	_expect(_menu.visible and paused, "a finger on the pause button must pause")
	await _tap(PAGES + "Pause/Resume")
	_expect(not _menu.visible and not paused, "a finger on Resume must go on")


func _check_every_page() -> void:
	await _press(KEY_P)
	for button: Button in _game.get_node(PAGES + "Pause").get_children():
		if button.name in [&"Resume", &"Make"]:
			continue
		var page: Control = _game.get_node(PAGES + button.name)
		await _click(PAGES + "Pause/" + button.name)
		_expect(page.is_visible_in_tree(), "a click must open " + button.name)
		await _press(KEY_ESCAPE)
		_expect(not page.visible and button.has_focus(), "Escape must close " + button.name)


func _check_map() -> void:
	var map: MapPage = _game.get_node(PAGES + "Map")
	var photo: CityPhoto = map.get_node("CityPhoto")
	await _click(PAGES + "Pause/Map")
	var middle := photo.middle
	var meters := photo.meters_high
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.relative = Vector2(50, 0)
	map._gui_input(drag)
	_expect(photo.middle.x < middle.x, "dragging right must show what is further west")
	await _tap(PAGES + "Map/Zoom/In")
	_expect(photo.meters_high < meters, "a finger on + must zoom in")
	await _press(KEY_ESCAPE)


func _check_options() -> void:
	var minimap: OptionRow = _game.get_node(PAGES + "Options/Minimap")
	await _click(PAGES + "Pause/Options")
	var language_before := TranslationServer.get_locale()
	await _tap(PAGES + "Options/Language")
	_expect(TranslationServer.get_locale() != language_before, "the language must change")
	_expect(
		GameSettings.load_from().language == TranslationServer.get_locale(),
		"the language must be kept"
	)
	minimap.grab_focus()
	var on_screen: Minimap = _hud.get_node("Minimap")
	var was_shown := on_screen.visible
	await _press(KEY_RIGHT)
	_expect(on_screen.visible != was_shown, "the minimap must switch")
	await _press(KEY_ESCAPE)
	await _press(KEY_ESCAPE)


func _check_statistics() -> void:
	var statistics: PlayStatistics = _game.get_node("PlayStatistics")
	var walked := statistics.meters_walked
	_game.player.stand_at(Vector3(500, 0, 500))
	await _settle()
	_expect(statistics.meters_walked - walked < 1.0, "being moved must not count as walking")
	Input.action_press("move_forward")
	for i in 30:
		await physics_frame
	Input.action_release("move_forward")
	_expect(statistics.meters_walked - walked > 1.0, "walking must be counted")


func _press(key: Key) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = is_pressed
		Input.parse_input_event(event)
		await _settle()


func _click(button_path: String) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = _middle_of(button_path)
		event.pressed = is_pressed
		Input.parse_input_event(event)
		await _settle()


func _tap(button_path: String) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = _middle_of(button_path)
		event.pressed = is_pressed
		Input.parse_input_event(event)
		await _settle()


## In pixels of the window, where fingers and mice are.
func _middle_of(button_path: String) -> Vector2:
	var button: Button = _game.get_node(button_path)
	return root.get_final_transform() * button.get_global_rect().get_center()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_problems.append(message)


func _settle() -> void:
	for i in FRAMES_TO_SETTLE:
		await physics_frame
		await process_frame
