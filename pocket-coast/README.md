# Pocket Coast (working name)

A palm-sized car on a coast built for giants. The plan is in `TASKS.md`.

**Stage 2: the race.** Practise on the beach, press **RACE** (Enter, or X on a controller)
and others have 8 seconds to join. Four stretches, three checkpoints in each, and a
countdown that each checkpoint tops up. At the end of a stretch keep **left** for the
gentle road or **right** for the hard one. Five endings. Up to 8 cars.

**Arctic Dash:** three legs to the North Pole, first by dog sled, then snowmobile, then snow truck.

Open `PocketCoast.rbxlx` in Roblox Studio and press Play. After changing code, run
`sh tools/check.sh` to test and rebuild it.

| To | Keyboard | Controller | Phone |
|---|---|---|---|
| Drive | W or Up | R2 | by itself |
| Brake, reverse | S or Down | L2 | BRAKE |
| Steer | A D or arrows | left stick | < > |
| Drift (let go to boost) | Space or Shift | A | DRIFT |
| Back to last checkpoint | R | Y | |
| Race | Enter | X | RACE |
| Arctic Dash | B | | ARCTIC DASH |
| Try another sky / weather (lobby) | N / M | | |

Every number that changes how the car feels is in `Drive.Feel` in `src/shared/Drive.luau`.
