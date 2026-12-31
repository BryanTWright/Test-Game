local Course = require("../src/shared/Course")
local Track = require("../src/shared/Track")

local wide = 0
for n = 1, 10 do
	local c = Course.get(n)
	assert(c.endAt - c.startAt > 2400, "long enough")
	local x, z = Course.sample(c, c.startAt)
	assert(math.abs(x - (n - 1) * Course.Spacing) < 1 and math.abs(z) < 1, "every start line is at z 0")
	for k = 1, Course.PerStretch do
		local s = Course.checkpoint(c, k)
		local cx, cz = Course.sample(c, s)
		local _, _, _, index, bx, bz = Track.nearest(c.points, cx, cz, true)
		assert(math.abs(Course.distance(c, index, bx, bz) - s) < 2, "distance matches the sample")
	end
	for _, p in c.points do wide = math.max(wide, math.abs(p.x - (n - 1) * Course.Spacing)) end
	local last = c.points[#c.points]
	local beyond = Track.nearest(c.points, (c.points[1].x + last.x) / 2, (c.points[1].z + last.z) / 2, true)
	assert(beyond >= 0)
end
assert(wide < Course.Spacing / 2 - 200, `stretches do not touch ({wide})`)
assert(Course.row(0) == 1 and Course.row(3) == 2 and Course.row(11) == 4 and Course.row(12) == 4)
assert(Course.Total == 12)
print("course tests passed", wide)
