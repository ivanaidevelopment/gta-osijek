# Writing a good mission

## Shape

- 2 to 6 steps, 1 to 4 minutes. One clear goal and one twist, problem or joke.
- Start with a reason to care: someone needs something now.
- Use a time limit on one or two steps, where the story explains the hurry.
- End where a person is, so someone can react.

## Distances and times

The player runs 6 metres per second, and can sprint faster.

| Way between points | Without a limit | Fair limit |
| --- | --- | --- |
| 30 m | fine | 10 to 12 s |
| 60 m | fine | 18 to 22 s |
| 120 m | the longest that stays fun | 35 to 45 s |

Add 5 seconds for each building the player must walk around. The test only checks the straight line.

A mission starts when the player comes within 2.5 metres of its giver. If one character gives several missions, they come in alphabetical order of their ids.

## Reward

`money` between 20 and 100 for a normal mission. More only for a long, hard one.

## Dialogue

- One or two lines at a time, under 80 characters each. Each line stays on screen for 4 seconds.
- `intro` gives the reason. `text` on a step is an order: "Uzmi mlijeko". `say` is what someone says when the step is done.
- Write the Croatian first, as people in Osijek really talk: short, dry, warm. Then write English that is natural, not word for word.
- A little local speech is good. Don't make fun of how people talk, and don't guess a dialect you are not sure of.
- Use č, ć, đ, š and ž correctly in the text.
- Invented people and shops only. Real streets, squares, the Drava and the tram are fine.

Weak: "Molim te idi do lokacije i donesi predmet."
Better: "Burek je vani, a muštarija čeka. Trči!"

## Full example

```json
{
  "id": "retfala.vruci-burek",
  "title": {"hr": "Vrući burek", "en": "Hot burek"},
  "kvart": "retfala",
  "giver": "pekar-stipe",
  "intro": [
    {"hr": "Dostavljač mi je opet zaspao.", "en": "My delivery guy fell asleep again."},
    {"hr": "Baka Mara čeka burek. Hladan ne prima!", "en": "Granny Mara wants her burek. She won't take it cold!"}
  ],
  "steps": [
    {
      "type": "collect", "item": "burek", "target": [16, -4],
      "text": {"hr": "Uzmi burek s pulta", "en": "Take the burek from the counter"},
      "say": [{"hr": "Još se puši. Kreni!", "en": "Still steaming. Go!"}]
    },
    {
      "type": "talk_to", "character": "baka-mara", "time_limit": 22,
      "text": {"hr": "Odnesi burek baki Mari dok je vruć", "en": "Take it to Granny Mara while it's hot"},
      "say": [{"hr": "Vruć! Stipe se napokon popravio.", "en": "It's hot! Stipe has finally improved."}]
    }
  ],
  "reward": {"money": 40},
  "authors": ["github-name"]
}
```
