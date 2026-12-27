extends Node3D
## Starts the game: loads content folders, then places every playable kvart.

var kvarts := {}
var missions := {}
var characters := {}


func _ready() -> void:
	kvarts = Content.load_all("city")
	missions = Content.load_all("missions")
	characters = Content.load_all("characters")
	for kvart in kvarts.values():
		if kvart["scene"] == "":
			continue
		var scene: PackedScene = load(kvart["folder"].path_join(kvart["scene"]))
		var node := scene.instantiate() as Node3D
		node.name = kvart["id"]
		node.position = Vector3(kvart["origin"][0], 0, kvart["origin"][1])
		add_child(node)
	$Hud/Label.text = "%d kvarts, %d missions, %d characters loaded\nWASD or drag to move" % [
		kvarts.size(), missions.size(), characters.size()]
	print("CONTENT_OK kvarts=%d missions=%d characters=%d" % [
		kvarts.size(), missions.size(), characters.size()])
