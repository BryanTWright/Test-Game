local Distress = require("../src/shared/Distress")
local Layout = require("../src/shared/Layout")
local Stages = require("../src/shared/Stages")

local seen = {}
for _, caller in Distress.Callers do
	assert(not seen[caller.name], "two callers share a name")
	seen[caller.name] = true
	assert(#caller.story <= 100, "story too long: " .. caller.name)
	for _, place in Layout.Zones do
		local line = Distress.line(caller, place)
		assert(line:find(place, 1, true) and not line:find("{", 1, true), "the call must name the area")
		assert(#line <= 110, "call too long: " .. caller.name)
	end
end

-- Stages have calls, except one that is already about freeing explorers.
for _, stage in Stages.List do assert(Distress.allowed(stage.kind), stage.name) end
assert(not Distress.allowed("explorers"))

-- Rooms: only open ones, and nil when there are none.
local function pick(k) return math.random(1, k) end
for _ = 1, 200 do
	local room = Distress.choose({ 5, 6, 7, 8 }, function(r) return r == 5 or r == 8 end, pick)
	assert(room == 6 or room == 7)
end
assert(Distress.choose({ 5 }, function() return true end, pick) == nil)
assert(Distress.choose({}, function() return false end, pick) == nil)

-- The signal only gets stronger as you get closer.
local rank = { faint = 1, weak = 2, good = 3, strong = 4 }
for steps = 1, 60 do
	assert(rank[Distress.signal(steps)] <= rank[Distress.signal(steps - 1)])
end
assert(Distress.signal(0) == "strong" and Distress.signal(60) == "faint")
print("distress tests passed")
