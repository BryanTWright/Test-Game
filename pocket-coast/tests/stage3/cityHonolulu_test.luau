local city = require("../../src/shared/CityHonolulu")
local check = require("../cityrules")

local named = check(city, "honolulu", { ["diamond-head"] = 232, ["aloha-tower"] = 56 })
for _, b in city.buildings do
	if b.name ~= "diamond-head" then
		local h = 0
		for _, t in b.tiers do h += t.h end
		assert(h <= 70, "Honolulu is low: nothing over 140 m")
	end
end
assert(named["diamond-head"])
print("CityHonolulu tests passed")
