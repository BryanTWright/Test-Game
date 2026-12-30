local SculptRay = require("../src/shared/SculptRay")

-- One flat triangle in front of us: hit inside it, miss outside it.
local one = SculptRay.build({ v = "-100 -100 0 100 -100 0 0 100 0", f = "1 2 3 2" })
local distance, shade = SculptRay.cast(one, 0, 0, -5, 0, 0, 1)
assert(math.abs(distance - 5) < 1e-6 and shade == 2)
assert(SculptRay.cast(one, 3, 0, -5, 0, 0, 1) == nil)
assert(SculptRay.cast(one, 0, 0, 5, 0, 0, 1) == nil, "nothing behind the ray")

for _, name in { "ShroudRest", "ShroudAwake", "ShroudLobby" } do
	local data = require("../src/shared/" .. name)
	local triangles = SculptRay.decode(data)
	assert(#triangles > 1000, name)
	for _, t in triangles do
		assert(t.shade >= 1 and t.shade <= 6, name)
		for i = 1, 9 do assert(t[i] and math.abs(t[i]) < 7, name) end
	end
	local tree = SculptRay.build(data)
	-- A ray straight at its middle must hit, and one far to the side must miss.
	assert(SculptRay.cast(tree, 0, -1, -20, 0, 0, 1), name)
	assert(SculptRay.cast(tree, 9, -1, -20, 0, 0, 1) == nil, name)
end
print("shroud tests passed")
