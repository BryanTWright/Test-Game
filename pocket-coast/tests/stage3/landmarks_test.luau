local Landmarks = require("../../src/shared/Landmarks")

local shapes = { block = true, ball = true, cylinder = true, wedge = true }
for _, id in { "lighthouse", "arch-bridge", "great-wall", "cactus", "torii-gate", "palm-tree", "skyscraper", "mountain" } do
	local mark = Landmarks.get(id)
	assert(mark and #mark.parts >= 4 and #mark.parts <= 40, id)
	local top = 0
	for _, p in mark.parts do
		assert(shapes[p.shape], id)
		assert(#p.size == 3 and #p.at == 3 and #p.rgb == 3, id)
		for _, v in p.size do assert(v > 0 and v <= 300, id) end
		for _, v in p.rgb do assert(v >= 0 and v <= 255, id) end
		assert(p.at[2] - p.size[2] / 2 >= -0.01 or p.shape == "cylinder", `{id} goes below the ground`)
		top = math.max(top, p.at[2] + p.size[2] / 2)
	end
	assert(top >= 12, `{id} is too small to see from a car`)
end
print("landmarks tests passed")
