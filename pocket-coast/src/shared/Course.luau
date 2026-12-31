-- Where each of the ten stretches sits in the world, and how far along one you are.
-- No Roblox objects, so it can be tested by itself.
local Road = require("./Road")
local Stretches = require("./Stretches")
local Arctic = require("./Arctic") -- stretches 11 to 13

local Course = {}

Course.Spacing = 4000     -- each stretch has its own patch of coast, this far apart
Course.LeadIn = 110       -- road behind the start line, for the grid
Course.LeadOut = 120      -- road past the fork line
Course.PerStretch = 3     -- checkpoints in each stretch, the last one is the fork
Course.Rows = 4
Course.StartSeconds = 25
Course.BonusSeconds = 16  -- for each checkpoint
Course.ForkWarning = 450  -- studs before a fork when the signs show

local built = {}

function Course.get(n)
	if built[n] then return built[n] end
	local stretch = Stretches.List[n] or Arctic[n - 10]
	local pieces = table.clone(stretch.pieces)
	table.insert(pieces, 1, { "straight", Course.LeadIn })
	table.insert(pieces, { "straight", Course.LeadOut })
	local points = Road.build(pieces, (n - 1) * Course.Spacing, Course.LeadIn, 0)
	local along = { 0 }
	for i = 2, #points do
		local dx, dz = points[i].x - points[i - 1].x, points[i].z - points[i - 1].z
		along[i] = along[i - 1] + math.sqrt(dx * dx + dz * dz)
	end
	local course = {
		number = n, name = stretch.name, points = points, along = along,
		startAt = Course.LeadIn, endAt = along[#points] - Course.LeadOut,
	}
	built[n] = course
	return course
end

-- The spot s studs along the road: x, z and the heading there.
function Course.sample(course, s)
	local p, along = course.points, course.along
	local i = 1
	while i < #p - 1 and along[i + 1] < s do i += 1 end
	local a, b = p[i], p[i + 1]
	local t = math.clamp((s - along[i]) / (along[i + 1] - along[i]), 0, 1)
	return a.x + (b.x - a.x) * t, a.z + (b.z - a.z) * t, math.atan2(-(b.x - a.x), -(b.z - a.z))
end

-- How far along the road a spot is. index is the piece Track.nearest found.
function Course.distance(course, index, bx, bz)
	local a = course.points[index]
	return course.along[index] + math.sqrt((bx - a.x) ^ 2 + (bz - a.z) ^ 2)
end

-- Where checkpoint k (1 to PerStretch) of a stretch is.
function Course.checkpoint(course, k)
	return course.startAt + (course.endAt - course.startAt) * k / Course.PerStretch
end

-- The stretch a run is on after number checkpoints are passed (the last one stays).
function Course.row(number)
	return math.min(Course.Rows, number // Course.PerStretch + 1)
end

Course.Total = Course.Rows * Course.PerStretch

return Course
