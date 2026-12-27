class_name PlaceData
extends RefCounted
## One places/<kvart>/<place>/place.json file.

var id := ""
var kvart_id := ""
var position := Vector2.ZERO
var turn_degrees := 0.0
var parts: Array[PlacePartData] = []


static func from_dictionary(data: Dictionary) -> PlaceData:
	var place := PlaceData.new()
	place.id = data["id"]
	place.kvart_id = data["kvart"]
	var point: Array = data["position"]
	place.position = ContentPoint.flat(point)
	place.turn_degrees = data.get("turn", 0.0)
	for part: Dictionary in data["parts"]:
		place.parts.append(PlacePartData.from_dictionary(part))
	return place
