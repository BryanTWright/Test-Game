-- Config: Game configuration constants

return {
	-- Movement
	JumpHeight = 6,
	Gravity = 196.2,
	
	-- Scanning
	ScanDuration = 3, -- seconds
	ScanRange = 25,
	ScanRate = 0.125, -- seconds between ticks (8 ticks/second)
	
	-- Battery
	BatteryDrainRate = 0.05, -- per second
	BatteryRechargeRate = 0.1, -- per second
	BatteryMax = 1,
	
	-- Player
	MaxHealth = 100,
	MaxStamina = 100,
	
	-- World
	MaxObstacle = 4,
}
