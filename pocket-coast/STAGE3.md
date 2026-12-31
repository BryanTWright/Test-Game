# Stage 3: lobby, ten vehicles and world tours

## What we are building
- **A lobby:** a harbour with all ten vehicles on show. Walk up or tap to pick one and a
  colour, vote for a course, then ready up. Up to **10 drivers**.
- **No way to end your own game:** every road, bridge and sea lane has solid edges. If
  anything still puts you somewhere impossible, you are set back on the last good spot.
- **Better driving:** each vehicle has its own weight, grip and speed; surfaces matter;
  bumps between vehicles; hills and jumps; less twitchy steering at speed.

## The ten vehicles (our own names, no real brands)
| Kind | Vehicle | Best at | Special |
|---|---|---|---|
| Street | Pepper Hatch | quick starts, tight turns | fast away from a stop |
| Street | Midnight Tuner | drifting | boost fills fastest |
| Baja | Dune Hopper | sand and dirt | full speed off road |
| Baja | Canyon Crawler | rough ground, jumps | lands without slowing |
| Exotic | Solstice | top speed | fastest on a long straight |
| Exotic | Comet | boost | boost lasts longest |
| GT | Apex GT | corners | most grip |
| GT | Longhaul GT | staying fast | loses little on edges |
| Semi | Big Mule | weight | shoves others, shrugs off bumps |
| Semi | Night Hauler | slipstream | others behind it go faster |

Trucks may leave the road and cut corners. Low cars crawl off road.

## The courses
| Course | Legs |
|---|---|
| Beach Forks | the race there is now |
| Coast to Coast | New York city, the plains, the mountains, the desert, California |
| Pacific World Tour | New York to California, **boat** to Hawaii, island road, **boat** to Japan, mountain road, **boat** to China, finish at the Great Wall |
| Baja Rally | open desert, made for trucks |

## Objectives
Each course sets goals on top of your place: collect postcards, beat a target time,
drift a distance, or deliver your load without hard hits.

## Local model tasks
Same rules and way of working as `STAGE2.md`: one file and one commit per task, **never
edit a test or a file the task does not name**, run `sh tools/check.sh`, push a branch
`aider/pocket-stage3`. A task is done only when its test in `tests/stage3/` passes.

- [x] **V1 `src/shared/Cars.luau`.** `Cars.List`, the ten vehicles above, in table order:
  `{ id, name, kind, top, accel, brake, turn, grip, offroad, weight, charge, boost }`.
  `kind` is "street", "baja", "exotic", "gt" or "semi". `offroad` is the share of top
  speed kept off the road (0 to 1). `Cars.get(id)`.
- [x] **V2 `src/shared/Surfaces.luau`.** `Surfaces.speed(car, surface)` for "road",
  "sand", "dirt", "rough": road is `car.top`; others are `car.top` times
  `car.offroad` (sand), and half way between that and full for dirt; rough equals sand
  for baja and semi, and half of sand for the rest.
- [x] **V3 `src/shared/Safety.luau`.** `new(x, z, heading)`, `remember(s, t, x, z,
  heading, ok)` keeps the newest good spot at most once a second (only when `ok`),
  `rescue(s)` returns x, z, heading of the one before the newest.
- [x] **V4 `src/shared/Courses.luau`.** `Courses.List`, the four courses:
  `{ id, name, legs = { { kind = "road" or "boat", place, seconds } } }`. `seconds` is
  the rough time for that leg. `Courses.get(id)`.
- [ ] **V5 `src/shared/Selection.luau`.** The lobby's choices: `new()`,
  `pick(sel, player, carId)` (only real ids), `vote(sel, player, courseId)`,
  `ready(sel, player, true or false)` (needs a car first), `leave(sel, player)`,
  `winner(sel)` (most votes, earliest course in `Courses.List` on a tie),
  `allReady(sel)` (at least one player and all ready), and no more than 10 players
  (`pick` returns false for an eleventh).
- [ ] **V6 `src/shared/Objectives.luau`.** `Objectives.List`, at least 8 goals:
  `{ id, text, kind = "postcards" | "time" | "drift" | "careful", target }`.
  `Objectives.done(goal, stats)` with `stats = { postcards, time, drift, hardHits,
  finished }`: postcards and drift need at least the target, time needs finishing
  within it, careful needs finishing with no more than target hard hits.
- [ ] **V7 `src/shared/Boat.luau`.** `new(x, z, heading)` and `step(boat, throttle,
  steer, dt)`. Same directions as `Drive`. Top speed 60, gathers speed slowly, slides on
  turns, coasts to a stop, cannot turn when still.

## Graphics tasks (after V1 to V7)
Claude turns these into models; you write the data. Same rules.

- [ ] **V8 `src/shared/Landmarks.luau`.** `Landmarks.List`, big things to drive past:
  at least "lighthouse", "arch-bridge", "great-wall", "cactus", "torii-gate",
  "palm-tree", "skyscraper", "mountain". Each
  `{ id, parts = { { shape = "block" | "ball" | "cylinder" | "wedge", size = { x, y, z },
  at = { x, y, z }, rgb = { r, g, b } } } }` with 4 to 40 parts. `at` is the middle of
  the part, with the landmark's foot at 0, 0, 0; nothing goes below the ground.
  No real brands or copies of real signs. `Landmarks.get(id)`.
- [ ] **V9 `src/shared/Roadside.luau`.** `Roadside.spots(length, gap, random)` returns
  `{ along, side, out, turn }` for decorations beside a road: `along` 0 to length, at
  least `gap` apart on the same `side` (-1 or 1), `out` 34 to 90 studs from the middle,
  `turn` 0 to 2 pi. `random()` returns 0 to 1.

## Claude's tasks (after or alongside)
- [ ] **C1** The water and edge fix: solid edges everywhere, rescue with `Safety`.
- [ ] **C2** Lobby harbour, vehicle and course picking, ten drivers.
- [ ] **C3** Physics: per-vehicle handling, surfaces, bumps, hills and jumps.
- [ ] **C4** Ten vehicle bodies, each recognisable.
- [ ] **C5** Coast to Coast, then boat legs, then the World Tour and Baja Rally.
- [ ] **C6** Objectives on screen, coins and the garage from stage 2.
