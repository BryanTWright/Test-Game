-- The test loop: a smooth closed road through a few corner points.
-- No Roblox objects, so it can be tested by itself.
local Track = {}

Track.RoadHalf = 17 -- road, then sand, then the edge you bounce off
Track.WallHalf = 27

local CORNERS = {
	{ 0, 0 }, { 0, -220 }, { 60, -330 }, { 200, -340 }, { 280, -250 }, { 210, -160 },
	{ 260, -60 }, { 390, -40 }, { 420, 90 }, { 320, 180 }, { 150, 130 }, { 40, 150 },
}

local function spline(p0, p1, p2, p3, t)
	local t2, t3 = t * t, t * t * t
	return 0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (3 * p1 - p0 - 3 * p2 + p3) * t3)
end

-- Points along the middle of the road, a few studs apart, going round once.
function Track.points()
	local out, n = {}, #CORNERS
	for i = 1, n do
		local a, b, c, d = CORNERS[(i - 2) % n + 1], CORNERS[i], CORNERS[i % n + 1], CORNERS[(i + 1) % n + 1]
		local length = math.sqrt((c[1] - b[1]) ^ 2 + (c[2] - b[2]) ^ 2)
		local steps = math.ceil(length / 7)
		for s = 0, steps - 1 do
			local t = s / steps
			table.insert(out, { x = spline(a[1], b[1], c[1], d[1], t), z = spline(a[2], b[2], c[2], d[2], t) })
		end
	end
	return out
end

-- The closest spot on the road's middle: its distance, the direction out from it, and
-- which piece of road it is on. open means the road does not join back to its start.
function Track.nearest(points, x, z, open)
	local best, index, bx, bz = math.huge, 1, 0, 0
	for i = 1, if open then #points - 1 else #points do
		local a, b = points[i], points[i % #points + 1]
		local dx, dz = b.x - a.x, b.z - a.z
		local t = math.clamp(((x - a.x) * dx + (z - a.z) * dz) / math.max(dx * dx + dz * dz, 1e-6), 0, 1)
		local px, pz = a.x + dx * t, a.z + dz * t
		local d = (x - px) ^ 2 + (z - pz) ^ 2
		if d < best then best, index, bx, bz = d, i, px, pz end
	end
	local distance = math.sqrt(best)
	local ox, oz = 0, 0
	if distance > 0 then ox, oz = (x - bx) / distance, (z - bz) / distance end
	return distance, ox, oz, index, bx, bz
end

-- Keeps the car inside the edges. Hitting one bounces it and costs speed.
-- Returns whether it is on the sand, and whether it hit.
function Track.keepIn(points, car, open)
	local distance, ox, oz, _, bx, bz = Track.nearest(points, car.x, car.z, open)
	local hit = false
	if distance > Track.WallHalf then
		car.x, car.z = bx + ox * Track.WallHalf, bz + oz * Track.WallHalf
		local out = car.vx * ox + car.vz * oz
		if out > 0 then
			car.vx -= ox * out * 1.4
			car.vz -= oz * out * 1.4
			local keep = math.max(0.5, 1 - out / 120) -- a glancing touch costs little
			car.vx *= keep
			car.vz *= keep
			car.charge, car.boost = 0, 0
			hit = true
		end
	end
	return distance > Track.RoadHalf, hit
end

return Track
