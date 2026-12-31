local Cars = require("../../src/shared/Cars")

assert(#Cars.List == 10)
local kinds, ids = {}, {}
for _, c in Cars.List do
	assert(not ids[c.id] and #c.name > 0, c.name)
	ids[c.id] = true
	kinds[c.kind] = (kinds[c.kind] or 0) + 1
	assert(c.top >= 65 and c.top <= 120, c.name)
	assert(c.accel >= 20 and c.accel <= 80 and c.brake >= 60 and c.brake <= 160, c.name)
	assert(c.turn >= 1.2 and c.turn <= 2.8 and c.grip >= 6 and c.grip <= 18, c.name)
	assert(c.offroad >= 0.3 and c.offroad <= 1 and c.weight >= 1 and c.weight <= 8, c.name)
	assert(c.charge >= 0.8 and c.charge <= 2.4 and c.boost >= 1 and c.boost <= 2.4, c.name)
	assert(Cars.get(c.id) == c)
end
for _, k in { "street", "baja", "exotic", "gt", "semi" } do assert(kinds[k] == 2, k) end
assert(Cars.get("nothing") == nil)

-- Each is the best of all at something.
local function best(field, low)
	local b = Cars.List[1]
	for _, c in Cars.List do
		if (not low and c[field] > b[field]) or (low and c[field] < b[field]) then b = c end
	end
	return b.name
end
assert(best("charge", true) == "Midnight Tuner", "charge is seconds to fill: lowest is fastest")
assert(best("top") == "Solstice" and best("boost") == "Comet" and best("grip") == "Apex GT")
assert(best("weight") == "Big Mule" and best("offroad") == "Dune Hopper")
for _, c in Cars.List do
	if c.kind == "baja" then assert(c.offroad >= 0.9) elseif c.kind ~= "semi" then assert(c.offroad <= 0.6) end
end
print("cars tests passed")
