local Noise = require("../src/shared/Noise")
local Config = require("../src/shared/Config")
local rules = Config.Noise

-- How long can you hold the scanner before something hears you?
local function hold(loud)
	local n = Noise.new()
	for tick = 1, 6000 do
		if Noise.step(n, true, 0.01, loud, rules) then return tick / 100, n end
	end
	return nil, n
end
local explorer = hold(Config.Modes.Explorer.Noise)
local hybrid, after = hold(Config.Modes.Hybrid.Noise)
local scary = hold(Config.Modes.Scary.Noise)
assert(explorer == nil, "Explorer is silent")
assert(hybrid > 8 and hybrid < Config.ScanSeconds, "Hybrid: a warning first, but before the battery runs out")
assert(scary > 4 and scary < hybrid, "Scary is louder")
assert(after.level < 0.5, "being heard gives you some room again")

-- Being quiet empties it, and it never goes below silent.
local n = Noise.new()
n.level = 0.9
for _ = 1, 2000 do assert(not Noise.step(n, false, 0.01, 1, rules)) end
assert(n.level == 0)

-- One sweep alone is never heard. Sweeping and scanning together is.
for _, loud in { Config.Modes.Hybrid.Noise, Config.Modes.Scary.Noise } do
	local s = Noise.new()
	Noise.sweep(s, loud, rules)
	assert(not Noise.step(s, false, 0.01, loud, rules), "one sweep from silence is safe")
	Noise.sweep(s, loud, rules)
	Noise.sweep(s, loud, rules)
	assert(Noise.step(s, true, 0.01, loud, rules), "three in a row are not")
end
local quiet = Noise.new()
Noise.sweep(quiet, 0, rules)
assert(quiet.level == 0, "Explorer sweeps are silent")
assert(rules.WakeSteps <= Config.GiveUpSteps, "or the Stiller would go straight back to sleep")
print("noise tests passed")
