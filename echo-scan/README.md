# Echo Scan

A co-op horror game for Roblox. The maze is pitch black and your scanner paints it
in dots. The Stillers only move when nobody is looking at them.

## Set up a new computer
These are Mac commands.

    brew install ollama aider luau gh
    gh repo clone BryanTWright/Test-Game
    cd Test-Game && git switch echo-scan
    cd echo-scan
    ollama serve &
    ollama pull qwen3-coder:30b
    python3 tools/build.py

The model is an 18 GB download and needs a computer with plenty of memory.
Also install Roblox Studio. Pull before you start work and push when you finish:

    git pull
    git push

## Check the code
    luau tests/maze_test.luau
    luau-compile --null src/server/Main.server.luau

## Play it
1. Install Roblox Studio from https://create.roblox.com and sign in.
2. Run `python3 tools/build.py`, then open `EchoScan.rbxlx` (File > Open from File).
3. Press **Play**. A round starts after about 9 seconds.
4. For rescues, use the **Test** tab: start a local server with 2 players.

## Controls
| Action | Keyboard / mouse | Gamepad |
|---|---|---|
| Scan | Hold left click | R2 |
| Wide sweep (every 4 s) | Q | L2 |
| Rescue a teammate | Hold E next to them | prompt button |
| Struggle free (solo, once) | Tap Space | X |

On phones, use the on-screen Scan, Sweep and Struggle buttons.

## Rules
- Collect 3 power cells (yellow dots), then reach the exit (green).
- A Stiller (red dots) freezes while any free player looks at it.
- You blink every so often, and they can move then.
- If one grabs you, a teammate has 45 seconds to pull you free.
- The team wins when someone reaches the exit and nobody is still held.

## Changing the game
Numbers are in `src/shared/Config.luau`. After any change, rebuild and reopen:

    python3 tools/build.py

Rebuilding replaces `EchoScan.rbxlx`, so make changes in `src/`, not in Studio.

## Using the local model
    tools/local-helper.sh

Then type: `Do Task 1 in TASKS.md`. Type `/exit` when it finishes. Then rebuild,
playtest, and ask Claude to review the change. Aider saves its edit as a git commit.

## Publishing
In Studio: File > Publish to Roblox. Fill in the content questionnaire, and only
then make the game public.
