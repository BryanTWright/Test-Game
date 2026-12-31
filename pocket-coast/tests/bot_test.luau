-- A plain computer driver (no drifting) must beat the clock on every stretch.
local Course = require("../src/shared/Course")
local Drive = require("../src/shared/Drive")
local Track = require("../src/shared/Track")

local worst = 0
for n = 1, 10 do
	local c = Course.get(n)
	local x, z, h = Course.sample(c, c.startAt)
	local car = Drive.new(x, z, h)
	local t, s, sand, hits, k, lastAt = 0, c.startAt, false, 0, 1, 0
	while s < c.endAt do
		local ax, az = Course.sample(c, math.min(s + 45, c.along[#c.along]))
		local want = math.atan2(-(ax - car.x), -(az - car.z))
		local off = (want - car.heading + math.pi) % (2 * math.pi) - math.pi
		local input = { throttle = 1, steer = math.clamp(-off * 3, -1, 1), drift = false }
		for _ = 1, 2 do
			Drive.step(car, input, 1 / 120, sand)
			local hit
			sand, hit = Track.keepIn(c.points, car, true)
			if hit then hits += 1 end
		end
		t += 1 / 60
		local _, _, _, i, bx, bz = Track.nearest(c.points, car.x, car.z, true)
		s = Course.distance(c, i, bx, bz)
		if s >= Course.checkpoint(c, k) then
			worst = math.max(worst, t - lastAt)
			lastAt, k = t, k + 1
		end
		assert(t < 120, `stretch {n}: stuck`)
	end
	print(`stretch {n}: {math.floor(t)} s, edge hits {hits}`)
end
assert(worst < Course.BonusSeconds, `the slowest third takes {worst} s, more than the bonus gives back`)
print("bot tests passed, slowest third", worst)
