local city = require("../../src/shared/CityBeijing")
local check = require("../cityrules")

check(city, "beijing", { ["citic-tower"] = 528, cctv = 234, ["temple-of-heaven"] = 38 })
print("CityBeijing tests passed")
