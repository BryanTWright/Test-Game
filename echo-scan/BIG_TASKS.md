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

## Discoveries and crew roles
Do these after the hiding places are merged. Keys already taken: Q, E, Space,
Shift, C, B, T, F, H and J.

- [x] **B37** New `src/shared/Discoveries.luau`: a list of things to discover, each
  with a name, a one-line description and the scan kinds that count for it. Use the
  kinds in `Palette.Colors`, and count `wall1` to `wall4` as one per zone. Add
  `Discoveries.find(kind)`. New `tests/discoveries_test.luau`: no kind is listed
  twice, every description is under 80 characters. Add the test to `tools/check.sh`.
- [ ] **B38** C: a discoveries card, opened and closed with the N key. The first time
  you scan something, show "Discovered: <name>" for 3 seconds. Things not found yet
  show as "???". This play session only, no saving.
- [ ] **B39** C: on phones, make the Run and Scan buttons larger and easy to reach
  with the right thumb. They must not cover each other or the jump button.
- [x] **B40** New `src/shared/Roles.luau`: names, one-line descriptions and numbers
  for three roles, with a test added to `tools/check.sh`. Data only, nothing uses it yet.
  - Medic: rescues a teammate in 2 seconds instead of 3.
  - Scout: scans 25% further.
  - Engineer: scanner battery refills 25% faster.
  - `Roles.limit(mode)`: how many of each role a crew can have. No limit in
    Explorer, 2 in Hybrid, 1 in Scary.

## More for the lobby
The lobby is 110 studs square. Spawn is in the middle, the stall is west, the ship
north and the monsters south. **The east side is empty**, so new places go there.
Keep the paths, the spawn and the ship's open side clear. L = `src/shared/Lobby.luau`

- [x] **B41** L: a path from the middle to a training camp in the east, matching the
  stall's path, with two lamps and a sign. Add `Lobby.Camp = Vector3.new(34, 0, 0)`.
- [x] **B42** L: a short practice course beside the camp: hurdles, low walls and
  stepping blocks, all at most 3 tall. Looks and jumping only, no timer or prizes.
- [x] **B43** L: three role tables at the camp, one each for Medic, Scout and
  Engineer, with a sign reading its name and description from `Roles`. Needs B40.
  Nothing to press yet; H11 makes them work.
- [x] **B44** L: a sign by each monster on show with its name (Hollow, Prowler) and
  one tip on how to stay safe from it.
- [x] **B45** C: while a crew is boarding, list who is aboard, with the captain
  first. Use the players' `Aboard` attribute and `Captain`. Show it to everyone in
  the lobby.
- [x] **B46** C: show the number of votes on each version's button, from the
  players' `Vote` attribute.
- [ ] **B47** C: a small menu at the left edge, in the lobby only, with buttons for
  Discoveries and Controls, so phone players do not need N or H. Needs B18 and B38.
  No red badges, timers or offers.

## Progress line
- [x] **B48** C: a thin line just above the objective showing how far the crew has got: one
  mark for each objective (`Cells` out of `Needed`), then a mark for the gate, or the
  ship in Lift Off. Marks fill in as they are done. Show it only while playing. It
  must not show where anything is. Fit it on a phone, clear of the zone name.

## Harder jobs: draft them, Claude cleans up

These are big. A rough, working first draft is the goal.

**Do each on its own branch, so a broken draft never breaks the game:**

    git switch echo-scan && git pull
    git switch -c aider/h1-takeoff      # use the task's own short name
    ...work with Aider...
    git push -u origin HEAD

Then ask Claude to review that branch. Here the "leave it for Claude" rule about
multiplayer and Stiller code is lifted, but **never touch `Store.server.luau` or
anything about buying or saving.** Put new code in new files where you can, and
write a short "what works, what doesn't" note in the commit message.

- [ ] **H1 takeoff.** A 6 second scene when the ship launches: camera outside the
  Lantern Moth, it shakes, rises, stars streak past. New client script.
- [ ] **H2 landing.** The Moth stands in a large start room on the planet, and in
  Lift Off the crew finishes by walking back aboard instead of through a gate.
