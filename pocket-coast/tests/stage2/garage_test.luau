local Garage = require("../../src/shared/Garage")
local red = { id = "red", kind = "paint", price = 100 }
local blue = { id = "blue", kind = "paint", price = 500 }

local g = Garage.new(0)
assert(Garage.earn(g, 1, true) == 100 and g.coins == 100)
assert(Garage.earn(g, 8, true) == 20 and Garage.earn(g, 2, false) == 10, "not finishing still pays a little")
assert(g.coins == 130)
assert(not Garage.equip(g, red), "not yours yet")
assert(not Garage.buy(g, blue) and g.coins == 130, "cannot afford it")
assert(Garage.buy(g, red) and g.coins == 30)
assert(not Garage.buy(g, red) and g.coins == 30, "never charged twice")
assert(Garage.equip(g, red) and g.wearing.paint == "red")
print("garage tests passed")
