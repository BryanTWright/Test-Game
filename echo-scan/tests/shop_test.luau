local Shop = require("../src/shared/Shop")

local seen = {}
for _, item in Shop.Items do
	assert(not seen[item.key], "two items share a key")
	seen[item.key] = true
	assert(item.price >= 5 and item.price <= 500, "price outside 5 to 500: " .. item.name)
	assert(item.kind == "use" or item.kind == "pass")
	assert(item.kind == "pass" or item.perRound > 0, "consumables need a per-round limit")
	assert(Shop.find(item.key) == item)
end
print("shop tests passed")
