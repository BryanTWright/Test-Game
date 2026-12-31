local Glyphs = require("../../src/shared/Glyphs")

assert(#Glyphs.List >= 8)
local names = {}
for _, g in Glyphs.List do
	assert(#g.name > 0 and not names[g.name], g.name)
	names[g.name] = true
	assert(#g.lines >= 3 and #g.lines <= 12, g.name)
	for _, l in g.lines do
		assert(#l == 4)
		for _, v in l do assert(v >= -1 and v <= 1, g.name) end
		assert((l[3] - l[1]) ^ 2 + (l[4] - l[2]) ^ 2 >= 0.15 ^ 2, g.name)
	end
end
print("glyphs tests passed")
