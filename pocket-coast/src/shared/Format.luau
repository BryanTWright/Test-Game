-- Times on screen: clocks, countdowns and gaps between racers.
-- No Roblox objects, so it can be tested by itself.
local Format = {}

-- "1:05.20": minutes, seconds and hundredths.
function Format.clock(seconds)
	local centis = math.floor(seconds * 100 + 0.5)
	local minutes = centis // 6000
	local secs = (centis % 6000) // 100
	local hundredths = centis % 100
	return string.format("%d:%02d.%02d", minutes, secs, hundredths)
end

-- Whole seconds, rounded up, never below zero.
function Format.countdown(seconds)
	return tostring(math.max(0, math.ceil(seconds)))
end

-- A gap to the car ahead or behind, always with a sign: "+1.25" or "-0.40".
function Format.gap(seconds)
	local sign = if seconds < 0 then "-" else "+"
	return sign .. string.format("%.2f", math.abs(seconds))
end

return Format
