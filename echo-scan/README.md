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
    luau tests/layout_test.luau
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
| Hide (scan the place first) | Hold E next to it, E to get out | prompt button, B to get out |
| Struggle free (solo, once) | Tap Space | X |
| Run (short bursts) | Hold Shift | Press in left stick |

On phones, use the on-screen Scan, Sweep and Struggle buttons.

## Versions
Pick one in the lobby. With friends, the most votes wins and a tie goes to the
gentler one. With no votes it is Hybrid.

| Version | What it is like |
|---|---|
| Explorer | No Stillers or blinking. Explore, collect cells, find the exit. |
| Hybrid | 7 slower Stillers, longer between blinks. |
| Scary | 14 faster Stillers. |

## Sounds
`sounds/` holds our own footstep, breathing and stone-dragging sounds (made by
`tools/make_sounds.py`). Until they are uploaded, the game uses stand-ins that
come with Roblox. To use ours: in Studio open View > Asset Manager, import the
three files, copy each asset id into `Config.Sounds` as `rbxassetid://NUMBER`,
set its `speed` to 1, then rebuild.

## Monsters
All are our own designs: **the Hollow**, tall with a cracked bone mask and a crown
of broken branches, and **the Prowler**, a hunched stone beast with back spines. **The Shroud**
is a hooded, robed figure with a broken mask and long fingers.
Colours live in `src/shared/Palette.luau`, shapes in `src/shared/StillerModel.luau`.

## The story
Your crew flies the **Lantern Moth** to a dark planet to find a lost survey team,
and then has to get off it again.

1. **Landfall:** collect 4 power cells, then reach the gate.
2. **The Lost Survey Team:** free 3 trapped explorers, then reach the gate.
3. **Lift Off:** light 3 beacons (the noise wakes Stillers), then run for the ship. After
   the last beacon you have at least 60 seconds, or longer if you are far away. In
   Explorer the ship waits for you.

While you scan, the lamp in your scanner lights the real stone, wood and metal around you,
then it dies away and only the dots are left.

Anything monster-shaped glows **red** when your scan finds it.

## Music
`assets/dark-maze.wav` is the game's own tune, made by `tools/make_music.py`. Roblox only
plays sounds that have been uploaded to it, so until then you hear a low wind. To use the
tune: in Studio open **Window > Asset Manager**, choose **Bulk Import**, pick the file,
then right-click it, **Copy ID to Clipboard**, and put it in `src/shared/Config.luau`:
`Music = { id = "rbxassetid://YOUR_NUMBER", speed = 1 },`

An arrow at the top of the screen points toward the next thing to find. It points straight
there, so you still have to work out the way round the walls. It also says about how many
rooms away it is, and once everything is done the gate glows green.

**Scanning makes noise.** In Hybrid and Scary, a meter fills while you scan, and a wide
sweep fills it a lot. If it gets full, the nearest sleeping Stiller wakes up and comes
for you. Scan in short bursts and let it settle. Explorer is always quiet.

**Distress calls.** In stages 1 and 3, a lost explorer may call on the radio. They say
which area they are in, and the signal gets stronger as you get closer. Going is up to
you. Free them and the whole crew gets full batteries, or a story in Explorer.

**Echo chimes.** In Explorer and Hybrid, five chimes hang in the maze. Hold E to ring
each one. Ring them all and a sealed vault opens. In Hybrid the noise wakes Stillers
nearby. You can win without them.

**Cracking floor.** In Scary, some floors crack if you stand on them for 3 seconds. You
drop into a shallow hole and have to jump out, and the noise wakes Stillers nearby.
Walking straight across is safe.

**The lobby.** Walk around the camp. Shop at the **supply stall** (press E at the
counter), then walk onto the Lantern Moth. The first aboard is captain: they pick
up to 6 seats and press **Ready**. It counts down 5 seconds, or starts by itself
30 seconds after the captain boards. One expedition runs at a time per server.

**Crew roles.** Press E at a table in the training camp to take a role, and again to
give it back. Playing without one is fine. The Medic frees teammates faster, the Scout
scans further and the Engineer's battery refills faster. A crew can have 2 of each role
in Hybrid, 1 in Scary and any number in Explorer. First aboard gets first choice.

For more avatars in a server, set **Game Settings > Places > Server Size** (try 20).

## The store
Visit the supply stall in the lobby. Every crew member also gets one free Lantern Flare a
round. In Studio, items with `id = 0` are free test copies and are not saved.

| Item | Robux | Key |
|---|---|---|
| Glow Chalk | 5 | C |
| Spare Battery | 10 | B |
| Swift Tonic | 20 | T |
| Lantern Flare | 25 | F |
| Stone Ward | 40 | automatic |
| Moonlit Dots, Sepia Dots | 75 | |
| Big Battery | 150 | |
| Expedition Founder Kit | 500 | |

To charge real Robux: publish the game; in the Creator Dashboard create a
developer product for each used-up item and a game pass for each owned one, at the
same price; paste each number into `id` in `src/shared/Shop.luau`; turn on
**Game Settings > Security > Enable Studio Access to API Services** to test saving.

## Rules
- Your team sees the wall and object dots you scan, never the monsters.
- In Hybrid and Scary the scanner has a battery (the thin bar). Stop scanning to refill it.
- Finish the stage goal (amber dots), then reach the gate (green).
- Statues (white dots) may be harmless, or Stillers that are still asleep.
- Scan a sleeping Stiller and it wakes, turns red, and hunts whoever found it.
- An awake Stiller freezes while any free player looks at it.
- Creaky boards wake the ones nearby. Sludge slows you. Jump the fallen beams.
- A heartbeat and red screen edge mean an awake one is close.
- You blink every so often, and they can move then.
- If one grabs you, a teammate has 45 seconds to pull you free.
- The team wins when someone reaches the exit and nobody is still held.

## Changing the game
Numbers are in `src/shared/Config.luau`. After any change, rebuild and reopen:

    python3 tools/build.py

Rebuilding replaces `EchoScan.rbxlx`, so make changes in `src/`, not in Studio.

## Using the local model
Start it with the files your task names:

    tools/local-helper.sh src/shared/Messages.luau

Then type: `Do task 1 in TASKS.md`. It runs the checks after editing and saves
its change as a git commit. Type `/exit`, then play it in Studio. `/undo` in
Aider takes back its last change.

**The current list is `BIG_TASKS.md`.** Older jumping and world tasks are in `WORLD_TASKS.md`. For example:

    tools/local-helper.sh src/shared/Config.luau src/server/Main.server.luau

Then type: `Do task W1 in WORLD_TASKS.md`.

## Publishing
In Studio: File > Publish to Roblox. Fill in the content questionnaire, and only
then make the game public.

## The magic bag
In Hybrid and Scary you carry magic items. Press **1** Moon Salt (break a grab), **2** Frost
Bell (freeze nearby Stillers, caught or not) or **3** Mist Cloak (break free and hide), or
tap the buttons. On a controller: D-pad left, up, right. Find more glowing in the maze.
