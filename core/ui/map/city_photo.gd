class_name CityPhoto
extends SubViewport
## A picture of the real city from straight above, with north up. Because it
## shows what is really there, a new place is on every map by itself.
##
## It draws the city only when asked, so it costs nothing in between. Things
## that don't belong on a map are on the render layer "Not on maps".

const CAMERA_HEIGHT := 300.0

## The point of the city in the middle of the picture.
var middle := Vector2.INF
## How much of the city fits between the top and the bottom of the picture.
var meters_high := 0.0

@onready var _camera: Camera3D = $Camera


static func flat(city_position: Vector3) -> Vector2:
	return Vector2(city_position.x, city_position.z)


func take(new_middle: Vector2, new_meters_high: float) -> void:
	middle = new_middle
	meters_high = new_meters_high
	_camera.position = Vector3(middle.x, CAMERA_HEIGHT, middle.y)
	_camera.size = meters_high
	render_target_update_mode = SubViewport.UPDATE_ONCE


func pixels_per_meter() -> float:
	return size.y / meters_high


## Where a point of the city is in the picture, in pixels.
func to_picture(city_point: Vector2) -> Vector2:
	return (city_point - middle) * pixels_per_meter() + size / 2.0
