local Road = require("../../src/shared/Road")
local Stretches = require("../../src/shared/Stretches")

assert(#Stretches.List == 10, "one for each place in the pyramid")
for n, stretch in Stretches.List do
	assert(#stretch.name > 0)
	local length = 0
	for _, piece in stretch.pieces do
		if piece[1] == "straight" then
			length += piece[2]
		else
			assert(piece[1] == "turn" and math.abs(piece[2]) <= 120 and piece[3] >= 70, `stretch {n}: gentle enough`)
			length += math.rad(math.abs(piece[2])) * piece[3]
		end
	end
	assert(length >= 2500 and length <= 3600, `stretch {n}: {length} studs, want 2500 to 3600`)
	-- The road must never come near itself.
	local p = Road.build(stretch.pieces, 0, 0, 0)
	for i = 1, #p, 3 do
		for j = i + 40, #p, 3 do
			assert((p[i].x - p[j].x) ^ 2 + (p[i].z - p[j].z) ^ 2 > 70 * 70, `stretch {n} comes too close to itself`)
		end
	end
end
print("stretches tests passed")
