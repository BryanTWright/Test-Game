local Stamina = require("../src/shared/Stamina")

local s, ran = Stamina.new(), 0
for _ = 1, 100 do
	if Stamina.step(s, true, true, 0.1) then ran += 0.1 end
end
assert(ran >= 4.9 and ran < 7, "running should be short")

local t = Stamina.new()
for _ = 1, 51 do Stamina.step(t, true, true, 0.1) end
assert(t.tired and not Stamina.step(t, true, true, 0.1), "empty meter must stop running")
for _ = 1, 30 do Stamina.step(t, false, false, 0.1) end
assert(not t.tired and Stamina.step(t, true, true, 0.1), "rest should allow running again")

local u = Stamina.new()
Stamina.step(u, true, false, 1)
assert(u.energy == 1, "standing still costs nothing")
print("stamina tests passed")
