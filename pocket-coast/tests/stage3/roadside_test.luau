local Roadside = require("../../src/shared/Roadside")

local seed = 5
local function random()
	seed = (seed * 1103515245 + 12345) % 2147483648
	return (seed // 65536) / 32768
end
local spots = Roadside.spots(2000, 80, random)
assert(#spots >= 20, "a road should not look empty")
local last = {}
table.sort(spots, function(a, b) return a.along < b.along end)
for _, s in spots do
	assert(s.side == -1 or s.side == 1)
	assert(s.along >= 0 and s.along <= 2000 and s.out >= 34 and s.out <= 90 and s.turn >= 0 and s.turn <= 2 * math.pi)
	if last[s.side] then assert(s.along - last[s.side] >= 79.99, "too close together") end
	last[s.side] = s.along
end
print("roadside tests passed")
