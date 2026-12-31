-- The ten stretches of the fork pyramid, in order: 1, then 2-3, 4-6, 7-10.
-- Each is a list of pieces for Road.build. Later rows twist more, and the
-- right side of each row twists more than the left. No Roblox objects, so it
-- can be tested by itself.
local Stretches = {}

-- An S-curve stretch: a straight, then cycles of turn, straight, turn back,
-- straight, then a straight. The heading never strays more than `first` from
-- straight ahead, so the road never loops back on itself.
local function zigzag(first, straight, radius, cycles)
	local pieces = { { "straight", 200 } }
	for _ = 1, cycles do
		table.insert(pieces, { "turn", first, radius })
		table.insert(pieces, { "straight", straight })
		table.insert(pieces, { "turn", -first, radius })
		table.insert(pieces, { "straight", straight })
	end
	table.insert(pieces, { "straight", 200 })
	return pieces
end

Stretches.List = {
	{ name = "Sunny Towel", pieces = zigzag(35, 260, 110, 4) },
	{ name = "Boardwalk Breeze", pieces = zigzag(-40, 240, 110, 4) },
	{ name = "Gull Wing Curve", pieces = zigzag(45, 230, 100, 4) },
	{ name = "Pebble Lane", pieces = zigzag(-35, 240, 110, 4) },
	{ name = "Rock Pool Weave", pieces = zigzag(45, 220, 100, 5) },
	{ name = "Shingle Bend", pieces = zigzag(-50, 210, 95, 5) },
	{ name = "Garden Gate", pieces = zigzag(40, 230, 110, 5) },
	{ name = "Petal Weave", pieces = zigzag(-48, 220, 100, 5) },
	{ name = "Hose Tunnel Run", pieces = zigzag(55, 200, 90, 5) },
	{ name = "Lighthouse Zigzag", pieces = zigzag(-58, 160, 85, 6) },
}

return Stretches
