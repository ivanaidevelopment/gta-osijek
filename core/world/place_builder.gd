class_name PlaceBuilder
extends RefCounted
## Builds a place out of simple coloured shapes, solid by default.
## See "A place" in CONTRIBUTING.md for the file format.

const ROUND_SEGMENTS := 16
const BALL_RINGS := 8
const SIGN_FONT_SIZE := 96


static func build(place: PlaceData) -> Node3D:
	var body := StaticBody3D.new()
	body.name = place.id.validate_node_name()
	body.rotation_degrees.y = place.turn_degrees
	for part in place.parts:
		if part.shape == PlacePartData.Shape.SIGN:
			body.add_child(_build_sign(part))
			continue
		var mesh := _build_mesh(part)
		body.add_child(_build_look(part, mesh))
		if part.is_solid:
			body.add_child(_build_collision(part, mesh))
	return body


static func _build_look(part: PlacePartData, mesh: Mesh) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = part.color
	var look := MeshInstance3D.new()
	look.mesh = mesh
	look.material_override = material
	look.transform = part.center_transform()
	return look


static func _build_collision(part: PlacePartData, mesh: Mesh) -> CollisionShape3D:
	var collision := CollisionShape3D.new()
	collision.shape = mesh.create_convex_shape()
	collision.transform = part.center_transform()
	return collision


static func _build_sign(part: PlacePartData) -> Label3D:
	var label := Label3D.new()
	label.text = part.sign_text
	label.modulate = part.color
	label.font_size = SIGN_FONT_SIZE
	label.pixel_size = part.size.y / SIGN_FONT_SIZE
	label.transform = part.center_transform()
	return label


static func _build_mesh(part: PlacePartData) -> Mesh:
	match part.shape:
		PlacePartData.Shape.ROOF:
			return _build_roof(part.size)
		PlacePartData.Shape.CYLINDER:
			return _build_round(part.size, part.size.x / 2.0)
		PlacePartData.Shape.CONE:
			return _build_round(part.size, 0.0)
		PlacePartData.Shape.BALL:
			return _build_ball(part.size)
		_:
			return _build_box(part.size)


static func _build_box(size: Vector3) -> BoxMesh:
	var box := BoxMesh.new()
	box.size = size
	return box


static func _build_roof(size: Vector3) -> PrismMesh:
	var roof := PrismMesh.new()
	roof.size = size
	return roof


static func _build_ball(size: Vector3) -> SphereMesh:
	var ball := SphereMesh.new()
	ball.radius = size.x / 2.0
	ball.height = size.y
	ball.radial_segments = ROUND_SEGMENTS
	ball.rings = BALL_RINGS
	return ball


static func _build_round(size: Vector3, top_radius: float) -> CylinderMesh:
	var cylinder := CylinderMesh.new()
	cylinder.bottom_radius = size.x / 2.0
	cylinder.top_radius = top_radius
	cylinder.height = size.y
	cylinder.radial_segments = ROUND_SEGMENTS
	return cylinder
