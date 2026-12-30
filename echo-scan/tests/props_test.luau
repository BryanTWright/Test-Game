local Props = require("../src/shared/Props")
local Layout = require("../src/shared/Layout")
local Config = require("../src/shared/Config")

assert(#Props.Zones == #Layout.Zones, "every area needs obstacles")
local half = Layout.MaxObstacle / 2
for _, zone in Props.Zones do
	assert(#zone > 0)
	for _, prop in zone do
		for _, p in prop.pieces do
			local shape, x, y, z, w, h, d = p[1], p[2], p[3], p[4], p[5], p[6], p[7]
			assert(shape == "box" or shape == "pillar" or shape == "ball", prop.name)
			-- A little slack for leaning pieces, so walkways stay clear.
			assert(math.abs(x) + w / 2 <= half + 0.2 and math.abs(z) + d / 2 <= half + 0.2, "too wide: " .. prop.name)
			assert(y - h / 2 > -0.3 and y + h / 2 < Config.WallHeight, "too tall or sunk: " .. prop.name)
		end
	end
end
print("props tests passed")
