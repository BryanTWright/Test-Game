local Boat = require("../../src/shared/Boat")
local function run(b, throttle, steer, seconds)
	for _ = 1, math.floor(seconds * 60) do Boat.step(b, throttle, steer, 1 / 60) end
end
local function speed(b) return math.sqrt(b.vx ^ 2 + b.vz ^ 2) end

local b = Boat.new(0, 0, 0)
run(b, 0, 1, 1)
assert(b.heading == 0, "no turning when still")
run(b, 1, 0, 1)
assert(speed(b) < 40, "slow to get going")
run(b, 1, 0, 9)
assert(math.abs(speed(b) - 60) < 1 and b.z < -200 and math.abs(b.x) < 0.01)
run(b, 1, 1, 0.5)
assert(b.heading < -0.2, "positive steer turns right")
local slide = math.abs(b.vx * math.cos(b.heading) - b.vz * math.sin(b.heading))
assert(slide > 3, "it slides on the water")
run(b, 0, 0, 12)
assert(speed(b) < 5, "coasts to a stop")
print("boat tests passed")
