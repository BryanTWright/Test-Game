# Next jobs for the local model

**Work from this file only, top to bottom, one task per commit.** `TASKS.md` and
`BIG_TASKS.md` are older lists; leave them alone.

## Before you start
```
git switch echo-scan && git pull
```
Start the helper with the files your task names: `tools/local-helper.sh <files>`.
It refuses to start if your copy is behind.

## Rules
1. Only edit the files the task names. Never rewrite a whole file.
2. **Never delete or move a line that the task does not ask you to change.**
3. Tick a task only when every sentence of it is done. If you cannot finish one,
   leave it unticked and write one line under it saying why.
4. `sh tools/check.sh` must say "wrote ... EchoScan.rbxlx". Do not edit `check.sh`
   to make it pass.
5. Look at `git diff` before committing. If lines vanished that you did not mean to
   remove, undo them.
6. Dots do not fade, except on monsters and friends. Do not change that.
7. Original work only: no names, characters or designs from other games or shows.
8. Push to a branch named `aider/<topic>`, never to `echo-scan`.

## Scenery (only `src/shared/Scenery.luau`)
Write one new `local function` per task, above `Scenery.decorate`, and call it from
`decorate`. Make parts with `add(makePart, folder, size, cframe, colour, kind)`.
Keep them within 6.5 studs of `centre`, flat or against a corner, so nobody is
blocked. Copy how `clawMarks` does it.

- [x] **N1 benches.** Zone 1: a broken stone bench in about 1 room in 6. Kind "wall1".
- [x] **N2 mushrooms.** Zone 2: a cluster of 3 to 5 mushrooms in about 1 room in 5. Kind "hedge".
- [x] **N3 barrels.** Zone 3: two or three half-sunk barrels in about 1 room in 5. Kind "crate".
- [x] **N4 gears.** Zone 4: a flat gear made of a disc and 8 teeth on the floor, about 1 room in 6. Kind "floor".

## New screens (each is a NEW file in `src/client/`)
The build picks up new `*.client.luau` files by itself. Each makes its own
`ScreenGui` with `ResetOnSpawn = false`. **Do not edit `Client.client.luau`.**
`player:GetAttribute("Status")` is "lobby", "free", "grabbed" or "hidden".
`ReplicatedStorage.State:GetAttribute("Phase")` is "playing" during a round.
Text must fit a phone: use `UDim2.fromScale` and `TextScaled`.

- [ ] **N5 how to play.** `HowTo.client.luau`: in the lobby, a "How to play" button on
  the right edge opens a card with the goal and controls from `README.md`. Tap or
  click the button again to close. Hide both outside the lobby.
- [ ] **N6 round timer.** `Timer.client.luau`: minutes and seconds in the top right
  corner while the phase is "playing". Start again at 0:00 each round.
- [ ] **N7 caught effect.** `Caught.client.luau`: when Status becomes "grabbed", fade a
  dark red screen in over 1 second. Remove it when Status changes. No flashing.

## Words (new files, with tests)
- [ ] **N8 journal.** New `src/shared/Journal.luau`: `Journal.Pages`, 12 pages from the
  lost survey team, each under 160 characters, spooky but kind. New
  `tests/journal_test.luau` checks the count and lengths. Add
  `luau tests/journal_test.luau` to `tools/check.sh` (the one allowed edit there).
- [ ] **N9 show a page.** New `src/client/Journal.client.luau`: when a round starts,
  show one random page for 8 seconds, low on the left side.

## Monsters and tidying
- [ ] **N10 spines.** `src/shared/StillerModel.luau`, Prowler only: give each one 3 to 6
  back spines, chosen when it is built. Do not change the other monsters.
- [ ] **N11 controls table.** `README.md` only: make the controls table match the
  `BindAction` lines in `src/client/Client.client.luau`. Do not edit the code.
