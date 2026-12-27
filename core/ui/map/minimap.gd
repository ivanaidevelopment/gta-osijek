class_name Minimap
extends Control
## The round map in the corner. The player is in the middle, and what is
## ahead of the camera is up. A mission further away sticks to the edge.

const VIEW_RADIUS_METERS := 60.0
const PHOTO_METERS := 220.0
## A new picture is taken after walking this far, before its edge would show.
const RETAKE_METERS := 40.0
const CIRCLE_POINTS := 48
const RIM := 7.0
const RIM_COLOR := Color("0b0716")
const NORTH_FONT_SIZE := 24

var _player: Node3D
var _objective := MissionObjective.new()

@onready var _photo: CityPhoto = $CityPhoto


func _ready() -> void:
	set_process(false)


func _process(_delta: float) -> void:
	var player_point := CityPhoto.flat(_player.global_position)
	if not player_point.distance_to(_photo.middle) < RETAKE_METERS:
		_photo.take(player_point, PHOTO_METERS)
	queue_redraw()


func _draw() -> void:
	if _player == null or _photo.meters_high == 0.0:
		return
	var middle := size / 2.0
	var radius := middle.y - RIM
	var heading := _camera_heading()
	draw_circle(middle, radius + RIM, RIM_COLOR, true, -1.0, true)
	_draw_city(middle, radius, heading)
	if _objective.has_position():
		var offset := _objective.offset.rotated(-heading) * radius / VIEW_RADIUS_METERS
		var symbol := MapSymbol.of_objective(_objective)
		MapSymbol.draw_on(self, symbol, middle + offset.limit_length(radius))
	_draw_north(middle + Vector2.UP.rotated(-heading) * radius)
	MapSymbol.draw_on(self, MapSymbol.Kind.PLAYER, middle, _player_heading() - heading)


func follow(player: Node3D) -> void:
	_player = player
	set_process(true)


func show_objective(objective: MissionObjective) -> void:
	_objective = objective


func _draw_city(middle: Vector2, radius: float, heading: float) -> void:
	var player_point := CityPhoto.flat(_player.global_position)
	var points := PackedVector2Array()
	var picture_points := PackedVector2Array()
	for index in CIRCLE_POINTS:
		var direction := Vector2.from_angle(TAU * index / CIRCLE_POINTS)
		points.append(middle + direction * radius)
		var city_point := player_point + direction.rotated(heading) * VIEW_RADIUS_METERS
		picture_points.append(_photo.to_picture(city_point) / Vector2(_photo.size))
	draw_colored_polygon(points, Color.WHITE, picture_points, _photo.get_texture())


func _draw_north(at: Vector2) -> void:
	var font := get_theme_default_font()
	var letter := tr("N", "north")
	var letter_size := font.get_string_size(
		letter, HORIZONTAL_ALIGNMENT_LEFT, -1.0, NORTH_FONT_SIZE
	)
	draw_circle(at, letter_size.y / 2.0, RIM_COLOR, true, -1.0, true)
	var baseline := at + Vector2(-letter_size.x / 2.0, font.get_ascent(NORTH_FONT_SIZE) / 2.5)
	draw_string(font, baseline, letter, HORIZONTAL_ALIGNMENT_LEFT, -1.0, NORTH_FONT_SIZE)


## Clockwise from north, in radians.
func _camera_heading() -> float:
	return _heading_of(get_viewport().get_camera_3d())


func _player_heading() -> float:
	return _heading_of(_player)


func _heading_of(node: Node3D) -> float:
	return Vector2.UP.angle_to(CityPhoto.flat(-node.global_basis.z))
