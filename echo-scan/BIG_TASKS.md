# The big list for the local model

One task per Aider session, in order. Start Aider with only the files the task
names, then say: `Do task B1 in BIG_TASKS.md`.

## Rules for every task
- `sh tools/check.sh` must pass. Then tick the box, commit, and play it in Studio.
- **The maze stays pitch black.** No lights, no Neon, no glowing parts in the maze.
- Everything is our own design. No names, art or sounds from other games or shows.
- Keep text kid-friendly. Numbers go in `Config`.
- Do not edit `Store.server.luau`, or the grab, rescue, boarding, saving or
  Stiller movement code. Leave those for Claude.
- Anything across a walkway is at most 3 tall. Corner objects fit `Layout.MaxObstacle`.

Files: C = `src/client/Client.client.luau`, M = `src/server/Main.server.luau`

## World (scenery only)
- [ ] **B1** `src/shared/Scenery.luau`: broken stone benches in The Gallery corners.
- [ ] **B2** Scenery: empty picture frames flat against walls in The Gallery.
- [ ] **B3** Scenery: mushroom clusters in corners of The Overgrowth.
- [ ] **B4** Scenery: fallen leaves as thin flat squares on Overgrowth floors.
- [ ] **B5** Scenery: barrels and half-sunk crates in The Flooded Vault.
- [ ] **B6** Scenery: pipes running along the ceiling of The Flooded Vault.
- [ ] **B7** Scenery: gears flat on the walls of The Workshop.
- [ ] **B8** Scenery: workbenches with small tools in Workshop corners.
- [ ] **B9** Scenery: the lost team's camps (tent, bedroll, crate) in about 1 room in 20.
- [ ] **B10** `src/shared/Palette.luau` and Scenery: give B1-B9 their own scan kinds
  and muted colours, so each shows differently in the dots.

## Story and words
- [ ] **B11** New `src/shared/Journal.luau`: 12 short journal pages (under 160
  characters each) from our lost survey team, 4 per stage.
- [ ] **B12** C: show one journal page for 8 seconds when a stage starts.
- [ ] **B13** `Stages.luau`: add a one-line `briefing` to each stage; C shows it in
  the lobby under the stage name.
- [ ] **B14** `Messages.luau`: different win and lose lines for each stage.

## Screen (client only, C)
- [ ] **B15** A round timer at the top, showing minutes and seconds.
- [ ] **B16** A results card after a round: time taken and objectives done.
- [ ] **B17** A compass strip that shows which way you face (N, E, S, W).
- [ ] **B18** A controls card, opened and closed with the H key.
- [ ] **B19** A button that hides all on-screen text for screenshots (key J).
- [ ] **B20** Make all text and bars fit a phone screen; test with Studio's device emulator.
- [ ] **B21** A settings card: film flicker on/off and heartbeat volume.

## Sound (client only, C, built-in sounds or our files in `sounds/`)
- [ ] **B22** `tools/make_sounds.py`: add drip, creak and wind sounds, made by code.
- [ ] **B23** Drips near you in The Flooded Vault, at random times.
- [ ] **B24** A creaking sound when you step on a board.
- [ ] **B25** A short chime when the crew completes an objective.

## Lobby (`src/shared/Lobby.luau`)
- [ ] **B26** A notice board showing the three stages.
- [ ] **B27** Tents, crates and a campfire made of parts (lights are fine in the lobby).
- [ ] **B28** Benches where avatars can sit (use `Seat`).
- [ ] **B29** A display shelf at the stall with a sign and price for each item,
  reading names and prices from `Shop.Items`.
- [ ] **B30** Glowing floor arrows leading from spawn to the stall and ship.

## Monsters (looks only, `src/shared/StillerModel.luau`)
- [ ] **B31** Give each Hollow a slightly different branch crown.
- [ ] **B32** Give each Prowler a random number of back spines (3 to 6).
- [ ] **B33** Make 1 in 4 monsters a little bigger or smaller (0.9 to 1.15). Keep
  the part named `Torso` as the primary part and keep both poses working.

## Tidying
- [ ] **B34** `README.md`: update the controls table to match the game.
- [ ] **B35** Add tests for `Palette.shade`: colours stay between 0 and 1.
- [ ] **B36** Read `NOTES.md` playtest notes and fix the small word and number ones.
