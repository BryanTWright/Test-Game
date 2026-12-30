-- Crew roles. Data only: nothing in the game uses the numbers yet (see H11).
local Roles = {}

Roles.List = {
	{ key = "medic", name = "Medic", about = "Frees a teammate in 2 seconds, not 3.", RescueHold = 2 },
	{ key = "scout", name = "Scout", about = "Scans 25% further.", ScanRange = 1.25 },       -- times the normal range
	{ key = "engineer", name = "Engineer", about = "Scanner battery refills 25% faster.", Recharge = 1.25 }, -- times the normal speed
}

-- How many of each role one crew can have. Explorer has no limit.
local LIMITS = { Explorer = math.huge, Hybrid = 2, Scary = 1 }

function Roles.find(key)
	for _, role in Roles.List do
		if role.key == key then return role end
	end
	return nil
end

function Roles.limit(mode)
	return LIMITS[mode] or 1
end

return Roles
