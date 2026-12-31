local Drive = require("../src/shared/Drive")
local Track = require("../src/shared/Track")
local f = Drive.Feel

local function run(car, input, seconds, sand)
	for _ = 1, math.floor(seconds * 60) do Drive.step(car, input, 1 / 60, sand) end
end
local gas = { throttle = 1, steer = 0, drift = false }

local car = Drive.new(0, 0, 0)
run(car, gas, 5)
assert(math.abs(Drive.speed(car) - f.TopSpeed) < 0.5, "reaches top speed and no more")
assert(car.z < -100 and math.abs(car.x) < 0.01, "heading 0 drives toward -Z")
run(car, { throttle = -1, steer = 0, drift = false }, 0.8)
assert(Drive.speed(car) < 3, "brakes stop it quickly")

local still = Drive.new(0, 0, 0)
run(still, { throttle = 0, steer = 1, drift = false }, 1)
assert(still.heading == 0, "no turning on the spot")

local right = Drive.new(0, 0, 0)
run(right, gas, 2)
run(right, { throttle = 1, steer = 1, drift = false }, 0.5)
assert(right.heading < -0.5 and right.x > 0, "positive steer turns right")

local drift = Drive.new(0, 0, 0)
run(drift, gas, 3)
run(drift, { throttle = 1, steer = 1, drift = true }, 1.2)
assert(drift.drifting and drift.charge > 0.6)
local _, _, rx, rz = Drive.axes(drift.heading)
assert(math.abs(drift.vx * rx + drift.vz * rz) > 15, "a drift slides")
run(drift, gas, 1)
assert(drift.charge == 0 and Drive.speed(drift) > f.TopSpeed, "letting go of a drift boosts")
run(drift, gas, 4)
assert(Drive.speed(drift) < f.TopSpeed + 1, "and the boost wears off")

local sand = Drive.new(0, 0, 0)
run(sand, gas, 4, true)
assert(Drive.speed(sand) <= f.SandSpeed + 0.5, "sand is slow")

local points = Track.points()
assert(#points > 100)
for i, a in points do
	local b = points[i % #points + 1]
	assert((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 < 15 * 15, "no gaps, including the join")
end
local lost = Drive.new(-200, 0, 0)
lost.vx = -50
local onSand, hit = Track.keepIn(points, lost)
assert(onSand and hit and lost.vx > 0, "the edge bounces you back")
assert(Track.nearest(points, lost.x, lost.z) <= Track.WallHalf + 0.01)
print("drive tests passed")
