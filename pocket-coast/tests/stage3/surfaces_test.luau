local Surfaces = require("../../src/shared/Surfaces")
local low = { top = 100, offroad = 0.4, kind = "exotic" }
local truck = { top = 80, offroad = 1, kind = "baja" }
local function near(a, b) return math.abs(a - b) < 0.01 end

assert(near(Surfaces.speed(low, "road"), 100) and near(Surfaces.speed(low, "sand"), 40))
assert(near(Surfaces.speed(low, "dirt"), 70) and near(Surfaces.speed(low, "rough"), 20))
for _, s in { "road", "sand", "dirt", "rough" } do assert(near(Surfaces.speed(truck, s), 80), s) end
print("surfaces tests passed")
