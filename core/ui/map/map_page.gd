class_name MapPage
extends Control
## The big map. Drag it, zoom with the wheel, two fingers or the buttons, or
## use the arrow and page keys.

const CLOSEST_METERS := 80.0
const FARTHEST_METERS := 8000.0
const START_METERS := 220.0
const ZOOM_STEP := 1.3
const KEY_PAN_SCREENS_PER_SECOND := 0.8
const NAME_FONT_SIZE := 28
const NAME_OUTLINE := 8

var _library: ContentLibrary
var _player: Node3D
var _objective := MissionObjective.new()
var _middle := Vector2.ZERO
var _meters_high := START_METERS
var _fingers: Dictionary[int, Vector2] = {}

@onready var _photo: CityPhoto = $CityPhoto
@onready var _zoom_in: Button = $Zoom/In
@onready var _zoom_out: Button = $Zoom/Out


func _ready() -> void:
	_zoom_in.pressed.connect(_zoom.bind(1.0 / ZOOM_STEP))
	_zoom_out.pressed.connect(_zoom.bind(ZOOM_STEP))
	resized.connect(_refresh)
	visibility_changed.connect(_on_visibility_changed)
	set_process(false)


func _process(delta: float) -> void:
	if not has_focus():
		return
	var pan := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if pan != Vector2.ZERO:
		_pan(pan * size.y * KEY_PAN_SCREENS_PER_SECOND * delta)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event
		if motion.button_mask & MOUSE_BUTTON_MASK_LEFT and _fingers.size() < 2:
			_pan(-motion.relative)
	elif event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed:
			_fingers[touch.index] = touch.position
		else:
			_fingers.erase(touch.index)
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		_move_finger(drag.index, drag.position)
	elif event.is_action_pressed("ui_page_up") or _is_wheel(event, MOUSE_BUTTON_WHEEL_UP):
		_zoom(1.0 / ZOOM_STEP)
	elif event.is_action_pressed("ui_page_down") or _is_wheel(event, MOUSE_BUTTON_WHEEL_DOWN):
		_zoom(ZOOM_STEP)
	elif _is_arrow_key(event):
		accept_event()


func _draw() -> void:
	if _player == null or _photo.meters_high == 0.0:
		return
	draw_texture(_photo.get_texture(), Vector2.ZERO)
	for kvart: KvartData in _library.kvarts.values():
		_draw_name(kvart.display_name, _on_page(_library.to_city(kvart.id, Vector2.ZERO)))
	if _objective.has_position():
		var symbol := MapSymbol.of_objective(_objective)
		MapSymbol.draw_on(self, symbol, _on_page(_objective.position))
	var forward := CityPhoto.flat(-_player.global_basis.z)
	MapSymbol.draw_on(
		self, MapSymbol.Kind.PLAYER, _on_page(_player.global_position), Vector2.UP.angle_to(forward)
	)


func follow(player: Node3D, library: ContentLibrary) -> void:
	_player = player
	_library = library


func show_objective(objective: MissionObjective) -> void:
	_objective = objective


func _on_visibility_changed() -> void:
	set_process(is_visible_in_tree())
	_fingers.clear()
	if is_visible_in_tree():
		_middle = CityPhoto.flat(_player.global_position)
		_meters_high = START_METERS
		_refresh()


func _refresh() -> void:
	if _player == null or not is_visible_in_tree():
		return
	_photo.size = Vector2i(size)
	_photo.take(_middle, _meters_high)
	queue_redraw()


func _pan(pixels: Vector2) -> void:
	_middle += pixels / _photo.pixels_per_meter()
	_refresh()


func _zoom(factor: float) -> void:
	_meters_high = clampf(_meters_high * factor, CLOSEST_METERS, FARTHEST_METERS)
	_refresh()


func _move_finger(index: int, to: Vector2) -> void:
	var spread_before := _finger_spread()
	_fingers[index] = to
	if _fingers.size() == 2 and spread_before > 0.0 and _finger_spread() > 0.0:
		_zoom(spread_before / _finger_spread())


func _finger_spread() -> float:
	if _fingers.size() != 2:
		return 0.0
	var places := _fingers.values()
	var first: Vector2 = places[0]
	var second: Vector2 = places[1]
	return first.distance_to(second)


func _on_page(city_position: Vector3) -> Vector2:
	return _photo.to_picture(CityPhoto.flat(city_position))


func _draw_name(words: String, at: Vector2) -> void:
	var font := get_theme_font("font", "Heading")
	var width := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, NAME_FONT_SIZE).x
	var start := at - Vector2(width / 2.0, 0.0)
	draw_string_outline(
		font,
		start,
		words,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1.0,
		NAME_FONT_SIZE,
		NAME_OUTLINE,
		MapSymbol.INK
	)
	draw_string(font, start, words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, NAME_FONT_SIZE)


func _is_wheel(event: InputEvent, button: MouseButton) -> bool:
	if not event is InputEventMouseButton:
		return false
	var click: InputEventMouseButton = event
	return click.pressed and click.button_index == button


## Arrow keys move the map, so they must not move the focus as well.
func _is_arrow_key(event: InputEvent) -> bool:
	for action: StringName in [&"ui_left", &"ui_right", &"ui_up", &"ui_down"]:
		if event.is_action(action):
			return true
	return false
