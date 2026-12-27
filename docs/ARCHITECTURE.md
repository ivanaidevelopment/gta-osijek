# How the code is built

This page says where code goes and why. `tools/check_structure.py` checks most of it on every change, so the code stays this way without anyone remembering to look.

It follows the official [Godot best practices](https://docs.godotengine.org/en/4.8/tutorials/best_practices/index.html), the [GDScript style guide](https://docs.godotengine.org/en/4.8/tutorials/scripting/gdscript/gdscript_styleguide.html) and the usual split of larger games into content, systems and screen.

## Content and code are separate

| | Folders | Who changes it |
| --- | --- | --- |
| Content | `city/`, `missions/`, `places/`, `characters/` | Everyone |
| The game | `core/` | Ivan, or with an agreed issue |
| Checks and helpers | `tests/`, `tools/` | Ivan, or with an agreed issue |
| Web pages around the game | `web/` | Ivan, or with an agreed issue |

Content never holds scripts. The game never names one mission, place, character or kvart. That is why a hundred people can add content without touching each other's work or breaking the game.

## The parts of `core/`

| Part | Its one job | May use |
| --- | --- | --- |
| `content/` | Reads content files into typed classes | nothing |
| `platform/` | Talks to the browser and the device | nothing |
| `player/` | Moves the player, shows the body and holds the camera and touch controls | nothing |
| `progress/` | Remembers what the player earned and finished | nothing |
| `world/` | Builds the city from content | `content` |
| `missions/` | Plays missions | `content`, `progress` |
| `ui/` | Shows things on the screen, never changes the game | `content`, `missions` |
| `main/` | Creates the parts and connects them | all |

A scene, its script and everything only it needs are in the same folder.

The player is four small parts: `player.gd` moves the body, `player_look.gd` plays the movements of the model, `follow_camera.gd` is the camera and `touch_controls.tscn` presses the same actions as the keys. The model itself is content: `main.gd` passes in the one from `characters/`.

## How the parts talk

`core/main/main.gd` is the only place that knows all parts. It does two things:

- **Down: it passes in what a part needs.** `mission_runner.start(library, progress, player)`
- **Up: a part emits a signal, and main connects it.** `mission_runner.mission_failed.connect(_hud.show_mission_failed)`

So the mission runner does not know that a screen exists. A new screen, a sound or a saved game can listen to the same signals, and the mission runner stays as it is.

## Rules

1. One script has one job. If you need "and" to describe it, split it.
2. Everything has a type. Every GDScript warning is an error.
3. No autoloads, no `get_parent()`, no paths to nodes outside the scene. Pass things in or emit signals.
4. JSON is read only in `core/content/`. The rest of the game sees classes such as `MissionData`, never dictionaries.
5. Numbers with a meaning are named constants or `@export` variables.
6. Text on the screen goes through `tr()` with English in the code and Croatian in `core/ui/hr.po`.
7. Keys are actions in the project settings, never key codes in scripts.
8. A rule of the game has a unit test in `tests/unit/`.
9. Nothing is built for a possible future. Add it when the first real use arrives.

## Decisions

| Decision | Why |
| --- | --- |
| Content is JSON, not Godot resources | A `.tres` file can carry a script, and strangers send content. JSON holds only data, any AI can write it, and it is checked without Godot. The typed classes give the code what resources would have given it. |
| No autoloads | Godot advises them only for systems that stand alone. With one main scene, `main.gd` can pass everything in, and tests can create a part by itself. |
| Our own small test runner | On 2026-12-27 neither GUT nor GdUnit4 had a finished release for Godot 4.8. When one does, `tests/unit/` can move to it. |
| Folder names of content have dashes | They are the `id`, which appears in links and saved games. Scripts and scenes use `snake_case`. |
| The buildings of a kvart are one `.glb` model | Everything uses one small palette picture, so a phone draws it in few steps. A mesh whose name ends in `-colonly` becomes the solid shape. |
| The legs of the player are a ray, not part of the capsule | It is Godot's own way to walk over kerbs and steps. |
| Step types share one class | All three mean "reach a spot". When the first step needs different behaviour, give each type its own class in `core/missions/steps/`, chosen by `MissionStepData.Type`. |

## Staying upgradable

- **Content files:** new fields are optional and have a default in the typed class, so old files keep working. A field that has been used is never renamed or given a new meaning.
- **Ids** never change.
- **Godot and the style tools** have one version each, in `tools/godot_version.txt` and `tools/requirements.txt`. The guide is `.claude/skills/upgrade-godot/SKILL.md`.
- **Changing this page** is a decision for Ivan. Change the page, `tools/check_structure.py` and its tests in the same pull request.
