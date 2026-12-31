local Road = require("../../src/shared/Road")
local function near(a, b) return math.abs(a - b) < 0.5 end

local p, x, z, h = Road.build({ { "straight", 100 } }, 0, 0, 0)
assert(near(x, 0) and near(z, -100) and near(h, 0), "heading 0 goes toward -Z")
assert(near(p[1].x, 0) and near(p[1].z, 0) and near(p[#p].z, -100), "starts and ends on the road")

local _, rx, rz, rh = Road.build({ { "turn", 90, 100 } }, 0, 0, 0)
assert(near(rx, 100) and near(rz, -100) and near(rh, -math.pi / 2), "positive degrees turns right")
local _, lx, lz = Road.build({ { "turn", -90, 100 } }, 0, 0, 0)
assert(near(lx, -100) and near(lz, -100), "negative turns left")

local all = Road.build({ { "straight", 60 }, { "turn", 45, 80 }, { "straight", 60 } }, 5, 5, 1)
for i = 2, #all do
	local d = math.sqrt((all[i].x - all[i - 1].x) ^ 2 + (all[i].z - all[i - 1].z) ^ 2)
	assert(d > 0.5 and d <= 8, "points 0.5 to 8 studs apart, with no doubles at the joins")
end
print("road tests passed")
