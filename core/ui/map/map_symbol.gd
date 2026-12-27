class_name MapSymbol
extends Control
## One symbol of the maps. The minimap and the map draw them on themselves,
## and the legend shows each one as a node.

enum Kind {
	PLAYER,
	MISSION,
	TARGET,
}

const RADIUS := 13.0
const OUTLINE := 4.0
const INK := Color("0b0716")
const PLAYER_COLOR := Color("f3e3c3")
const MISSION_COLOR := Color("ffc062")
const TARGET_COLOR := Color("5fc2c9")
const ARROW: PackedVector2Array = [
	Vector2(0, -1.2), Vector2(0.9, 1), Vector2(0, 0.55), Vector2(-0.9, 1)
]
const DIAMOND: PackedVector2Array = [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]

@export var kind := Kind.PLAYER


func _draw() -> void:
	draw_on(self, kind, size / 2.0)


static func of_objective(objective: MissionObjective) -> Kind:
	return Kind.TARGET if objective.kind == MissionObjective.Kind.DO_STEP else Kind.MISSION


## The angle turns the symbol clockwise. Only the player's arrow needs it.
static func draw_on(canvas: CanvasItem, symbol: Kind, at: Vector2, angle: float = 0.0) -> void:
	match symbol:
		Kind.PLAYER:
			_draw_shape(canvas, ARROW, PLAYER_COLOR, Transform2D(angle, at))
		Kind.TARGET:
			_draw_shape(canvas, DIAMOND, TARGET_COLOR, Transform2D(angle, at))
		Kind.MISSION:
			canvas.draw_circle(at, RADIUS + OUTLINE, INK)
			canvas.draw_circle(at, RADIUS, MISSION_COLOR)
			canvas.draw_circle(at, RADIUS / 3.0, INK)


static func _draw_shape(
	canvas: CanvasItem, shape: PackedVector2Array, color: Color, place: Transform2D
) -> void:
	var points := place * (Transform2D.IDENTITY.scaled(Vector2.ONE * RADIUS) * shape)
	var closed := points.duplicate()
	closed.append(points[0])
	canvas.draw_polyline(closed, INK, OUTLINE * 2.0, true)
	canvas.draw_colored_polygon(points, color)
