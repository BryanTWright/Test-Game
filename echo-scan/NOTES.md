# Notes for the local model (and for any computer)

## The project
Echo Scan is an original co-op horror game for Roblox, written in Luau.
- `src/shared`: settings, maze logic, on-screen text
- `src/server/Main.server.luau`: rounds, Stillers, grabs and rescues
- `src/client/Client.client.luau`: scanner, controls, screen text
- `tools/build.py`: packs `src` into `EchoScan.rbxlx` for Roblox Studio

## Rules
- Do one task from `TASKS.md` at a time and only edit the files it names.
- Keep everything original: no names, art or music from other games or shows.
- Keep text kid-friendly.
- Do not change multiplayer, rescue or creature logic. Claude handles those.
- The server decides who is grabbed, rescued or escaped. Never trust the client.

## Handoff
When a task is done, mark it under "Status" with the date, then commit.

## Status
- Task 1 (messages): not started
- Task 2 (colour-blind scanner): not started
- First playtest in Roblox Studio: not done yet
