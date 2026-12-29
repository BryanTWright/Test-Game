# Work for the local model

Do one task at a time, in order. Only edit the files the task names. After each
task, `sh tools/check.sh` must pass. Mark it done here and play it in Studio.

## Easy: words, numbers, colours

- [ ] **1. Better messages.** `src/shared/Messages.luau`
  Keep `Messages.status(phase, cells, needed, result)` and
  `Messages.hint(status, canStruggle, cells, needed)` as they are called now.
  3 or 4 short, spooky but kid-friendly lines per situation, under 45 characters.
  Both run every frame: pick with `math.floor(os.clock() / 6)`, never `math.random`.

- [ ] **2. Colour-blind colours.** `src/shared/Config.luau`, `src/client/Client.client.luau`
  Move `COLORS` to `Config.Colors`. Add `Config.ColorBlindColors` (same keys) and
  `Config.ColorBlind = false`. Stiller, statue, power and exit must be easy to
  tell apart without red and green.

- [ ] **3. Difficulty presets.** `src/shared/Config.luau`
  Add `Config.Difficulty = "Normal"` with "Easy" and "Scary" options that change
  StillerCount, StillerSpeed, CellsNeeded and BlinkEvery. Apply the preset just
  before `return`, so the rest of the game needs no changes.

- [ ] **4. Zone warnings.** `src/shared/Messages.luau`, `src/client/Client.client.luau`
  Add `Messages.zoneTip(zoneName)` with one tip per zone (creaky boards, sludge,
  beams, pillars). Show it for 4 seconds when the player enters a new zone.

## Medium: screen and sound (client only)

- [ ] **5. How-to-play card.** `src/client/Client.client.luau`
  In the lobby, show a card with the rules and controls. Hide it in the maze.

- [ ] **6. Power cell lights.** `src/client/Client.client.luau`
  Show the collected cells as small squares at the top, filled or empty.

- [ ] **7. Grab effect.** `src/client/Client.client.luau`
  When grabbed, shake the camera gently for 1 second. No flashing.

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

## Ongoing

- [ ] **12. Playtest tweaks.** Work through "Playtest notes" in `NOTES.md`, one line
  at a time. Skip anything about grabbing, rescuing or Stiller behaviour, and mark
  it "for Claude".

## Save these for Claude
Multiplayer, rescue, round rules, how Stillers move and wake, saving progress,
anything paid, and reviews before publishing.
