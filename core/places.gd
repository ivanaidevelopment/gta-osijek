class_name PlaceBuilder
extends RefCounted
## Builds a place from its place.json: simple coloured shapes, solid by default.
## See "A place" in CONTRIBUTING.md for the file format.

static func build(place: Dictionary) -> Node3D:
	var root := StaticBody3D.new()
	root.name = str(place["id"]).replace(".", "_")
	root.rotation_degrees.y = place.get("turn", 0.0)
	for part in place["parts"]:
		if part["shape"] == "sign":
			root.add_child(_sign(part))
			continue
		var mesh := _mesh(part["shape"], part["size"])
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(part["color"])
		var at: Array = part["at"]
		var where := Transform3D(Basis(Vector3.UP, deg_to_rad(part.get("turn", 0.0))),
			Vector3(at[0], at[1] + part["size"][1] / 2.0, at[2]))
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.material_override = material
		node.transform = where
		root.add_child(node)
		if part.get("solid", true):
			var shape := CollisionShape3D.new()
			shape.shape = mesh.create_convex_shape()
			shape.transform = where
			root.add_child(shape)
	return root


static func _mesh(shape: String, size: Array) -> PrimitiveMesh:
	var whole := Vector3(size[0], size[1], size[2])
	match shape:
		"box":
			var box := BoxMesh.new()
			box.size = whole
			return box
		"roof":
			var roof := PrismMesh.new()
			roof.size = whole
			return roof
		"ball":
			var ball := SphereMesh.new()
			ball.radius = whole.x / 2
			ball.height = whole.y
			ball.radial_segments = 16
			ball.rings = 8
			return ball
	var round_mesh := CylinderMesh.new()
	round_mesh.bottom_radius = whole.x / 2
	round_mesh.top_radius = 0.0 if shape == "cone" else whole.x / 2
	round_mesh.height = whole.y
	round_mesh.radial_segments = 16
	return round_mesh


static func _sign(part: Dictionary) -> Label3D:
	var label := Label3D.new()
	label.text = part["text"]
	label.modulate = Color(part["color"])
	label.font_size = 96
	label.pixel_size = part["size"][1] / 96.0
	label.position = Vector3(part["at"][0], part["at"][1] + part["size"][1] / 2.0, part["at"][2])
	label.rotation_degrees.y = part.get("turn", 0.0)
	return label
