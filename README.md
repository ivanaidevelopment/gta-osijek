# Osijek (working title)

A free, open source open-world game set in Osijek, built kvart by kvart.
It is an original game: it is not connected to Rockstar Games or Take-Two.

[![Napravi nešto s AI-jem / Make something with AI](web/ai-button.svg)](https://ivanaidevelopment.github.io/gta-osijek/ai.html)

**[Play the game](https://ivanaidevelopment.github.io/gta-osijek/)** · **[See what is waiting for approval](https://ivanaidevelopment.github.io/gta-osijek/requests.html)**

**Pick a part:**

| Part | Folder | You need |
| --- | --- | --- |
| Missions | `missions/<kvart>/<mission>/` | A text editor |
| Characters | `characters/<character>/` | A text editor, or Blender for models |
| Places | `places/<kvart>/<place>/` | A text editor |
| Kvart maps | `city/<kvart>/` | Godot, agreed with Ivan |
| Core game | `core/` | GDScript, see [how the code is built](docs/ARCHITECTURE.md) |

Jug 2 is being built first. Every kvart whose `kvart.json` says `"status": "open"` is looking for a maintainer.

## Run it

1. Install [Godot 4.8](https://godotengine.org/download) (the standard version, not .NET).
2. Open `project.godot` and press Play.

Then read [CONTRIBUTING.md](CONTRIBUTING.md). Working with Claude or another AI? Its instructions are in [AGENTS.md](AGENTS.md).

## Licence

Code is under [MIT](LICENSE). Models, textures, sound and writing are under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Map data from OpenStreetMap
stays under the [ODbL](https://opendatacommons.org/licenses/odbl/). See [CREDITS.md](CREDITS.md).
