extends SceneTree
## Shows an AI (or anyone without the editor) what is in a kvart.
## Use it through tools/game.sh map and tools/game.sh picture.

const MAIN_SCENE := preload("res://core/main/main.tscn")
const FRAMES_TO_SETTLE := 5
const CELL_METERS := 4.0
const CELLS_EACH_WAY := 15
const LABEL_EVERY_CELLS := 5
const CHEST_HEIGHT := 1.2
const PLAYER_VIEW_OFFSET := Vector3(0, 0, 8)
const ABOVE_VIEW_OFFSET := Vector3(25, 35, 40)

var _game: Main
var _marks: Dictionary[Vector2i, String] = {}
var _notes: Array[String] = []


func _initialize() -> void:
	var wanted := OS.get_cmdline_user_args()
	_game = MAIN_SCENE.instantiate()
	root.add_child(_game)
	await _settle()
	_game.play()
	var kvart_id := wanted[1] if wanted.size() > 1 else ""
	if not _game.library.kvarts.has(kvart_id):
		printerr("Unknown kvart. Choose one of: ", ", ".join(_game.library.kvarts.keys()))
		quit(1)
		return
	var middle := Vector2.ZERO
	if wanted.size() > 3:
		middle = Vector2(wanted[2].to_float(), wanted[3].to_float())
	if wanted[0] == "picture":
		await _save_pictures(_game.library.to_city(kvart_id, middle))
	else:
		_collect_marks(kvart_id, middle)
		_print_map(kvart_id, middle)
	quit()


func _settle() -> void:
	for i in FRAMES_TO_SETTLE:
		await physics_frame
		await process_frame


func _collect_marks(kvart_id: String, middle: Vector2) -> void:
	for character: CharacterData in _game.library.characters.values():
		if character.kvart_id == kvart_id and not character.is_player():
			_mark("C", character.position, "character " + character.id, middle)
	for mission: MissionData in _game.library.missions.values():
		for step in mission.steps:
			if mission.kvart_id == kvart_id and step.type != MissionStepData.Type.TALK_TO:
				_mark("T", step.target, "target in mission " + mission.id, middle)
	for place: PlaceData in _game.library.places.values():
		if place.kvart_id == kvart_id:
			_notes.append("place %s, middle at %s" % [place.id, _point_text(place.position)])


func _mark(letter: String, spot: Vector2, note: String, middle: Vector2) -> void:
	_marks[Vector2i(((spot - middle) / CELL_METERS).round())] = letter
	_notes.append("%s at %s" % [note, _point_text(spot)])


func _point_text(point: Vector2) -> String:
	return "[%s, %s]" % [point.x, point.y]


func _print_map(kvart_id: String, middle: Vector2) -> void:
	print(
		(
			"MAP of %s around %s. North is up. One letter is %d x %d m."
			% [kvart_id, _point_text(middle), CELL_METERS, CELL_METERS]
		)
	)
	print("# solid, . free, C character, T mission target, + the middle of this map")
	print(_header_line(middle))
	for row in range(-CELLS_EACH_WAY, CELLS_EACH_WAY + 1):
		var line := str(int(middle.y + row * CELL_METERS)).lpad(6) + "  "
		for column in range(-CELLS_EACH_WAY, CELLS_EACH_WAY + 1):
			line += _cell_letter(kvart_id, middle, Vector2i(column, row))
		print(line)
	for note in _notes:
		print("- ", note)


func _header_line(middle: Vector2) -> String:
	var line := " ".repeat(8)
	for column in range(-CELLS_EACH_WAY, CELLS_EACH_WAY + 1, LABEL_EVERY_CELLS):
		line += str(int(middle.x + column * CELL_METERS)).rpad(LABEL_EVERY_CELLS)
	return line + " x"


func _cell_letter(kvart_id: String, middle: Vector2, cell: Vector2i) -> String:
	if _marks.has(cell):
		return _marks[cell]
	var spot := middle + Vector2(cell) * CELL_METERS
	if _is_solid(_game.library.to_city(kvart_id, spot)):
		return "#"
	return "+" if cell == Vector2i.ZERO else "."


func _is_solid(spot: Vector3) -> bool:
	var box := BoxShape3D.new()
	box.size = Vector3(CELL_METERS, 1.0, CELL_METERS)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.transform.origin = spot + Vector3.UP * CHEST_HEIGHT
	query.exclude = [_game.player.get_rid()]
	var space := _game.world.get_world_3d().direct_space_state
	return not space.intersect_shape(query, 1).is_empty()


func _save_pictures(spot: Vector3) -> void:
	_game.player.stand_at(spot + PLAYER_VIEW_OFFSET)
	await _save_picture("player")
	var above := Camera3D.new()
	above.far = 500.0
	_game.world.add_child(above)
	above.look_at_from_position(spot + ABOVE_VIEW_OFFSET, spot)
	above.make_current()
	await _save_picture("above")


func _save_picture(view_name: String) -> void:
	await _settle()
	DirAccess.make_dir_recursive_absolute("res://build")
	var path := "res://build/look-%s.png" % view_name
	root.get_texture().get_image().save_png(path)
	print("PICTURE ", ProjectSettings.globalize_path(path))
