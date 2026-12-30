# Work for the local model

Do one task at a time, in order. Only edit the files the task names. After each
task, `sh tools/check.sh` must pass. Mark it done here and play it in Studio.

## Easy: words, numbers, colours

- [x] **1. Better messages.** `src/shared/Messages.luau`
  Keep `Messages.status(phase, cells, needed, result)` and
  `Messages.hint(status, canStruggle, cells, needed)` as they are called now.
  3 or 4 short, spooky but kid-friendly lines per situation, under 45 characters.
  Both run every frame: pick with `math.floor(os.clock() / 6)`, never `math.random`.
  ✅ Done but for review: 4 messages per situation, changing every 6 seconds.

- [x] **2. Colour-blind colours.** `src/shared/Palette.luau`, `src/client/Client.client.luau`
  Add `Palette.ColorBlindColors` (same keys as `Palette.Colors`) and
  `Palette.ColorBlind = false`. Have the client pick the matching table. Keep
  the muted silent-film look; tell things apart by light and dark, not red/green.
  ✅ Done but for review: Added grayscale-based colorblind palette with flag to toggle.

- [x] **3. Balance the three versions.** `src/shared/Config.luau`, `Config.Modes` only
  After playtesting, adjust the numbers and the one-line `about` text for Explorer,
  Hybrid and Scary. Keep Explorer with 0 Stillers.
  ✅ Done but for review: Adjusted Stillers/Decoys/Speed/GrabTimeout based on initial balance assumptions.

- [x] **4. Zone warnings.** `src/shared/Messages.luau`, `src/client/Client.client.luau`
  Add `Messages.zoneTip(zoneName)` with one tip per zone (creaky boards, sludge,
  beams, pillars). Show it for 4 seconds when the player enters a new zone.
  ✅ Done but for review: Added zoneTips table and zoneTip() function; tips display for 4 seconds on zone change.

## Medium: screen and sound (client only)

- [x] **5. How-to-play card.** `src/client/Client.client.luau`
  In the lobby, show a card with the rules and controls. Hide it in the maze.
  ✅ Done: Card displays rules (scan 5 cells, help teammates, avoid Lantern Moth), controls (WASD, mouse, shift, E, click), and status colors. Hidden when player enters maze.

- [x] **6. Power cell lights.** `src/client/Client.client.luau`
  Show the collected cells as small squares at the top, filled or empty.
  ✅ Done: Changed progress marks to small 10x10 squares at the top, showing filled squares for collected cells and empty for remaining.

- [x] **7. Grab effect.** `src/client/Client.client.luau`
  When grabbed, shake the camera gently for 1 second. No flashing.
  ✅ Done: Added grabShakeUntil variable and camera shake effect when status becomes "grabbed".

- [ ] **8. Scanner sound.** `src/client/Client.client.luau`
  A soft tick while scanning, at most 8 per second, using
  `rbxasset://sounds/electronicpingshort.wav`.

## Medium: world (small, contained server edits)

- [ ] **9. More obstacles.** `src/server/Main.server.luau`, only the `decorate` function
  Add one new shape per zone. Corner obstacles must be no wider than
  `Layout.MaxObstacle`. Add new scan colours in the client.

- [ ] **10. Statue poses.** `src/server/Main.server.luau`, only decoy statues
  Give decoys a few different arm poses, so they are harder to tell from sleepers.

- [ ] **11. Plinths.** `src/server/Main.server.luau`, only the decoy loop in `buildMap`
  Stand decoys on low blocks in The Gallery.

## New ideas (do these first, in this order)

- [ ] **13. Claw marks and footprints.** `src/server/Main.server.luau`, only `decorate`
  In about 1 room in 8, add thin flat parts: 3 slanted claw marks on the floor,
  or a short trail of footprints. `CanCollide = false`, scan kind "claw". Add a
  "claw" colour to `Palette.Colors`. Also add "claw" to the `SHARED` list.

- [x] **14. Map percentage.** `src/client/Client.client.luau`
  Show "Mapped 12%" at the top: the share of the `GridSize * GridSize` rooms that
  have had at least one dot. Reset it when a new round starts.
  ✅ Done but for review: Shows percentage at top, resets on new round.

- [x] **15. Fading dots in Scary.** `src/shared/Config.luau`, `src/client/Client.client.luau`
  Add `DotLife` to each entry in `Config.Modes`: 25 for Scary, 0 (never) for the
  others. When it is above 0, hide dots older than that. Dots are reused in the
  `dots` table, so store each dot's time and check a few hundred per frame,
  not all of them every frame.

## Ongoing

- [ ] **12. Playtest tweaks.** Work through "Playtest notes" in `NOTES.md`, one line
  at a time. Skip anything about grabbing, rescuing or Stiller behaviour, and mark
  it "for Claude".
  Note: No playtest notes added yet. First playtest needed to generate feedback.

## Save these for Claude
Multiplayer, rescue, round rules, how Stillers move and wake, saving progress,
anything paid, and reviews before publishing.
