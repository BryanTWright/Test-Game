local Tour = require("../src/shared/Tour")
local Routes = require("../src/shared/Routes")
local Course = require("../src/shared/Course")
local Drive = require("../src/shared/Drive")
local Track = require("../src/shared/Track")

assert(Tour.kind("arctic") == "arctic" and Tour.kind("junk") == "beach" and Tour.kind(nil) == "beach")
assert(Tour.total("arctic") == 9 and Tour.total("beach") == 12)
local r = Routes.new()
assert(Tour.stretch("arctic", r, 0) == 11 and Tour.stretch("arctic", r, 3) == 12 and Tour.stretch("arctic", r, 9) == 13)
assert(Tour.stretch("beach", r, 0) == 1)
assert(not Tour.done("arctic", r, 8) and Tour.done("arctic", r, 9))
assert(Tour.vehicle(11) == "sled" and Tour.vehicle(12) == "snowmobile" and Tour.vehicle(1) == nil)

-- A plain driver, on a snowy (slippery) day, beats the clock on every Arctic stretch.
local base = table.clone(Drive.Feel)
for _, n in Tour.Arctic do
	for key, value in base do Drive.Feel[key] = value end
	for key, value in Tour.feel(Tour.vehicle(n)) do Drive.Feel[key] = value end
	Drive.Feel.GripScale = 0.6
	local c = Course.get(n)
	local x, z, h = Course.sample(c, c.startAt)
	local car = Drive.new(x, z, h)
	local t, s, sand, k, lastAt, worst, hits = 0, c.startAt, false, 1, 0, 0, 0
	while s < c.endAt do
		local ax, az = Course.sample(c, math.min(s + 45, c.along[#c.along]))
		local off = (math.atan2(-(ax - car.x), -(az - car.z)) - car.heading + math.pi) % (2 * math.pi) - math.pi
		for _ = 1, 2 do
			Drive.step(car, { throttle = 1, steer = math.clamp(-off * 3, -1, 1), drift = false }, 1 / 120, sand)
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
	assert(worst < Course.BonusSeconds - 1, `stretch {n}: a third takes {worst} s`)
	print(`arctic stretch {n}: {math.floor(t)} s, slowest third {math.floor(worst)}, edge hits {hits}`)
end
print("tour tests passed")
