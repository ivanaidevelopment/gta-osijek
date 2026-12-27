# How to add something

You can write in Croatian or English.

1. **Say what you want to make.** Open an issue with "I want to make something" and wait for a yes, so two people do not build the same thing.
2. **Copy an example.** `missions/jug2/first-coffee/` for a mission, `characters/barista/` for a character, `places/jug2/bus-stop/` for a place.
3. **Check it.** Run `tools/game.sh test` on Linux, or `python3 tools/check_content.py` elsewhere. It says what is wrong and in which file.
4. **Open a pull request.** Within a few minutes a review card appears with a link where anyone can play your version in the browser.
5. **Ivan plays it and approves**, or asks for a change.

The easy way is to let an AI do steps 2 to 4: [make something with AI](https://ivanaidevelopment.github.io/gta-osijek/ai.html).

## Rules

- **One thing per pull request.** One mission, one character, one place or one core feature.
- **Stay in your folder.** Open an issue before you change `core/`, because it affects every kvart.
- **Never rename an `id` after it is merged.** Saved games depend on it.
- **Only your own work, or work with a free licence** listed in `CREDITS.md`. Nothing from GTA or any other commercial game, and nothing traced from Google Maps or Street View.
- **No real people.** Characters are invented. Use invented names for shops and companies too.
- **No hate.** Crime is part of the story. Content that attacks people for nationality, religion, sex or orientation is not, and neither is content that mocks war victims.
- **Keep it light.** The game has to run in a phone browser. No file over 25 MB.

By opening a pull request you agree that your code is under MIT and your art, sound and writing under CC BY 4.0.

## Using Claude or another AI

AI tools are welcome. The project's instructions for them are in `AGENTS.md`, and `CLAUDE.md` points there. If your tool does not read either file by itself, tell it to read `AGENTS.md` first.

- **You answer for it.** Be able to explain what the change does. "The AI wrote it" is not an answer to a review question.
- **Play it yourself** before you open the pull request.
- **Still one thing.** If the AI changed files outside your folder, undo those changes.
- **Say so.** Tick the AI box in the pull request. It does not count against you.
- **No secrets.** Never paste passwords, API keys or private data into the project.
- **Check AI-made art and sound.** Its terms must allow sharing under CC BY 4.0, and it must not copy a known work. List the tool in `CREDITS.md`.

## A mission

The folder name and the kvart make the `id`: `missions/retfala/night-race/` is `retfala.night-race`.

The player starts a mission by walking up to its `giver`, then does the steps in order.

| Step type | Needs | The step is done when |
| --- | --- | --- |
| `go_to` | `target` | The player reaches the point |
| `collect` | `target`, `item` | The player reaches the item |
| `talk_to` | `character` | The player reaches the character |

Every step needs `text`, the task shown on screen. A step can also have `time_limit` in seconds (5 to 600) and `say`, lines spoken when the step is done. A mission can have an `intro`, lines spoken at the start. Write all text in Croatian and English: `{"hr": "...", "en": "..."}`.

Points are `[x, z]` in metres, counted from the middle of the mission's kvart. The player runs 6 metres per second, and faster with Shift or the sprint button. `reward.money` is 0 to 1000.

`tools/game.sh test` plays every mission and says if one can't be finished.

There are no cars yet, so there are no driving missions yet.

## A character

`position` is `[x, z]` inside the character's kvart. Until there is a 3D model, `color` (like `#8c5a3c`) gives the placeholder its colour. To use a model, put a `.tscn` in the same folder and name it in `scene`.

The model of the player also needs an `AnimationPlayer` with the movements `idle`, `walk`, `run`, `sprint`, `jump` and `fall`. It is 1.8 metres high, stands on `[0, 0, 0]` and faces `-z`.

## A place

A building, kiosk, park or anything else that stands in a kvart. The folder `places/retfala/park/` has the `id` `retfala.park`.

`position` is the middle of the place, `[x, z]` inside the kvart. `turn` rotates it in degrees. `parts` are 1 to 60 simple shapes:

| Field | Meaning |
| --- | --- |
| `shape` | `box`, `roof`, `cylinder`, `cone`, `ball` or `sign` |
| `size` | `[width, height, depth]` in metres. Round shapes use the width for both directions |
| `at` | `[x, height of the bottom, z]` from the middle of the place |
| `color` | Like `#8c5a3c` |
| `turn` | Optional, degrees |
| `solid` | Optional, `false` lets the player walk through |
| `text` | Only for a `sign` |

## A kvart

One unit is one metre. `origin` in `kvart.json` places the kvart in the shared city, so neighbours line up. The origins are rough guesses until the real map is in. To take over an open kvart, open an issue first.
