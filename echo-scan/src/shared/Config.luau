-- Numbers you can tune. Safe for the local model to edit.
return {
	GridSize = 13,         -- maze is GridSize x GridSize rooms
	CellSize = 16,         -- studs per room
	WallHeight = 12,
	ExtraOpenings = 30,    -- loops, so you can get away
	CellsNeeded = 4,       -- power cells that unlock the exit
	StillerCount = 14,     -- all asleep until someone finds them
	DecoyCount = 8,        -- ordinary statues that never move
	GiveUpSteps = 9,       -- a Stiller sleeps again if everyone is this many rooms away
	WakeDelay = 1.5,       -- head start after you find one
	NoiseSteps = 5,        -- how far a creaky board wakes them
	SlowSpeed = 8,         -- walking through sludge
	StillerSpeed = 11,     -- walking speed of a player is 14
	PlayerSpeed = 14,
	GrabRange = 4,
	RescueHold = 3,        -- seconds a teammate holds the prompt
	GrabTimeout = 45,      -- seconds before a grabbed player is out
	RescueGrace = 5,       -- cannot be grabbed again for this long
	StruggleTaps = 12,     -- solo only, once per round
	BlinkEvery = { 10, 18 },
	BlinkLength = 0.4,
	Intermission = 8,
	MaxDots = 5000,
	RaysPerFrame = 14,
	ScanRange = 70,
}
