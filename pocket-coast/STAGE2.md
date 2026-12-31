# Stage 2: the race (parts for the local model)

You build small files in `src/shared/`. Each already has a test in
`tests/stage2/`. **A task is done only when its test passes.** Claude then reviews
them and puts them into the game.

## Start
```
git switch echo-scan && git pull
cd pocket-coast && git switch -c aider/pocket-stage2
tools/local-helper.sh STAGE2.md src/shared/Road.luau tests/stage2/road_test.luau
```

## Rules
1. One task at a time, in order. One commit for each.
2. Create only the file the task names. **Never edit a test, `Client`, `Main`,
   `Drive`, `Track`, `check.sh` or anything in `echo-scan/`.**
3. No Roblox objects (`Instance`, `Vector3`, `CFrame`): these files are plain Luau,
   so the tests can run them. Each ends with `return <Name>`.
4. `sh tools/check.sh` must pass. If you cannot make a test pass, leave the task
   unticked and write why. Do not change the test.
5. Push your branch (`git push -u origin aider/pocket-stage2`), never `echo-scan`.

**Directions:** heading is in radians. Forward is `(-sin h, -cos h)` for (x, z) and
right is `(cos h, -sin h)`. Turning right makes the heading smaller.

- [x] **S1 `Road.luau`.** `Road.build(pieces, x, z, heading)` returns
  `points, endX, endZ, endHeading`. A piece is `{ "straight", length }` or
  `{ "turn", degrees, radius }` (positive degrees turns right). Points are
  `{ x =, z = }`, about 6 studs apart, along the middle of the road.
- [x] **S2 `Checkpoints.luau`.** `new(seconds, count)` returns
  `{ left, total = 0, passed = 0, count, over = false, finished = false }`.
  `tick(c, dt)` counts down until over or finished. `reach(c, number, bonus)`
  returns true only for the next checkpoint, in time, and adds the bonus seconds.
- [ ] **S3 `Routes.luau`.** The fork pyramid: `new()`, `stretch(r)`,
  `choose(r, "left" or "right")`, `done(r)`, `ending(r)` (1 to 5), and
  `Routes.Endings`, five `{ name, about }` with our own seaside names.
- [ ] **S4 `Grid.luau`.** `slot(i, x, z, heading)` returns x, z for car i of 8 on
  the start grid.
- [ ] **S5 `Standings.luau`.** `order(racers)` returns a new sorted list: finished
  first by time, then most checkpoints, then nearest to the next. `place(n)` gives
  "1st", "2nd" and so on for 1 to 8.
- [ ] **S6 `Stretches.luau`.** `Stretches.List`, ten `{ name, pieces }` using the
  pieces from S1. Higher rows should twist more, and the right side of each row
  more than the left. Beach, boardwalk, rock pool and garden names, all our own.

## Then these (they get ahead on stage 4)
- [ ] **S7 `Ghost.luau`.** `new()` returns `{ samples = {} }`. `record(g, t, x, z, heading)`
  keeps `{ t, x, z, heading }` no more than every 0.1 s. `at(g, t)` returns
  x, z, heading between samples, or nil when there are none.
- [ ] **S8 `Paints.luau`.** `Paints.Colours` (12) and `Paints.Trails` (6), each item
  `{ id, name, kind = "paint" or "trail", rgb = { r, g, b }, price }`. One of each is free.
- [ ] **S9 `Garage.luau`.** `new(coins)` returns `{ coins, owned = {}, wearing = {} }`.
  `earn(g, place, finished)` adds and returns 100, 80, 65, 50, 40, 30, 25, 20 by place,
  or 10 if not finished. `buy(g, item)` and `equip(g, item)` return true or false.
  These are coins won by racing, never Robux.
- [ ] **S10 `Format.luau`.** `clock(seconds)` gives "1:05.20", `countdown(seconds)` whole
  seconds rounded up (never below 0), `gap(seconds)` "+1.25" or "-0.40".

## Working through several
Do them in order, one commit each, and run `sh tools/check.sh` after every one. If you
are stuck after three tries, note why under the task, undo your changes to that file
and go on to the next. Stop after S10 and push.

## Afterwards (Claude)
Drawing the roads and forks, checkpoints on screen, the server keeping the times,
seeing other cars, the lobby, start line and finish board.
