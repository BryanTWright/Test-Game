-- The start grid: two cars a row, 12 studs apart side to side, rows 14 studs
-- apart, behind the start line. No Roblox objects, so it can be tested by itself.
local Grid = {}

-- Forward is (-sin h, -cos h) for (x, z) and right is (cos h, -sin h).
-- Slot i is car i of 8, counting from the front row.
function Grid.slot(i, x, z, heading)
	local fx, fz = -math.sin(heading), -math.cos(heading)
	local rx, rz = math.cos(heading), -math.sin(heading)
	local along = -10 - ((i - 1) // 2) * 14 -- behind the line
	local side = if i % 2 == 1 then -6 else 6
	return x + fx * along + rx * side, z + fz * along + rz * side
end

return Grid
