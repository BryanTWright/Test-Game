-- A safety net for drivers: remember good spots, and rescue to the one
-- before the newest, so anything impossible sends you back to somewhere
-- safe. No Roblox objects, so it can be tested by itself.
local Safety = {}

function Safety.new(x, z, heading)
	return { history = { { x = x, z = z, heading = heading } }, lastTime = nil }
end

-- Keep a good spot, at most once a second. Bad spots are never kept.
function Safety.remember(s, t, x, z, heading, ok)
	if not ok then return end
	if s.lastTime and t - s.lastTime < 1 then return end
	table.insert(s.history, { x = x, z = z, heading = heading })
	s.lastTime = t
	if #s.history > 2 then table.remove(s.history, 1) end -- only the last two are ever used
end

-- The spot one before the newest good one, or the start if there is none.
function Safety.rescue(s)
	local spot = s.history[#s.history - 1] or s.history[1]
	return spot.x, spot.z, spot.heading
end

return Safety
