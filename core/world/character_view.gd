class_name CharacterView
extends Node3D
## Shows a character in the city: its own model, or a simple coloured shape,
## with the name above it.

@onready var _simple_body: MeshInstance3D = $SimpleBody
@onready var _name_label: Label3D = $NameLabel


## Call this after adding the view to the scene tree.
func show_character(character: CharacterData) -> void:
	name = character.id.validate_node_name()
	_name_label.text = character.display_name
	_simple_body.visible = character.scene_path == ""
	if character.scene_path == "":
		var material := StandardMaterial3D.new()
		material.albedo_color = character.color
		_simple_body.material_override = material
		return
	var model: PackedScene = load(character.scene_path)
	add_child(model.instantiate())