- [x] **H3 escape.** After the last beacon, a 60 second countdown: more Stillers
  wake and the crew must reach the ship in time. This is the big finale, so build
  up to it: a rumble, a warning, then the chase. In Explorer there are no Stillers
  and no way to fail: just a gentle countdown to lift off.
- [ ] **H4 carry.** In stage 2, a freed explorer follows the rescuer to the gate and
  counts only when they arrive.
- [ ] **H5 team-tasks.** Two-person jobs: two levers pulled within 3 seconds open a
  shortcut. Solo crews get a single lever.
- [ ] **H6 new-zone.** A fifth area, an original ice cavern, with slippery floor
  patches. Update `Layout` and its test.
- [ ] **H7 new-monster.** A third original monster, the Creeper on the ceiling,
  in `StillerModel.luau` with resting and reaching poses. Looks only at first.
- [ ] **H8 hide-and-seek.** A fourth version where one player is a Hollow and can
  move only while no hider is looking.
- [ ] **H9 journal-book.** Collectable journal pages in the maze and a book screen
  in the lobby to reread them (this session only, no saving).
- [ ] **H10 spectate.** Players waiting in the lobby can watch the crew's progress
  on a map board, showing rooms visited but never the monsters.
- [x] **H11 crew-roles.** Needs B40. Players pick a role in the lobby, and the crew
  can see who has which. The server keeps the choice, enforces `Roles.limit` and
  applies the Medic's rescue time. Playing without a role is always allowed. Free
  the role if the player leaves. Roles are never sold.
- [ ] **H12 scan-practice.** A small, fully dark tent at the training camp where one
  player at a time can try the scanner on a harmless statue. The scanner is off in
  the lobby today, so turn it on only inside the tent. Nothing in it can grab.
- [x] **H13 distress-calls.** Once in a round, a lost explorer calls on the radio:
  a short line of text with their name and the area they are in. The radio signal
  gets stronger as you get closer. Going to help is always optional, and ignoring it costs nothing. Free
  them the same way as in stage 2 and the whole crew gets full scanner batteries.
  In Explorer they tell a short story from the journal instead. Use stages 1 and 3
  only. Original names, and nobody is hurt or scared for real. The server picks the
  room and checks the rescue. It must not count towards `Needed`.
- [x] **H14 echo-chimes.** Five stone chimes hidden in the maze, with their own dot
  colour. Ringing all five (hold E) opens a sealed vault room with something new to
  discover (B37). Explorer: no danger. Hybrid: each chime wakes nearby Stillers, the
  same way a beacon does. Not in Scary. The round can be won without it, and the
  vault must never cut off part of the maze.
- [x] **H15 cracking-floor.** Scary only: a few floor patches with their own dot
  colour that creak, then crack, if someone stands on them for 3 seconds. The player
  drops into a shallow hole and climbs out slowly, and the noise wakes nearby
  Stillers. Nobody is hurt. Never in the start room, the exit room, by a hiding place
  or under an objective. Numbers in `Config`.

## For Claude: making the scanner the star
**Local model: do not start these.** They change the scanner, the Stillers and what
the crew shares. Do H16 first: it matters more than any other task on this list.
Lasting dots (`DotGrid.luau`) are already built, and several of these rely on them.

- [x] **H16 scan-noise.** Hybrid and Scary only: scanning makes noise, so seeing more
  puts you in more danger. Holding the scanner slowly fills a noise meter, a sweep
  fills it a lot, and being quiet empties it. A full meter wakes the nearest sleeping
  Stiller. Always show the meter, so it feels fair. Scary is louder than Hybrid, and
  Explorer has no noise at all. The server keeps the meter; numbers in `Config`.
- [ ] **H17 scan-modes.** Two ways to scan: the Q sweep, a wide, rough and loud burst for
  emergencies, and a new slow, narrow, quiet beam for detail and clues. Needs H16.
- [ ] **H18 last-seen.** Monster dots stay where the monster was until someone scans that
  spot again, so the crew sees old shapes and wonders where it went.
- [ ] **H19 plain-shapes.** Scary only: statues and Stillers scan in the wall colour, so you
  spot them by their shape, and the scanner paints more slowly. Explorer and Hybrid
  keep the colour clues.
