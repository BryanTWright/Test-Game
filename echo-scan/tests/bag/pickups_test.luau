local Pickups = require("../../src/shared/Pickups")

local seed = 7
local function random(n)
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed // 65536 % n + 1
end
local blocked = { [1] = true, [2] = true }
for _ = 1, 50 do
	local rooms = Pickups.rooms(20, blocked, 5, random)
	assert(#rooms == 5)
	local seen = {}
	for _, r in rooms do
		assert(r >= 1 and r <= 20 and not blocked[r] and not seen[r])
		seen[r] = true
	end
end
assert(#Pickups.rooms(4, blocked, 5, random) == 2, "only as many as there are")
print("pickups tests passed")
