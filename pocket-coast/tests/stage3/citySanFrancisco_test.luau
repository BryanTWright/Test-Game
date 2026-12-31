local city = require("../../src/shared/CitySanFrancisco")
local check = require("../cityrules")

check(city, "san-francisco", { salesforce = 326, transamerica = 260, ["golden-gate-north"] = 227, ["golden-gate-south"] = 227, coit = 64 })
print("CitySanFrancisco tests passed")
