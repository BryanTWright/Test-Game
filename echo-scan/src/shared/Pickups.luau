-- Picking rooms for pickups: distinct, and never in a blocked room.
-- No Roblox objects, so it can be tested by itself.
local Pickups = {}

-- `wanted` different room numbers from 1 to `total`, none in `blocked`
-- (blocked[room] == true). `random(n)` returns 1 to n. Fewer if there is
-- not enough room.
function Pickups.rooms(total, blocked, wanted, random)
	local available = {}
	for room = 1, total do
		if not blocked[room] then
			table.insert(available, room)
		end
	end
	local rooms = {}
	while #rooms < wanted and #available > 0 do
		local pick = random(#available)
		table.insert(rooms, available[pick])
		table.remove(available, pick)
	end
	return rooms
end

return Pickups
