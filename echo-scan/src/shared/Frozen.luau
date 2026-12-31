-- When a Stiller is frozen, and which Stillers are near enough to freeze.
-- No Roblox objects, so it can be tested by itself.
local Frozen = {}

function Frozen.new()
	return { expiry = {} }
end

-- Freeze an id for seconds from now. A shorter freeze never cuts a longer one.
function Frozen.freeze(f, id, now, seconds)
	local ends = now + seconds
	if not f.expiry[id] or ends > f.expiry[id] then
		f.expiry[id] = ends
	end
end

function Frozen.isFrozen(f, id, now)
	return f.expiry[id] ~= nil and now < f.expiry[id]
end

-- The ids in a list of { id, x, z } within radius of (x, z).
function Frozen.near(list, x, z, radius)
	local ids = {}
	for _, entry in list do
		local dx, dz = entry.x - x, entry.z - z
		if dx * dx + dz * dz <= radius * radius then
			table.insert(ids, entry.id)
		end
	end
	return ids
end

return Frozen
