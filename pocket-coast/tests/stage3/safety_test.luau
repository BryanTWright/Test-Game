local Safety = require("../../src/shared/Safety")

local s = Safety.new(1, 2, 3)
local x, z, h = Safety.rescue(s)
assert(x == 1 and z == 2 and h == 3, "with nothing better, the start")
Safety.remember(s, 1, 10, 0, 0, true)
Safety.remember(s, 1.5, 15, 0, 0, true) -- too soon
Safety.remember(s, 2, 20, 0, 0, true)
Safety.remember(s, 3, 999, 0, 0, false) -- not a good spot
assert(Safety.rescue(s) == 10, "one before the newest, clear of the trouble")
Safety.remember(s, 4, 40, 0, 0, true)
assert(Safety.rescue(s) == 20)
for t = 5, 100 do Safety.remember(s, t, t, 0, 0, true) end
assert(#s.history <= 2, "old spots are not kept")
assert(Safety.rescue(s) == 99)
print("safety tests passed")
