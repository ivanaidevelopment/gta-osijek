class_name ContentPoint
extends RefCounted
## Turns the [x, z] and [x, y, z] lists of content files into vectors.


static func flat(data: Array) -> Vector2:
	var x: float = data[0]
	var z: float = data[1]
	return Vector2(x, z)


static func solid(data: Array) -> Vector3:
	var x: float = data[0]
	var y: float = data[1]
	var z: float = data[2]
	return Vector3(x, y, z)
