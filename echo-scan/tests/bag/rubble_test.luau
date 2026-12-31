local Rubble = require("../../src/shared/Rubble")

local seed = 3
local function random()
	seed = (seed * 1103515245 + 12345) % 2147483648
	return (seed // 65536) / 32768
end
for _ = 1, 200 do
	local list = Rubble.pieces(16, random)
	assert(#list >= 3 and #list <= 7)
	for _, p in list do
		local far = math.max(math.abs(p.x), math.abs(p.z))
		assert(far >= 16 * 0.3 and far <= 7, `not beside a wall: {far}`)
		assert(p.size >= 0.4 and p.size <= 1.6 and p.turn >= 0 and p.turn <= 2 * math.pi)
	end
end
print("rubble tests passed")
