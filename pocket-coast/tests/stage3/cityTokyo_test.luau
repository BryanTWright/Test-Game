local city = require("../../src/shared/CityTokyo")
local check = require("../cityrules")

check(city, "tokyo", { skytree = 634, ["tokyo-tower"] = 333, ["mori-tower"] = 238 })
print("CityTokyo tests passed")
