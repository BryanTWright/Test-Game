local Crack = require("../src/shared/Crack")
local Config = require("../src/shared/Config")

-- Standing still: one warning, then one break, at the right times.
local patch, events = Crack.new(), {}
for tick = 1, 60 do
	local event = Crack.step(patch, true, 0.1, 3)
	if event then table.insert(events, event .. math.round(tick / 10)) end
end
assert(table.concat(events, ",") == "warn1,break3", table.concat(events, ","))
assert(patch.broken)

-- Walking across is safe, and stepping off lets it settle.
local walked = Crack.new()
local crossing = Config.Crack.Size / Config.PlayerSpeed
assert(crossing < Config.Crack.Seconds / 3, "crossing at walking speed should not even warn")
for _ = 1, 20 do
	assert(Crack.step(walked, true, crossing, Config.Crack.Seconds) == nil)
	for _ = 1, 10 do Crack.step(walked, false, 0.1, Config.Crack.Seconds) end
end
assert(not walked.broken)

assert(Config.Crack.Depth < Config.JumpHeight, "you must be able to jump out")
assert(Config.Modes.Explorer.Cracks == 0 and Config.Modes.Hybrid.Cracks == 0, "Scary only")
print("crack tests passed")
