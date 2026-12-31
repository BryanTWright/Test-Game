-- Numbers you can tune. Safe for the local model to edit.
return {
	GridSize = 13,         -- maze is GridSize x GridSize rooms
	CellSize = 16,         -- studs per room
	WallHeight = 12,
	ExtraOpenings = 30,    -- loops, so you can get away
	CellsNeeded = 4,       -- power cells that unlock the exit

	-- The three versions of the game. Players pick one in the lobby.
	ModeOrder = { "Explorer", "Hybrid", "Scary" },   -- gentlest first
	DefaultMode = "Hybrid",
	Modes = {
		Explorer = { about = "No monsters. Explore and collect.", Stillers = 0, Decoys = 14,
			StillerSpeed = 0, Blink = false, Battery = false, GrabTimeout = 60, Rays = 26, Chimes = 5, Cracks = 0, Chase = 0, Noise = 0 },
		Hybrid = { about = "A few Stillers. Spooky but fair.", Stillers = 7, Decoys = 9,
			StillerSpeed = 6.5, Blink = { 16, 26 }, Battery = true, GrabTimeout = 60, Rays = 18, Chimes = 5, Cracks = 0, Chase = 3, Noise = 1 },
		Scary = { about = "Many Stillers. Stay sharp!", Stillers = 14, Decoys = 8,
			StillerSpeed = 8.5, Blink = { 10, 18 }, Battery = true, GrabTimeout = 45, Rays = 14, Chimes = 0, Cracks = 8, Chase = 6, Noise = 1.5 },
	},

	GiveUpSteps = 9,       -- a Stiller sleeps again if everyone is this many rooms away
	WakeDelay = 1.5,       -- head start after you find one
	NoiseSteps = 5,        -- how far a creaky board wakes them
	SlowSpeed = 8,         -- walking through sludge
	PlayerSpeed = 14,
	MaxCrew = 6,           -- biggest crew the ship takes
	CrewWait = 30,         -- launches by itself this long after the captain boards
	LaunchCountdown = 5,   -- seconds after the crew is aboard
	RunSpeed = 20,

	-- The scanner battery (not used in Explorer). It refills whenever you stop.
	ScanSeconds = 14,      -- continuous scanning on a full battery
	RechargeSeconds = 10,  -- from empty to full
	SweepCost = 0.15,      -- share of the battery one wide sweep uses
	JumpHeight = 6,
	Gravity = 196.2,

	-- Built-in Roblox sounds stand in until you upload the ones in sounds/
	-- (see README). After uploading, paste each id and set its speed to 1.
	Sounds = {
		Footstep = { id = "rbxasset://sounds/action_footsteps_plastic.mp3", speed = 1 },
		Breath = { id = "rbxasset://sounds/action_falling.ogg", speed = 0.6 },
		StoneDrag = { id = "rbxasset://sounds/action_footsteps_plastic.mp3", speed = 0.35 },
		ScanTick = { id = "rbxasset://sounds/volume_slider.ogg", speed = 1.6 },
		-- A low moaning wind until the real music is uploaded: see README.md, "Music".
		Music = { id = "rbxasset://sounds/action_falling.ogg", speed = 0.18 },
	},
	GrabRange = 4,
	RescueHold = 3,        -- seconds a teammate holds the prompt
	RescueGrace = 5,       -- cannot be grabbed again for this long
	StruggleTaps = 12,     -- solo only, once per round
	BlinkLength = 0.4,
	Intermission = 15,     -- time to pick a version
	-- Scanner dots. A spot that already has one is skipped, so rooms stay painted.
	MaxDots = 30000,       -- then the oldest dot moves
	DotSpacing = 0.9,      -- studs between dots
	TraceDots = 30000,     -- old dots left behind for good, about 1 in 4
	PhoneTraceDots = 4000,
	PhoneDots = 5000,      -- phones and tablets keep fewer, a little further apart
	PhoneDotSpacing = 1.2,
	ScanRange = 70,
	MonsterDotSeconds = 10, -- how long monsters and statues stay lit

	-- Scanning makes noise. Noise, above, is how loud each version is (0 is silent).
	Noise = {
		FillSeconds = 10,  -- holding the scanner this long gets you heard, at loudness 1
		QuietSeconds = 12, -- from full to silent without scanning
		Sweep = 0.35,      -- how much one wide sweep adds, at loudness 1
		After = 0.3,       -- where the meter goes once you have been heard
		MinSteps = 2,      -- never wakes one closer than this many rooms
		WakeSteps = 9,     -- or further than this
	},

	-- Distress calls: a lost explorer asks for help, once in a round
	Distress = {
		After = { 40, 70 }, -- seconds into the round
		MinSteps = 4,       -- at least this many rooms from every player
		ShowSeconds = 9,    -- how long a radio line stays on screen
	},

	-- The final chase, after the last beacon. Chase, above, is how many Stillers wake.
	-- With Chase = 0 there is no way to fail.
	Escape = {
		Seconds = 60, -- at least this long to reach the ship
		PerRoom = 3,  -- or this long for every room the furthest player has to cross
	},

	-- Cracking floor patches (Cracks, above, is how many rooms have one)
	Crack = {
		Seconds = 3,   -- stand on it this long and it breaks
		Size = 5.5,    -- studs across
		Depth = 3,     -- of the hole: must be less than JumpHeight
	},

	-- Hiding places
	Hiding = {
		OneIn = 8,         -- about 1 room in this many has one
		HoldSeconds = 0.5, -- hold E this long to get in
		Range = 7,         -- how close you must be
		MaxSeconds = 10,   -- longest you can stay in
		Cooldown = 15,     -- then nobody can use that place for this long
		LeaveGrace = 2,    -- cannot be grabbed for this long after getting out
	},
}