- [ ] **H20 mapped.** A percent-mapped score for the crew, and a soft chime with "Room
  mapped" when a room is filled in. A calm goal of its own in Explorer.
- [ ] **H21 big-reveal.** When the crew wins, the maze lights up for a few seconds and they
  see what they were walking past. This is the only time light is allowed in the
  maze: the round must already be over, and it goes dark again before the lobby.
- [ ] **H22 gap-monster.** A new, original monster that gives no dots at all: it shows only
  as a gap in a wall you have already painted. Needs lasting dots.
- [ ] **H23 shy-monster.** A new, original monster that moves only while nobody is scanning
  it. Looking is not enough, which is the opposite lesson to the Stillers. After H22.
- [ ] **H24 false-colour.** Scary only, late in a round: something copies the colour of a
  power cell. Never fake the exit, a hiding place or another player, so those can
  always be trusted.
- [ ] **H25 split-jobs.** Scary only, as a vote: each player sees only their own dots, and one
  carries a motion tracker instead of a scanner, so the crew has to talk. Solo
  players keep the normal scanner.

The sled's giant scan (S3) should use the noise from H16, so build H16 first.

## For Claude: the scanner sled

**Local model: do not start these.** They change driving, multiplayer and Stiller
behaviour together. Do them in order, after the hiding places and H11 are merged.

A narrow sled that hovers over hurdles and carries one giant scanner. One player
drives, one aims, and the rest walk beside it. Big scans light up a large area in
dots for the whole crew, but they are loud.

| | Explorer | Hybrid | Scary |
|---|---|---|---|
| At the start | Ready to use | Ready to use | Broken: find 3 parts |
| Giant scans | No limit | Uses the sled's battery | 2 in a round |
| Noise | None | Wakes Stillers nearby | Wakes Stillers further away |

- [ ] **S1 sled.** Our own design, at most 5 studs wide so it fits the walkways. It
  floats over hurdles, cannot leave the maze or push players through walls, and
  can always be reversed out of a dead end. No lights or Neon: it shows only as dots.
  Park one on show at the training camp in the lobby.
- [ ] **S2 seats.** One driver and one scanner seat, with the server deciding who
  has them. Solo players can do both. Free a seat when a player leaves, is grabbed
  or the round ends. A grabbed player can still be rescued next to the sled.
- [ ] **S3 giant-scan.** A wide, long scan shared with the crew, with a cooldown.
  Respect `Config.MaxDots`, and check it runs smoothly on a phone.
- [ ] **S4 modes.** The table above, with every number in `Config.Modes`.
- [ ] **S5 repair.** Scary only: 3 parts hidden in the maze, each with its own dot
  colour. Any crew member can carry one back. The round can be won without the sled.
- [ ] **S6 playtest.** Try all three versions, alone and with 2 or more players.
  Write what felt too easy, too loud or too slow in `NOTES.md`.
- [ ] **S7 crew-upgrades.** After S6. Spare parts lie around the maze and belong to the
  whole crew. Anyone can add them at the sled to unlock an upgrade for that round:
  a longer battery, a wider scan or a quieter engine. Everyone sees the total and who
  chipped in. Explorer and Hybrid only. Parts are found, never sold.

The store may sell sled colours. It must never sell scans, battery, parts or speed
for the sled. No countdown offers and no offers on screen in the maze.

**Rescues are always free.** Never sell a rescue, a revive or a way out of a grab.

## Next version: clues and stun items (for Claude)

**Local model: do not start these.** Found by playing, never sold.

- [ ] **C1 stun-item.** The Tuning Fork: hidden in one room each round (Hybrid and
  Scary). Striking it freezes every Stiller within 30 studs for 8 seconds. One use.
  The server decides where it is, who holds it and what it freezes.
- [ ] **C2 clues.** Three carvings to scan that lead to the fork, each with its own
  dot colour: the first names the area, the second points an arrow, the third marks
  the room. Never needed to win the round.
- [ ] **C3 clue-card.** Clues found so far stay on screen for the whole crew.
- [ ] **C4 more-items.** After playtesting C1: a lamp that stuns one monster you aim
  at, and a wind-up toy that lures them away. All numbers in `Config`.
