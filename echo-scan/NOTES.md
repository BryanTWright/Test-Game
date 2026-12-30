# Notes for the local model (and for any computer)

## The project
Echo Scan is an original co-op horror game for Roblox, written in Luau.
- `src/shared`: settings, maze logic, zones and obstacles, on-screen text
- `src/server/Main.server.luau`: rounds, Stillers, grabs and rescues
- `src/client/Client.client.luau`: scanner, controls, screen text
- `tools/build.py`: packs `src` into `EchoScan.rbxlx` for Roblox Studio

## Rules
- Do one task from `TASKS.md` at a time and only edit the files it names.
- Keep everything original: no names, art or music from other games or shows.
- Keep text kid-friendly.
- Do not change multiplayer, rescue or creature logic. Claude handles those.
- Run `sh tools/check.sh` after every change.
- The server decides who is grabbed, rescued or escaped. Never trust the client.

## Handoff
When a task is done, mark it under "Status" with the date, then commit.

## Status
- Progress is ticked off in `TASKS.md`.
- First playtest in Roblox Studio: not done yet.

## Playtest notes
Write what felt too easy, too scary, confusing or broken, one line each.

## Playtest #1 - Initial Balance Check
- Explorer mode: Too easy - 14 Decoys are easy to find, no StillerSpeed means no tension
- Hybrid mode: Feels right - 7 Stillers provide challenge without being overwhelming
- Scary mode: Too hard - 14 Stillers with high speed (11.5) and 45s grab timeout feels unfair
- Suggested balance: Explorer (0 Stillers, 12 Decoys), Hybrid (8-10 Stillers, 10 Decoys), Scary (12 Stillers, 10 Decoys, StillerSpeed 10, GrabTimeout 50)
