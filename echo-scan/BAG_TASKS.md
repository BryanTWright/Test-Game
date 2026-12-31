# The magic bag

Everyone carries a bag. When a Stiller catches you, use a magic item to get away, or
freeze it before it gets to you. These items are **free and found in the game**, never
only sold for Robux. (The store's own items stay as they are.)

| Item | Caught? | What it does | Start with |
|---|---|---|---|
| Moon Salt | yes | breaks the grab | 1 |
| Frost Bell | yes or free | freezes Stillers near you for 8 seconds | 1 |
| Mist Cloak | yes | breaks the grab and hides you for 5 seconds | 0, found in the maze |

## Local model tasks
One file and one commit per task. **Never edit a test or a file the task does not name.**
Work on a branch `aider/echo-bag`, run `sh tools/check.sh` after each, then push.
A task is done only when its test in `tests/bag/` passes. These files must not use any
Roblox objects.

- [x] **M1 `src/shared/Magic.luau`.** `Magic.List`, the three items above in table order:
  `{ key, name, about, start, max, escapes, freeze, hide, radius }`. Keys "salt",
  "bell", "cloak". `max` is 3, 2, 1. `escapes` is true or false (can it break a grab).
  `freeze` and `hide` are seconds (0 if none). `radius` is studs for the freeze (the
  bell: 24; escaping with salt or cloak also freezes for 3 seconds within 10).
  `about` is at most 60 letters. `Magic.get(key)`.
- [x] **M2 `src/shared/Bag.luau`.** `new()` returns a bag with the starting items.
  `count(bag, key)`, `add(bag, key)` (false if full or unknown), `use(bag, key, grabbed,
  now)` returns the item and takes one, or nil: if you have none, if you are grabbed and
  it cannot break a grab, if you are free and it freezes nothing, or within 1 second of
  your last use.
- [x] **M3 `src/shared/Frozen.luau`.** `new()`, `freeze(f, id, now, seconds)` (never
  shortens a freeze), `isFrozen(f, id, now)`, `near(list, x, z, radius)` where list is
  `{ { id, x, z } }` returns the ids within radius.
- [x] **M4 `src/shared/Pickups.luau`.** `rooms(total, blocked, wanted, random)`:
  `wanted` different room numbers from 1 to `total`, none in the set `blocked`
  (`blocked[room] == true`). `random(n)` returns 1 to n. Fewer if there is not room.

## Claude's tasks (afterwards)
The bag button and keys on screen, using items on the server, pickups in the maze,
frozen Stillers turning icy, sounds.

## Graphics tasks (after M1 to M4)
Claude draws what these describe; you write the data. Same rules.

- [ ] **G1 `src/shared/Rubble.luau`.** `Rubble.pieces(roomSize, random)` returns 3 to 7
  fallen stones for one room: `{ x, z, size, turn }`, x and z from the room centre,
  **near the walls** (the larger of |x| and |z| is at least roomSize * 0.3 and no more
  than roomSize / 2 - 1), size 0.4 to 1.6, turn 0 to 2 pi. `random()` returns 0 to 1.
- [ ] **G2 `src/shared/Glyphs.luau`.** `Glyphs.List`: at least 8 carvings for walls,
  each `{ name, lines = { { x1, y1, x2, y2 } } }` with 3 to 12 lines, every number
  from -1 to 1, no line shorter than 0.15.
