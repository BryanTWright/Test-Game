# Work for the local model

Do one task at a time. Only edit the files the task names.

## Task 1: better on-screen messages
File: `src/shared/Messages.luau`

- Keep both functions and their inputs exactly: `Messages.status(phase, cells, needed, result)`
  and `Messages.hint(status, canStruggle, cells, needed)`. Each returns a string.
- `phase` is "waiting" or "playing". `status` is "lobby", "free" or "grabbed".
  `canStruggle` may be nil.
- Give each situation 3 or 4 short, spooky but kid-friendly lines and rotate between them.
- The client calls these every frame, so pick the line from the clock
  (`math.floor(os.clock() / 6)`), never `math.random`, or the text will flicker.
- Keep lines under 45 characters. Keep the key names (click, Q, Space) correct.

## Task 2: colour-blind scanner colours
Files: `src/shared/Config.luau`, `src/client/Client.client.luau`

- Move the `COLORS` table into Config as `Config.Colors`.
- Add `Config.ColorBlindColors` with the same keys, where stiller, exit and power
  are easy to tell apart without red and green.
- Add `Config.ColorBlind = false` and have the client use the matching table.
