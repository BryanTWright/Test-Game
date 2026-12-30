-- Crew roles, picked at the training camp. Never sold. No Roblox objects, so it can be tested.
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

-- One of a role's numbers, or the normal value if the role does not change it.
function Roles.value(key, number, normal)
	local role = Roles.find(key)
	return role and role[number] or normal
end

-- picks is what each crew member asked for, in the order they boarded.
-- Returns what each one gets. "" means no role, which is always allowed.
function Roles.assign(picks, limit)
	local used, out = {}, {}
	for i, key in picks do
		local count = used[key] or 0
		if Roles.find(key) and count < limit then
			used[key] = count + 1
			out[i] = key
		else
			out[i] = ""
		end
	end
	return out
end

return Roles
