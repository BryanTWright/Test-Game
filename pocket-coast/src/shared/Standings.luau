-- Race places. No Roblox objects, so it can be tested by itself.
local Standings = {}

-- A new list in race order: finished first, fastest first; then the most
-- checkpoints; then the nearest to the next one. The given list is left alone.
function Standings.order(racers)
	local order = {}
	for _, racer in racers do table.insert(order, racer) end
	table.sort(order, function(a, b)
		if a.finished ~= b.finished then return a.finished end
		if a.finished then return a.time < b.time end
		if a.passed ~= b.passed then return a.passed > b.passed end
		return a.toNext < b.toNext
	end)
	return order
end

function Standings.place(n)
	if n == 1 then return "1st" end
	if n == 2 then return "2nd" end
	if n == 3 then return "3rd" end
	return string.format("%dth", n)
end

return Standings
