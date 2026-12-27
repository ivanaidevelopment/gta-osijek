class_name World
extends Node3D
## The city: ground, light and everything contributors have built in it.

const CHARACTER_VIEW := preload("res://core/world/character_view.tscn")


func build(library: ContentLibrary) -> void:
	for kvart: KvartData in library.kvarts.values():
		if kvart.scene_path != "":
			_add_kvart(kvart, library.to_city(kvart.id, Vector2.ZERO))
	for place: PlaceData in library.places.values():
		var place_node := PlaceBuilder.build(place)
		place_node.position = library.to_city(place.kvart_id, place.position)
		add_child(place_node)
	for character: CharacterData in library.characters.values():
		if not character.is_player():
			_add_character(character, library.character_position(character.id))


func _add_kvart(kvart: KvartData, city_position: Vector3) -> void:
	var scene: PackedScene = load(kvart.scene_path)
	var kvart_node: Node3D = scene.instantiate()
	kvart_node.name = kvart.id.validate_node_name()
	kvart_node.position = city_position
	add_child(kvart_node)


func _add_character(character: CharacterData, city_position: Vector3) -> void:
	var view: CharacterView = CHARACTER_VIEW.instantiate()
	view.position = city_position
	add_child(view)
	view.show_character(character)
