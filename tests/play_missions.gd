extends SceneTree
## Plays every mission from start to finish without a screen.
## Run: godot --headless --script tests/play_missions.gd

const FRAMES := 4

var problems: Array[String] = []


func _initialize() -> void:
	var game: Node3D = load("res://core/main.tscn").instantiate()
	root.add_child(game)
	await _frames()
	var runner = game.get_node("Missions")
	var player: Node3D = game.get_node("Player")
	for id in game.missions:
		var mission: Dictionary = game.missions[id]
		var giver: Dictionary = game.characters[mission["giver"]]
		var at: Vector3 = game.place(giver["kvart"], giver["position"])
		runner.only = id
		_check_spot(game, at, id + ": the mission giver")
		player.position = at + Vector3(1, 1.2, 0)
		await _frames()
		if runner.active.get("id", "") != id:
			problems.append(id + ": did not start next to its giver")
			continue
		for number in mission["steps"].size():
			var now: Dictionary = mission["steps"][number]
			var goal: Vector3 = runner.target()
			var name := "%s: step %d" % [id, number + 1]
			_check_spot(game, goal, name)
			var seconds: float = Vector2(goal.x - at.x, goal.z - at.z).length() / player.SPEED
			if now.has("time_limit") and now["time_limit"] < seconds * 1.2:
				problems.append("%s: %d s is too short, walking takes %d s" % [name, now["time_limit"], ceili(seconds)])
			player.position = goal + Vector3(0, 1.2, 0)
			at = goal
			await _frames()
		if not runner.done.has(id):
			problems.append(id + ": did not finish")
			runner.active = {}
		else:
			print("Played ", id)
	for id in game.characters:
		if game.characters[id]["role"] != "player":
			var stands: Dictionary = game.characters[id]
			_check_spot(game, game.place(stands["kvart"], stands["position"]), "character " + id)
	for problem in problems:
		printerr("MISSION PROBLEM ", problem)
	if problems.is_empty():
		print("MISSIONS_OK ", game.missions.size())
	quit(0 if problems.is_empty() else 1)


func _frames() -> void:
	for i in FRAMES:
		await physics_frame
		await process_frame


func _check_spot(game: Node3D, spot: Vector3, name: String) -> void:
	var query := PhysicsPointQueryParameters3D.new()
	query.position = spot + Vector3.UP * 1.5
	query.exclude = [game.get_node("Player").get_rid()]
	if not game.get_world_3d().direct_space_state.intersect_point(query).is_empty():
		problems.append(name + " is inside a wall or building")
