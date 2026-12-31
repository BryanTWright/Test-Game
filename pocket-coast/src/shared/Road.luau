-- Builds a road from pieces: { "straight", length } or { "turn", degrees, radius }.
-- Positive degrees turns right, which makes the heading smaller. Forward is
-- (-sin h, -cos h) for (x, z). No Roblox objects, so it can be tested by itself.
local Road = {}

local STEP = 6 -- studs between points, about

-- Where a turn is after travelling a fraction t of it, from its start.
local function turnPoint(x, z, heading, degrees, radius, t)
	local sweep = -math.rad(degrees) -- heading change: right turns go down
	local h = heading + sweep * t
	-- Arc length is radius * |sweep|, and the sign keeps left and right apart.
	local sign = if sweep >= 0 then 1 else -1
	return x + radius * sign * (math.cos(h) - math.cos(heading)),
		z + radius * sign * (-math.sin(h) + math.sin(heading))
end

-- Road.build(pieces, x, z, heading) returns points, endX, endZ, endHeading.
-- Points are { x =, z = } along the middle of the road, starting at (x, z).
function Road.build(pieces, x, z, heading)
	local points = { { x = x, z = z } }
	for _, piece in pieces do
		if piece[1] == "straight" then
			local length = piece[2]
			if length > 0 then
				local steps = math.ceil(length / STEP)
				local fx, fz = -math.sin(heading), -math.cos(heading)
				for s = 1, steps do
					local along = length * s / steps
					table.insert(points, { x = x + fx * along, z = z + fz * along })
				end
				x, z = x + fx * length, z + fz * length
			end
		elseif piece[1] == "turn" then
			local degrees, radius = piece[2], piece[3]
			local arc = math.rad(math.abs(degrees)) * radius
			if arc > 0 then
				local steps = math.ceil(arc / STEP)
				for s = 1, steps do
					local px, pz = turnPoint(x, z, heading, degrees, radius, s / steps)
					table.insert(points, { x = px, z = pz })
				end
				x, z = turnPoint(x, z, heading, degrees, radius, 1)
				heading -= math.rad(degrees)
			end
		end
	end
	return points, x, z, heading
end

return Road
