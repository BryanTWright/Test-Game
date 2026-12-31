# Pocket Coast (working name)

A palm-sized car on a coast built for giants. The plan is in `TASKS.md`.

**This is stage 1: does driving feel good?** One car, one test loop, a lap clock.
Other players do not see your car yet.

Open `PocketCoast.rbxlx` in Roblox Studio and press Play. After changing code, run
`sh tools/check.sh` to test and rebuild it.

| To | Keyboard | Controller | Phone |
|---|---|---|---|
| Drive | W or Up | R2 | by itself |
| Brake, reverse | S or Down | L2 | BRAKE |
| Steer | A D or arrows | left stick | < > |
| Drift (let go to boost) | Space or Shift | A | DRIFT |
| Restart | R | Y | |

Every number that changes how the car feels is in `Drive.Feel` in `src/shared/Drive.luau`.
