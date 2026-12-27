class_name GameMenu
extends CanvasLayer
## The title screen and the pause menu. Both are a list of buttons that open
## pages. It never changes the game: it tells what the player wants.

signal play_requested
signal title_requested
signal make_page_requested
signal requests_page_requested

const GAME_NAME := "Osijek"
const TITLE_SHADE := 0.0
const PAUSE_SHADE := 0.78

var _home: MenuList
var _home_heading := ""
var _open_page: Control

@onready var map: MapPage = $Margin/Rows/Pages/Map
@onready var brief: BriefPage = $Margin/Rows/Pages/Brief
@onready var stats: StatsPage = $Margin/Rows/Pages/Stats
@onready var options: OptionsPage = $Margin/Rows/Pages/Options
@onready var _controls: ControlsPage = $Margin/Rows/Pages/Controls
@onready var _leave: MenuList = $Margin/Rows/Pages/Leave
@onready var _title: MenuList = $Margin/Rows/Pages/Title
@onready var _pause: MenuList = $Margin/Rows/Pages/Pause
@onready var _shade: ColorRect = $Shade
@onready var _heading: Label = $Margin/Rows/Heading
@onready var _back: Button = $Margin/Rows/Back


func _ready() -> void:
	_back.pressed.connect(go_back)
	_connect_button(_title, "Start", play_requested.emit)
	_connect_button(_title, "Make", make_page_requested.emit)
	_connect_button(_title, "Requests", requests_page_requested.emit)
	_connect_button(_pause, "Resume", play_requested.emit)
	_connect_button(_pause, "Make", make_page_requested.emit)
	_connect_button(_leave, "Confirm", title_requested.emit)
	_connect_page(_title, "Options", options)
	_connect_page(_title, "Controls", _controls)
	_connect_page(_pause, "Map", map)
	_connect_page(_pause, "Brief", brief)
	_connect_page(_pause, "Stats", stats)
	_connect_page(_pause, "Options", options)
	_connect_page(_pause, "Controls", _controls)
	_connect_page(_pause, "Leave", _leave)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		go_back()


func show_title() -> void:
	_show_home(_title, GAME_NAME, TITLE_SHADE)


func show_pause() -> void:
	_show_home(_pause, "Pause", PAUSE_SHADE)


## The website's own pages only exist when the game runs on it.
func show_project_pages(are_available: bool) -> void:
	for path: NodePath in [^"Make", ^"Requests"]:
		var button: Button = _title.get_node(path)
		button.visible = are_available
	var make: Button = _pause.get_node("Make")
	make.visible = are_available


## From a page to the list, and from the pause list to the game.
func go_back() -> void:
	if _open_page != _home:
		_show_page(_home, _home_heading)
	elif _home == _pause:
		play_requested.emit()


func _connect_button(list: MenuList, button_name: String, action: Callable) -> void:
	var button: Button = list.get_node(button_name)
	button.pressed.connect(action)


func _connect_page(list: MenuList, button_name: String, page: Control) -> void:
	var button: Button = list.get_node(button_name)
	button.pressed.connect(_show_page.bind(page, button.text))


func _show_home(home: MenuList, heading: String, shade: float) -> void:
	_home = home
	_home.start_over()
	_home_heading = heading
	_shade.color.a = shade
	show()
	_show_page(home, heading)


func _show_page(page: Control, heading: String) -> void:
	if _open_page != null:
		_open_page.hide()
	_open_page = page
	page.show()
	_heading.text = heading
	_heading.theme_type_variation = &"Logo" if page == _title else &"Heading"
	_back.visible = page != _home
	if page is MenuList:
		var list: MenuList = page
		list.light_up()
	elif page.focus_mode == Control.FOCUS_ALL:
		page.grab_focus()
	else:
		_back.grab_focus()
