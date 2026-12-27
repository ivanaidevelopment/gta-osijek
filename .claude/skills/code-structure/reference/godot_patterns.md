# Godot patterns used here

Each one shows the hack first and then the way this project does it.

## One part needs another

```gdscript
# No: breaks as soon as the scene tree changes
var _player := get_parent().get_node("Player")
```

```gdscript
# Yes: main.gd passes it in
func start(library: ContentLibrary, progress: PlayerProgress, player: Node3D) -> void:
	_player = player
```

Ask for the least you need. `Node3D` is enough when you only read a position, and a test can then use an empty node.

## Something happened

```gdscript
# No: the mission runner now depends on the screen
_hud.show_mission_failed(mission)
```

```gdscript
# Yes: it tells, and main.gd decides who listens
signal mission_failed(mission: MissionData)

mission_failed.emit(mission)
```

Signals are in the past tense. Use them for news. To start something, call a method.

## Reading content

```gdscript
# No: a typing mistake shows up only while playing
var limit = mission["steps"][0].get("time_limit", 0)
```

```gdscript
# Yes: read once in core/content/, with a type and a default
step.time_limit = data.get("time_limit", 0.0)
```

A new field in a content file needs, in the same change: the typed class with a default, `tools/check_content.py` with a test, the table in `CONTRIBUTING.md`, and the guide in `.claude/skills/` that should mention it.

## A new kind of something

```gdscript
# No: the same "if" grows in every file
if step.type == "drive_to":
```

Use an enum in the typed class and one `match` where the kinds differ. When kinds need different behaviour over time, give each kind its own class with the same methods, and choose the class in one place.

## Scenes

- A scene works when you run it alone. It uses only its own children.
- The script is on the root and is named after the scene: `hud.tscn`, `hud.gd`, `class_name Hud`.
- Get children with `@onready var _title: Label = $Title`.
- Split a scene when a branch has its own job, as `Subtitles` has in the screen.
- Prefer putting small nodes together over long chains of inheritance.
- Keep the `uid` in scene files and commit each `.gd.uid` file. Godot finds moved files by it.

## Waiting

Use a `Timer` node, `await` on a signal, or `delta`. Never count frames in the game.

## Text on the screen

```gdscript
_task.text = tr("Next mission: {title} ({meters} m)").format({"title": title, "meters": meters})
```

Then add the same English line and its Croatian to `core/ui/hr.po`. Named placeholders let a translation change the order.

## Order inside a script

`class_name`, `extends`, `##` comment, signals, enums, constants, `@export`, public variables, private variables, `@onready`, static functions, Godot's own functions, public functions, private functions. `gdlint` checks it.

## Phones

- Create things once, not every frame. Don't load files in `_process`.
- Turn off work that isn't needed with `set_process(false)`.
- Reuse meshes and materials when many things look the same.
- Measure before making code more complicated for speed.

## Settings

Change `project.godot` through the editor or `ProjectSettings.save()`, and check that the difference holds only what you meant.
