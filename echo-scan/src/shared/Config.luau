-- Numbers you can tune. Safe for the local model to edit.
return {
	GridSize = 9,          -- maze is GridSize x GridSize rooms
	CellSize = 16,         -- studs per room
	WallHeight = 12,
	ExtraOpenings = 14,    -- loops, so you can get away
	CellsNeeded = 3,       -- power cells that unlock the exit
	StillerCount = 3,
	StillerSpeed = 13,     -- walking speed of a player is 14
	PlayerSpeed = 14,
	GrabRange = 4,
	RescueHold = 3,        -- seconds a teammate holds the prompt
	GrabTimeout = 45,      -- seconds before a grabbed player is out
	RescueGrace = 5,       -- cannot be grabbed again for this long
	StruggleTaps = 12,     -- solo only, once per round
	BlinkEvery = { 10, 18 },
	BlinkLength = 0.4,
	Intermission = 8,
	MaxDots = 3500,
	RaysPerFrame = 14,
	ScanRange = 70,
}
