-- Rules for hiding places. No Roblox objects, so it can be tested by itself.
-- One player at a time, for a short while, then the place needs a rest.
local Hiding = {}

-- Picks rooms for hiding places: returns { [room] = corner number }.
-- Never the first room (the start) or the last (the exit).
-- pick(k) must return a whole number from 1 to k.
function Hiding.rooms(n, corners, oneIn, pick)
	local out = {}
	for room = 2, n * n - 1 do
		if pick(oneIn) == 1 then out[room] = pick(corners) end
	end
	return out
end

function Hiding.new()
	return { player = nil, leaveAt = 0, readyAt = 0, found = {} }
end

function Hiding.ready(place, now)
	return place.player == nil and now >= place.readyAt
end

-- You can only use a place you have scanned yourself.
function Hiding.canEnter(place, player, now)
	return place.found[player] == true and Hiding.ready(place, now)
end

function Hiding.enter(place, player, now, seconds)
	if not Hiding.canEnter(place, player, now) then return false end
	place.player = player
	place.leaveAt = now + seconds
	return true
end

function Hiding.secondsLeft(place, now)
	if place.player == nil then return 0 end
	return math.max(0, math.ceil(place.leaveAt - now))
end

function Hiding.leave(place, now, cooldown)
	if place.player == nil then return end
	place.player = nil
	place.readyAt = now + cooldown
end

return Hiding
