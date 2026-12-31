local Ghost = require("../../src/shared/Ghost")
local function near(a, b) return math.abs(a - b) < 0.001 end

local g = Ghost.new()
assert(Ghost.at(g, 0) == nil, "nothing recorded yet")
for i = 0, 100 do Ghost.record(g, i / 100, i, -i, 0) end
assert(#g.samples <= 11 and #g.samples >= 9, "at most one sample every tenth of a second")
local x, z = Ghost.at(g, 0.55)
assert(math.abs(x - 55) < 1 and math.abs(z + 55) < 1, "fills the gaps")
assert(Ghost.at(g, -5) == 0, "before the start: the first spot")
assert(Ghost.at(g, 99) == g.samples[#g.samples].x, "after the end: the last spot")

local h = Ghost.new()
Ghost.record(h, 0, 0, 0, math.pi - 0.1)
Ghost.record(h, 1, 0, 0, -math.pi + 0.1)
local _, _, heading = Ghost.at(h, 0.5)
assert(near(math.cos(heading), -1), "turns the short way round")
print("ghost tests passed")
