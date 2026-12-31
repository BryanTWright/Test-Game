local Paints = require("../../src/shared/Paints")

assert(#Paints.Colours == 12 and #Paints.Trails == 6)
local ids = {}
for kind, list in { paint = Paints.Colours, trail = Paints.Trails } do
	local free = 0
	for _, item in list do
		assert(item.kind == kind and #item.name > 0 and #item.name <= 20)
		assert(not ids[item.id], `two items called {item.id}`)
		ids[item.id] = true
		assert(item.price >= 0 and item.price <= 500)
		if item.price == 0 then free += 1 end
		assert(#item.rgb == 3)
		for _, v in item.rgb do assert(v >= 0 and v <= 255) end
	end
	assert(free == 1, `one free {kind} to start with`)
end
print("paints tests passed")
