-- A recording of a best run, played back as a ghost car. No Roblox objects,
-- so it can be tested by itself.
local Ghost = {}

function Ghost.new()
	return { samples = {} }
end

-- Keep a sample at most every 0.1 s, so the recording stays small.
function Ghost.record(g, t, x, z, heading)
	local last = g.samples[#g.samples]
	if last and t - last.t < 0.1 then return end
	table.insert(g.samples, { t = t, x = x, z = z, heading = heading })
end

-- Where the ghost is at time t, filling the gaps between samples. Before the
-- first sample it stands at the first spot; after the last, at the last spot.
function Ghost.at(g, t)
	local first, last = g.samples[1], g.samples[#g.samples]
	if not first then return nil end
	if t <= first.t then return first.x, first.z, first.heading end
	if t >= last.t then return last.x, last.z, last.heading end
	for i = 1, #g.samples - 1 do
		local a, b = g.samples[i], g.samples[i + 1]
		if t < b.t then
			local f = (t - a.t) / (b.t - a.t)
			-- Turn the short way round, across the -pi / pi seam.
			local turn = (b.heading - a.heading + math.pi) % (2 * math.pi) - math.pi
			return a.x + (b.x - a.x) * f, a.z + (b.z - a.z) * f, a.heading + turn * f
		end
	end
	return last.x, last.z, last.heading
end

return Ghost
