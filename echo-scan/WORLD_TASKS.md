# World, jumping and movement tasks for the local model

Do one at a time, in order. Roblox already does the physics (gravity, falling,
collisions), so we tune it and build with it. We do not write a physics engine.

Every time:
- Only edit the files the task names.
- `sh tools/check.sh` must pass.
- Tick the box, commit, then play it in Studio before the next task.

Safety rules for anything you place:
- A block that crosses a walkway must be no taller than 3, so it can be jumped.
- Never put one in room 1 (the start) or room N * N (the exit).
- Corner obstacles must be no wider than `Layout.MaxObstacle`.
- Do not change how Stillers move, grab or wake, or how players are rescued.

- [x] **W1. Jump settings.** `src/shared/Config.luau`, `src/server/Main.server.luau`
  Add `Config.JumpHeight = 6` and `Config.Gravity = 196.2`. In `setSpeed`, use
  `Config.JumpHeight` in place of the number 5. Near the `Lighting` lines at the
  top of the server script, add `workspace.Gravity = Config.Gravity`.
  Done when: Space jumps in the maze, and a grabbed player still cannot jump.

- [x] **W2. Hurdles in every zone.** `src/server/Main.server.luau`, only `decorate`
  Replace the single "fallen beam" with hurdles across a walkway in any zone,
  in about 1 room in 6, sometimes along X and sometimes along Z.
  Size: `CELL - 1` long, 1.2 thick, top no higher than 3. Scan kind "crate".
  Do not put a hurdle in a room that has sludge or a creaky board.
  Done when: you meet hurdles in all four zones and can jump every one.

- [x] **W3. Low walls and broken columns.** same file, only `decorate`
  Add to the corners: rubble piles (3 small blocks), fallen columns (long, low)
  and low walls. Use different heights from 1.5 to 3.

- [x] **W4. Stepping blocks.** same file, only `decorate`
  In The Workshop, make a few corner stacks you can climb: one block 2.5 tall
  beside one 5 tall. Both fit inside `Layout.MaxObstacle` together.

- [x] **W5. Landing feel.** `src/client/Client.client.luau`
  When you land after a jump, dip the camera slightly and play
  `rbxasset://sounds/action_jump_land.mp3`. Use `Humanoid.StateChanged`, and
  connect it again when the character respawns. Use `Humanoid.CameraOffset`.

- [x] **W6. A landmark per zone.** `src/server/Main.server.luau`, only `buildMap`
  Build one large original landmark in a room of each zone (for example a broken
  fountain or a stopped clock), made from blocks, placed only in the room's corners.

## For Claude, not the local model
Moving platforms, jumping costing run energy, Stillers reacting to jumps, and
anything that changes rounds, rescue or multiplayer.
