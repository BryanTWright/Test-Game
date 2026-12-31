-- The three Arctic stretches, as pieces for Road.build. No Roblox objects.
local function weave(angle, straight, radius, cycles)
	local pieces = { { "straight", 180 } }
	for _ = 1, cycles do
		table.insert(pieces, { "turn", angle, radius })
		table.insert(pieces, { "straight", straight })
		table.insert(pieces, { "turn", -angle, radius })
		table.insert(pieces, { "straight", straight })
	end
	table.insert(pieces, { "straight", 180 })
	return pieces
end

return {
	{ name = "Husky Trail", pieces = weave(30, 130, 140, 3) },
	{ name = "Frozen Fjord", pieces = weave(-45, 200, 120, 4) },
	{ name = "North Pole Run", pieces = weave(40, 170, 110, 4) },
}
