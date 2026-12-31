local city = require("../../src/shared/CityNewYork")
local check = require("../cityrules")

check(city, "new-york", { ["one-world-trade"] = 541, ["empire-state"] = 443, chrysler = 319, flatiron = 87, liberty = 93 })
print("CityNewYork tests passed")
