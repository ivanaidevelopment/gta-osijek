extends SceneTree
## Shows an AI (or anyone without the editor) what is in a kvart.
## Use it through tools/game.sh map and tools/game.sh picture.

const CELL := 4.0

var game: Node3D


func _initialize() -> void:
	var wanted := OS.get_cmdline_user_args()
	game = load("res://core/main.tscn").instantiate()
	root.add_child(game)
	for i in 4:
		await physics_frame
		await process_frame
	var kvart := wanted[1] if wanted.size() > 1 else ""
	if not game.kvarts.has(kvart):
		printerr("Unknown kvart. Choose one of: ", ", ".join(game.kvarts.keys()))
		quit(1)
		return
	var x := float(wanted[2]) if wanted.size() > 2 else 0.0
	var z := float(wanted[3]) if wanted.size() > 3 else 0.0
	if wanted[0] == "picture":
		await _pictures(game.place(kvart, [x, z]))
	else:
		_map(kvart, x, z)
	quit()


func _map(kvart: String, x: float, z: float) -> void:
	var half := 15
	var marks := {}
	var notes: Array[String] = []
	for item in game.characters.values():
		if item["role"] != "player" and item["kvart"] == kvart:
			_mark(marks, notes, "C", item["position"], "character " + item["id"], x, z)
	for item in game.missions.values():
		for step in item["steps"]:
			if item["kvart"] == kvart and step.has("target"):
				_mark(marks, notes, "T", step["target"], "target in mission " + item["id"], x, z)
	for item in game.places.values():
		if item["kvart"] == kvart:
			notes.append("place %s, middle at [%s, %s]" % [item["id"], item["position"][0], item["position"][1]])
	print("MAP of %s around [%s, %s]. North is up. One letter is %d x %d m." % [kvart, x, z, CELL, CELL])
	print("# solid, . free, C character, T mission target, + the middle of this map")
	var line := "        "
	for column in range(-half, half + 1, 5):
		line += str(int(x + column * CELL)).rpad(5)
	print(line, " x")
	for row in range(-half, half + 1):
		line = str(int(z + row * CELL)).lpad(6) + "  "
		for column in range(-half, half + 1):
			var cell := Vector2i(column, row)
			if marks.has(cell):
				line += marks[cell]
			elif _solid(game.place(kvart, [x + column * CELL, z + row * CELL])):
				line += "#"
			else:
				line += "+" if cell == Vector2i.ZERO else "."
		print(line)
	for note in notes:
		print("- ", note)


func _mark(marks: Dictionary, notes: Array[String], letter: String, at: Array, note: String, x: float, z: float) -> void:
	marks[Vector2i(roundi((at[0] - x) / CELL), roundi((at[1] - z) / CELL))] = letter
	notes.append("%s at [%s, %s]" % [note, at[0], at[1]])


func _solid(at: Vector3) -> bool:
	var box := BoxShape3D.new()
	box.size = Vector3(CELL, 1.0, CELL)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.transform.origin = at + Vector3.UP * 1.2
	query.exclude = [game.get_node("Player").get_rid()]
	return not game.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func _pictures(at: Vector3) -> void:
	game.get_node("Player").position = at + Vector3(0, 1.0, 8)
	await _save("player")
	var above := Camera3D.new()
	above.far = 500
	game.add_child(above)
	above.look_at_from_position(at + Vector3(25, 35, 40), at)
	above.current = true
	await _save("above")


func _save(name: String) -> void:
	for i in 5:
		await process_frame
	DirAccess.make_dir_recursive_absolute("res://build")
	var path := "res://build/look-%s.png" % name
	root.get_texture().get_image().save_png(path)
	print("PICTURE ", ProjectSettings.globalize_path(path))
