extends Node3D
## Starts the game: loads content folders, places every kvart and character,
## then hands the missions to the mission runner.

var kvarts := {}
var missions := {}
var characters := {}
var places := {}
var language := "hr" if OS.get_locale_language() in ["hr", "bs", "sr"] else "en"


func _ready() -> void:
	kvarts = Content.load_all("city")
	missions = Content.load_all("missions")
	characters = Content.load_all("characters")
	places = Content.load_all("places")
	for kvart in kvarts.values():
		if kvart["scene"] != "":
			_place(kvart["folder"].path_join(kvart["scene"]), kvart["id"], place(kvart["id"], [0, 0]))
	for spot in places.values():
		var node := PlaceBuilder.build(spot)
		node.position = place(spot["kvart"], spot["position"])
		add_child(node)
	for character in characters.values():
		if character["role"] != "player":
			_add_character(character)
	$Missions.start(self)
	_go_to_linked_mission()
	print("CONTENT_OK kvarts=%d places=%d missions=%d characters=%d" % [
		kvarts.size(), places.size(), missions.size(), characters.size()])


## Turns a point inside a kvart into a point in the whole city.
func place(kvart_id: String, point: Array) -> Vector3:
	var origin: Array = kvarts[kvart_id]["origin"]
	return Vector3(origin[0] + point[0], 0, origin[1] + point[1])


func words(text: Dictionary) -> String:
	return text[language]


func _place(path: String, id: String, at: Vector3) -> Node3D:
	var node := (load(path) as PackedScene).instantiate() as Node3D
	node.name = id
	node.position = at
	add_child(node)
	return node


func _add_character(character: Dictionary) -> void:
	var at := place(character["kvart"], character["position"])
	var height := 2.3
	if character.get("scene", "") != "":
		_place(character["folder"].path_join(character["scene"]), character["id"], at)
	else:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(character.get("color", "#d9a441"))
		var body := MeshInstance3D.new()
		body.name = character["id"]
		body.mesh = CapsuleMesh.new()
		body.material_override = material
		body.position = at + Vector3.UP
		add_child(body)
	var label := Label3D.new()
	label.text = character["name"]
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 64
	label.outline_size = 16
	label.position = at + Vector3.UP * height
	add_child(label)


## A play link that ends in ?mission=<id> starts next to that mission, and
## ?kvart=<id> starts in that kvart. Review links use this.
func _go_to_linked_mission() -> void:
	if not OS.has_feature("web"):
		return
	var mission_id := str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('mission') || ''"))
	var kvart_id := str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('kvart') || ''"))
	if missions.has(mission_id):
		var giver: Dictionary = characters[missions[mission_id]["giver"]]
		$Missions.only = mission_id
		$Player.position = place(giver["kvart"], giver["position"]) + Vector3(0, 1.2, 6)
	elif kvarts.has(kvart_id):
		$Player.position = place(kvart_id, [0, 0]) + Vector3.UP * 1.2
