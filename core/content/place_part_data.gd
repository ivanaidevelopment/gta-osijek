class_name PlacePartData
extends RefCounted
## One simple shape of a place.

enum Shape {
	BOX,
	ROOF,
	CYLINDER,
	CONE,
	BALL,
	SIGN,
}

var shape := Shape.BOX
var size := Vector3.ONE
## The middle of the part on the ground plan and the height of its bottom.
var bottom_center := Vector3.ZERO
var color := Color.WHITE
var turn_degrees := 0.0
var is_solid := true
var sign_text := ""


static func from_dictionary(data: Dictionary) -> PlacePartData:
	var part := PlacePartData.new()
	var shape_name: String = data["shape"]
	part.shape = Shape[shape_name.to_upper()]
	var size_list: Array = data["size"]
	part.size = ContentPoint.solid(size_list)
	var at_list: Array = data["at"]
	part.bottom_center = ContentPoint.solid(at_list)
	var html_color: String = data["color"]
	part.color = Color.html(html_color)
	part.turn_degrees = data.get("turn", 0.0)
	part.is_solid = data.get("solid", true)
	part.sign_text = data.get("text", "")
	return part


## Where the middle of the shape goes inside its place.
func center_transform() -> Transform3D:
	var center := bottom_center + Vector3.UP * size.y / 2.0
	return Transform3D(Basis(Vector3.UP, deg_to_rad(turn_degrees)), center)
