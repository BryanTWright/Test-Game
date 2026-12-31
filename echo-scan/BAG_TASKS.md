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

- [ ] **M1 `src/shared/Magic.luau`.** `Magic.List`, the three items above in table order:
  `{ key, name, about, start, max, escapes, freeze, hide, radius }`. Keys "salt",
  "bell", "cloak". `max` is 3, 2, 1. `escapes` is true or false (can it break a grab).
  `freeze` and `hide` are seconds (0 if none). `radius` is studs for the freeze (the
  bell: 24; escaping with salt or cloak also freezes for 3 seconds within 10).
  `about` is at most 60 letters. `Magic.get(key)`.
- [ ] **M2 `src/shared/Bag.luau`.** `new()` returns a bag with the starting items.
  `count(bag, key)`, `add(bag, key)` (false if full or unknown), `use(bag, key, grabbed,
  now)` returns the item and takes one, or nil: if you have none, if you are grabbed and
  it cannot break a grab, if you are free and it freezes nothing, or within 1 second of
  your last use.
- [ ] **M3 `src/shared/Frozen.luau`.** `new()`, `freeze(f, id, now, seconds)` (never
  shortens a freeze), `isFrozen(f, id, now)`, `near(list, x, z, radius)` where list is
  `{ { id, x, z } }` returns the ids within radius.
- [ ] **M4 `src/shared/Pickups.luau`.** `rooms(total, blocked, wanted, random)`:
  `wanted` different room numbers from 1 to `total`, none in the set `blocked`
  (`blocked[room] == true`). `random(n)` returns 1 to n. Fewer if there is not room.

## Claude's tasks (afterwards)
The bag button and keys on screen, using items on the server, pickups in the maze,
frozen Stillers turning icy, sounds.
