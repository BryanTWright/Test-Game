local Layout = require("../src/shared/Layout")

local seen = {}
for x = 1, 13 do
	for y = 1, 13 do seen[Layout.zone(13, x, y)] = true end
end
for i = 1, #Layout.Zones do assert(seen[i], "a zone has no rooms") end

for _, corner in Layout.corners() do
	for _, value in corner do
		assert(math.abs(value) - Layout.MaxObstacle / 2 >= 2.5, "obstacle blocks a walkway")
		assert(math.abs(value) + Layout.MaxObstacle / 2 <= 7.5, "obstacle goes into a wall")
	end
end
print("layout tests passed")
