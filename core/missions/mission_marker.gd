class_name MissionMarker
extends MeshInstance3D
## The beam of light over the place the player has to reach.

const HEIGHT_OF_MIDDLE := 10.0


func show_objective(objective: MissionObjective) -> void:
	visible = objective.has_position()
	position = objective.position + Vector3.UP * HEIGHT_OF_MIDDLE
