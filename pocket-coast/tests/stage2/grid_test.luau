local Grid = require("../../src/shared/Grid")
local function near(a, b) return math.abs(a - b) < 0.01 end

-- Two cars a row, 12 apart side to side, rows 14 apart, behind the start line.
local x1, z1 = Grid.slot(1, 0, 0, 0)
local x2, z2 = Grid.slot(2, 0, 0, 0)
assert(near(x1, -6) and near(x2, 6) and near(z1, 10) and near(z2, 10), "heading 0: behind is +Z")
local _, z3 = Grid.slot(3, 0, 0, 0)
local _, z8 = Grid.slot(8, 0, 0, 0)
assert(near(z3, 24) and near(z8, 52))
-- Turned a quarter turn right (heading -90 degrees), you face +X.
local x, z = Grid.slot(1, 0, 0, -math.pi / 2)
assert(near(x, -10) and near(z, -6))
print("grid tests passed")
