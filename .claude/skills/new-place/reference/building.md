# Building from simple shapes

`x` goes right (east), `z` goes towards the player (south). The player starts looking north and can walk around everything. **The front of a place is its south side, with the larger `z`**, unless a street is on another side. Put doors, signs and benches there.

`at` is the middle of the part on the ground plan and the height of its **bottom**. A part on top of a wall 3 metres high has height 3.

## Sizes in metres

| Thing | Width × height × depth |
| --- | --- |
| Person | 0.6 × 1.8 × 0.6 |
| Door | 1 × 2.1 × 0.1 |
| Window | 1.2 × 1.3 × 0.1 |
| One floor of a building | 3 high |
| Kiosk | 3 × 2.7 × 2.5 |
| Family house | 10 × 6 × 9, roof 3 high |
| Four-floor building | 16 × 12 × 12 |
| Bench | 1.8 × 0.45 × 0.5 |
| Tree | trunk 0.4 × 2.5 × 0.4, crown ball 3.5 × 4 × 3.5 |
| Street lamp | 0.15 × 5 × 0.15 |

## Recipes

**Door or window on a front wall:** the wall is 8 deep with its middle at `z` 0, so its front is at `z` 4. Put the door at `z` 4.05 so that it stands out a little. If two flat parts share the same plane, they flicker.

**House:** box for the walls, `roof` with the same width and depth plus 0.6, at the height of the walls. The ridge runs along the depth, so the front shows a triangle. For a ridge along the width, give the roof `"turn": 90` and swap its width and depth.

**Tree:** cylinder trunk, and a ball that starts a little below the top of the trunk. Make the crown `"solid": false` so nobody gets stuck.

**Path, grass or square:** a box 0.05 to 0.1 high with `"solid": false`. Two flat parts on top of each other need different heights.

**Sign:** `size` is `[1, letter height, 0.1]`. Letters 0.5 high can be read from about 20 metres. Put it 0.1 in front of the wall.

**Fence:** long thin boxes. Leave a gap of at least 2 metres to walk through.

## Colours

Choose one main colour, one for the roof or trim and one accent. Slightly greyed colours fit the game better than pure ones.

| Use | Colour |
| --- | --- |
| Old yellow facade | `#d9b36c` |
| Warm white facade | `#e8e0d0` |
| Brick | `#a5533c` |
| Roof tile | `#8c4030` |
| Concrete | `#9a9a94` |
| Glass | `#7fb2c9` |
| Wood | `#8a5a34` |
| Leaves | `#4f7d3f` |
| Path | `#b8aa90` |
